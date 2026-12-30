extends RefCounted

const CHAPTER:=79
const KEY:=316
const JUG:=317
const REGION:=16
const STALLS:=["parcel79_bread","parcel79_milk"]
const STALL_NAMES:=["Печь хлебника","Молоко у сырницы"]
const Figure=preload("res://portraits/figure.gd")
const TALK:="Для Даны нужен тёплый хлеб и молоко. Возьми их у двух прилавков. Сумку закрепим на том, что осталось у нас после Арха."
const MAIN_TITLE:="Сумка Анунаха"
const JUG_TITLE:="Кувшин с двумя метками"
const AFTER:=[
	["Свёрток в войлоке","Свёрток на раме"],
	["Кувшин для Даны","Оттиск дворцового герба"]
]
const REPORT:=[
	"Лаит оставил войлок от кладки. Анунах завернул в него кувшин и проложил тёплый хлеб сухим полотном.",
	"Дозор прислал мерную раму. Анунах защёлкнул кувшин в гнезде, а хлеб положил выше, под отдельный клапан."
]
const JUG_REPORT:=[
	"Хозяйка завернула старый кувшин Даны в платок. На ручке под большим пальцем всё ещё видно её имя.",
	"Рисунок с ручки перенесён на бумагу. Дворцовая арка узнаваема по трём листьям над дверью."
]
const JUG_HINT:="В доме поверни ручку старого кувшина. Сравни две метки и обведи ту, которую сделала Дана."
const MARKS:=["Три листа над дверью","Процарапанное имя"]

static func phase(s)->int:
	return int(s.witness.progress.get(KEY,0))&3

static func working(s)->bool:
	return s.current()==CHAPTER and s.active and not s.receipt and not s.tracing and not s.ready()

static func side(s)->int:
	return s.witness.history.get(s.witness.Clutch78.KEY,[13,"dungeon",0])[2]

static func hint(s)->String:
	if phase(s)==3:return "Хлеб и молоко готовы. Подойди к сумке Анунаха и закрепи продукты на дорогу."
	return "На рынке Изначального города забери хлеб у печи и молоко у сырницы. Можно начать с любого прилавка."

static func install(l):
	if not l.active or l.region!=REGION or l.kind!="market":return
	var s=l.g.saga
	var live:=working(s)
	for i in 2:
		var k:String=STALLS[i]
		var served:=bool(phase(s)&(1<<i))
		if l.sites.has(k):
			if live and l.sites[k].served==served:continue
			var old:Dictionary=l.sites[k]
			if l.target==k:l.stop()
			l.sites.erase(k)
			old.node.queue_free()
		if not live:continue
		var at:=place(l,i)
		var mesh:=MeshInstance3D.new()
		mesh.name=k
		mesh.mesh=Art.new().stall(i,served)
		mesh.material_override=l.streets._material._material
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mesh.position=Vector3(at.x,0.,at.y)
		l.root.add_child(mesh)
		l.sites[k]={"key":k,"title":STALL_NAMES[i],"node":mesh,"pos":at,"served":served}

static func place(l,i:int)->Vector2:
	var start:Vector2=l.data.start
	var spot:=start
	var best:=0.
	var flank:=-1. if i==0 else 1.
	for x:float in [4.6,3.4,5.6,2.75]:
		for y:float in [-1.5,-3.,1.5,3.2]:
			var p:=start+Vector2(flank*x,y)
			if not l.valid(p,.54) or l.nav.plan(start,p).is_empty():continue
			var room:=p.distance_squared_to(start)
			for k in l.sites:
				if k in STALLS or k=="witness34":continue
				room=minf(room,p.distance_squared_to(l.sites[k].pos))
			if room>5.2:return p
			if room>best:
				spot=p
				best=room
	return spot

static func table(l,fallback:Vector2)->Vector2:
	var start:Vector2=l.data.start
	var bread:=place(l,0)
	var milk:=place(l,1)
	for p:Vector2 in [start+Vector2(0.,-4.6),start+Vector2(0.,4.6),fallback]:
		if not l.valid(p,.51) or l.nav.plan(start,p).is_empty():continue
		if p.distance_to(bread)>=2.5 and p.distance_to(milk)>=2.5:return p
	return fallback

static func actor(l,prop:Node3D,at:Vector2):
	for offset:Vector2 in [Vector2(0.,-1.38),Vector2(-1.3,.35),Vector2(1.3,.35),Vector2(0.,1.35)]:
		if not l.valid(at+offset,.38):continue
		var person:=Figure.new()
		person.preview=l.g.quality>=2
		prop.add_child(person)
		person.make("Анунах")
		person.position=Vector3(offset.x,0.,offset.y)
		person.rotation.y=atan2(-offset.x,-offset.y)
		return

static func use(l,key:String)->bool:
	var index:=STALLS.find(key)
	if index<0:return false
	var s=l.g.saga
	if not working(s) or not l.near(key):return true
	var mark:=1<<index
	if phase(s)&mark:
		l.g.note("Заказ уже в корзине.",3.)
		return true
	s.witness.progress[KEY]=phase(s)|mark
	l.g.save_game()
	install(l)
	l.g.note(["Хлебник снял буханку с решётки.","Сырница отдала молоко в запечатанной фляге."][index],3.)
	return true

static func act(w,s,cmd:String):
	w.notice=""
	if w.key(s)==KEY:
		if cmd!="wrap":return
		if phase(s)!=3:
			w.notice="Сначала забери хлеб и молоко у двух прилавков."
			s.g.hud.queue_redraw()
			return
		w.Night.close(w,s,side(s))
		return
	var n:int=int(w.progress.get(JUG,0))&1
	match cmd:
		"turn":n^=1
		"handle":
			if n&1:
				w.Night.close(w,s,0)
				return
			w.notice="Поверни кувшин ручкой к свету."
		"crest":w.notice="Это клеймо мастера. Имя написано рукой ребёнка."
		_:return
	w.progress[JUG]=n
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	if w.key(s)==JUG:
		var back:bool=(int(w.progress.get(JUG,0))&1)!=0
		s.reader._fit(h,JUG_TITLE,m.x,m.y+40,584,h.HIGHLIGHT,h.TITLE,29)
		s.reader._paragraph(h,JUG_HINT,p+Vector2(43,69),574,90)
		h.draw_circle(m+Vector2(0,206),45.,Color("825644"))
		h.draw_arc(m+Vector2(38,202),20.,-PI/2.,PI/2.,16,Color("997561"),6.,true)
		h.words("ДАНА" if back else "Три листа",m+Vector2(0,204),21,h.IVORY)
		w.button(h,m,"turn","Повернуть кувшин",0,278,316)
		w.button(h,m,"crest",MARKS[0],-149,369,269)
		w.button(h,m,"handle",MARKS[1],149,369,269)
	else:
		s.reader._fit(h,MAIN_TITLE,m.x,m.y+40,584,h.HIGHLIGHT,h.TITLE,31)
		s.reader._paragraph(h,hint(s),p+Vector2(43,70),572,94)
		h.words("Основа · "+["войлок из Арха","рама дозора"][side(s)],m+Vector2(0,204),24,h.IVORY)
		h.words("Хлеб · "+("в корзине" if phase(s)&1 else "у печи"),m+Vector2(0,253),23,h.IVORY)
		h.words("Молоко · "+("во фляге" if phase(s)&2 else "у сырницы"),m+Vector2(0,291),23,h.IVORY)
		w.button(h,m,"wrap","Закрепить свёрток",0,379,320,phase(s)==3)
	s.reader._fit(h,w.notice,m.x,m.y+446,580,h.GOLD,h.BODY,19)

class Art extends "res://craft24/geometry.gd":
	func vessel(at:Vector3):
		stone(at,Vector3(.163,.197,.169),Color("9a654d"),STONE,12,.018)
		rod(at+Vector3.UP*.12,at+Vector3.UP*.25,.088,BRASS,STONE,12)
		rod(at+Vector3(.12,.13,0.),at+Vector3(.22,.05,0.),.027,BRASS,STONE,8)
		rod(at+Vector3(.22,.05,0.),at+Vector3(.14,-.053,0.),.027,BRASS,STONE,8)
	func board():
		for x:float in [-.53,.53]:box(x,.41,0.,.12,.81,.63,BEAM,WOOD)
		box(0.,.84,0.,1.42,.14,.94,OAK,WOOD)
	func stall(kind:int,served:bool)->Mesh:
		rng.seed=792+kind
		board()
		if kind==0:
			for x:float in [-.41,-.12,.21]:
				stone(Vector3(x,.98,.04),Vector3(.18,.091,.25),Color("ba8952"),STONE,10,.048)
			box(.5,.984,.17,.14,.094,.31,Color("ab6659") if served else OAK,CLOTH)
		else:
			vessel(Vector3(-.34,1.10,-.12))
			vessel(Vector3(.18,1.10,.03))
			box(.32,.94,.29,.32,.047,.22,Color("ab6659") if served else OAK,CLOTH)
		return finish()
	func exhibit(jug:bool,result:int,v:int)->Mesh:
		rng.seed=795
		board()
		if jug:
			vessel(Vector3(.14,1.10,0.))
			if result>=0:box(-.39,.924,.04,.42,.025,.54,Color("967362") if result else IVORY,CLOTH)
		else:
			if v==0:
				box(-.05,.975,0.,.89,.13,.66,Color("516450"),CLOTH)
				for x:float in [-.49,.39]:
					rod(Vector3(x,.955,-.26),Vector3(x,1.014,.26),.044,Color("738277"),CLOTH,8)
			else:
				for z:float in [-.29,.29]:box(-.05,.986,z,.97,.18,.116,BEAM,WOOD)
				box(-.51,.985,0.,.12,.16,.66,OAK,WOOD)
				box(.41,.985,0.,.12,.16,.66,OAK,WOOD)
			if result>=0:
				box(.04,1.115,.03,.51,.22,.41,Color("a08060"),CLOTH)
				rod(Vector3(-.14,1.24,-.24),Vector3(-.14,1.24,.26),.032,BRASS,CLOTH,8)
		return finish()
