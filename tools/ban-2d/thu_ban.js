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
  A.deepEqual(await p.evaluate(() => { const d = JSON.parse(JSON.stringify(pack())); d.plans[1].items = [node('tavern', 9, 9)]; d.tab = 1; fromDoc(d); refresh(); return [tab, plans.map(q => q.items.length)] }), [3, [0, 0, 8739, 38]])
  A.deepEqual(await p.$$eval('header button', b => b.filter(n => n.offsetParent).map(n => n.textContent.trim())), ['Sảnh game', 'Hồ Marlow', 'Hồ Marlow 3', 'Nhập JSON', 'Xuất dự án ↓'])
  await p.click('#export'); const [zip] = await Promise.all([p.waitForEvent('download', { timeout: 60000 }), p.click('#zip')]); await p.click('#close')
  A.ok(!/01-tu-quy-hoach|02-bo-cuc-cu|03-quy-hoach-moi/.test(require('fs').readFileSync(await zip.path(), 'latin1')), 'gói xuất chỉ có một mặt bằng')
  // đo trong trang giống hệt đo bằng Node trên cùng dữ liệu
  A.equal(await p.evaluate(() => JSON.stringify(DoBoCuc.doTatCa(banBoCuc.KHO['can-cu'].P).so)), goc)
  await p.setInputFiles('#bdTep', docCC); await p.waitForFunction(() => /Đọc từ tệp/.test(banBoCuc.KHO['can-cu'].docLuc))
  A.equal(await kq('can-cu', 'k=>k.so.tong-k.so.khop'), 1 + +(process.env.SUA || 0))
  // Hồ Marlow: lớp phân tích và so với Studio
  await p.click('#bdPlace [data-ma=ho-marlow]')
  for (const l of ['lo', 'rong', 'chet', 'dong', 'mat']) { await p.click(`[data-lop=${l}]`); await chup('ho-marlow-' + l) }
  A.equal(await p.evaluate(() => banBoCuc.dangDo), '', 'chưa sửa gì thì không đo lại')
  await p.setInputFiles('#bdTep', docHM); await p.waitForFunction(() => /Đọc từ tệp/.test(banBoCuc.KHO['ho-marlow'].docLuc)); await chup('ho-marlow-so')
  // sửa từng món như ở Sảnh: mỗi món của dữ liệu là một khối, đúng chỗ, đúng cỡ
  await p.click('#bdPT'); const sua = () => p.evaluate(() => banBoCuc.T.suaNay()), lui = async n => { while (n--) await p.keyboard.press('Control+z') }
  const nhin = (x, z, t) => p.evaluate(a => { Object.assign(view(), { x: a[0], y: a[1], z: a[2] }); draw() }, [x, z, t]), man = (x, z) => p.evaluate(a => { const b = map.getBoundingClientRect(), q = screen(a); return [q[0] + b.left, q[1] + b.top] }, [x, z])
  const keo = async (a, b) => { await p.mouse.move(...a); await p.mouse.down(); await p.mouse.move((a[0] + b[0]) / 2, (a[1] + b[1]) / 2); await p.mouse.move(...b); await p.mouse.up() }
  A.deepEqual(await p.evaluate(() => { const G = banBoCuc.KHO['ho-marlow'].P; let sai = 0; list().forEach((n, i) => { const m = G.mon[i], k = G.mau[m[0]].khung, s = size(n); if (n.x !== m[1] || n.y !== m[2] || n.a !== m[3] || Math.abs(s.w - k[2] + k[0]) > 0.001 || Math.abs(s.d - (k[3] - k[1]) * (m[6] || 1)) > 0.001) sai++ }); return [list().length - G.mon.length, sai] }), [0, 0])
  const [so, x, z] = await p.evaluate(() => { const G = banBoCuc.KHO['ho-marlow'].P, i = G.mon.findIndex(m => m[0] === 'van'); return [i, G.mon[i][1], G.mon[i][2]] })
  await nhin(x, z, 10); let q = await man(x, z); await keo(q, [q[0] + 50, q[1] + 20]); A.deepEqual(await sua(), [{ mon: so, x: x + 5, z: z + 2 }])
  q = await p.evaluate(() => { const b = map.getBoundingClientRect(), a = handle(one()); return [a[0] + b.left, a[1] + b.top] }); const t = await man(x + 5, z + 2); await keo(q, [t[0] + 120, t[1]]); A.deepEqual(await sua(), [{ mon: so, x: x + 5, z: z + 2, goc: 90 }])
  await p.fill('#htY', '2'); await p.press('#htY', 'Enter'); A.equal((await sua())[0].y, 2); await p.click('#undo'); await lui(2); A.deepEqual(await sua(), [])
  // thêm từ thư viện, đổi cấp hòm, nhân bản, xóa; xóa một món gốc; cả nhà xoay cùng nhau
  await p.selectOption('#category', 'Hòm loot'); await p.locator('#cards .card').first().click(); await p.selectOption('#htMau', 'hm:hom_B5'); A.deepEqual((await sua()).map(s => s.them[0]), ['hom_B5'])
  await p.evaluate(() => map.focus()); await p.keyboard.press('Control+d'); A.equal((await sua()).length, 2); await p.keyboard.press('Delete'); A.equal((await sua()).length, 1); await lui(4); A.deepEqual(await sua(), [])
  await p.mouse.click(...await man(x, z)); await p.keyboard.press('Delete'); A.deepEqual(await sua(), [{ xoa: [so] }]); await lui(1)
  await p.evaluate(() => { const G = banBoCuc.KHO['ho-marlow'].P, r = G.phong.find(k => k.ten.startsWith('P11 Nhà bắc')).vong, a = (r[0] + r[4]) / 2, b = (r[1] + r[5]) / 2, n = list().filter(o => /wall/.test(o.k)).sort((u, v) => Math.hypot(u.x - a, u.y - b) - Math.hypot(v.x - a, v.y - b))[0]; selected = new Set([n.id]); refresh(false); fit([n]) })
  await p.click('[data-cung=nha]'); const nha = await p.evaluate(() => chosen().filter(n => /wall|floor|roof|truss/.test(n.k)).length); A.ok(nha > 10); await p.fill('#htXoay', '30'); await p.press('#htXoay', 'Enter'); await p.waitForTimeout(700); await chup('ho-marlow-nha')
  const Q = await p.evaluate(() => { const T = banBoCuc.T, P = T.ap(T.suaNay()).P, G = banBoCuc.KHO['ho-marlow'].P, r = P.phong.findIndex(k => k.ten.startsWith('P11 Nhà bắc')), g = k => Math.atan2(k[3] - k[1], k[2] - k[0]) * 180 / Math.PI; return ((g(P.phong[r].vong) - g(G.phong[r].vong)) % 360 + 360) % 360 }); A.ok(Math.abs(Q - 30) < 0.01, 'phòng xoay theo nhà')
  await p.click('#undo'); A.deepEqual(await sua(), [])
  // nắn đường, vẽ nước, hoàn tác
  const D = await p.evaluate(() => { const o = banBoCuc.KHO['ho-marlow'].P.duong[0].diem; return o[o.length >> 1] }); await nhin(...D, 2); await p.click('#bdDat'); q = await man(...D); await keo(q, [q[0] + 60, q[1] - 50])
  await p.click('[data-d="l:nuoc"]'); await p.click('[data-d="v:ve"]'); for (const c of [[500, 300], [620, 320], [600, 430]]) await p.mouse.click(...c); await p.keyboard.press('Enter'); await chup('ho-marlow-dat')
  A.deepEqual((await sua()).map(s => Object.keys(s)[0]), ['keo', 'them_nuoc']); await p.click('#undo'); await p.click('#undo'); A.deepEqual(await sua(), []); await p.click('#pick')
  // bản sửa dở còn nguyên sau khi tải lại; sang Sảnh không lẫn món
  await p.evaluate(() => change(() => { list()[3].x += 7 })); await p.waitForTimeout(600); await p.reload(); await p.waitForFunction(() => window.banBoCuc); A.equal((await sua()).length, 1); await p.click('#undo').catch(() => {})
  await p.click('#reset'); A.deepEqual(await sua(), []); await p.click('#bdPlace [data-ma=can-cu]'); A.equal(await p.evaluate(() => list().length), 38); A.ok(!await p.evaluate(() => templates.some(n => n.k.startsWith('hm:'))))
  await b.close(); A.deepEqual(loi, []); console.log('bàn 2D: mọi thao tác đạt')
})().catch(e => { console.error(e); process.exit(1) })
