"""Build seven private WAV banks from the frozen ballot. No network or player data."""
import argparse
import hashlib
import json
import re
import struct
import wave
from collections import defaultdict
from pathlib import Path

SHA = "57cc16e0f0b34f280b97ca2337e2563a8046e8ac28aa22526e29b6802ddd31f5"
RATE = 44100
GAP = int(.12 * RATE)
GROUPS = {
    "kit": "kit",
    "pistol": "glock_17 colt_python desert_eagle",
    "smg": "uzi mp5 p90 vector",
    "shotgun": "hai_nong remington_870 spas_12",
    "rifle": "ak_47 m4a1 aug scar_l",
    "sniper": "kar98k svd awm",
    "mg": "rpk m249 m134",
}
KINDS = {g: k for k, names in GROUPS.items() for g in names.split()}


def load(source):
    raw = (source / 'manifest.json').read_bytes()
    if hashlib.sha256(raw).hexdigest() != SHA:
        raise ValueError("Unexpected approval manifest")
    data = json.loads(raw)
    ballot = (source / data["ballot"]).read_bytes()
    assert hashlib.sha256(ballot).hexdigest() == data["ballot_sha256"]
    items = json.loads(ballot)["items"]
    assert len(items) == len(data["items"]) == 338
    for e in data["items"]:
        assert items.pop(e["cue"])["selected"] == e["selected"]
        file = e["files"]["wav"]
        path = source / file["path"]
        assert hashlib.sha256(path.read_bytes()).hexdigest() == file["sha256"]
        with wave.open(str(path), 'rb') as w:
            assert w.getparams()[:3] == (1, 2, RATE)
            pcm = w.readframes(w.getnframes())
        assert abs(len(pcm) / (2 * RATE) - e["seconds"]) < .00001
        yield e, pcm


def offset(pcm):
    # Peak 1 ms energy of a mechanical contact, matching the audition mixer.
    samples = struct.unpack('<%dh' % (len(pcm) // 2), pcm)
    def energy(i):
        return sum(x*x for x in samples[i:i+44])
    peak = max(range(0, len(samples), 44), key=energy)
    assert energy(peak) > 0
    return min(peak, round(.13 * RATE))


def build(source, dest, module):
    dest.mkdir(parents=True, exist_ok=True)
    cues = defaultdict(dict)
    marks = defaultdict(dict)
    banks = defaultdict(bytearray)
    rows = []
    for e, pcm in load(source):
        g, k = e["gun"], e["action"]
        assert k not in cues[g]
        name = KINDS[g]
        tape = banks[name]
        tape.extend(bytes(2 * GAP))
        start = len(tape) // 2
        attack = offset(pcm) if e['kind'] in ('part', 'shared') or k in ('dry', 'selector') else 0
        cues[g][k] = (start, len(pcm)//2, attack, e['vote'])
        tape.extend(pcm)
        tape.extend(bytes(2 * GAP))
        for event in e['markers']:
            if len(event) > 2:
                marker = event[2]
                assert marks[g].setdefault(marker, event[1]) == event[1]
        rows.append((e["selected"], name, start, len(pcm)//2, attack, hashlib.sha256(pcm).hexdigest()))
    assert set(cues) == set(KINDS)
    result = {}
    for name, tape in banks.items():
        assert len(tape) < 20_000_000 and len(tape) < RATE * 2 * 420
        filename = f'Extraction_SFX_{name}_01.wav'
        path = dest / filename
        if path.exists():
            with wave.open(str(path)) as w:
                assert w.readframes(w.getnframes()) == tape, "Bank changed. Check upload history."
        else:
            with wave.open(str(path),'wb') as w:
                w.setparams((1, 2, RATE, 0, 'NONE', ''))
                w.writeframes(tape)
        with wave.open(str(path)) as w:
            for _, bank, start, size, _, digest in rows:
                if bank != name:
                    continue
                w.setpos(start-GAP)
                assert not any(w.readframes(GAP))
                assert hashlib.sha256(w.readframes(size)).hexdigest() == digest
                assert not any(w.readframes(GAP))
        result[name] = {'sha256':hashlib.sha256(path.read_bytes()).hexdigest(), 'seconds':len(tape)/(2*RATE)}
    (dest.parent/'bank-details.json').write_text(json.dumps(dict(banks=result, clips=rows), indent=2))
    if module:
        lines = ['--!strict','-- Sinh từ phiếu chốt bằng tools/audio/gun_banks.py. Đơn vị mẫu, mono 44100 Hz.',
                 '-- Từng hàng gồm vị trí, độ dài, mốc chạm và chữ đã chọn.',
                 'export type Cue = {number | string}', 'export type Bank = {name: string, cues: {[string]: Cue}, marks: {[string]: string}}',
                 'return {']
        for g, table in cues.items():
            lines.append(f'\t{g} = {{\n\t\tname = "{KINDS[g]}",\n\t\tcues = {{')
            for k,(start,n,at,v) in table.items():
                assert re.fullmatch('[A-Za-z0-9_]+',k)
                key = f'["{k}"]' if k in ('return','break') else k
                lines.append(f'\t\t\t{key} = {{ {start}, {n}, {at}, "{v}" }},')
            lines.append('\t\t},\n\t\tmarks = {')
            for m,key in sorted(marks[g].items()):
                lines.append(f'\t\t\t{m} = "{key}",')
            lines.append('\t\t},\n\t},')
        lines.append('} :: { [string]: Bank }')
        module.write_text('\n'.join(lines)+'\n',encoding='utf8',newline='\n')
    print(f'{len(rows)} verified cues across {len(banks)} banks')
    for k,info in result.items():
        print(k,round(info["seconds"],3))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source",type=Path)
    parser.add_argument("dest",type=Path)
    parser.add_argument("--module",type=Path)
    args=parser.parse_args()
    build(args.source,args.dest,args.module)
