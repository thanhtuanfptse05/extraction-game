// Sinh danh mục thử GĐ4.0 từ cùng nguồn với bảng kinh tế.
const fs = require('node:fs');
const path = require('node:path');
const { execFileSync } = require('node:child_process');
const MAY = require('./may.js');
const MON = require('./mon.json');

const kinds = { suutam: 'loot', vatlieu: 'material', tien: 'cash' };
// Chỉ tái dùng ID khi món mẫu và món thật đại diện cùng một vật phẩm.
const legacy = {
  ĐT1: 'item_usb_drive', ĐT2: 'item_parts', ĐT3: 'item_hard_drive',
  ĐT5: 'item_smartphone', ĐT6: 'item_camera', ĐT7: 'item_tablet', ĐT8: 'item_laptop',
  MN14: 'item_old_watch', MN18: 'item_antique_vase', MN21: 'item_gold_ring', MN22: 'item_gold_necklace',
  M1: 'item_scrap_metal', M2: 'item_fabric', M3: 'item_bolts', M4: 'item_duct_tape',
  M7: 'item_copper_wire', M8: 'item_batteries', N2: 'item_cash_bundle',
};

const { R } = MAY.tinh(MON, MAY.GOC);
const items = MON.filter((item) => item.nhom in kinds && item.nguon?.includes('hom'));
const ids = new Set();
const q = JSON.stringify;
const lines = [
  '--!strict',
  '-- Sinh từ tools/economy/xuat-do-loot.js. Số liệu thử, chỉ kích hoạt ở Dev và Studio.',
  '',
  'local Types = require("../Contracts/Types")',
  '',
  'export type Entry = { code: string, def: Types.ItemDef, en: string, vi: string, category: string? }',
  '',
  'local list: { Entry } = {',
];

for (const item of items) {
  const id = legacy[item.id] || 'item_gd4_' + item.id.toLowerCase().replace(/^đ/, 'd');
  if (!/^item_[a-z0-9_]+$/.test(id) || ids.has(id)) throw new Error(`ID không hợp lệ: ${id}`);
  ids.add(id);
  const kind = kinds[item.nhom];
  const fields = [
    `id = ${q(id)}`, `kind = ${q(kind)}`, `nameKey = ${q(`item.gd4.${id}.name`)}`,
    `rank = ${item.bac}`, `weight = ${item.kg}`, `value = ${R[item.id].v}`,
    `stack = ${kind === 'loot' ? 1 : 10}`,
  ];
  lines.push('\t{', `\t\tcode = ${q(item.id)},`, `\t\ten = ${q(item.en)},`, `\t\tvi = ${q(item.ten)},`);
  if (item.loai) lines.push(`\t\tcategory = ${q(item.loai)},`);
  lines.push('\t\tdef = {', ...fields.map((field) => `\t\t\t${field},`), '\t\t},', '\t},');
}
lines.push(
  '}', '',
  'export type Part = { code: string, count: number }',
  'export type Rule = { value: number, market: boolean, sellable: boolean, recipe: { Part }?, yield: number?, salvage: { Part }? }',
  '',
  'local trade: { [string]: Rule } = {',
);
const pairs = (values) => `{ ${values.map(([code, count]) => `{ code = ${q(code)}, count = ${count} }`).join(', ')} }`;
for (const item of MON) {
  const itemRule = R[item.id];
  const fields = [
    `value = ${itemRule.v}`, `market = ${itemRule.npc > 0}`, `sellable = ${!item.khongBan}`,
  ];
  if (itemRule.che) fields.push(`recipe = ${pairs(itemRule.che.can)}`, `yield = ${itemRule.che.so}`);
  if (itemRule.thao) fields.push(`salvage = ${pairs(itemRule.thao)}`);
  lines.push(`\t[${q(item.id)}] = { ${fields.join(', ')} },`);
}
lines.push('}', '', 'return {', '\tlist = list,');
lines.push('\tweights = {');
for (const row of MAY.GOC.hom) lines.push(`\t\t{ ${row.map((percent) => Math.round(percent * 100)).join(', ')} },`);
lines.push(
  '\t},', `\tcount = { ${MAY.GOC.lan.join(', ')} },`,
  `\tcollectible = ${MAY.GOC.phanST},`, `\tmaterial = ${MAY.GOC.phanVL},`,
  `\tcash = ${MAY.GOC.phanTien},`, `\ttagBonus = ${MAY.GOC.phanTheoThe},`,
  `\tnpcMultiplier = ${MAY.GOC.nhan},`, '\ttrade = trade,', '}', '',
);

const target = path.join(__dirname, '../../src/Shared/Data/DevLoot.luau');
const output = execFileSync('stylua', ['--stdin-filepath', target, '-'], {
  input: lines.join('\n'), encoding: 'utf8',
}).replace(/\r\n/g, '\n');
if (process.argv.includes('--kiem')) {
  const existing = fs.readFileSync(target, 'utf8').replace(/\r\n/g, '\n');
  if (existing !== output) throw new Error('Dữ liệu DevLoot lệch. Chạy node tools/economy/xuat-do-loot.js.');
} else {
  fs.writeFileSync(target, output);
}
console.log(`${items.length} món GĐ4.0.`);
