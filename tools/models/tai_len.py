"""Tai ca mot thu muc anh, am thanh, model len Roblox qua Open Cloud Assets API, khong bao gio tai hai lan cung mot tep.
Ban chep tu kho roblox-kb (skills/roblox-game-builder/assets/tai_len.py), them --chi de tai rieng vai tep.
Trong game nay: thu muc la assets/export (models/*.fbx, icons/*.png); xong thi chay tools/models/ghi_danh_muc.py.
  python tai_len.py <thu_muc> --user <userId> | --group <groupId>      chay kho: chi liet ke se lam gi, khong gui gi
  python tai_len.py <thu_muc> --user <userId> --chay                   gui that
  python tai_len.py <thu_muc> --user <userId> --chi models/wpn_rifle_sample.fbx[,...] [--chay]   chi cac tep co ten chua chuoi nay
  python tai_len.py <thu_muc> --kiem                                   hoi lai trang thai duyet cua cac mon da gui
  python tai_len.py <thu_muc> --cap-quyen <universeId> [--chi ...] [--chay]   cap quyen Use cho mot game (universe)
     voi moi mon da co ID ma chua cap; di kem --user/--group thi tai truoc roi cap. Toi da 50 mon moi lan goi.
  python tai_len.py <thu_muc> --cap-quyen-nguoi <userId> [--chi ...] [--chay]  cap quyen Use cho mot tai khoan
     Can khi Studio dang nhap tai khoan khac chu asset: LoadAsset doi CA game LAN tai khoan Studio co quyen dung model
     (tai khoan phai la ban be/Connection cua chu asset theo trang Permissions cua Creator Hub).
     Quyen da cap KHONG go duoc (tai lieu Roblox "Asset privacy"), chi cap cho game cua minh.
Khoa API: tao o create.roblox.com/dashboard/credentials (quyen assets: Read + Write; them asset-permissions: Write
neu dung --cap-quyen), dat vao bien moi truong ROBLOX_ASSET_KEY. KHONG dan khoa vao chat, khong ghi vao tep, khong dua len git.
So ghi <thu_muc>/tai_len.json nho ma bam noi dung tung tep: tep da co ID thi bo qua, tep doi noi dung thi tai ban moi.
Truoc khi gui, so ghi "dang_gui"; neu may tat giua chung thi lan sau KHONG tu gui lai ma bao de nguoi kiem (tranh trung).
Xong thi in <thu_muc>/ids.luau: bang ten -> ID de game doc. Mon chua duoc duyet se im lang hoac trang trong game.
Gioi han theo tai lieu Roblox (doc 18/12/2026): moi tep toi da 20 MB; anh nho hon 8000x8000; am thanh toi da 7 phut,
10 tep moi thang neu chua xac minh danh tinh, 100 neu da xac minh; model .fbx .gltf .glb vao thanh Package.
Da tai that 1 model ngay 20/12/2026 (Approved). --cap-quyen moi thu voi may chu gia: lan dau hay cap 1 mon (--chi).
"""
import hashlib, http.client, json, os, sys, time, urllib.error, urllib.parse, urllib.request, uuid
API = "https://apis.roblox.com/assets/v1"
QUYEN_API = "https://apis.roblox.com/asset-permissions-api/v1"   # beta; PATCH /assets/permissions, <= 50 mon moi lan
TYPES = {".png": ("Image", "image/png"), ".jpg": ("Image", "image/jpeg"), ".jpeg": ("Image", "image/jpeg"),
         ".bmp": ("Image", "image/bmp"), ".tga": ("Image", "image/tga"),
         ".mp3": ("Audio", "audio/mpeg"), ".ogg": ("Audio", "audio/ogg"), ".wav": ("Audio", "audio/wav"), ".flac": ("Audio", "audio/flac"),
         ".fbx": ("Model", "model/fbx"), ".gltf": ("Model", "model/gltf+json"), ".glb": ("Model", "model/gltf-binary")}
MAX_BYTES, MAX_IMG, WAIT, LO_QUYEN = 20 * 1024 * 1024, 8000, 120, 50

def local_base(env, default):
    b = os.environ.get(env)   # chi de thu voi may chu gia tren chinh may nay
    if not b: return default
    if urllib.parse.urlsplit(b).hostname not in ("127.0.0.1", "localhost"): sys.exit(f"{env} chi duoc tro ve 127.0.0.1")
    return b
def api_base(): return local_base("TAI_LEN_API", API)
def quyen_base(): return local_base("TAI_LEN_QUYEN_API", QUYEN_API)
def call(url, key, data=None, ctype=None, method=None):
    req = urllib.request.Request(url, data=data, method=method, headers={"x-api-key": key, **({"Content-Type": ctype} if ctype else {})})
    try:
        with urllib.request.urlopen(req, timeout=300) as r: return json.loads(r.read() or b"{}")
    except urllib.error.HTTPError as e:
        raise RuntimeError(f"HTTP {e.code}: {e.read()[:300].decode('utf-8', 'ignore')}")   # giu loi cua Roblox de doc
def multipart(meta, name, blob, ctype):
    b = uuid.uuid4().hex
    head = (f'--{b}\r\nContent-Disposition: form-data; name="request"\r\n\r\n{json.dumps(meta)}\r\n'
            f'--{b}\r\nContent-Disposition: form-data; name="fileContent"; filename="{name}"\r\nContent-Type: {ctype}\r\n\r\n')
    return head.encode() + blob + f"\r\n--{b}--\r\n".encode(), f"multipart/form-data; boundary={b}"
def check(path, ext, size):
    """Tra ve loi (chuoi) hoac None."""
    if ext not in TYPES: return "dinh dang khong ho tro"
    if size == 0: return "tep rong"
    if size > MAX_BYTES: return f"lon hon 20 MB ({size / 1048576:.1f} MB)"
    if TYPES[ext][0] == "Image":
        try:
            from PIL import Image
            with Image.open(path) as im:
                if max(im.size) >= MAX_IMG: return f"anh {im.size[0]}x{im.size[1]}, phai nho hon 8000x8000"
        except ImportError: pass
        except Exception as e: return f"anh hong: {str(e)[:60]}"
    return None
def scan(folder, book):
    rows = []
    for d, _, fs in sorted(os.walk(folder)):
        for f in sorted(fs):
            if f in ("tai_len.json", "ids.luau"): continue
            p = os.path.join(d, f); rel = os.path.relpath(p, folder).replace("\\", "/"); ext = os.path.splitext(f)[1].lower()
            if ext not in TYPES and ext in (".json", ".txt", ".md", ".luau", ".py", ".blend"): continue   # tep phu, khong bao loi
            size = os.path.getsize(p); err = check(p, ext, size); old = book.get(rel, {})
            with open(p, "rb") as h: sha = hashlib.sha1(h.read()).hexdigest()
            if err: st = "loi"
            elif old.get("sha") == sha and old.get("assetId"): st = "da_co"
            elif old.get("sha") == sha and old.get("state") == "dang_gui": st = "kiem_tay"; err = "lan truoc dang gui thi dut: xem Creator Dashboard; da co thi dien assetId vao tai_len.json, chua co thi xoa muc nay roi chay lai"
            elif old.get("assetId"): st = "doi_noi_dung"
            else: st = "moi"
            rows.append({"rel": rel, "path": p, "ext": ext, "size": size, "sha": sha, "st": st, "err": err})
    return rows
def save(folder, book):
    with open(os.path.join(folder, "tai_len.json"), "w", encoding="utf-8") as h: json.dump(book, h, indent=1, ensure_ascii=False, sort_keys=True)
def wait_op(op, key):
    t0 = time.time()
    while not op.get("done"):
        if time.time() - t0 > WAIT: return op
        time.sleep(float(os.environ.get("TAI_LEN_NGHI", "2")))
        op = call(f"{api_base()}/{op['path']}", key)
    return op
def upload(row, creator, key, folder, book):
    kind, ctype = TYPES[row["ext"]]; name = os.path.splitext(os.path.basename(row["rel"]))[0][:50]
    meta = {"assetType": kind, "displayName": name, "description": "", "creationContext": {"creator": creator}}
    with open(row["path"], "rb") as h: body, ct = multipart(meta, os.path.basename(row["rel"]), h.read(), ctype)
    prev = book.get(row["rel"]) if book.get(row["rel"], {}).get("assetId") else None   # ban cu con dung duoc thi giu lai khi ban moi hong
    book[row["rel"]] = {"sha": row["sha"], "type": kind, "state": "dang_gui", "truoc": prev}; save(folder, book)
    try: op = call(f"{api_base()}/assets", key, body, ct)
    except RuntimeError as e:   # Roblox tra loi ro rang la khong nhan: an toan de thu lai
        book[row["rel"]] = prev or {"sha": "", "type": kind, "state": "loi", "loi": str(e)}; save(folder, book); return f"LOI {e}"
    except (OSError, http.client.HTTPException) as e:   # dut mang giua chung: khong biet Roblox da nhan chua, de nguyen "dang_gui"
        return f"DUT {type(e).__name__}"
    book[row["rel"]]["op"] = op.get("path"); save(folder, book)
    return finish(row["rel"], wait_op(op, key), folder, book)
def finish(rel, op, folder, book):
    e = book[rel]
    if not op.get("done"): e["state"] = "cho"; save(folder, book); return "CHO (chay lai voi --kiem)"
    r = op.get("response")
    if not r:
        why = json.dumps(op.get("error") or op.get("status") or op)[:200]
        book[rel] = e.get("truoc") or {"sha": "", "type": e["type"], "state": "loi", "loi": why}; save(folder, book); return f"LOI {why}"
    e.pop("truoc", None); e.update(state="xong", assetId=str(r.get("assetId")), duyet=(r.get("moderationResult") or {}).get("moderationState", "?")); save(folder, book)
    return f"ID {e['assetId']} duyet: {e['duyet']}"
def write_ids(folder, book):
    rows = [(os.path.splitext(k)[0], v) for k, v in sorted(book.items()) if v.get("assetId")]
    with open(os.path.join(folder, "ids.luau"), "w", encoding="utf-8", newline="\n") as h:
        h.write("-- sinh boi tai_len.py; dung: \"rbxassetid://\" .. ID. Model vao thanh Package (Toolbox > Inventory > My Packages)\nreturn {\n")
        for k, v in rows: h.write(f'\t["{k}"] = {v["assetId"]}, -- {v["type"]}, duyet: {v.get("duyet", "?")}\n')
        h.write("}\n")
    return len(rows)

def grant(folder, book, kind, uni, key, chi, run):
    """Cap quyen Use cho game (kind "Universe") hoac tai khoan (kind "User") uni voi moi mon da xong ma chua cap.
    Tra ve 0 neu khong loi."""
    field, who = ("quyen", "game") if kind == "Universe" else ("quyen_nguoi", "tai khoan")
    todo = [(rel, e) for rel, e in sorted(book.items()) if e.get("assetId") and e.get("state") == "xong" and uni not in e.get(field, [])]
    if chi: todo = [(rel, e) for rel, e in todo if any(c in rel for c in chi)]
    for rel, e in todo: print(f"cap_quyen    {e['type']:6} {e['assetId']:>16}  {rel}")
    print(f"\nse cap quyen Use cho {who} {uni}: {len(todo)} mon, {-(-len(todo) // LO_QUYEN)} lan goi" + (" (quyen da cap khong go duoc)" if kind == "Universe" else ""))
    if not run: print("CHAY KHO: chua gui gi. Them --chay de gui that."); return 0
    fail = 0
    for i in range(0, len(todo), LO_QUYEN):
        lo = todo[i:i + LO_QUYEN]
        body = {"subjectType": kind, "subjectId": uni, "action": "Use",
                # grantToDependencies chi nhan voi Universe + Use (Roblox tra 400 "CompositeGrantConfig..." voi User)
                "requests": [{"assetId": e["assetId"], **({"grantToDependencies": True} if kind == "Universe" else {})} for _, e in lo]}
        try: r = call(f"{quyen_base()}/assets/permissions", key, json.dumps(body).encode(), "application/json", "PATCH")
        except (RuntimeError, OSError, http.client.HTTPException) as err:   # cap lai cung mot quyen khong hai gi: an toan de chay lai
            print(f"[lo {i // LO_QUYEN + 1}] LOI {err}"); fail += len(lo); continue
        ok = {str(x) for x in r.get("successAssetIds") or []}
        for rel, e in lo:
            if e["assetId"] in ok: e[field] = sorted(set(e.get(field, [])) | {uni})
        save(folder, book); fail += len(lo) - sum(1 for _, e in lo if e["assetId"] in ok)
        print(f"[lo {i // LO_QUYEN + 1}] cap {len(ok)}/{len(lo)} mon" + (f"; loi: {json.dumps(r.get('errors'))[:300]}" if r.get("errors") else ""))
    print("cap quyen:", fail, "mon loi")
    return 1 if fail else 0
def send(folder, book, creator, key, chi, run):
    rows = scan(folder, book)
    if chi: rows = [r for r in rows if any(c in r["rel"] for c in chi)]
    todo = [r for r in rows if r["st"] in ("moi", "doi_noi_dung")]; bad = [r for r in rows if r["err"]]
    for r in rows: print(f'{r["st"]:13} {TYPES.get(r["ext"], ("?",))[0]:6} {r["size"] / 1024:8.0f} KB  {r["rel"]}' + (f'   <- {r["err"]}' if r["err"] else ""))
    audio = sum(1 for r in todo if TYPES[r["ext"]][0] == "Audio")
    print(f"\nse gui {len(todo)} tep ({sum(r['size'] for r in todo) / 1048576:.1f} MB), bo qua {sum(1 for r in rows if r['st'] == 'da_co')} tep da co ID, {len(bad)} tep co van de")
    if audio: print(f"luu y: {audio} tep am thanh; gioi han 10 tep/thang neu chua xac minh danh tinh, 100 neu da xac minh")
    if any(r["st"] == "doi_noi_dung" for r in todo): print("luu y: tep doi noi dung se thanh asset MOI (ID moi); ID cu van ton tai tren Roblox")
    if not run: print("CHAY KHO: chua gui gi. Them --chay de gui that."); return 1 if bad else 0
    fail = 0
    for i, r in enumerate(todo, 1):
        res = upload(r, creator, key, folder, book); fail += res.startswith("LOI"); print(f"[{i}/{len(todo)}] {r['rel']} -> {res}")
        if res.startswith("DUT"): print("mat ket noi, dung ca lo. Chay lai sau; tep dang gui do se duoc danh dau de kiem tay."); fail += 1; break
    print("ids.luau:", write_ids(folder, book), "mon;", fail, "loi")
    return 1 if (fail or bad) else 0

def main(a):
    if not a or a[0].startswith("-"): sys.exit(__doc__)
    folder = a[0]; run = "--chay" in a; recheck = "--kiem" in a
    if not os.path.isdir(folder): sys.exit(f"khong thay thu muc {folder}")
    bp = os.path.join(folder, "tai_len.json"); book = json.load(open(bp, encoding="utf-8")) if os.path.isfile(bp) else {}
    grants = []
    for flag, kind in (("--cap-quyen", "Universe"), ("--cap-quyen-nguoi", "User")):
        if flag not in a: continue
        v = a[a.index(flag) + 1] if a.index(flag) + 1 < len(a) else ""
        if not v.isdigit(): sys.exit(f"can {flag} <so>")
        grants.append((kind, v))
    chi = a[a.index("--chi") + 1].split(",") if "--chi" in a else None
    key = os.environ.get("ROBLOX_ASSET_KEY", "")
    if (run or recheck) and not key: sys.exit("thieu bien moi truong ROBLOX_ASSET_KEY (dung dan khoa vao chat)")
    api_base(); quyen_base()   # sai dia chi thi dung ngay, truoc khi gui khoa di dau
    if recheck:
        for rel, e in sorted(book.items()):
            if e.get("op") and e.get("state") in ("cho", "xong") and e.get("duyet") != "Approved":
                print(rel, "->", finish(rel, call(f"{api_base()}/{e['op']}", key), folder, book))
        print("ids.luau:", write_ids(folder, book), "mon"); return 0
    creator = {"userId": a[a.index("--user") + 1]} if "--user" in a else {"groupId": a[a.index("--group") + 1]} if "--group" in a else None
    if creator and not list(creator.values())[0].isdigit(): sys.exit("can --user <so> hoac --group <so>")
    if not creator and not grants: sys.exit("can --user <so> hoac --group <so> (hoac --cap-quyen / --cap-quyen-nguoi <so>)")
    rc = send(folder, book, creator, key, chi, run) if creator else 0
    for kind, v in grants: print(); rc = grant(folder, book, kind, v, key, chi, run) or rc
    return rc
if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
