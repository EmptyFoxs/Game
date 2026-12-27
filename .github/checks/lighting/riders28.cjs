'use strict'
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict')
const {pathToFileURL}=require('node:url')
const sharp=require('sharp')
const [base,out]=process.argv.slice(2)
assert(base && out,'node riders28.cjs captureFolder outputFolder')
const dirs=['before','after'].map(k=>path.join(base,'riders28-'+k))
const data=dirs.map(dir=>fs.readFileSync(path.join(dir,'metrics.txt'),'utf8').split(/\r?\n/).filter(s=>s.startsWith('PAIR28 ')))
assert.equal(data[0].length,12)
assert.deepEqual(data[0],data[1],'position, light, lens or quality mismatch')
const target=path.join(out,'Drumir-0.28-dev8.html')
async function packageViews(){
 const frames={}
 for(const line of data[0]){
  const [,key,row]=line.match(/^PAIR28 ((?:horse|stag)-(?:road|turn|hands|rest|climb|slope)) (.+)$/)
  assert.deepEqual(JSON.parse(row).slice(-3),[3,2,false])
  const pair=[]
  for(const dir of dirs){
   const source=sharp(path.join(dir,key+'.png'))
   const {width,height}=await source.metadata()
   assert.deepEqual([width,height],[1152,648])
   const pic=await source.webp({quality:94,effort:5}).toBuffer()
   pair.push('data:image/webp;base64,'+pic.toString('base64'))
  }
  assert.notEqual(pair[0],pair[1],key+' did not change')
  frames[key]=pair
 }
 assert.equal(Object.keys(frames).length,12)
 const html=fs.readFileSync(path.join(__dirname,'riders28.html'),'utf8').replace('/*CAPTURES*/',JSON.stringify(frames))
 fs.mkdirSync(out,{recursive:true});fs.writeFileSync(target,html)
 console.log('12 matching views, 24 images, '+Buffer.byteLength(html)+' bytes')
}
async function inspect(){
 const {chromium}=require('playwright-core')
 const browser=await chromium.launch({executablePath:process.env.CHROME_BIN,args:['--no-sandbox']})
 try{
  for(const [width,height] of [[393,852],[844,390],[360,780],[1280,800]]){
   const ctx=await browser.newContext({viewport:{width,height},hasTouch:true,offline:true})
   const page=await ctx.newPage()
   const errors=[]
   page.on('pageerror',e=>errors.push(e.message))
   page.on('request',r=>{if(!/^(?:file|data):/.test(r.url()))errors.push('network')})
   await page.goto(pathToFileURL(target).href)
   const mounts=await page.locator('[data-m]').all(),views=await page.locator('.views button').all()
   assert.equal(mounts.length,2);assert.equal(views.length,6)
   const range=page.locator('input')
   for(let m=0;m<2;m++){
    await mounts[m].tap()
    assert.equal(await mounts[m].getAttribute('aria-pressed'),'true')
    for(let i=0;i<6;i++){
     await views[i].tap()
     const info=await page.evaluate(async()=>{
      await Promise.all([...document.images].map(im=>im.decode()))
      const box=document.querySelector('.scene').getBoundingClientRect()
      return {width:document.documentElement.scrollWidth,height:document.documentElement.scrollHeight,
       ratio:box.width/box.height,images:[...document.images].map(im=>[im.naturalWidth,im.naturalHeight]),
       overflow:[...document.querySelectorAll('button')].filter(b=>b.scrollWidth>b.clientWidth+2).map(b=>b.textContent),
       correct:document.querySelector('#before').src===captures[mount+'-'+angles[angle][0]][0]&&document.querySelector('#after').src===captures[mount+'-'+angles[angle][0]][1]}
     })
     assert(info.width<=width && Math.abs(info.ratio-16/9)<.02 && info.correct,JSON.stringify(info))
     assert.deepEqual(info.images,[[1152,648],[1152,648]]);assert.deepEqual(info.overflow,[])
     assert.equal(await views[i].getAttribute('aria-pressed'),'true')
     for(const n of [100,0,50]){
      await page.locator('[data-p="'+n+'"]').tap()
      assert.equal(+await range.inputValue(),n)
      assert.equal(await page.locator('.line').isVisible(),n===50)
     }
     if(i===0 && m===(width===844?1:0))await page.screenshot({path:path.join(out,'riders-'+width+'.png'),fullPage:true})
     const pos=await range.boundingBox()
     await page.touchscreen.tap(pos.x+pos.width*.27,pos.y+pos.height*.52)
     const val=+await range.inputValue()
     assert(Math.abs(27-val)<2,'touch '+val)
     await range.focus();await page.keyboard.press('ArrowRight')
     assert.equal(+await range.inputValue(),val+1)
    }
   }
   assert.deepEqual(errors,[])
   console.log(width,height,'12 views, both mounts, touch, keyboard, 3 presets OK')
   await ctx.close()
  }
 }finally{await browser.close()}
}
packageViews().then(()=>process.env.CHROME_BIN?inspect():undefined).catch(e=>{console.error(e.message.slice(0,600));process.exit(1)})
