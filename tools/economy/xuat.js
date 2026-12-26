// Tính giá mọi món rồi ghi docs/design/GD4/kinh-te/so-kinh-te.json, bang-gia.md và trang/mon.js.
// node tools/economy/xuat.js          ghi tệp và in phép thử
// node tools/economy/xuat.js --kiem   chỉ so với tệp đang có, lệch thì thoát với mã 1
const fs = require('fs'), path = require('path');
const MAY = require('./may.js');
const MON = JSON.parse(fs.readFileSync(path.join(__dirname, 'mon.json'), 'utf8'));
const RA = path.join(__dirname, '../../docs/design/GD4/kinh-te');
const S = MAY.GOC, K = MAY.tinh(MON, S), T = MAY.thu(MON, S, K);

const NPC = { vukhi: 'Vũ khí', nhuyeupham: 'Nhu yếu phẩm', yte: 'Y tế', trangbi: 'Trang bị', vatlieu: 'Vật liệu' };
const MUC = ['', 'xa lạ', 'quen thuộc', 'tin tưởng'];
const NHOM = {
  suutam: 'Đồ sưu tầm', vatlieu: 'Vật liệu', quai: 'Đồ từ quái', tien: 'Đồ tiền', sach: 'Sách', banve: 'Bản vẽ súng', sung: 'Súng', phukien: 'Phụ kiện',
  dan: 'Đạn', nem: 'Đồ ném', canchien: 'Cận chiến', giap: 'Giáp', mu: 'Mũ', balo: 'Balo', tuinguc: 'Túi đeo ngực', bosua: 'Bộ sửa', yte: 'Đồ y tế', anuong: 'Ăn uống',
};
for (const m of MON) if (!NHOM[m.nhom]) throw new Error(`Nhóm lạ: ${m.nhom} (${m.id})`);

const mon = MON.map((m) => {
  const r = K.R[m.id];
  return {
    id: m.id, ten: m.ten, en: m.en, nhom: m.nhom, bac: m.bac, donVi: m.donvi,
    giaTri: r.v, npcMuaLai: m.khongBan ? null : r.v,
    npcBan: r.npc ? { npc: m.npc[0], muc: r.npc, gia: r.mua } : null,
    che: r.che ? { ban: r.che.ban, ra: r.che.so, vatLieu: r.che.can, banVe: r.che.banVe, ton: Math.round(r.phi * 10) / 10 } : null,
    thao: r.thao || null, nguon: m.nguon || [],
  };
});
const json = JSON.stringify({ ghiChu: 'Tệp sinh từ tools/economy/xuat.js. Mọi số là TẠM.', soChung: S, mon }, null, 1) + '\n';

const ten = (ds) => ds.map(([id, n]) => `${n} ${K.M[id].ten}`).join(', ');
const dong = [
  '# Bảng giá mọi món, bản thử', '',
  'Tệp sinh từ `tools/economy/xuat.js`, không sửa tay. Mọi số là TẠM (D-137, D-138). Giá trị cũng là giá NPC linh tinh mua lại.', '',
];
for (const n in NHOM) {
  dong.push(`## ${NHOM[n]}`, '', '| Mã | Tên | Bậc | Giá trị | NPC bán | Chế từ | Tháo ra |', '|---|---|---|---|---|---|---|');
  for (const m of mon.filter((x) => x.nhom === n)) {
    const ban = m.npcBan ? `${m.npcBan.gia} (${NPC[m.npcBan.npc]}, ${MUC[m.npcBan.muc]})` : '';
    const che = m.che ? `${ten(m.che.vatLieu)}, ra ${m.che.ra}` : '';
    dong.push(`| ${m.id} | ${m.ten} | ${m.bac || ''} | ${m.giaTri}${m.npcMuaLai === null ? ' (không bán lại được)' : ''} | ${ban} | ${che} | ${m.thao ? ten(m.thao) : ''} |`);
  }
  dong.push('');
}
const tep = {
  [path.join(RA, 'so-kinh-te.json')]: json,
  [path.join(RA, 'bang-gia.md')]: dong.join('\n'),
  [path.join(__dirname, 'trang/mon.js')]: `window.MON=${JSON.stringify(MON)};\n`,
};

const f = (x) => x.toFixed(2);
console.log(`${MON.length} món. Món hở giá: ${K.loi.length}${K.loi.map((x) => ' ' + x.id).join('')}`);
console.log(`Mất bộ đồ cấp 4: ${f(T.go)} trận rẻ. Món sưu tầm bậc 7: ${f(T.mon7Tran)} trận. Sống sót map khó: ${f(T.khoTran)} trận.`);
console.log(`Gặp món sưu tầm bậc 7: ${f(1 / T.re.co7)} trận dễ, ${f(1 / T.kho.co7)} trận khó, ${f(1 / T.hom[6].co7)} hòm cấp 7 thường.`);
console.log(`Hòm cấp 7 có thẻ: ${f(100 * T.hom[6].co7CoThe)}% có món sưu tầm bậc 7.`);
console.log(`Chưa có nguồn: ${K.nhac.filter((x) => x.kieu === 'nguon').map((x) => x.id).join(', ')}`);
let hong = K.loi.length > 0;
for (const p in tep) {
  if (process.argv.includes('--kiem')) {
    if (!fs.existsSync(p) || fs.readFileSync(p, 'utf8') !== tep[p]) { console.log(`Lệch: ${path.basename(p)}`); hong = true; }
  } else fs.writeFileSync(p, tep[p]);
}
process.exit(hong ? 1 : 0);
