'use strict';
const {chromium}=require('playwright-core');
const {pathToFileURL}=require('node:url');
const assert=require('node:assert/strict');
const [file,out]=process.argv.slice(2);
(async()=>{
 const browser=await chromium.launch({executablePath:process.env.CHROME_BIN,args:['--no-sandbox']});
 try{
  for(const [width,height] of [[390,844],[844,390],[1280,800]]){
   const ctx=await browser.newContext({hasTouch:true,offline:true,viewport:{width,height}});
   const page=await ctx.newPage(),errors=[];
   page.on('pageerror',e=>errors.push(e.message));
   page.on('request',r=>{if(!/^(file|data):/.test(r.url()))errors.push(r.url().slice(0,50))});
   await page.goto(pathToFileURL(file).href);
   const names=new Set();
   for(let i=0;i<18;i++){
    const name=await page.evaluate(async()=>{
     await Promise.all(Array.from(document.images,img=>img.decode()));
     if(!Array.from(document.images).every(img=>img.naturalWidth===1152 && img.naturalHeight===648))throw Error('size');
     if(document.documentElement.scrollWidth>innerWidth)throw Error('overflow');
     for(const b of document.querySelectorAll('button')){
      if(b.scrollWidth>b.clientWidth+1)throw Error('button '+b.id);
     }
     return document.getElementById('old').alt;
    });
    names.add(name);
    if(!i){
     await page.screenshot({path:out+'/reader-'+width+'.png',fullPage:true});
     const box=await page.locator('#bar').boundingBox();
     await page.touchscreen.tap(box.x+box.width*.23,box.y+box.height/2);
     const value=Number(await page.locator('#bar').inputValue());
     assert(Math.abs(value-23)<=2);
     await page.locator('#bar').focus();
     await page.keyboard.press('ArrowRight');
     assert.equal(Number(await page.locator('#bar').inputValue()),value+1);
    }
    for(const n of [100,0,50]){
     await page.locator('[data-p="'+n+'"]').tap();
     const ratio=await page.evaluate(()=>{
      const clip=getComputedStyle(document.getElementById('old')).clipPath;
      const pct=clip.match(/([0-9.]+)%/);
      return [pct?Number(pct[1]):0,document.getElementById('rule').hidden];
     });
     assert.deepEqual(ratio,[100-n,n!==50]);
    }
    await page.locator('#next').tap();
   }
   assert.equal(names.size,18);
   await page.locator('#duelist').tap();
   await page.locator('#elf').tap();
   await page.locator('#prev').tap();
   assert.equal(await page.locator('#now').getAttribute('alt'),'Дуэлянт, За штурвалом, dev7');
   assert.deepEqual(errors,[]);
   console.log('OFFLINE28',width,height,'18 pairs, 36 images, touch, keyboard, split presets, no requests');
   await ctx.close();
  }
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exit(1)});
