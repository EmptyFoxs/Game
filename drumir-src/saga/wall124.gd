extends RefCounted

const ID:=124
const REGION:=18
const LOG:=496
const LENS:=497
const FIT:=249
const POSTS:=["wall124_banner","wall124_incursion"]
const LABELS:=["Связной у знамени","Мастер у баллисты"]
const GUIDE:=["Передай знак связному у знамени. Гончие нашли дорогу для носилок.","Подойди к мастеру у баллисты. Дозор принёс отметку о направлении маяка."]
const AFTER:=[
	"Связной передал знак с парапета. Раненые ушли дальше стен и оставили список у Бэрримора.",
	"Мастер проверил направление маяка. Баллиста ударила по пустой дороге, и разведчики сменили вход."
]

static func live(s)->bool:
	return s.active and s.current()==ID and not s.tracing and not s.oath and not s.scout and not s.receipt

static func place(b):
	var s=b.g.saga
	var l=b.g.locals
	if not b.defending or b.region!=REGION or not live(s):return
	var positions:Array[Vector2]=[]
	for i in POSTS.size():
		var point:Vector2=b.fort.flag+Vector2(-4. if i==0 else 4.2,1.8)
		if not l.valid(point,.61) or l.nav.plan(l.data.start,point).is_empty():
			point=s.witness.Palms80.place(l,b.fort.flag,i*2+1,positions)
		positions.append(point)
		var node:=MeshInstance3D.new()
		node.name=POSTS[i]
		node.mesh=Art.new().signal_post(i,false)
		node.material_override=b.fort.material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.position=Vector3(point.x,0.,point.y)
		l.root.add_child(node)
		l.sites[POSTS[i]]={"key":POSTS[i],"pos":point,"node":node,"title":LABELS[i]}

static func usable(b,key:String)->bool:
	return b.defending and b.region==REGION and live(b.g.saga) and b.g.locals.sites.has(key) and not b.g.saga.witness.progress.has(LOG)

static func work(b,key:String):
	if not usable(b,key) or not b.g.locals.near(key):return
	var side:=POSTS.find(key)
	if side<0:return
	var s=b.g.saga
	s.witness.progress[LOG]=1+side
	b.g.locals.sites[key].node.mesh=Art.new().signal_post(side,true)
	if side==0:b._ally(b.hero_pos()+Vector2(-1.02,-.84))
	else:
		b.fire_wait=0.
		b.g.ring(b.fort.engine,1.14,Color("d5a26d"),.57)
	b.g.trail.speech.say(b.g.trail,AFTER[side],"Оркус")
	b.g.note(AFTER[side],5.)

static func finish(b,victory:bool):
	var s=b.g.saga
	if not live(s) or b.region!=REGION or not b.defending:return
	if victory and s.witness.progress.has(LOG):s.witness.history[LOG]=[REGION,"city",s.witness.progress[LOG]-1]
	s.witness.progress.erase(LOG)

class Art extends "res://craft24/geometry.gd":
	func reflector(mode:int)->Mesh:
		rng.seed=1241
		ashlar(Vector3(0.,.17,0.),Vector3(.61,.19,.49),.046,STONE_GREY,STONE)
		for x:float in [-.42,.42]:box(x,.64,0.,.11,.89,.17,IRON,METAL)
		var side:=.24 if mode==1 else -.24 if mode==0 else 0.
		stone(Vector3(side,.74,.055),Vector3(.33,.31,.081),Color("719d97"),STONE,13)
		rod(Vector3(-.44,.77,0.),Vector3(.43,.77,.13),.049,BRASS,METAL,8)
		return finish()

	func signal_post(side:int,ready:bool)->Mesh:
		rng.seed=1240+side
		ashlar(Vector3(0.,.13,0.),Vector3(.56,.19,.42),.042,STONE_GREY,STONE)
		if side==0:
			rod(Vector3(-.24,.16,0.),Vector3(-.24,1.63,0.),.061,OAK,WOOD,8)
			box(.07,1.34,.02,.65,.392,.031,Color("7e4035") if not ready else Color("52727c"),CLOTH)
		else:
			box(0.,.37,0.,.71,.43,.52,OAK,WOOD)
			rod(Vector3(-.29,.65,-.05),Vector3(.34,1.11,-.05),.065,IRON,METAL,10)
			band(.23,-.05,1.10,.14,.076,Color("759da0") if ready else BRASS,METAL,12)
		return finish()

const LENS_AFTER:=[
	"Стёкла повернули к дороге. Разведчики видят носилки у левого пролома и выводят их без шума.",
	"Стёкла смотрят на светлых. Пустой обоз уводит противника от стены."
]

static func lens(f,s,a:Array,cmd:String):
	f.notice=""
	match cmd:
		"look_lens":a[1]=1
		"road","camp":
			if a[1]==0:f.notice="Осмотри отражатель, прежде чем поворачивать оправу."
			else:
				var mode:=int(cmd=="camp")
				s.witness.history[LENS]=[REGION,"dungeon",mode]
				f.finish(s,s.g.locals,a)
				s.g.trail.speech.say(s.g.trail,LENS_AFTER[mode],"Оркус")
				return
		_:return
	f.work[FIT]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw_lens(f,h,s,o:Vector2,a:Array):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Глаз маяка",m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Под парапетом осталась линза маяка. Поверни отражение к дороге для носилок или отведи свет к пустому обозу.",o+Vector2(43,75),575,96)
	r._paragraph(h,"Грани дают два чётких направления. Линза держится на старом шарнире." if a[1]>0 else "Проверь след на оправе.",o+Vector2(43,177),575,81)
	f.btn(h,m,0,1,"look_lens","Осмотреть оправу",288)
	f.btn(h,m,0,2,"road","Повернуть к дороге",372)
	f.btn(h,m,1,2,"camp","Направить на обоз",372)
	r._fit(h,f.notice,m.x,m.y+432,582,h.GOLD,h.BODY,18)

static func tabs(b,h):
	for i in POSTS.size():
		if not usable(b,POSTS[i]):continue
		var at:=Vector2(h.size.x*.5+240.*(i-.5),204.)
		h.button("siege_"+POSTS[i],LABELS[i],at,219,b.g.locals.near(POSTS[i]),54)
