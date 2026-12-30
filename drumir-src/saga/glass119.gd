extends RefCounted

const ID:=119
const REGION:=30
const RECORD:=476
const SITES:=["glass119_wall","glass119_passage","glass119_guard"]
const TITLES:=["Разбитая перегородка","Проход для носилок","Переговорное окно"]
const AFTER:=[
	"Мать Лаита унесли по проходу. Свиток лежит на пустых носилках. Лекари спешат в Первохрам.",
	"Страж услышал пароль и сам открыл проход. Проводник несёт свиток в Первохрам вместе с донесением."
]
const HINTS:=[
	"Северный отражатель дразнит Тавора. Пока он смотрит на створку, к матери можно провести носилки.",
	"Западный дозор слышен в стене. Страж у окна знает ответ на пароль Асмодея."
]

static func live(s)->bool:
	return s.active and s.current()==ID and not s.tracing and not s.oath and not s.scout and not s.receipt

static func place(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==REGION and l.level==0 and not l.vault and not l.annex

static func report(s)->int:
	return s.witness.history.get(RECORD,[REGION,"dungeon",-1])[2]

static func install(l):
	if not place(l):return
	var s=l.g.saga
	var answer:=report(s)
	if answer<0 and (not live(s) or s.ready()):return
	var points:Array[Vector2]=[]
	for key in SITES:
		if not l.sites.has(key):continue
		var old:Dictionary=l.sites[key]
		if old.answer==answer:return
		points.append(old.pos)
		old.node.queue_free()
		l.sites.erase(key)
	if points.size()!=3:points=s.witness.Ring118.positions(l)
	if points.size()!=3:return
	for i in 3:
		var item:=MeshInstance3D.new()
		item.name=SITES[i]
		item.mesh=Art.new().prop(i,answer)
		item.material_override=l.hollows._material
		item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		item.position=Vector3(points[i].x,0.,points[i].y)
		l.root.add_child(item)
		l.sites[SITES[i]]={"key":SITES[i],"node":item,"pos":points[i],"title":TITLES[i],"answer":answer}

static func route(l)->String:
	if not place(l) or not live(l.g.saga) or not l.sites.has(SITES[0]):return ""
	var s=l.g.saga
	if not s.witness.progress.has(RECORD):return SITES[0]
	var side:int=s.witness.history.get(s.witness.Ring118.RECORD,[REGION,"dungeon",0])[2]
	return SITES[1+side]

static func use(l,key:String):
	if not place(l) or not l.near(key):return
	var s=l.g.saga
	var done:=report(s)
	if done>=0:
		l.g.note(AFTER[done],5.)
		return
	if not live(s) or s.ready():return
	if key==SITES[0]:
		s.witness.progress[RECORD]=1
		var prior:int=s.witness.history.get(s.witness.Ring118.RECORD,[REGION,"dungeon",-1])[2]
		l.g.note(HINTS[prior] if prior>=0 else "За стеклом ждут носилки. У окна страж колеблется. Обоими путями можно вывести пленницу.",6.)
		l.g.save_game()
		return
	if not s.witness.progress.has(RECORD):
		l.g.note("Осмотри стекло. Нужно узнать, где ждёт пленница.",5.)
		return
	var side:=int(key==SITES[2])
	s.witness.history[RECORD]=[REGION,"dungeon",side]
	s.witness.progress.erase(RECORD)
	s.signal_event("dungeon",REGION,"0")
	l.g.trail.speech.say(l.g.trail,AFTER[side],"Лаит")
	l.g.note(AFTER[side],5.)
	install(l)
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func prop(form:int,result:int)->Mesh:
		rng.seed=1190+form
		ashlar(Vector3(0.,.12,0.),Vector3(.70,.16,.49),.049,STONE_GREY,STONE)
		if form==0:
			for sign_x:float in [-1.,1.]:
				box(sign_x*.64,.70,0.,.14,1.14,.23,IRON,METAL)
			for i in 5:
				var x:=-.50+i*.25
				var tint:=Color("629295").lightened(.05*(i%3))
				stone(Vector3(x,.43+.11*(i%2),0.),Vector3(.18,.39+.04*i,.068),tint,STONE,6)
		elif form==1:
			for z:float in [-.21,.21]:
				box(0.,.43,z,1.38,.055,.056,BEAM,WOOD)
				for x:float in [-.46,.46]:box(x,.29,z,.08,.38,.08,OAK,WOOD)
			box(0.,.43,0.,1.02,.055,.40,Color("754841"),CLOTH)
			if result==0:band(.13,.49,0.,.13,.15,IVORY,WOOD,8)
		else:
			for x:float in [-.39,.39]:box(x,.68,0.,.12,1.11,.14,IRON,METAL)
			box(0.,.56,.06,.82,.093,.39,OAK,WOOD)
			box(0.,1.19,.0,.94,.13,.14,IRON,METAL)
			if result==1:stone(Vector3(0.,.66,.12),Vector3(.14,.16,.12),BRASS,METAL,10)
		return finish()
