// node chup.js <tệp png ra>: chụp cả trang ở 2x.
const {chromium}=require('playwright');const path=require('path');
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:1800,height:1000},deviceScaleFactor:2});await p.goto('file://'+path.resolve(__dirname,'ban-ve.html'));await p.waitForTimeout(400);await p.screenshot({path:process.argv[2],fullPage:true});await b.close()})()
