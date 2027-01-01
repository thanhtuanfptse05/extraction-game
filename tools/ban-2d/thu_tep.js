// Thử tệp thay đổi chung trên trang thật: NODE_PATH=$(npm root -g) node tools/ban-2d/thu_tep.js <thư mục do dong_goi.py tạo, kèm bàn>
// Chép sang thư mục tạm rồi mới sửa, không đụng thay-doi.js của thư mục đưa vào.
'use strict'
const A = require('node:assert'), fs = require('fs'), path = require('path'), { chromium } = require('playwright'), PA = require('./phuong_an.js')
const nguon = path.resolve(process.argv[2]), tam = fs.mkdtempSync(path.join(require('os').tmpdir(), 'ban-2d-')), tep = path.join(tam, 'thay-doi.js')
fs.symlinkSync(path.join(nguon, 'Ban-quy-hoach-2D.html'), path.join(tam, 'ban.html'))
const mau = fs.readFileSync(path.join(__dirname, 'thay-doi.js'), 'utf8'), P = JSON.parse(fs.readFileSync(path.join(nguon, 'du-lieu/can-cu.json'), 'utf8'))
const ghi = (cc, hm) => fs.writeFileSync(tep, PA.ghiTep(PA.ghiTep(mau, 'can-cu', 'bbf9a98b', cc), 'ho-marlow', '8f0db1cd', hm))
const lech = (a, b) => Math.abs(((a - b) % 360 + 540) % 360 - 180)
;(async () => {
  const b = await chromium.launch(), moi = () => b.newContext({ viewport: { width: 1440, height: 860 } }), loi = []
  const mo = async c => { const p = c.pages()[0] || await c.newPage(); if (!p.co) { p.co = 1; p.on('pageerror', e => loi.push(e.message)) } await p.goto('file://' + tam + '/ban.html'); await p.waitForFunction(() => window.banBoCuc, null, { timeout: 8000 }).catch(e => { throw Error(loi.join() || e.message) }); return p }
  const cho = p => p.evaluate(() => plans[3].items.flatMap(leaves).map(n => [n.id, n.x, n.y, n.a, n.k]))
  const luu = p => p.evaluate(() => !document.getElementById('bdLuu').hidden)
  // tệp trống: y bản đang chạy, không mời lưu
  ghi([], [])
  const c1 = await moi(); let p = await mo(c1)
  const goc = new Map((await cho(p)).map(n => [n[0], n])); A.equal(goc.size, P.mon.length); A.equal(await luu(p), false)
  // người khác ghi tệp: máy đang mở và máy mới đều thấy như nhau, cả hai map
  const xoay = P.mon.findIndex(m => m[0] !== 'tavern' && goc.get(m[6]) && Math.abs(m[3]) > 5), xoa = P.mon.length - 1, m = P.mon[xoay]
  ghi([{ mon: xoay, dx: 5, dz: -3, xoay: 20, ghi: 'thử' }, { xoa: [xoa] }, { them: [m[0], 0, 200, 45] }], [{ mon: 2663, x: 1746, z: 655 }, { nha: 'P11 Nhà bắc', dx: -3 }])
  const c2 = await moi()
  for (const c of [c1, c2]) {
    p = await mo(c); const q = await cho(p), t = q.find(n => n[0] === m[6])
    A.ok(Math.abs(t[1] - m[1] - 5) < 0.002 && Math.abs(t[2] - m[2] + 3) < 0.002 && lech(t[3], m[3] + 20) < 0.01, JSON.stringify([t, m]))
    A.ok(!q.some(n => n[0] === P.mon[xoa][6])); A.ok(q.some(n => n[4] === m[0] && Math.abs(n[1]) < 0.01 && Math.abs(n[2] - 200) < 0.01)); A.equal(q.length, P.mon.length); A.equal(await luu(p), false)
    const hm = await p.evaluate(() => { const k = banBoCuc.KHO['ho-marlow']; return [k.sua, k.P.mon[2663].slice(1, 3)] }); A.deepEqual(hm, [true, [1746, 655]])
  }
  await p.click('#bdPlace [data-ma=ho-marlow]'); await p.waitForFunction(() => banBoCuc.dangDo); await p.waitForFunction(() => !banBoCuc.dangDo, null, { timeout: 60000 })
  A.equal(await p.locator('.bd-nhom:has-text("Phải vòng ra lề") button:has-text("Làng tre")').count(), 0) // đống gỗ đã dời nên cảnh báo đó hết
  if (process.argv[3]) await p.screenshot({ path: process.argv[3] })
  // kéo tay rồi lưu: dòng cũ và ghi chú còn nguyên, map kia còn nguyên, máy khác thấy
  p = await mo(c1); const keo = () => p.evaluate(() => { const t = list().find(n => n.k === 'tavern'); change(() => { t.x += 30 }); return t.id })
  const id = await keo(); A.equal(await luu(p), true)
  await p.exposeFunction('docT', () => fs.readFileSync(tep, 'utf8')); await p.exposeFunction('ghiT', s => fs.writeFileSync(tep, s))
  await p.evaluate(() => { window.showOpenFilePicker = async () => [{ getFile: async () => ({ text: docT }), createWritable: async () => ({ write: ghiT, close: async () => {} }) }] })
  const truoc = PA.docTep(fs.readFileSync(tep, 'utf8')); await p.click('#bdLuu'); await p.waitForFunction(() => document.getElementById('bdLuu').hidden)
  const sau = PA.docTep(fs.readFileSync(tep, 'utf8')); A.deepEqual(sau['ho-marlow'], truoc['ho-marlow']); A.deepEqual(sau['can-cu'].sua.slice(0, 3), truoc['can-cu'].sua); A.equal(sau['can-cu'].sua.length, 4)
  const x = (await cho(p)).find(n => n[0] === id)[1], p2 = await mo(c2); A.ok(Math.abs((await cho(p2)).find(n => n[0] === id)[1] - x) < 0.002)
  // tệp đổi trong lúc trang đang mở: không ghi đè
  await keo(); ghi([{ xoa: [0] }], []); const giu = fs.readFileSync(tep, 'utf8'); await p.click('#bdLuu'); await p.waitForFunction(() => /người khác sửa/.test(document.getElementById('toast').textContent)); A.equal(fs.readFileSync(tep, 'utf8'), giu)
  // dòng sai: trang vẫn mở, nói rõ dòng nào
  ghi([], [{ mon: 1, dx: 1 }, { mon: 999999, dx: 1 }]); p = await mo(c2); A.match(await p.textContent('.bd-loitep'), /Hồ Marlow.*Dòng 2/)
  await b.close(); A.deepEqual(loi, []); console.log('tệp thay đổi chung: đạt')
})().catch(e => { console.error(e); process.exit(1) })
