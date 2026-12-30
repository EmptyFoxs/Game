extends RefCounted

const ID:=120
const REGION:=18
const BELL:=480
const LITTER:=481
const TITLES:=["Часы хранителя","Лишняя носилка"]
const BRIEF:=[
	"Бэрримор ждёт у скамьи. Посмотри на часы и проверь бирку первой повозки, прежде чем открывать двери.",
	"На носилках нет полотна. Осмотри плащ хранителя и проверь, чей знак пришит к подголовнику."
]
const CLUES:=[
	["На циферблате засечка перед сменой караула. Ещё успеет пройти одна повозка.","На бирке лекарей чернила расплылись от дождя. Связные предъявляют сразу три приказа."],
	["Плащ плотный, но чистого полотна под ним хватит только на одного раненого.","Знак Тавора пришит с изнанки. Снаружи носилки выглядят как обычная постель."]
]
const LINES:=[
	"Лекарям открыли двери. Скамью освободили для носилок, а книгу приказов унесли к Бэрримору.",
	"Связных пропустили во двор. Поддельный приказ сложили вчетверо и оставили у часов."
]
const HOME:=[
	"Плащ расстелили чистой стороной вверх. На этой постели ждёт лекаря раненый.",
	"Плащ лёг поверх носилок. Чужие увидят холст и не узнают, кого вынесли из Инферно."
]

static func adjust(w,s,cmd:String):
	var id:int=w.key(s)
	var state:int=w.progress.get(id,0)&3
	w.notice=""
	match cmd:
		"gear":state|=1
		"tag":state|=2
		"allow","bed","cover":
			if state!=3:w.notice="Сначала осмотри и предмет, и бирку."
			elif cmd=="allow" and id==BELL:
				s.signal_event("room",REGION,"temple")
				w.install(s.g.locals)
				s.g.hud.queue_redraw()
				return
			elif id==LITTER and cmd in ["bed","cover"]:
				var side:=int(cmd=="cover")
				w.Night.close(w,s,side)
				s.g.trail.speech.say(s.g.trail,HOME[side],"Бэрримор")
				return
			else:return
		_:return
	w.progress[id]=state
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,o:Vector2):
	var m:=o+Vector2(329,0)
	var r=s.reader
	var id:int=w.key(s)
	var part:=int(id==LITTER)
	var mask:int=w.progress.get(id,0)&3
	r._fit(h,TITLES[part],m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,BRIEF[part],o+Vector2(43,74),572,91)
	for j in 2:
		r._paragraph(h,CLUES[part][j] if mask&(1<<j) else ["Предмет ещё не осмотрен.","Бирка ещё не прочитана."][j],o+Vector2(43,168+64*j),571,59)
	w.button(h,m,"gear","Развернуть плащ" if part else "Проверить часы",-145,300,268,bool(mask&1))
	w.button(h,m,"tag","Осмотреть подголовник" if part else "Проверить бирки",145,300,268,bool(mask&2))
	if part:
		w.button(h,m,"bed","Разложить постель",-145,378,273)
		w.button(h,m,"cover","Укрыть носилки",145,378,273)
	else:w.button(h,m,"allow","Позвать Бэрримора",0,378,420,mask==3)
	r._fit(h,w.notice,m.x,m.y+434,575,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func furnish(litter:bool,result:int)->Mesh:
		rng.seed=1200+int(litter)
		if litter:
			for z:float in [-.29,.29]:
				box(0.,.53,z,1.60,.075,.069,OAK,WOOD)
				for x:float in [-.54,.54]:box(x,.28,z,.096,.51,.092,BEAM,WOOD)
			for i in 10:
				box(-.53+i*.118,.556,0.,.13,.065,.58,Color("634d43") if result==1 else IVORY,CLOTH)
		else:
			ashlar(Vector3(0.,.19,0.),Vector3(.49,.25,.40),.048,STONE_GREY,STONE)
			box(0.,.64,0.,.85,.55,.22,OAK,WOOD)
			stone(Vector3(0.,.67,.14),Vector3(.24,.24,.04),BRASS,METAL,20)
			rod(Vector3(0.,.67,.275),Vector3(.105,.764,.275),.015,IRON,METAL,7)
			if result==0:box(.42,.43,.13,.26,.09,.30,IVORY,CLOTH)
			if result==1:box(-.39,.444,.16,.25,.055,.31,Color("74564b"),CLOTH)
		return finish()
