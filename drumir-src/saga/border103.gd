extends RefCounted

const ID:=103
const REGION:=18
const KEY:=412
const SITES:=["border103_wash","border103_post"]
const TITLES:=["Смытый уголь у водостока","Зарубка за столбом"]
const CLUES:=[
	"Вода смыла верхнюю полосу. Под навесом остался угольный след до самой ступени.",
	"Зарубку закрывал караульный щит. Если соединить её со следом у стока, получится проход между дозорами."
]
const REPORT:=[
	"Проводники натянули белую ленту. Носилки идут вдоль рубежа по одной паре.",
	"В штабе прикололи карту к столбу. Дозор знает, где не пропустить резерв Верена."
]

static func live(s)->bool:
	return s.current()==ID and s.active and s.tracing and not s.ready() and not s.receipt

static func known(s)->int:return s.witness.progress.get(KEY,0)&3

static func hint(s)->String:
	return "Вернись к карте Андрея, соедини обе точки." if known(s)==3 else "Проверь уголь у водостока и зарубку за столбом."

static func install(l):
	if l.kind!="city" or l.region!=REGION:return
	var s=l.g.saga
	var working:=live(s)
	var route:int=s.traces.get(ID,s.decision if s.current()==ID else -1)
	var used:Array[Vector2]=[]
	for i in SITES.size():
		var key:String=SITES[i]
		var state:=int(bool(known(s)&(1<<i))) if working else (2 if route==i else -1)
		var at:=Vector2.INF
		if l.sites.has(key):
			at=l.sites[key].pos
			if state==l.sites[key].state:
				used.append(at)
				continue
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		if state<0:continue
		if not at.is_finite():
			at=s.witness.Palms80.place(l,l.sites.landmark.pos,2*i,used,SITES)
		used.append(at)
		var n:=MeshInstance3D.new()
		n.name=key
		n.mesh=Art.new().station(i,state)
		n.material_override=l.streets._material._material
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.position=Vector3(at.x,0.,at.y)
		l.root.add_child(n)
		var title:String=["Белая лента проводников","Карта у дозорного столба"][i] if state==2 else TITLES[i]
		l.sites[key]={"key":key,"title":title,"node":n,"pos":at,"state":state}

static func use(l,key:String)->bool:
	var i:=SITES.find(key)
	if i<0:return false
	var s=l.g.saga
	if l.sites[key].state==2:l.g.note(REPORT[i],6.)
	elif live(s):
		s.witness.progress[KEY]=known(s)|(1<<i)
		l.g.note(CLUES[i],6.)
		l.g.save_game()
		install(l)
	return true

static func act(p,s,cmd:String):
	if cmd!="border":return
	if known(s)!=3:
		p.problem="Для границы нужны обе отметки."
	else:
		p.problem=""
		s.signal_event("landmark",REGION,"")
		p.decorate(s.g.locals)
		s.g.trail.speech.say(s.g.trail,"Учти обе отметки. По этой полосе можно двигаться под стеной.","Андрей")
	s.g.hud.queue_redraw()

static func draw(p,h,s,o:Vector2):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Стёртый рубеж",m.x,m.y+40,576,h.GOLD,h.TITLE,29)
	r._paragraph(h,hint(s),o+Vector2(43,78),571,86)
	for i in SITES.size():
		r._paragraph(h,CLUES[i] if known(s)&(1<<i) else TITLES[i]+" · ещё не осмотрено",o+Vector2(43,174+78*i),570,71)
	p.button(h,m,"border","Соединить отметки",0,375,444,known(s)==3)
	r._fit(h,p.problem,m.x,m.y+442,575,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func station(i:int,state:int)->Mesh:
		rng.seed=1030+i
		if i==0:
			for j in 4:
				var z:=-.54+j*.36
				ashlar(Vector3(0.,.070,z),Vector3(.83,.155,.34),.038,Color("79776a"),STONE)
				box(.09*cos(j*1.7),.157,z,.09,.018,.30,Color("433b32") if state>0 else Color("686253"),STONE)
			if state==2:
				for x:float in [-.59,.59]:
					rod(Vector3(x,.04,-.15),Vector3(x,.87,-.15),.044,OAK,WOOD,9)
				box(0.,.74,-.15,1.13,.143,.026,IVORY,CLOTH)
		else:
			ashlar(Vector3(0.,.12,0.),Vector3(.73,.21,.63),.063,STONE_GREY,STONE)
			box(0.,.59,0.,.255,.98,.267,BEAM,WOOD)
			box(.01,.635,.143,.18,.026,.039,IVORY if state>0 else SOOT,WOOD)
			if state==2:
				box(.02,.856,.169,.76,.53,.078,Color("c0a271"),CLOTH)
				rod(Vector3(-.20,.67,.217),Vector3(.24,.979,.217),.018,Color("6b4540"),CLOTH,6)
		return finish()
