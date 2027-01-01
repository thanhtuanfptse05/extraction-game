// Thử bàn đã dựng trong trình duyệt: node tools/ban-2d/thu_ban.js <bàn.html> <đọc-căn-cứ.json> <đọc-trận.json> [thư mục ảnh]
'use strict'
const A = require('node:assert'), { chromium } = require('playwright'), [, , tep, docCC, docHM, anh] = process.argv
;(async () => {
  const b = await chromium.launch(), p = await b.newPage({ viewport: { width: 1440, height: 860 } }), loi = []
  p.on('pageerror', e => loi.push(e.message)); p.on('dialog', d => d.accept())
  const chup = n => anh ? p.screenshot({ path: `${anh}/${n}.png` }) : 0, kq = (m, f) => p.evaluate(`(k=>(${f})(k))(banBoCuc.KHO['${m}'])`), xong = () => p.waitForFunction(() => !banBoCuc.dangDo, null, { timeout: 60000 })
  await p.goto('file://' + require('path').resolve(tep)); await p.click('#bdPT'); await p.waitForTimeout(1500)
  A.equal(await p.evaluate(() => banBoCuc.dangDo), '', 'chưa sửa gì thì không đo lại')
  const goc = await kq('can-cu', 'k=>JSON.stringify(k.ket.so)')
  // bấm cảnh báo: bản vẽ nhảy tới đúng chỗ
  await p.click('.bd-nhom.bd-loi summary'); await p.click('.bd-nhom.bd-loi [data-ph]')
  A.ok(await p.evaluate(() => { const f = banBoCuc.KHO['can-cu'].ket.phat_hien[0]; return view().x === f.x && view().y === f.z }), 'nhảy tới lỗi'); await chup('can-cu-loi')
  // dời một món 30 stud: đo lại và số đổi; hoàn tác: về đúng số cũ
  await p.evaluate(() => { change(() => { list().find(n => n.k === 'tavern').x += 30 }) }); await p.waitForTimeout(1000); await xong()
  A.equal(await kq('can-cu', 'k=>k.sua'), true); A.notEqual(await kq('can-cu', 'k=>JSON.stringify(k.ket.so)'), goc); await chup('can-cu-sua')
  await p.evaluate(() => rewind(false)); await p.waitForTimeout(1100); await xong()
  A.equal(await kq('can-cu', 'k=>k.sua'), false); A.equal(await kq('can-cu', 'k=>JSON.stringify(k.ket.so)'), goc)
  // bản lưu của bàn cũ nhập được
  A.equal(await p.evaluate(() => { const d = JSON.parse(JSON.stringify(pack())); fromDoc(d); refresh(); return plans[3].items.length }), 38)
  // bản lưu cũ có bốn mặt bằng, mở ở mặt bằng khác: chỉ lấy Sảnh game; đầu trang chỉ có hai nút place
  A.deepEqual(await p.evaluate(() => { const d = JSON.parse(JSON.stringify(pack())); d.plans[1].items = [node('tavern', 9, 9)]; d.tab = 1; fromDoc(d); refresh(); return [tab, plans.map(q => q.items.length)] }), [3, [0, 0, 0, 38]])
  A.deepEqual(await p.$$eval('header button', b => b.filter(n => n.offsetParent).map(n => n.textContent.trim())), ['Sảnh game', 'Hồ Marlow', 'Nhập JSON', 'Xuất dự án ↓'])
  await p.click('#export'); const [zip] = await Promise.all([p.waitForEvent('download', { timeout: 60000 }), p.click('#zip')]); await p.click('#close')
  A.ok(!/01-tu-quy-hoach|02-bo-cuc-cu|03-quy-hoach-moi/.test(require('fs').readFileSync(await zip.path(), 'latin1')), 'gói xuất chỉ có một mặt bằng')
  // đo trong trang giống hệt đo bằng Node trên cùng dữ liệu
  A.equal(await p.evaluate(() => JSON.stringify(DoBoCuc.doTatCa(banBoCuc.KHO['can-cu'].P).so)), goc)
  await p.setInputFiles('#bdTep', docCC); await p.waitForFunction(() => /Đọc từ tệp/.test(banBoCuc.KHO['can-cu'].docLuc))
  A.equal(await kq('can-cu', 'k=>k.so.tong-k.so.khop'), 1 + +(process.env.SUA || 0))
  // Hồ Marlow: lớp, đo đoạn thẳng, xem số đo món, phím xóa không đụng bàn căn cứ
  await p.click('#bdPlace [data-ma=ho-marlow]')
  for (const l of ['lo', 'rong', 'chet', 'dong', 'mat']) { await p.click(`[data-lop=${l}]`); await chup('ho-marlow-' + l) }
  const n = await p.evaluate(() => { selected.add(list()[3].id); return list().length }); await p.keyboard.press('Delete'); A.equal(await p.evaluate(() => list().length), n)
  await p.click('#bdRule'); await p.mouse.click(300, 300); await p.mouse.click(600, 300); await chup('ho-marlow-do')
  await p.click('#bdXem'); await p.setInputFiles('#bdTep', docHM); await p.waitForFunction(() => /Đọc từ tệp/.test(banBoCuc.KHO['ho-marlow'].docLuc)); await chup('ho-marlow-so')
  await b.close(); A.deepEqual(loi, []); console.log('bàn 2D: mọi thao tác đạt')
})().catch(e => { console.error(e); process.exit(1) })
