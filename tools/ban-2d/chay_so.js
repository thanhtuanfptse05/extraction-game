// So tệp đọc Studio với bản 2D: node tools/ban-2d/chay_so.js <can-cu | ho-marlow> <đọc.json> [ra.json]
'use strict'
const fs = require('fs'), path = require('path'), { so } = require('./so.js')
const [, , ma, doc, ra] = process.argv
const P = JSON.parse(fs.readFileSync(path.join(__dirname, '..', '..', 'docs', 'design', 'map-moi', 'ban-2d', ma + '.json'), 'utf8'))
const k = so(P, JSON.parse(fs.readFileSync(doc, 'utf8')))
console.log(`${P.ten}: ${k.khop}/${k.tong} món khớp, lệch ${k.lech.length}, thiếu ${k.thieu.length}, thừa ${k.thua.length}`)
for (const n of ['lech', 'thieu', 'thua']) for (const q of k[n].slice(0, 12)) console.log(n, JSON.stringify(q))
if (ra) fs.writeFileSync(ra, JSON.stringify(k))
