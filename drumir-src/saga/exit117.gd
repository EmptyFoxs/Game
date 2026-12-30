extends RefCounted

const ID:=117
const REGION:=15
const FIT:=235
const LATCH:=469
const APPROACH:=[Vector2(9.,-28.),Vector2(-24.,18.)]
const TITLES:=["Северные носилки","Западный дозор"]
const REPORT:=[
	"Младкор увёл охрану с северной дороги. Носилки дошли до створки.",
	"Младкор снял западный заслон. Часовые успели занять проход."
]
const DRAWING:=[
	"Северный выход держит стойка под створкой. Подними её до белой метки.",
	"У западного выхода под стойкой поперечный люфт. Сначала стяни проушины."
]
const AFTER:=[
	"Створка подперта. Носильщики проходят к раме, не задевая края.",
	"Проушины стянуты. Младкор может оставить дозор у западной двери."
]

static func live(s)->bool:return s.active and s.current()==ID and not s.tracing and not s.oath and not s.scout and not s.receipt and not s.ready()

static func side(s)->int:
	return clampi(s.answers[116],0,1) if s.answers.size()>116 else 0

static func anchor(w,choice:int)->Vector2:
	var origin:Vector2=w.center(REGION)
	var offset:Vector2=APPROACH[choice]
	for turn in 9:
		var a:=offset.rotated(ceili(turn*.5)*.19*(1 if turn%2 else -1))
		var at:=origin+a
		if w.region(at)==REGION and w.data.land(at) and w.valid(at,.65) and at.distance_to(w.packs.lair(REGION))>14.:return at
	return origin+Vector2(-18. if choice else 16.,12.)

static func deploy(s):
	var w=s.g.wild
	var at:=anchor(w,side(s))
	if w.pos().distance_squared_to(at)>900.:return
	var party:=["scout","guard"] if side(s)==0 else ["guard","archer"]
	w.packs.ambush(at,party.slice(0,s.needed()-s.count))

static func credit(s,group:String):
	if not live(s) or not s.g.wild.active:return
	var w=s.g.wild
	if group==w.packs._quest_key(anchor(w,side(s))):s.signal_event("kill",REGION,TITLES[side(s)])

static func work(f,s,a:Array,cmd:String):
	f.notice=""
	match cmd:
		"lean":a[1]=1
		"shore","chain":
			if a[1]>0:a[1]=2+int(cmd=="chain")
			else:f.notice="Проверь створку, прежде чем снимать нагрузку."
		"open":
			if a[1]==2+side(s):
				s.witness.history[LATCH]=[REGION,"dungeon",side(s)]
				f.finish(s,s.g.locals,a)
				s.g.trail.speech.say(s.g.trail,AFTER[side(s)],"Алексей")
				return
			f.notice="Створка заедает. Сверь направление нагрузки."
		_:return
	f.work[FIT]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(f,h,s,o:Vector2,a:Array):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Задняя дверь",m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"За дверью видна рама Тавора. Осмотри опору выбранного выхода. Работать можно за створкой, вне боя.",o+Vector2(43,75),575,96)
	r._paragraph(h,DRAWING[side(s)] if a[1]>0 else "Створка пока не осмотрена.",o+Vector2(43,177),575,81)
	f.btn(h,m,0,3,"lean","Проверить створку",291)
	f.btn(h,m,1,3,"shore","Подпереть стойку",291)
	f.btn(h,m,2,3,"chain","Стянуть проушины",291)
	f.btn(h,m,0,1,"open","Открыть выход",372)
	r._fit(h,f.notice,m.x,m.y+432,582,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func door(mode:int)->Mesh:
		rng.seed=1170
		ashlar(Vector3(0.,.13,0.),Vector3(.72,.17,.38),.042,STONE_GREY,STONE)
		for i in 5:box(-.41+.205*i,.83,0.,.184,1.31,.123,OAK,WOOD)
		for y:float in [.45,1.23]:box(0.,y,.076,1.06,.071,.043,IRON,METAL)
		if mode==0:rod(Vector3(.57,.10,.26),Vector3(.47,1.29,.11),.067,BEAM,WOOD,8)
		if mode==1:
			for i in 5:band(-.29+i*.145,.16,.84+(i%2)*.05,.073,.066,IRON,METAL,8)
		return finish()
