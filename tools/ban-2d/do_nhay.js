// Đổi giả định của mô phỏng dòng người rồi chạy lại: kết luận nào còn nguyên? node tools/ban-2d/do_nhay.js <mã> [số tiến trình]
'use strict'
const fs = require('fs'), path = require('path'), { Worker, isMainThread, workerData, parentPort } = require('worker_threads')
const KIEU = {
  'Gốc': {}, 'Hạt giống khác': { hat: 2 }, 'Ghé 2 nơi': { ghe: 2 }, 'Ghé 4 nơi': { ghe: 4 }, 'Ngại đi vòng hơn': { suc_vong: 250 }, 'Không ngại đi vòng': { suc_vong: 1500 }, 'Không quan tâm đồ': { deu: true },
}
const doc = ma => JSON.parse(fs.readFileSync(path.join(__dirname, '..', '..', 'docs', 'design', 'map-moi', 'ban-2d', ma + '.json'), 'utf8'))
if (!isMainThread) {
  const P = doc(workerData.ma), { deu, ...cach } = KIEU[workerData.k]
  Object.assign(P.cach_phan_tich, cach)
  if (deu) P.diem.forEach(d => { delete d.hom })
  const s = require('./do.js').doTatCa(P).so
  parentPort.postMessage({ k: workerData.k, ghe: s.ghe, cau: s.cau.map(c => c.phan_tram), stud: s.chuyen_stud[1], phut: s.chuyen_phut[1], chet: s.dat_chet.phan_tram })
} else (async () => {
  const ma = process.argv[2], viec = Object.keys(KIEU), kq = {}
  await Promise.all(Array.from({ length: +(process.argv[3] || 3) }, async () => {
    while (viec.length) { const k = viec.shift(); kq[k] = await new Promise((ok, loi) => { const w = new Worker(__filename, { workerData: { ma, k } }); w.on('message', ok); w.on('error', loi) }) }
  }))
  for (const k of Object.keys(KIEU)) { const q = kq[k], g = q.ghe.filter(v => v.loai === 'khu'); console.log(`${k}: cầu ${q.cau.join(' / ')} | trung vị ${q.stud} stud, ${q.phut} phút | đất thừa ${q.chet}% | nhiều nhất ${g.slice(0, 3).map(v => v.ten + ' ' + v.phan_tram).join(', ')} | ít nhất ${g.slice(-3).map(v => v.ten + ' ' + v.phan_tram).join(', ')}`) }
})()
