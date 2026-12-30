extends RefCounted

const ID:=132
const REGION:=13
const RECORD:=528
const COAL:=529
const STANDS:=["hearth132_glow","hearth132_guard"]
const MARKS:=["Уголёк у надписи","Ожидающий голем"]
const TITLE:="Поклон Очагу"
const CLUES:=[
	"Рамка просела к старой трещине. По ней можно провести людей по одному, если голем держит опору.",
	"Орк отступает от углей. Если пройти мимо Очага, голем услышит шаги и опустит платформу."
]
const AFTER:=[
	"Голем держал опору. Отряд вышел по узкой трещине и услышал голос Василька.",
	"Уголь закрыли жаростойкой плитой. Голем опустил платформу, и Василька увели вместе со всеми."
]

const ASH:=[
	"Уголёк лег на плиту с именами. Караул оставил место для тех, чьих имён ещё не знает.",
	"Голем наклонился к жару. На нагрудной плите отразился знак нижнего хода."
]
const VIEWS:=[
	"В углублении на плите держится уголёк. Под ним различимы три имени защитников.",
	"У голема на груди медный паз. Он указывает на нижний ход под площадью."
]

static func trace(s)->bool:
	return s.active and s.current()==ID and s.tracing and not s.ready() and not s.receipt

static func known(s)->int:
	return s.witness.progress.get(COAL,0)&3

static func place(l):
	if not l.active or l.kind!="city" or l.region!=REGION:return
	var s=l.g.saga
	var result:int=s.witness.history.get(COAL,[REGION,"city",-1])[2]
	var active:=trace(s)
	var points:Array[Vector2]=[]
	for i in STANDS.size():
		var key:=String(STANDS[i])
		var mark:=-1 if not active and result!=i else (2 if not active else int(bool(known(s)&(1<<i))))
		var at:=Vector2.INF
		if l.sites.has(key):
			at=l.sites[key].pos
			if l.sites[key].mark==mark:
				points.append(at)
				continue
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		if mark<0:continue
		if not at.is_finite():at=s.witness.Palms80.place(l,l.sites.landmark.pos,2*i,points,STANDS)
		points.append(at)
		var node:=MeshInstance3D.new()
		node.name=key
		node.mesh=Art.new().coal(i,mark)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.position=Vector3(at.x,0.,at.y)
		l.root.add_child(node)
		l.sites[key]={"key":key,"pos":at,"node":node,"title":MARKS[i],"mark":mark}

static func observe(l,key:String):
	if not l.near(key):return
	var s=l.g.saga
	var index:=STANDS.find(key)
	if index<0:return
	if l.sites[key].mark==2:l.g.note(ASH[index],5.)
	elif trace(s):
		s.witness.progress[COAL]=known(s)|(1<<index)
		l.g.note(VIEWS[index],5.)
		l.g.save_game()
		place(l)

static func choose(p,s,cmd:String):
	if cmd not in ["keep132","hail132"]:return
	if known(s)!=3:p.problem="Осмотри уголёк и голема у площади."
	else:
		var mode:=int(cmd=="hail132")
		s.witness.history[COAL]=[REGION,"city",mode]
		s.witness.progress.erase(COAL)
		s.signal_event("landmark",REGION,"")
		p.decorate(s.g.locals)
		s.g.trail.speech.say(s.g.trail,ASH[mode],"Лаит")
	s.g.hud.queue_redraw()

static func draw_coal(p,h,s,o:Vector2):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Чёрный уголёк",m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"На площади ждут големы. Рассмотри живой уголёк и нагрудную плиту. Реши, где оставить тепло.",o+Vector2(43,72),575,93)
	for i in 2:
		r._paragraph(h,VIEWS[i] if known(s)&(1<<i) else MARKS[i]+" ещё не осмотрен.",o+Vector2(43,167+69*i),575,66)
	p.button(h,m,"keep132","Оставить на плите",-145,387,272,known(s)==3)
	p.button(h,m,"hail132","Подозвать голема",145,387,272,known(s)==3)
	r._fit(h,p.problem,m.x,m.y+444,575,h.GOLD,h.BODY,18)

static func work(w,s,cmd:String):
	var state:int=w.progress.get(RECORD,0)&3
	w.notice=""
	match cmd:
		"crack132":state|=1
		"coals132":state|=2
		"file132","cover132":
			if state!=3:w.notice="Проверь трещину и место у платформы."
			else:
				var side:=int(cmd=="cover132")
				w.Night.close(w,s,side)
				s.g.trail.speech.say(s.g.trail,AFTER[side],"Лаит")
				return
		_:return
	w.progress[RECORD]=state
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,o:Vector2):
	var m:=o+Vector2(329,0)
	var r=s.reader
	var bits:int=w.progress.get(RECORD,0)&3
	r._fit(h,TITLE,m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	var lead:String=s.echo(ID)
	if lead.is_empty():lead="Лаит слушает Очаг. Пока он говорит, отряд нужно провести к Васильку."
	r._paragraph(h,lead,o+Vector2(43,74),573,90)
	for j in 2:
		r._paragraph(h,CLUES[j] if bits&(1<<j) else ["Трещина ещё не осмотрена.","Платформа ещё не осмотрена."][j],o+Vector2(43,172+64*j),573,59)
	w.button(h,m,"crack132","Проверить трещину",-145,304,273,bool(bits&1))
	w.button(h,m,"coals132","Осмотреть платформу",145,304,273,bool(bits&2))
	w.button(h,m,"file132","Вывести по одному",-145,383,273)
	w.button(h,m,"cover132","Укрыть угли",145,383,273)
	r._fit(h,w.notice,m.x,m.y+444,575,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func coal(side:int,phase:int)->Mesh:
		rng.seed=1328+side
		ashlar(Vector3(0.,.15,0.),Vector3(.59,.23,.39),.045,STONE_GREY,STONE)
		if side:
			ashlar(Vector3(0.,.57,0.),Vector3(.39,.24,.20),.051,IRON,METAL)
			stone(Vector3(0.,.94,0.),Vector3(.22,.18,.20),STONE_GREY,STONE,12)
			for x:float in [-.47,.47]:rod(Vector3(x,.29,0.),Vector3(x*.71,.76,0.),.082,IRON,METAL,9)
		else:
			box(0.,.302,0.,.93,.087,.66,STONE_GREY,STONE)
			for i in 5:box(-.31+i*.148,.355,-.06,.074,.018,.023,BRASS,STONE)
		var stage_colour:=Color("ce7b4d") if phase==2 else Color("906147")
		stone(Vector3(0.,.578 if side else .38,.12),Vector3(.101,.055,.093),stage_colour,STONE,9)
		return finish()

	func firepit(answer:int)->Mesh:
		rng.seed=1320
		for i in 11:
			var angle:=i*TAU/11
			stone(Vector3(.55*cos(angle),.24,.41*sin(angle)),Vector3(.15,.22,.14),STONE_GREY,STONE,10)
		for i in 7:
			var x:=-.36+i*.12
			rod(Vector3(x,.12,-.24),Vector3(x+.09,.20,.28),.056,SOOT,WOOD,9)
			stone(Vector3(x,.257,.053*cos(i)),Vector3(.061,.044,.048),Color("bd704b"),STONE,8)
		if answer==0:rod(Vector3(.18,.12,.39),Vector3(.29,.79,.42),.071,BEAM,WOOD,9)
		if answer==1:ashlar(Vector3(0.,.41,0.),Vector3(.46,.06,.31),.041,STONE_GREY,STONE)
		return finish()
