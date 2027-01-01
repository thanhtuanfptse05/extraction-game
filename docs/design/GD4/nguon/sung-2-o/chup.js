// node chup.js <thư mục ra>: chụp hai bản vẽ ở 2x.
const {chromium}=require('playwright');const path=require('path');
(async()=>{const b=await chromium.launch();const out=process.argv[2];
for(const[f,w,h]of[['1-sung-2-o',1500,1040],['2-thanh-keo',1500,1290]]){const p=await b.newPage({viewport:{width:w,height:h},deviceScaleFactor:2});await p.goto('file://'+path.resolve(__dirname,f+'.html'));await p.waitForTimeout(400);await p.screenshot({path:path.join(out,`GD4-${f}.png`)})}await b.close()})()
