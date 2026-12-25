// Kịch bản đồ ném và cận chiến. Khóa: [giây, dáng hoặc góc, kiểu chuyển]. Số giây, tầm là số tạm theo danh mục.
const MON = {
  nm1: { ten: 'Lựu đạn lon', phu: 'Tự chế', loai: 'no', cham: 1, no: 4, R: 12 }, nm2: { ten: 'Lựu đạn nổ', phu: 'Quân dụng', loai: 'no', no: 3, R: 16 },
  nm3: { ten: 'Hộp khói sơn', phu: 'Tự chế', loai: 'khoi', cham: 1, dai: 8, R: 9 }, nm4: { ten: 'Lựu đạn khói', phu: 'Quân dụng', loai: 'khoi', dai: 15, R: 14 },
  nm5: { ten: 'Bó pháo choáng', phu: 'Tự chế', loai: 'choang', cham: 1, no: 2.4, dai: 1.8, R: 10 }, nm6: { ten: 'Lựu đạn choáng', phu: 'Quân dụng', loai: 'choang', no: 2.2, dai: 3, R: 14 },
  nm7: { ten: 'Chai lửa', phu: 'Tự chế', loai: 'lua', cham: 1, dai: 6, R: 6 }, nm8: { ten: 'Lựu đạn lửa', phu: 'Quân dụng', loai: 'lua', dai: 10, R: 8 },
  cc1: { ten: 'Dao găm', phu: '0,60 giây mỗi nhát', loai: 'can', nhat: .60 }, cc2: { ten: 'Rìu nhỏ', phu: '0,75 giây mỗi nhát', loai: 'can', nhat: .75 }, cc3: { ten: 'Xẻng gấp', phu: '0,68 giây mỗi nhát', loai: 'can', nhat: .68 },
};
const LOAI = { no: 'Nổ', khoi: 'Khói', choang: 'Choáng', lua: 'Lửa', can: 'Cận chiến' };
const DUNG_YEN = [0, 0, 0], CHAN0 = [0, 0, 0, 0, 0];
// HA1 rút chốt rồi ném; HA2 châm lửa rồi ném. giu: số giây đứng ngắm.
function kichNem(cham, giu) {
  const a = .20, b = .42, c = cham ? .70 : .50, d = c + (cham ? .24 : .28), e = d + giu, f = e + .13, g = f + .55, L = [];
  const K = {
    P: [[0, 'nghiP'], [a, 'lay_lung', 'v'], [b, 'nm_giu', 's'], [c, 'nm_giu'], [d, 'nm_sau', 'm'], [e, 'nm_sau'], [f, 'nm_tha', 'v'], [f + .09, 'vut_xa', 'd'], [f + .22, 'vut_theo', 'r'], [f + .30, 'vut_theo'], [g + .12, 'nghiP']],
    T: [[0, 'nghiT'], [a, 'nghiT'], [b, 'nm_chotT', 's'], [cham ? c : b + .04, 'nm_chotT'], ...(cham ? [] : [[c + .04, 'nm_giatT', 's']]), [d, 'nm_nhamT', 'm'], [e, 'nm_nhamT'], [f + .06, 'nm_thuT', 'm'], [f + .26, 'nm_thuT'], [g + .12, 'nghiT']],
    than: [[0, DUNG_YEN], [a, [-6, -14, -3], 'r'], [b, [-4, 4, 0], 's'], [c, cham ? [-7, 5, 0] : [2, 12, 2], cham ? 'm' : 's'], [d, [10, -25, -5], 'm'], [e, [10, -25, -5]], [f, [-9, 16, 5], 'v'], [f + .16, [-24, 34, 5], 'r'], [f + .30, [-20, 28, 3]], [g + .12, DUNG_YEN]],
    dau: [[0, DUNG_YEN], [a, [-12, -20, 0], 'r'], [b, [-16, 0, 0]], [c, [-16, 0, 0]], [d, [-4, 26, 3]], [e, [-4, 26, 3]], [f, [6, -14, -3], 'v'], [f + .16, [18, -28, -3], 'r'], [g + .12, DUNG_YEN]],
    hong: [[0, DUNG_YEN], [c, DUNG_YEN], [d, [2, -9, 0]], [e, [2, -9, 0]], [f, [-3, 8, 0], 'v'], [f + .2, [-4, 12, 0]], [g + .12, DUNG_YEN]],
    chan: [[0, CHAN0], [b, [0, 6, 0, 6, .02]], [c, [0, 6, 0, 6, .02]], [d, [-20, 24, 20, 8, .13]], [e, [-20, 24, 20, 8, .13]], [f, [-24, 10, 30, 30, .22], 'r'], [f + .22, [-20, 20, 30, 34, .24]], [g + .12, CHAN0]],
  };
  return { K, lay: a * .9, chot: b + .05, chay: b + .12, san: d, nham: e, tha: f, xong: g + .12 };
}
// HA3 vung cận chiến: giơ qua vai phải, chém chéo xuống hông trái
const NHAT = { gio: .30, trung: .44, het: .57 };
function kichVung(n, lan) {
  const v0 = .4, K = { P: [[0, 'nghiP'], [v0, 'cc_thu', 's']], T: [[0, 'nghiT'], [v0, 'cc_T', 's']], than: [[0, DUNG_YEN], [v0, [-3, -12, 0], 'r']], dau: [[0, DUNG_YEN], [v0, [0, 10, 0], 'r']], hong: [[0, DUNG_YEN], [v0, [0, -8, 0]]], chan: [[0, CHAN0], [v0, [-12, 20, 14, 14, .11]]] };
  for (let i = 0; i < lan; i++) {
    const o = v0 + i * n, x = k => o + k * n; K.P.push([x(NHAT.gio), 'cc_gio', 'r'], [x(NHAT.trung), 'cc_trung', 'v'], [x(NHAT.het), 'cc_qua', 'r'], [x(.68), 'cc_qua'], [x(1), 'cc_thu']);
    K.T.push([x(NHAT.gio), 'nm_nhamT'], [x(NHAT.trung), 'cc_T', 'v'], [x(NHAT.het), 'nm_thuT', 'r'], [x(.68), 'nm_thuT'], [x(1), 'cc_T']);
    K.than.push([x(NHAT.gio), [8, -34, -5], 'r'], [x(NHAT.trung), [-10, 6, 3], 'v'], [x(NHAT.het), [-20, 32, 6], 'r'], [x(.68), [-19, 30, 5]], [x(1), [-3, -12, 0]]);
    K.dau.push([x(NHAT.gio), [-2, 30, 3], 'r'], [x(NHAT.trung), [4, -4, 0], 'v'], [x(NHAT.het), [12, -26, -4], 'r'], [x(1), [0, 10, 0]]); K.hong.push([x(NHAT.gio), [0, -14, 0]], [x(NHAT.trung), [-3, 2, 0], 'v'], [x(NHAT.het), [-4, 12, 0], 'r'], [x(1), [0, -8, 0]]);
    K.chan.push([x(NHAT.gio), [-18, 22, 12, 10, .10]], [x(NHAT.trung), [-26, 12, 30, 32, .24], 'v'], [x(NHAT.het), [-24, 14, 32, 36, .27], 'r'], [x(1), [-12, 20, 14, 14, .11]]);
  }
  const x = v0 + lan * n + .15; for (const [k, z] of [['P', 'nghiP'], ['T', 'nghiT'], ['than', DUNG_YEN], ['dau', DUNG_YEN], ['hong', DUNG_YEN], ['chan', CHAN0]]) K[k].push([x, K[k][K[k].length - 1][1]], [x + .4, z]);
  return { K, dau: v0, dai: x + .5, lay: v0 * .4 };
}
