extends RefCounted

const ID:=109
const REGION:=30
const CASTLE:=436
const FORGE:=437
const TITLE:=["Нагрудник и браслеты","Два из пяти"]
const SITES:=["mirror109_breast","mirror109_bracelets"]
const PARTS:=["Нагрудник у стола","Браслеты у стойки"]
const FINDINGS:=[
	"Внутри нагрудника защемлён шнур из темницы. Владелец ещё там.",
	"На браслетах стоит печать Асмодея. По ней караул пропускает людей через боковую дверь."
]
const AFTER:=[
	"Лекари оставили у двери список выведенных пленников. Клоп ждёт слово, которое они назвали.",
	"У стойки остался оттиск Асмодея. Звезда Оркуса повела людей через боковую дверь."
]
const FORGED:=[
	"Кожаная прокладка разомкнула связь. На стойке хранится безопасный образец для лекарей.",
	"На оправе сохранены обе отметки. По ним кузнец отличает отзвук комплекта от обычного удара."
]

static func live(s)->bool:return s.current()==ID and s.active and not s.tracing and not s.oath and not s.scout and not s.receipt and not s.ready()

static func found(s)->int:return s.witness.progress.get(CASTLE,0)&3

static func castle_result(s)->int:
	return s.answers[ID] if s.answers.size()>ID and s.answers[ID] in [0,1] else -1

static func place(l):
	if l.kind!="castle" or l.region!=REGION:return
	var s=l.g.saga
	var result:=castle_result(s)
	var positions:Array[Vector2]=[]
	for i in SITES.size():
		var key:String=SITES[i]
		var state:=int(bool(found(s)&(1<<i))) if live(s) else (2 if result==i else -1)
		var at:=Vector2.INF
		if l.sites.has(key):
			var old:Dictionary=l.sites[key]
			if state==old.state:
				positions.append(old.pos)
				continue
			at=old.pos
			old.node.free()
			l.sites.erase(key)
		if state<0:continue
		if not at.is_finite():at=s.witness.Palms80.place(l,l.data.start,2*i+1,positions,SITES)
		positions.append(at)
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(at.x,0.,at.y)
		node.mesh=Art.new().stand(i,state)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		l.sites[key]={"key":key,"title":PARTS[i],"pos":at,"node":node,"state":state}

static func look(l,key:String)->bool:
	var i:=SITES.find(key)
	if i<0:return false
	var s=l.g.saga
	if l.sites[key].state==2:l.g.note(AFTER[i],6.)
	elif live(s):
		s.witness.progress[CASTLE]=found(s)|(1<<i)
		l.g.note(FINDINGS[i],6.)
		l.g.trail.speech.say(l.g.trail,FINDINGS[i],"Лаит")
		place(l)
		l.g.save_game()
	return true

static func next(l)->String:
	for key in SITES:
		if l.sites.has(key) and l.sites[key].state==0:return key
	return "witness34"

static func act(w,s,cmd:String):
	w.notice=""
	if w.key(s)==CASTLE:
		if cmd!="exchange":return
		if found(s)!=3:w.notice="Осмотри обе вещи перед обменом."
		else:
			s.signal_event("room",REGION,"castle")
			w.install(s.g.locals)
	elif w.key(s)==FORGE:
		var state:int=w.progress.get(FORGE,0)&3
		match cmd:
			"plate":state=1
			"rings":
				if state&1:state|=2
				else:w.notice="Сначала дай одиночный удар по нагруднику."
			"pad","frame":
				if state!=3:w.notice="Сначала проверь, как откликаются браслеты."
				else:
					var choice:=int(cmd=="frame")
					w.Night.close(w,s,choice)
					s.g.trail.speech.say(s.g.trail,FORGED[choice],"Кузнец")
					return
			_:return
		w.progress[FORGE]=state
		s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var r=s.reader
	var forging:bool=w.key(s)==FORGE
	r._fit(h,TITLE[int(forging)],m.x,m.y+40,576,h.GOLD,h.TITLE,30)
	if forging:
		var state:int=w.progress.get(FORGE,0)&3
		var instruction:="Дай один удар по нагруднику. Проверь браслеты и сравни отклик с ударом."
		if state&1:instruction="Нагрудник дал один короткий удар. На полосе видна одна насечка."
		if state&2:instruction="Обе скобы отзываются позже. На полосе две насечки справа от первой."
		r._paragraph(h,instruction,p+Vector2(43,82),570,140)
		w.button(h,m,"plate","Ударить по нагруднику",-145,222,273,bool(state&1))
		w.button(h,m,"rings","Проверить браслеты",145,222,273,bool(state&2))
		w.button(h,m,"pad","Разомкнуть кожей",-145,340,273)
		w.button(h,m,"frame","Сохранить отзвук",145,340,273)
	else:
		var context:String=s.echo(ID)
		r._paragraph(h,context if not context.is_empty() else "Лаит ждёт у стола с добычей.",p+Vector2(43,76),572,97)
		for i in 2:
			r._paragraph(h,FINDINGS[i] if found(s)&(1<<i) else PARTS[i]+" · ещё не осмотрено",p+Vector2(43,182+i*63),571,60)
		w.button(h,m,"exchange","Позвать Асмодея",0,340,432,found(s)==3)
	r._fit(h,w.notice,m.x,m.y+426,575,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func fitting(i:int,x:float,height:float):
		if i==0:
			stone(Vector3(x,height,.03),Vector3(.31,.32,.11),Color("6e827f"),METAL,16,.025)
			for t in 3:
				var y:=height+.127-.115*t
				rod(Vector3(x-.24,y,.12),Vector3(x+.24,y,.12),.027,BRASS,METAL,8)
		else:
			for t in 2:
				var pos:=x-.13+.26*t
				rod(Vector3(pos,height-.14,.02),Vector3(pos,height+.11,.02),.079,IRON,METAL,12)
				for band in 2:
					var y:=height-.084+.14*band
					rod(Vector3(pos,y,.02),Vector3(pos,y+.028,.02),.085,BRASS,METAL,12)

	func stand(i:int,state:int)->Mesh:
		rng.seed=1091+i
		ashlar(Vector3(0.,.11,0.),Vector3(.57,.12,.35),.045,STONE_GREY,STONE)
		box(0.,.44,0.,.16,.60,.20,BEAM,WOOD)
		box(0.,.77,0.,.91,.11,.57,OAK,WOOD)
		fitting(i,0.,1.09)
		if state>0:
			box(.32,.833,.089,.145,.028,.216,IVORY,CLOTH)
			box(.32,.855,.09,.085,.012,.024,Color("706651"),CLOTH)
		return finish()

	func bench(result:int)->Mesh:
		rng.seed=1095
		for x:float in [-.61,.61]:box(x,.41,0.,.16,.83,.56,BEAM,WOOD)
		ashlar(Vector3(0.,.86,0.),Vector3(.76,.11,.35),.040,OAK,WOOD)
		fitting(0,-.35,1.19)
		fitting(1,.36,1.115)
		if result==0:box(.30,.984,.13,.49,.045,.31,Color("35694f"),CLOTH)
		if result==1:
			for x:float in [-.13,.08,.20]:box(x,.98,.29,.037,.016,.089,BRASS,METAL)
		return finish()
