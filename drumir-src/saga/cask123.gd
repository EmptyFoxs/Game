extends RefCounted

const ID:=123
const FIT:=246
const RECORD:=492
const MARKET:=493
const AFTER:=[
	"Главгончая узнала свой кофе. За бочкой раскрылась ниша с маяком, под швом остались сухие зёрна.",
	"Мешок со следом покупателя отдали дозору. Из-за целой пробки запах в подвале почти не изменился."
]
const ORDER:=["hoop","plug","tap","roll"]

const MARKET_CLUES:=[
	"Зёрна Главгончей пахнут смолой. Тот же запах стоит у открытого мешка.",
	"На перевязи две петли. Покупатель второго мешка развязал их по дороге к стене."
]
const MARKET_OUTCOME:=[
	"Мешок закрыт влажным холстом. Гончие прошли по следу, минуя рассыпанные зёрна.",
	"Торговец отметил зарубку покупателя. Дозор может найти его у стены."
]

static func market(w,s,cmd:String):
	var mask:int=w.progress.get(MARKET,0)&3
	w.notice=""
	match cmd:
		"scent":mask|=1
		"knot":mask|=2
		"wrap","buyer":
			if mask!=3:w.notice="Сравни запах зёрен и узел на мешке."
			else:
				var side:=int(cmd=="buyer")
				w.Night.close(w,s,side)
				s.g.trail.speech.say(s.g.trail,MARKET_OUTCOME[side],"Продавец кофе")
				return
		_:return
	w.progress[MARKET]=mask
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw_market(w,h,s,o:Vector2):
	var m:=o+Vector2(329,0)
	var r=s.reader
	var state:int=w.progress.get(MARKET,0)&3
	r._fit(h,"Горькое зерно",m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"У продавца остался один мешок из двух. Осмотри зёрна и развязанный узел, прежде чем вести гончих по следу.",o+Vector2(43,75),575,82)
	for j in 2:
		r._paragraph(h,MARKET_CLUES[j] if state&(1<<j) else ["Зёрна пока не осмотрены.","Перевязь ещё не проверена."][j],o+Vector2(43,162+63*j),575,62)
	w.button(h,m,"scent","Понюхать зёрна",-145,306,271,bool(state&1))
	w.button(h,m,"knot","Осмотреть перевязь",145,306,271,bool(state&2))
	w.button(h,m,"wrap","Укрыть мешок",-145,385,271)
	w.button(h,m,"buyer","Отметить покупателя",145,385,271)
	r._fit(h,w.notice,m.x,m.y+438,582,h.GOLD,h.BODY,18)

static func work(f,s,a:Array,cmd:String):
	f.notice=""
	if cmd=="look":
		a[1]=maxi(1,a[1])
	elif cmd in ORDER:
		var step:int=a[1]-1
		if step<0:f.notice="Сначала осмотри бочку. Она тяжёлая, и пробка под давлением."
		elif cmd!=ORDER[step]:f.notice="Ход заклинило. Сверь порядок на железном обруче."
		elif step==3:
			var side:int=s.witness.history.get(MARKET,[18,"market",0])[2]
			s.witness.history[RECORD]=[18,"dungeon",side]
			f.finish(s,s.g.locals,a)
			s.g.trail.speech.say(s.g.trail,AFTER[side],"Бэрримор")
			return
		else:a[1]+=1
	else:return
	f.work[FIT]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(f,h,s,o:Vector2,a:Array):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Кофейная бочка",m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"За бочкой видна створка. Бэрримор просит сберечь зёрна для Главгончей и не расплескать воду на пол.",o+Vector2(43,75),575,90)
	r._paragraph(h,"Сними обруч, вынь пробку, поверни кран и только потом откати бочку." if a[1]>0 else "Железный обруч пока не осмотрен.",o+Vector2(43,167),575,80)
	f.btn(h,m,0,1,"look","Осмотреть бочку",259)
	f.btn(h,m,0,4,"hoop","Снять обруч",337)
	f.btn(h,m,1,4,"plug","Вынуть пробку",337)
	f.btn(h,m,2,4,"tap","Повернуть кран",337)
	f.btn(h,m,3,4,"roll","Откатить бочку",337)
	var status:String=f.notice if not f.notice.is_empty() else ["Бочка на месте","Найден порядок","Обруч снят","Пробка вынута","Кран открыт"][a[1]]
	r._fit(h,status,m.x,m.y+416,582,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func sacks(result:int)->Mesh:
		rng.seed=1231
		for x:float in [-.36,.36]:
			stone(Vector3(x,.41,0.),Vector3(.29,.38,.25),Color("8f7354"),CLOTH,12)
			band(x,-.01,.76,.099,.075,BEAM,WOOD,8)
		if result==0:box(-.36,.744,.01,.61,.025,.51,Color("668272"),CLOTH)
		if result==1:box(.44,.499,.232,.24,.15,.019,IVORY,CLOTH)
		return finish()

	func cask(moved:bool)->Mesh:
		rng.seed=1230
		var x:=.56 if moved else -.10
		for i in 12:
			var side:=i*TAU/12.
			stem([Vector3(x+cos(side)*.42,.16,sin(side)*.42),Vector3(x+cos(side)*.49,.60,sin(side)*.49),Vector3(x+cos(side)*.43,1.04,sin(side)*.43)],[.11,.12,.11],OAK.darkened(.045*(i%3)),WOOD,7)
		band(x,0.,1.04,.405,.087,BEAM,WOOD,14)
		for y:float in [.27,.84]:ring(x,0.,y,.511,.50,.06,IRON,METAL,14)
		rod(Vector3(x,.37,.47),Vector3(x,.37,.65),.064,BRASS,METAL,8)
		if moved:
			for i in 9:
				stone(Vector3(-.47+rng.randf_range(-.26,.19),.032,rng.randf_range(-.24,.27)),Vector3(.052,.024,.042),Color("89582c"),STONE,6)
		return finish()
