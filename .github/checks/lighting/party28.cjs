'use strict'
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict')
const {pathToFileURL}=require('node:url')
const sharp=require('sharp')
const [base,out,edition="party28"]=process.argv.slice(2)
assert(base && out,'node party28.cjs captureFolder outputFolder')
assert(['aid28','party28','shutter28'].includes(edition))
const trio=edition==='aid28',workshop=edition==='shutter28'
const dirs=['before','after'].map(k=>path.join(base,edition+'-'+k))
const companions=workshop?['quiet','sail','copper']:trio?['smith','priest','drum']:['master','mel']
const angles=workshop?['yard','room','bench','forge']:trio?['work','tools','talk','battle']:['tools','work','talk','road','turn']
const keys=companions.flatMap(name=>angles.map(view=>name+'-'+view))
const target=path.join(out,workshop?'Drumir-0.28-dev11.html':trio?'Drumir-0.28-dev10.html':'Drumir-0.28-dev9.html')
function metrics(dir){
 const rows={}
 for(const line of fs.readFileSync(path.join(dir,'metrics.txt'),'utf8').split(/\r?\n/)){
  if(!line.startsWith('PAIR28 '))continue
  const [,key,data]=line.match(/^PAIR28 (\S+) (.+)$/)
  assert(keys.includes(key) && !rows[key],'Unexpected or duplicate view '+key)
  rows[key]=JSON.parse(data)
  assert.deepEqual(rows[key].slice(-3),[3,2,false],key+' quality')
 }
 assert.equal(Object.keys(rows).length,keys.length,'Incomplete gallery')
 return rows
}
async function packageViews(){
 const [old,now]=dirs.map(metrics),frames={}
 for(const key of keys){
  assert.deepEqual(old[key],now[key],key+' position, light, lens or quality mismatch')
  const pair=[]
  for(const dir of dirs){
   const source=sharp(path.join(dir,key+'.png'))
   const {width,height}=await source.metadata()
   assert.deepEqual([width,height],[1152,648],key)
   const pic=await source.webp({quality:94,effort:5}).toBuffer()
   pair.push('data:image/webp;base64,'+pic.toString('base64'))
  }
  if(!workshop || !key.endsWith('-yard'))assert(pair[0]!==pair[1],key+' did not change')
  frames[key]=pair
 }
 const html=fs.readFileSync(path.join(__dirname,edition+'.html'),'utf8').replace('/*CAPTURES*/',JSON.stringify(frames))
 fs.mkdirSync(out,{recursive:true})
 fs.writeFileSync(target,html)
 console.log(keys.length+' matching views, '+(2*keys.length)+' images, '+Buffer.byteLength(html)+' bytes')
}
async function inspect(){
 const {chromium}=require('playwright-core')
 const browser=await chromium.launch({executablePath:process.env.CHROME_BIN,args:['--no-sandbox']})
 try{
  for(const [width,height] of [[393,852],[844,390],[360,780],[1280,800],[320,640],[640,360]]){
   const ctx=await browser.newContext({viewport:{width,height},hasTouch:true,offline:true})
   const page=await ctx.newPage(),errors=[]
   page.on('pageerror',e=>errors.push(e.message))
   page.on('request',r=>{if(!/^(?:file|data):/.test(r.url()))errors.push('network')})
   await page.goto(pathToFileURL(target).href)
   const people=await page.locator('button[data-guide]').all(),views=await page.locator('.views button').all()
   assert.equal(people.length,companions.length);assert.equal(views.length,angles.length)
   const range=page.locator('input')
   for(let m=0;m<people.length;m++){
    await people[m].tap()
    assert.equal(await people[m].getAttribute('aria-pressed'),'true')
    for(let i=0;i<views.length;i++){
     await views[i].tap()
     const info=await page.evaluate(async key=>{
      await Promise.all([...document.images].map(im=>im.decode()))
      const box=document.querySelector('.scene').getBoundingClientRect()
      return {width:document.documentElement.scrollWidth,height:document.documentElement.scrollHeight,
       ratio:box.width/box.height,images:[...document.images].map(im=>[im.naturalWidth,im.naturalHeight]),
       overflow:[...document.querySelectorAll('button')].filter(b=>b.scrollWidth>b.clientWidth+2).map(b=>b.textContent),
       correct:document.querySelector('#before').src===captures[key][0]&&document.querySelector('#after').src===captures[key][1]}
     },companions[m]+'-'+angles[i])
     assert(info.width<=width && Math.abs(info.ratio-16/9)<.02 && info.correct,JSON.stringify(info))
     if(width>height && height<=560)assert(info.height<=height,JSON.stringify(info))
     assert.deepEqual(info.images,[[1152,648],[1152,648]]);assert.deepEqual(info.overflow,[])
     assert.equal(await views[i].getAttribute('aria-pressed'),'true')
     for(const n of [100,0,50]){
      await page.locator('[data-p="'+n+'"]').tap()
      assert.equal(+await range.inputValue(),n)
      assert.equal(await page.locator('.line').isVisible(),n===50)
      assert.equal(await page.locator('#left').isVisible(),n!==0)
      assert.equal(await page.locator('#right').isVisible(),n!==100)
     }
     if(workshop ? (i===(width===320?0:width===640?3:width===844?2:1) && m===(width===320?0:width===640||width===1280?2:1)) : (i===0 && m===(width===844?1:0)))await page.screenshot({path:path.join(out,'party-'+width+'.png'),fullPage:true})
     const pos=await range.boundingBox()
     await page.touchscreen.tap(pos.x+pos.width*.27,pos.y+pos.height*.52)
     const val=+await range.inputValue()
     assert(Math.abs(27-val)<2,'touch '+val)
     await range.focus();await page.keyboard.press('ArrowRight')
     assert.equal(+await range.inputValue(),val+1)
    }
   }
   await page.locator('#next').tap()
   assert.equal(await people[0].getAttribute('aria-pressed'),'true')
   assert.equal(await views[0].getAttribute('aria-pressed'),'true')
   await page.locator('#prev').tap()
   assert.equal(await people.at(-1).getAttribute('aria-pressed'),'true')
   assert.equal(await views.at(-1).getAttribute('aria-pressed'),'true')
   const pos=await range.boundingBox()
   const cdp=await ctx.newCDPSession(page)
   for(const [type,percent] of [['touchStart',28],['touchMove',51],['touchMove',78],['touchEnd',null]]){
    const touchPoints=percent?[{x:pos.x+pos.width*percent/100,y:pos.y+pos.height*.5}]:[]
    await cdp.send('Input.dispatchTouchEvent',{type,touchPoints})
   }
   assert(Math.abs(78-(+await range.inputValue()))<2,'drag '+await range.inputValue())
   assert.deepEqual(errors,[])
   console.log(width,height,keys.length,'views, all tabs, tap, drag, keyboard, 3 presets, wrap OK')
   await ctx.close()
  }
 }finally{await browser.close()}
}
packageViews().then(()=>process.env.CHROME_BIN?inspect():undefined).catch(e=>{console.error(e.stack.slice(0,800));process.exit(1)})
