// Kiểm bộ đo và bước so bằng các map nhỏ tính tay được: node --test tools/ban-2d/thu.js
'use strict'
const test = require('node:test'), A = require('node:assert'), B = require('./do.js'), { so } = require('./so.js')
const gan = (a, b, s, chu) => A.ok(Math.abs(a - b) <= s, `${chu || ''} được ${a}, đáp số ${b} ± ${s}`)
const NG = { r: 1.6, cao: 5.3, buoc: 0.5, mat: 4.5, mat_ngoi: 3.4, di: 12, chay: 20 }
// dựng map: hop = [x, z, rộng, sâu, góc, đáy, đỉnh]
const map = (khung, hop, them = {}) => Object.assign({
  ma: 'thu', ten: 'Map thử', vai: 'can-cu', goc_map: 'Thu', khung, san: 0, o: 0.5, nguoi: NG, goc: [khung[0] + 5, khung[1] + 5], mau: {}, cum: [], mon: [], khoi: [], nen: hop,
  duong: [], diem: [], moc: [], nguong: {}, cach_phan_tich: { ghe: 1, lap: 50, hat: 1, xa_diem: 20, suc_vong: 1e9 },
}, them)
const tuong = (x0, z0, x1, z1, cao = 10) => [[(x0 + x1) / 2, z0 - 0.5, x1 - x0 + 2, 1, 0, 0, cao], [(x0 + x1) / 2, z1 + 0.5, x1 - x0 + 2, 1, 0, 0, cao], [x0 - 0.5, (z0 + z1) / 2, 1, z1 - z0 + 2, 0, 0, cao], [x1 + 0.5, (z0 + z1) / 2, 1, z1 - z0 + 2, 0, 0, cao]]
const diem = (ma, loai, x, z, them) => Object.assign({ ma, ten: ma, loai, x, z }, them)
const BON = [diem('V', 'vao', 10, 50), diem('R', 'rut', 190, 50), diem('A', 'khu', 30, 50), diem('B', 'khu', 170, 50)]
const co = (k, ten) => k.phat_hien.filter(p => p.ten === ten)

test('khoảng cách Euclid đúng như tính từng ô', () => {
  const w = 23, h = 17, nn = B.ngauNhien(3), d = Uint8Array.from({ length: w * h }, () => nn() < 0.05 ? 1 : 0), r = B.khoangCach(d, w, h, 2)
  for (let k = 0; k < w * h; k++) {
    let m = Infinity
    for (let q = 0; q < w * h; q++) if (d[q]) m = Math.min(m, Math.hypot(k % w - q % w, Math.floor(k / w) - Math.floor(q / w)) * 2)
    gan(r[k], m, 1e-3)
  }
})

test('khe 3 stud người không lọt, khe 5 stud thì lọt', () => {
  for (const [khe, tui] of [[3, 1], [5, 0]]) {
    const v = [...tuong(0, 0, 200, 100), [100, 25 - khe / 4, 1, 50 - khe / 2, 0, 0, 10], [100, 75 + khe / 4, 1, 50 - khe / 2, 0, 0, 10]]
    const k = B.doTatCa(map([-2, -2, 202, 102], v, { diem: [diem('V', 'vao', 10, 50), diem('R', 'rut', 20, 50), diem('A', 'khu', 30, 50), diem('B', 'khu', 40, 50)] }))
    A.equal(k.so.tui_dat_kin, tui, `khe ${khe}`)
  }
})

test('bề rộng cửa đo theo cạnh thật, kể cả tường xoay 30 độ', () => {
  const g = 30, [x1, z1] = B.quay(-7.65, 0, g), [x2, z2] = B.quay(7.65, 0, g) // hai mảnh tường dài 10, khe giữa 5,3
  const P = map([-30, -30, 30, 30], [[x1, z1, 10, 1, g, 0, 10], [x2, z2, 10, 1, g, 0, 10]]), C = new B.ChiMuc(B.vatChan(P), P), [hx, hz] = B.quay(0, 1, g)
  gan(C.rong(0, 0, hx, hz), 5.3, 1e-6)
})

test('đường ngắn nhất: thẳng, chéo và vòng qua đầu tường', () => {
  const w = 101, h = 101, ok = new Uint8Array(w * h).fill(1)
  let G = new B.DoThi(ok, w, h, 1), kc = G.chay(50 * w + 0).kc
  gan(kc[50 * w + 100], 100, 1e-3, 'thẳng')
  gan(kc[100 * w + 50], Math.hypot(50, 50), 0.01, 'chéo 45 độ')
  const that = Math.hypot(100, 30)
  A.ok(kc[80 * w + 100] >= that - 1e-3 && kc[80 * w + 100] <= that * 1.028, 'góc lẻ dài thêm không quá 2,8%')
  for (let j = 0; j < 91; j++) ok[j * w + 50] = 0 // tường x = 50, hở từ z = 91
  G = new B.DoThi(ok, w, h, 1); kc = G.chay(50 * w).kc
  const vong = 2 * Math.hypot(50, 41)
  A.ok(kc[50 * w + 100] >= vong - 1.5 && kc[50 * w + 100] <= vong * 1.028 + 1, `vòng ${kc[50 * w + 100]} so với ${vong}`)
})

test('bậc 0,5 stud bước lên được, bậc 1 stud thì không; trần thấp 5 stud không chui qua', () => {
  const P = map([0, 0, 60, 20], [[20, 10, 10, 20, 0, 0, 0.5], [30, 10, 10, 20, 0, 0, 1], [50, 10, 4, 20, 0, 5, 9]], { goc: [5, 10] }), L = new B.Luoi(P, 0.5), { san } = B.matDi(P, L, B.vatChan(P))
  gan(san[L.tai(20, 10)], 0.5, 1e-6, 'bậc một'); gan(san[L.tai(30, 10)], 1, 1e-6, 'bậc hai')
  A.ok(Number.isNaN(san[L.tai(50, 10)]), 'dưới trần 5 stud')
  const Q = map([0, 0, 60, 20], [[20, 10, 4, 20, 0, 0, 1]], { goc: [5, 10] }), M = new B.Luoi(Q, 0.5), s = B.matDi(Q, M, B.vatChan(Q)).san
  A.ok(Number.isNaN(s[M.tai(20, 10)]) && Number.isNaN(s[M.tai(40, 10)]), 'bậc 1 stud chặn đường')
})

test('lỗ hở 10 stud trên tường bao bị tìm ra đúng chỗ; tường kín thì không báo', () => {
  const t = tuong(0, 0, 200, 100), vung = [[0, 0, 200, 0, 200, 100, 0, 100]], khung = [-20, -20, 220, 120]
  const ho = [t[0], [45, 100.5, 92, 1, 0, 0, 10], [151, 100.5, 100, 1, 0, 0, 10], t[2], t[3]] // hở x từ 91 đến 101
  const a = B.doTatCa(map(khung, ho, { vung, diem: BON })), b = B.doTatCa(map(khung, t, { vung, diem: BON }))
  A.equal(a.so.lo_ho.length, 1); gan(a.so.lo_ho[0].x, 96, 1); gan(a.so.lo_ho[0].z, 100, 1.5); gan(a.so.lo_ho[0].rong, 10, 1.5)
  A.equal(b.so.lo_ho.length, 0)
})

test('độ lộ: phòng trống 100 × 100 nhìn thấy đúng 10.000 stud vuông', () => {
  const k = B.doTatCa(map([-2, -2, 102, 102], tuong(0, 0, 100, 100), { diem: [diem('V', 'vao', 10, 50), diem('R', 'rut', 20, 50), diem('A', 'khu', 30, 50), diem('B', 'khu', 40, 50)] }))
  gan(k.so.do_lo.ban_kinh[1], Math.sqrt(10000 / Math.PI), 2)
})

test('một cầu duy nhất: mọi chuyến đi qua và bịt lại thì đứt hết', () => {
  const song = [[100, 20, 20, 40, 0, 0, 3], [100, 80, 20, 40, 0, 0, 3]] // sông chặn, chừa cầu rộng 20 ở giữa
  const k = B.doTatCa(map([-2, -2, 202, 102], [...tuong(0, 0, 200, 100), ...song], { diem: BON, cau: [{ ten: 'Cầu', x: 100, z: 50, rong: 20 }] }))
  A.equal(k.so.cau[0].phan_tram, 100)
  A.ok(co(k, 'Lối duy nhất').some(p => Math.abs(p.x - 100) <= 12 && p.so === k.so.that.find(t => t.cat_dut).cat_dut), 'phải báo lối duy nhất ở cầu')
  A.equal(k.so.diem_toi_duoc, 4)
})

test('hai cầu đối xứng: mỗi bên gần một nửa số chuyến', () => {
  const song = [[100, 50, 20, 60, 0, 0, 3]], d = [diem('V', 'vao', 10, 50), diem('R', 'rut', 190, 50), diem('A', 'khu', 100, 10), diem('B', 'khu', 100, 90)]
  const k = B.doTatCa(map([-2, -2, 202, 102], [...tuong(0, 0, 200, 100), ...song], { diem: d, cach_phan_tich: { ghe: 1, lap: 2000, hat: 1, xa_diem: 20, suc_vong: 500 }, cau: [{ ten: 'Bắc', x: 100, z: 10, rong: 20 }, { ten: 'Nam', x: 100, z: 90, rong: 20 }] }))
  gan(k.so.cau[0].phan_tram, 50, 4); gan(k.so.cau[0].phan_tram + k.so.cau[1].phan_tram, 100, 0.2)
})

test('cùng hạt giống thì ra đúng cùng kết quả', () => {
  const m = () => map([-2, -2, 202, 102], tuong(0, 0, 200, 100), { diem: BON })
  A.deepEqual(B.doTatCa(m()).so, B.doTatCa(m()).so)
})

test('láng giềng gần nhất: lưới đều cách 10 stud ra đúng 10', () => {
  const d = []
  for (let i = 0; i < 12; i++) for (let j = 0; j < 12; j++) d.push([i * 10, j * 10])
  gan(B.langGieng(d), 10, 1e-9)
})

test('độ tự nhiên: trồng kẻ ô ra chỉ số gần 2, rải ngẫu nhiên ra gần 1', () => {
  const nn = B.ngauNhien(5), mau = { cay: { ten: 'cây', khung: [-1, -1, 1, 1], cao: 3, nhom: 'cay', chan: [] } }, o = [], n = []
  for (let i = 0; i < 20; i++) for (let j = 0; j < 20; j++) { o.push(['cay', 7 + i * 15, 7 + j * 15, 0, 0, 0]); n.push(['cay', nn() * 300, nn() * 300, nn() * 360, 0, 0]) }
  const chay = mon => B.doTatCa(map([0, 0, 300, 300], [], { mau, mon, khoi: undefined, diem: [diem('V', 'vao', 10, 50), diem('R', 'rut', 190, 50), diem('A', 'khu', 30, 50), diem('B', 'khu', 170, 50)] })).so.tu_nhien[0]
  gan(chay(o).chi_so, 2, 0.15); gan(chay(n).chi_so, 1, 0.1); A.equal(chay(o).lap_goc > 300, true)
})

test('phòng 16 × 16 có kệ sâu 4 stud: khoảng trống vuông lớn nhất là 12', () => {
  const P = map([0, 0, 40, 40], [[20, 14, 16, 4, 0, 0, 6]]), L = new B.Luoi(P, 0.5), t = new Uint8Array(L.n)
  for (const q of B.vatChan(P)) L.to(q.v, k => { t[k] = 1 })
  gan(B.oVuong(L, [12, 12, 28, 12, 28, 28, 12, 28], t), 12, 0.5)
})

test('số lối vào: bốn cổng là bốn lối, gốc cây giữa cổng không tách thêm', () => {
  const P = map([0, 0, 200, 200], []), L = new B.Luoi(P, 1), ok = new Uint8Array(L.n).fill(1)
  for (let k = 0; k < L.n; k++) { const x = L.x(k) - 100, z = L.z(k) - 100, r = Math.hypot(x, z); if (r > 55 && r < 65 && Math.min(Math.abs(x), Math.abs(z)) > 12) ok[k] = 0; if (Math.hypot(x - 60, z) < 2) ok[k] = 0 }
  A.equal(B.loiVao(100, 100, 60, L, ok), 4)
  A.equal(B.loiVao(100, 100, 60, L, new Uint8Array(L.n)), 0)
})

const TRAN = { vai: 'tran', o: 1, khoi: undefined, mau: {}, nguong: { nhin: [300, 'thử'], vao_linh: [150, 'thử'] } }
test('đường nhìn quá 300 stud: đường trống dài 400 thì báo, chắn ngang ở giữa thì hết', () => {
  const d = [diem('V', 'vao', 20, 30), diem('R', 'rut', 380, 30), diem('A', 'khu', 200, 20), diem('B', 'khu', 260, 40)], duong = [{ ten: 'Đường', loai: 'main', rong: 12, diem: [[10, 30], [390, 30]] }]
  const a = B.doTatCa(map([-2, -2, 402, 62], tuong(0, 0, 400, 60), { ...TRAN, diem: d, duong })), b = B.doTatCa(map([-2, -2, 402, 62], [...tuong(0, 0, 400, 60), [200, 25, 2, 50, 0, 0, 8]], { ...TRAN, diem: d, duong }))
  A.ok(a.so.nhin_dai.vuot > 0); gan(a.so.nhin_dai.dai_nhat, 390, 4)
  A.equal(b.so.nhin_dai.vuot, 0); A.equal(co(b, 'Đường nhìn dọc đường').length, 1)
})

test('chỗ nấp: vật cao 4 che được khi ngồi, không che được khi đứng', () => {
  const d = [diem('V', 'vao', 20, 30), diem('R', 'rut', 180, 30), diem('A', 'khu', 60, 20), diem('B', 'khu', 160, 40)]
  const k = B.doTatCa(map([-2, -2, 202, 62], [...tuong(0, 0, 200, 60), [100, 30, 4, 4, 0, 0, 4]], { ...TRAN, diem: d }))
  A.ok(k.so.cho_nap.dung[2] >= k.so.cho_nap.ngoi[2]); gan(k.so.cho_nap.xa_nhat, 30, 2)
})

test('điểm vào sát lính bị báo; đồ và lính cùng tăng thì tương quan bằng 1', () => {
  const khu = [1, 2, 3, 4, 5].map(i => diem('K' + i, 'khu', 60 * i, 100, { hom: Array(i).fill([60 * i, 100, 2]), so_linh: i, linh: [[60 * i, 100]] }))
  const k = B.doTatCa(map([-2, -2, 402, 202], tuong(0, 0, 400, 200), { ...TRAN, diem: [diem('V', 'vao', 20, 100), diem('R', 'rut', 380, 100), ...khu] }))
  A.equal(co(k, 'Điểm vào sát địch').length, 1); gan(k.so.vao[0].linh_gan, 40, 0.01); A.equal(k.so.do_nguy.tuong_quan_linh, 1)
})

test('đường: xe chắn kín lòng đường thì phải ra lề, chắn cả lề thì báo bị chặn', () => {
  const duong = [{ ten: 'Đường', loai: 'main', rong: 12, diem: [[0, 50], [200, 50]] }]
  const chay = r => B.doTatCa(map([-2, -2, 202, 102], [...tuong(0, 0, 200, 100), [100, 50, 4, r, 0, 0, 6]], { diem: BON, duong }))
  A.equal(co(chay(4), 'Phải vòng ra lề').length, 0) // còn 4 stud mỗi bên
  A.equal(co(chay(12), 'Phải vòng ra lề').length, 1); A.equal(co(chay(12), 'Đường bị chặn').length, 0)
  A.equal(co(chay(28), 'Đường bị chặn').length, 1)
})

test('mốc: tháp 40 stud thấy được qua tường 10 ở xa, không thấy khi tường 40 đứng sát mắt', () => {
  const duong = [{ ten: 'a', loai: 'walk', rong: 8, diem: [[20, 10], [20, 90]] }, { ten: 'b', loai: 'walk', rong: 8, diem: [[20, 50], [60, 50]] }], moc = [{ ten: 'Tháp', x: 180, z: 50, cao: 40, chinh: true }]
  const chay = (x, cao) => B.doTatCa(map([-2, -2, 202, 102], [...tuong(0, 0, 200, 100), [x, 50, 1, 60, 0, 0, cao]], { diem: BON, duong, moc })).so.nga_re.find(q => Math.abs(q.x - 20) < 3)
  A.deepEqual(chay(150, 10).moc, ['Tháp']); A.deepEqual(chay(70, 40).moc, [])
})

test('đất thừa: nhánh cụt xa mọi điểm được tính đúng cỡ', () => {
  const k = B.doTatCa(map([-2, -2, 202, 302], [...tuong(0, 0, 200, 300), [90, 120, 180, 1, 0, 0, 10]], { diem: BON, cach_phan_tich: { ghe: 1, lap: 20, hat: 1, xa_diem: 30, suc_vong: 1e9 } }))
  // đáp số: chuyến nào cũng đi thẳng trên z = 50, nên đất thừa là chỗ cách đường đó hơn 15 stud và cách mọi điểm từ 30 stud
  let dung = 0
  for (let x = 2; x < 199; x++) for (let z = 2; z < 299; z++) if (Math.abs(z + 0.5 - 50) > 15 && BON.every(d => Math.hypot(x + 0.5 - d.x, z + 0.5 - d.z) >= 30) && !(x < 182 && z > 117 && z < 122)) dung++
  gan(k.so.dat_chet.stud2, dung, dung * 0.02); A.ok(co(k, 'Đất ít ai cần tới').some(p => p.z > 150))
})

test('so với Studio: bắt được món bị dời, xoay, đổi cỡ, xóa và món thừa', () => {
  const P = { goc_map: 'M', san: 0, mau: { xe: { khung: [-4, -2, 4, 2] } }, mon: [['xe', 10, 10, 0, 0, 0], ['xe', 50, 10, 90, 0, 0], ['xe', 90, 10, 0, 0, 0], ['xe', 130, 10, 0, 0, 0], ['xe', 300, 10, 0, 0, 0]] }
  const r = (x, g, w = 8) => ['', 'P1', 'xe', x, 0, 10, g, w, 3, 4, 1]
  const k = so(P, { goc: 'M', khoi: [r(10.05, 0.1), r(50.5, 90), r(90, 2), r(130, 0, 8.1), r(600, 0), ['', 'P1', 'la', 5, 0, 5, 0, 1, 1, 1, 1]] })
  A.equal(k.khop, 1); A.deepEqual(k.lech.map(q => q.mon).sort(), [1, 2, 3]); A.equal(k.lech.find(q => q.mon === 1).xa, 0.5); A.equal(k.lech.find(q => q.mon === 2).goc, 2)
  A.deepEqual(k.thieu.map(q => q.mon), [4]); A.deepEqual(k.thua.map(q => q.ten).sort(), ['la', 'xe'])
  A.throws(() => so(P, { goc: 'Khác', khoi: [] }))
})

const PA = require('./phuong_an.js')
const nhoP = () => ({
  ma: 'thu', ten: 'Map thử', vai: 'tran', khung: [0, 0, 200, 100], san: 0, o: 0.5, nguoi: NG,
  mau: { xe: { khung: [-4, -2, 4, 2], cao: 3, nhom: 'do', chan: [[[-4, -2, 4, -2, 4, 2, -4, 2], 0, 3]] } },
  cum: [{ ma: 'K1', ten: 'Khu một', loai: 'khu', vung: [[90, 40, 130, 40, 130, 60, 90, 60]] }, { ma: 'K2', ten: 'Khu hai', loai: 'khu' }],
  mon: [['xe', 20, 20, 0, 0, 1], ['xe', 40, 20, 90, 0, 1], ['xe', 100, 50, 0, 0, 0], ['xe', 120, 50, 0, 0, 0]],
  cua: [{ ten: 'K1 Kho', a: [100, 45], b: [106, 45] }], phong: [{ ten: 'K1 Kho / Kho', vong: [94, 44, 126, 44, 126, 56, 94, 56] }],
  diem: [{ ma: 'K1', ten: 'Khu một', loai: 'khu', x: 110, z: 50, hom: [[100, 52, 1]], linh: [[30, 30]] }], moc: [{ ten: 'Khu một', x: 110, z: 50, cao: 20 }], nuoc: [[[150, 0], [200, 0], [200, 100], [150, 100]]],
})
const pa = (P, ...sua) => ({ place: 'thu', ban: PA.dau(P), sua })

test('phương án: dời, xoay nhóm, xóa, thêm ra đúng tọa độ tính tay', () => {
  const P = nhoP(), k = PA.apDung(P, pa(P, { mon: 0, x: 25, goc: -10 }, { mon: [2, 3], dz: 5, xoay: 90 }, { xoa: [1] }, { them: ['xe', 60, 70, 45] }))
  A.deepEqual(k.P.mon.map(m => m.slice(0, 4)), [['xe', 25, 20, 350], ['xe', 110, 45, 90], ['xe', 110, 65, 90], ['xe', 60, 70, 45]])
  A.deepEqual(k.so, [0, 2, 3, -1]); A.deepEqual(P.mon, nhoP().mon, 'bản gốc không đổi')
})

test('phương án: dời cụm hay nhà thì cửa, phòng, hòm, mốc đi theo; khu khác đứng yên', () => {
  const P = nhoP()
  for (const s of [{ cum: 'K1', dx: 10 }, { nha: 'K1 Kho', dx: 10 }]) {
    const Q = PA.apDung(P, pa(P, s)).P
    A.deepEqual(Q.mon.map(m => m[1]), [20, 40, 110, 130]); A.deepEqual(Q.cua[0].a, [110, 45]); A.equal(Q.phong[0].vong[0], 104); A.equal(Q.diem[0].hom[0][0], 110)
  }
  const Q = PA.apDung(P, pa(P, { cum: 'K1', dx: 10 })).P
  A.equal(Q.diem[0].x, 120); A.equal(Q.moc[0].x, 120); A.equal(Q.cum[0].vung[0][0], 100)
})

test('phương án: báo món chạm nhau và rơi xuống nước, không báo cặp đã chạm sẵn', () => {
  const P = nhoP(), c = (...s) => PA.vaCham(PA.apDung(P, pa(P, ...s)), P)
  A.deepEqual(c({ mon: 0, x: 34.2 }).map(v => v.voi), [1]); A.equal(c({ mon: 0, x: 33.9 }).length, 0, 'kề nhau thì không báo')
  A.deepEqual(c({ mon: 0, x: 170 }).map(v => v.ten_voi), ['nước'])
  P.mon[1][1] = 23; A.equal(c({ mon: 0, dx: 0.5 }).length, 0)
})

test('phương án: sai bản dữ liệu, sai số món, sai kiểu thì dừng và nói rõ', () => {
  const P = nhoP()
  A.throws(() => PA.apDung(P, { place: 'thu', ban: 'x', sua: [{ xoa: 1 }] }), /bản dữ liệu/)
  A.throws(() => PA.apDung(P, pa(P, { mon: 99, dx: 1 })), /Dòng 1.*món số 99/); A.throws(() => PA.apDung(P, pa(P, { mon: [0, 1], x: 5 })), /nhiều món/)
  A.throws(() => PA.apDung(P, pa(P, { xoa: 1 }, { mon: 1, dx: 1 })), /đã xóa/); A.throws(() => PA.apDung(P, pa(P, { mon: 0, dx: '5' })), /phải là số/); A.throws(() => PA.apDung(P, pa(P, { them: ['la', 1, 1] })), /không có mẫu/)
})

// map thử có lớp chơi: hòm, lính, điểm vào, điểm rút là món
const choi = () => {
  const P = nhoP(), o = (r, them) => ({ khung: [-r, -r, r, r], cao: 0, chan: [], lop: 1, ...them })
  Object.assign(P.mau, { hom_A1: o(1, { nhom: 'hom', cap: 1 }), hom_A3: o(1, { nhom: 'hom', cap: 3 }), linh: o(1.6, { nhom: 'linh' }), vao: o(5, { nhom: 'vao' }), rut: o(6, { nhom: 'rut' }) })
  P.diem.push({ ma: 'V1', ten: 'V1', loai: 'vao', x: 10, z: 80 }, { ma: 'R1', ten: 'R1', loai: 'rut', x: 140, z: 80 })
  P.mon.push(['hom_A1', 100, 52, 0, 0, 0, null, { cap: 1 }], ['linh', 30, 30, 0, 0, 1, null, {}], ['vao', 10, 80, 0, 0, -1, null, { ma: 'V1' }], ['rut', 140, 80, 0, 0, -1, null, { ma: 'R1' }])
  Object.assign(P, { duong: [{ ten: 'Lối', loai: 'walk', rong: 8, diem: [[0, 70], [50, 70], [100, 70]] }], bien: [[150, 0, 150, 100]], doi_vung: [[[0, 0], [10, 0], [10, 10], [0, 10]]], doi: [] })
  return P
}

test('phương án: điểm vào, điểm rút, hòm sửa như món và dữ liệu đo đổi theo; không được bỏ hết điểm vào', () => {
  const P = choi(), ap = (...s) => PA.apDung(P, pa(P, ...s)).P, d = (Q, l) => Q.diem.filter(q => q.loai === l)
  const Q = ap({ mon: 6, x: 12, z: 85 }, { mon: 4, mau: 'hom_A3' }, { them: ['rut', 145, 20] })
  A.deepEqual([d(Q, 'vao')[0].x, d(Q, 'vao')[0].z], [12, 85]); A.equal(Q.mon[4][0], 'hom_A3'); A.equal(d(Q, 'rut').length, 2); A.equal(new Set(d(Q, 'rut').map(q => q.ma)).size, 2)
  A.deepEqual(d(Q, 'khu')[0].hom.map(h => h[2]), [3])
  A.throws(() => ap({ xoa: [6] }), /vào/); A.throws(() => ap({ mon: 4, mau: 'xe' })); A.equal(ap({ mon: 0, y: 2.5 }).mon[0][4], 2.5)
})

test('phương án: kéo mép đường và nước, vẽ thêm và xóa đồi, ra đúng số tính tay', () => {
  const P = choi(), ap = (...s) => PA.apDung(P, pa(P, ...s))
  const k = ap({ keo: 'duong', tai: [50, 70], toi: [50, 60], r: 100 })
  A.deepEqual(k.P.duong[0].diem, [[0, 64.375], [50, 60], [100, 64.375]]); A.equal(k.dat, 1); A.deepEqual(P.duong[0].diem[1], [50, 70], 'bản gốc không đổi')
  const n = ap({ keo: 'nuoc', tai: [150, 0], toi: [140, 0], r: 20 }).P; A.deepEqual(n.nuoc[0][0], [140, 0]); A.deepEqual(n.bien[0], [140, 0, 150, 100])
  A.equal(ap({ duong: 'Lối', rong: 12 }).P.duong[0].rong, 12); A.equal(ap({ xoa_duong: 'Lối' }).P.duong.length, 0)
  const t = ap({ them_doi: [[60, 80], [70, 80], [65, 90]], cao: 15 }); A.equal(t.P.doi.length, 3); A.equal(t.P.doi[0][4], 15); A.equal(ap({ xoa_doi: [5, 5] }).P.doi_vung.length, 0)
  A.throws(() => ap({ keo: 'nuoc', tai: [20, 20], toi: [25, 20], r: 5 }), /không có điểm nào/); A.throws(() => ap({ xoa_nuoc: [20, 20] }), /không có nước/)
})

test('thay-doi.js: ghi một map thì phần chữ đầu tệp và map kia còn nguyên, đọc lại ra đúng', () => {
  const chu = require('fs').readFileSync(require('path').join(__dirname, 'thay-doi.js'), 'utf8')
  const a = PA.ghiTep(chu, 'ho-marlow', 'x', [{ mon: 1, dx: 2, ghi: 'thử "ngoặc"' }]), b = PA.ghiTep(a, 'can-cu', 'y', [{ xoa: [3] }])
  A.equal(b.slice(0, b.indexOf('window.')), chu.slice(0, chu.indexOf('window.')))
  A.deepEqual(PA.docTep(b), { 'can-cu': { ban: 'y', sua: [{ xoa: [3] }] }, 'ho-marlow': { ban: 'x', sua: [{ mon: 1, dx: 2, ghi: 'thử "ngoặc"' }] }, 'ho-marlow-3': { ban: 'b4d08810', sua: [] } })
})
