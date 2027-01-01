// Chỉ mô phỏng thiết kế CX-003. LootRoll trong trận có bảng riêng.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const root = path.join(__dirname, '../../docs/design/GD4/kinh-te');
const s = require(path.join(root, 'so-kinh-te.json')).soChung;
const rows = fs.readFileSync(path.join(root, 'ty-le-hom.md'), 'utf8').split('\n')
  .filter(line => /^\| [1-7] \|/.test(line))
  .map(line => line.split('|').slice(1, -1).map(cell => Number(cell.trim().replace(',', '.').replace('%', ''))));
assert.equal(rows.length, 7);
assert.deepEqual([s.phanST, s.phanVL, s.phanTien, s.phanTheoThe], [50, 80, 15, 20]);
let seed = 302;
function random() {
  seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0;
  return seed / 4294967296;
}
const samples = 1000000;
function check(observed, expected, count) {
  const tolerance = 6 * Math.sqrt(expected * (1 - expected) / count) + 1 / count;
  assert.ok(Math.abs(observed / count - expected) <= tolerance, JSON.stringify({observed, expected, count}));
}
for (const [i, row] of rows.entries()) {
  const mean = s.lan[i], weights = s.hom[i];
  assert.deepEqual(row.slice(0, 9), [i + 1, mean, ...weights]);
  assert.ok(Math.abs(weights.reduce((a, b) => a + b) - 100) < 1e-8);
  for (const card of [0, 1]) {
    const ranks = Array(7).fill(0), groups = [0, 0, 0, 0];
    let pulls = 0, rare = 0, priority = 0;
    for (let n = 0; n < samples; n++) {
      const count = Math.floor(mean + random());
      pulls += count;
      let hit = false;
      for (let j = 0; j < count; j++) {
        if (j >= card) {
          if (random() * 100 >= s.phanST) {
            const r = random() * 100;
            groups[r < s.phanVL ? 1 : r < s.phanVL + s.phanTien ? 2 : 3]++;
            continue;
          }
          groups[0]++;
          if (card && random() * 100 < s.phanTheoThe) priority++;
        }
        let roll = random() * 100, rank = 0;
        while (rank < 6 && roll >= weights[rank]) roll -= weights[rank++];
        ranks[rank]++;
        if (rank === 6) hit = true;
      }
      if (hit) rare++;
    }
    const free = pulls - card * samples;
    check(pulls - Math.floor(mean) * samples, mean % 1, samples);
    groups.forEach((v, k) => check(v, [.5, .4, .075, .025][k], free));
    ranks.forEach((v, k) => check(v, weights[k] / 100, groups[0] + card * samples));
    if (card) check(priority, .2, groups[0]);
    const p = weights[6] / 100;
    const expected = 1 - (1 - card * p) * (1 - p / 2) ** (Math.floor(mean) - card) * (1 - (mean % 1) * p / 2);
    assert.ok(Math.abs(expected * 100 - row[9 + card]) <= .000501);
    check(rare, expected, samples);
    console.log(JSON.stringify({tier: i + 1, card, samples, pulls, rare, expected, groups, ranks, priority}));
  }
}
