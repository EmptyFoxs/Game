'use strict';
// Build a single-file preview from the paired lossless Godot captures.
// Keep the original framing and lighting. Only the exported page uses lossy WebP.
const fs=require('node:fs'), path=require('node:path');
const assert=require('node:assert/strict'), {execFileSync}=require('node:child_process');
const [before,after,target]=process.argv.slice(2);
assert(target,'Usage: node gallery.cjs views28-before views28-after preview.html');
const pairs=[
 ['river','Водопад','За водяной завесой','Сдвинь границу до левого края. На месте пустого берега появился грот. Найди три медные чаши у правого края воды.'],
 ['hero','Герой','Воин на переправе','Потяни границу влево. На плечах воина появился мех, на щите раскрылись крылья. У гнола справа изменилась морда.'],
 ['cape','Плащ','Знак воина','Нижний край плаща изгибается между складками. У каждого класса своя вышивка. У воина это крылья и остриё копья.'],
 ['scout','Посыльный','Гнол-посыльный','По краям морды выступают рыжие пряди, уши подняты над шлемом. Подвижные уши и челюсть видны в бою.'],
 ['archer','Дозор','Дозор у моста','Посмотри на двух гнолов. У воина на переднем плане широкие наплечники и тяжёлая челюсть. Слева за его плечом остался стрелок в зелёном.'],
 ['boss','Вожак','Надсмотрщик','Между рогами появилась красная грива. У Надсмотрщика тяжёлые надбровья и тёмные наплечники с медной каймой.'],
 ['gate','Город','Ясный город','У восточных ворот на мостовой выложен парусник в кольце из восьми звёзд. На фасаде у лавки расцвела лоза.'],
 ['forest','Лес','На лесной тропе','Взгляни на поляну за героем и левый край тропы. Между травинками появились стебли с мелкими цветами и новые листья.'],
 ['meadow','Поляна','Под ветвями ели','На ближнем плане видны стежки по краю плаща и побеги у земли. В игре растения реагируют на ветер, дождь и шаги героя.'],
 ['bank','Переправа','Правый берег','Проверочный ракурс у фонаря. Сравни блики на ободе и тени под мостом. Параметры света и камеры в обеих версиях совпадают.']
];
const walk=[
 ['chart','01 · Карта','Туман рассеивается вдоль пройденного пути. В 0.28 путь начинается с нового героя. На карте отмечены только открытые им места.'],
 ['walk','02 · В пути','Выбери «Идти к воротам». Дальше ищи весло с синей лентой чуть южнее дороги.'],
 ['camp','03 · У костра','На сухой земле за городом можно приготовить кашу и поговорить со спутником. Если за тобой погоня, сначала оторвись от врагов.'],
 ['night','04 · Сумерки','После заката на западе заметен зелёный огонёк. В дождь его видно и днём. Где оставить свет, решать тебе.'],
 ['ferrymen','05 · Ночлег у пошлины','Если оставить огонь у будки, на следующий день здесь будут Аксинья и её отец Савел. Почему он побоялся войти?'],
 ['hikers','06 · Мост на карте','Если оставить свет у весла, встретишь Ярину и Гордея. Карта чуть не завела их в воду. Теперь они хотят предупредить остальных.'],
 ['knot','07 · Лента проводников','Для условного знака пройди обратно к другой находке и проведи концы ленты через петлю по образцу. При ошибке можно начать заново.'],
 ['blue','08 · Для своих','Так выглядит условный знак у старой пошлины. Если вернуться к фонарю, Ярина расскажет, как проводники обошли сборщика.'],
 ['arrow','09 · Для каждого','Вместо тайного узла можно повесить стрелку. Если она указывает путь к лодочникам, проверь, сколько теперь чашек на столе.'],
 ['sand','10 · Песок Фронтира','На мягком песке видны чередующиеся отпечатки подошв. На каменной мостовой остаётся только пыль.'],
 ['rain','11 · Соляные топи','Порывы ветра отклоняют складки. Под дождём ткань темнеет, и тяжёлый подол меньше поднимается на бегу.'],
 ['mud','12 · Грязь после дождя','В сырой земле отпечатки постепенно размывает дождём. На мелководье от шага расходятся круги.'],
 ['snow','13 · Крепость Серебро','Снег ложится на плечи и складки плаща. Под дождём он сходит быстрее. Погода на одежде видна на высокой и максимальной детализации.'],
 ['frost','14 · По снегу','На свежем снегу за героем тянется цепочка следов. Чем сильнее метель, тем быстрее их засыпает.'],
 ['bowls','15 · Три чаши','Затвор наполняется после заката или в дождь. Средняя чаша расколота. Как отмерить четыре меры оставшимися двумя?'],
 ['diverted','16 · Открытая тропа','Правая чаша накреняется. Поток расходится, по камням можно пройти вглубь грота. Вход останется открытым и после рассвета.'],
 ['inside','17 · Под скалой','Вид из игры с обычной камерой. Камень между героем и камерой становится прозрачным. Вернуться можно той же дорогой.'],
 ['linen','18 · Маме в Медный Лог','На клочке льна сохранились слова Стеши. Два жёлоба, один штырь. Кому сейчас нужнее вода?'],
 ['domna','19 · У водопоя','Если пустить воду к старой пошлине, у будки появится Домна. Здесь раз в сутки можно наполнить флягу.'],
 ['flax','20 · На другом конце дороги','Если пустить воду к веслу, на берегу зацветёт лён. Домна встретит героя у грядки. Один моток в сутки можно забрать для ремесла.']
];
function metrics(dir,expected){
 const lines=fs.readFileSync(path.join(dir,'metrics.txt'),'utf8').trim().split(/\r?\n/);
 assert(lines.includes('VIEWS28 '+expected+' errors 0'));
 const pairs={},cost={};
 for(const line of lines){
   const [kind,key,...data]=line.split(' ');
   if(kind==='PAIR28') pairs[key]=JSON.parse(data.join(' '));
   if(kind==='COST28') cost[key]=data.map(Number);
 }
 assert.equal(Object.keys(pairs).length,expected);
 return {pairs,cost};
}
const old=metrics(before,pairs.length),current=metrics(after,pairs.length+walk.length);
const convert=(file,...args)=>execFileSync('convert',[file,...args],{maxBuffer:6*1024*1024});
function frame(dir,key) {
 const file=path.join(dir,key+'.webp');
 assert.equal(execFileSync('identify',['-format','%wx%h',file]).toString(),'1152x648');
 return 'data:image/webp;base64,'+convert(file,'-quality','90','webp:-').toString('base64');
}
function glare(dir) {
 const rgb=convert(path.join(dir,'bank.webp'),'-depth','8','rgb:-');
 assert.equal(rgb.length,1152*648*3);
 let n=0;
 for(let i=0;i<rgb.length;i+=3) if(2126*rgb[i]+7152*rgb[i+1]+722*rgb[i+2]>2350000)n++;
 return (300*n/rgb.length).toFixed(4).replace('.',',')+' %';
}
const shots=pairs.map(([key,label,title,tip])=>{
 const signature=old.pairs[key];
 assert(signature && signature[6]===3 && signature[7]===2,key);
 assert.deepEqual(signature,current.pairs[key],'Mismatched light, quality or camera for '+key);
 const [dc,tris]=old.cost[key], [newDc,newTris]=current.cost[key];
 const human=n=>n.toLocaleString('ru-RU');
 const cost='«'+title+'». Вызовы отрисовки '+dc+' → '+newDc+'. Примитивы '+human(tris)+' → '+human(newTris)+'.'+
  (key==='bank'?' Доля пикселей с яркостью выше 235 из 255 на исходных кадрах '+glare(before)+' → '+glare(after)+'.':'');
 return {title,tip,cost,before:frame(before,key),after:frame(after,key)};
});
const slots={...shots[0]};
delete shots[0].before;delete shots[0].after;
slots.buttons=pairs.map(([,label],i)=>'<button aria-pressed="'+(i===0)+'">'+label+'</button>').join('\n');
slots.shots=JSON.stringify(shots).replaceAll('<','\\u003c');
slots.trail=walk.map(([key,title,body])=>(key==='sand'?'<h2>Погода и следы</h2>':key==='bowls'?'<h2 id="spring">Письмо за водопадом</h2>':'')+'<figure><img src="'+frame(after,key)+'" alt="'+title.slice(5)+'" width="1152" height="648" loading="lazy"><figcaption><h3>'+title+'</h3><p>'+body+'</p></figcaption></figure>').join('\n');
const doc=fs.readFileSync(path.join(__dirname,'gallery.html'),'utf8').replace(/@@(\w+)@@/g,(_,k)=>{assert(slots[k]);return slots[k]});
fs.writeFileSync(target,doc);
console.log('Verified '+pairs.length+' pairs, '+walk.length+' views, bytes',fs.statSync(target).size,shots.at(-1).cost);
