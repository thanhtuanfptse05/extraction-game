// Chạy bộ đo cho một place, in tóm tắt và ghi kết quả: node tools/ban-2d/chay_do.js can-cu [thư mục ghi lớp vẽ]
'use strict'
const fs = require('fs'), path = require('path'), { doTatCa } = require('./do.js')
const RA = path.join(__dirname, '..', '..', 'docs', 'design', 'map-moi', 'ban-2d'), ma = process.argv[2]
const P = JSON.parse(fs.readFileSync(path.join(RA, ma + '.json'), 'utf8')), t = Date.now()
let truoc = ''
const k = doTatCa(P, b => { if (b !== truoc) process.stderr.write(`${((Date.now() - t) / 1000).toFixed(1)} giây  ${truoc = b}\n`) })
fs.writeFileSync(path.join(RA, ma + '-do.json'), JSON.stringify({ so: k.so, phat_hien: k.phat_hien }, null, 1) + '\n')
if (process.argv[3]) {
  const r = {}
  for (const [n, l] of Object.entries(k.lop)) r[n] = { w: l.w, h: l.h, o: l.o, d: Buffer.from(l.d.buffer).toString('base64') }
  fs.writeFileSync(path.join(process.argv[3], ma + '-lop.json'), JSON.stringify(r))
}
