extends RefCounted

const ID:=99
const REGION:=17
const KEY:=396
const BOLT:=397
const SITES:=["span99_beam","span99_eye"]
const POSITIONS:=[Vector2(9.4,13.8),Vector2(-12.1,12.5)]
const TITLES:=["Треснувшая балка у подъёма","Железное ушко у спуска"]
const CLUES:=[
	"На балке два уступа для стыков. Дурин велел снимать мерку с треснувшего конца.",
	"У шва на ушке выдавлен край. Целый участок даёт размер второго крепления."
]
const PROPS:=["Хомуты на стыке","Проушина с запасным тросом"]
const REPORT:=[
	"Дурин поднял на нижнюю галерею пару широких хомутов. На стыке больше нет щели.",
	"Гномы вывели запасной трос поверх старого шва. Он удержит рабочих, если раскачается настил."
]
const BOLT_TITLE:="Примерка третьего болта"
const BOLT_AFTER:=["Привязь верхолаза","Запасной трос пролёта"]

static func live(s)->bool:
	return s.current()==ID and s.active and not s.tracing and not s.receipt and not s.ready()

static func route_side(s)->int:
	return int(s.answers.size()>98 and s.answers[98]==1)

static func mask(s)->int:
	return s.witness.progress.get(KEY,0)&3

static func first(s)->int:
	if not mask(s)&(1<<route_side(s)):return route_side(s)
	return 1-route_side(s)

static func anchors(w,k:Vector2i,center:Vector2,spots:Array,objects:Array):
	if k!=w.data.CELLS[REGION]:return
	for i in SITES.size():
		spots.append(POSITIONS[i])
		objects.append({"key":SITES[i],"kind":"span99","title":TITLES[i],"pos":center+POSITIONS[i],"job":i})

static func visible(s,item:Dictionary)->bool:
	return live(s) or (s.witness.history.has(KEY) and s.witness.history[KEY][2]==item.job and not s.receipt)

static func create(w,item:Dictionary,holder:Node3D):
	var prop:=MeshInstance3D.new()
	prop.name="SpanJoint"
	prop.mesh=Art.new().joint(item.job,-1)
	prop.material_override=w.scenery._style(false)
	prop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(prop)

static func refresh(s,item:Dictionary):
	var stamp:=2 if s.witness.history.has(KEY) else int(bool(mask(s)&(1<<int(item.job))))
	if item.get("span_stage",-1)==stamp:return
	item.span_stage=stamp
	item.title=PROPS[item.job] if stamp==2 else TITLES[item.job]
	item.node.get_node("SpanJoint").mesh=Art.new().joint(item.job,stamp)

static func use(w,item:Dictionary):
	var s=w.g.saga
	var i:int=item.job
	if not live(s):
		if visible(s,item):w.g.note(REPORT[i],6.)
		return
	var bit:=1<<i
	if mask(s)&bit:
		w.g.note(CLUES[i],5.)
		return
	s.witness.progress[KEY]=mask(s)|bit
	w.g.note(CLUES[i],5.)
	w.g.trail.speech.say(w.g.trail,CLUES[i],"Дурин")
	if mask(s)==3:
		s.witness.history[KEY]=[REGION,"city",route_side(s)]
		for j in s.needed():s.signal_event("gather",REGION,item.key)
		s.open()
	s.g.save_game()

static func bolt_side(s)->int:
	return s.traces.get(98,route_side(s))

static func bolt(w,s,cmd:String):
	var stage:int=w.progress.get(BOLT,0)
	w.notice=""
	match cmd:
		"measure":
			stage=1
		"belt","line":
			var mode:=int(cmd=="line")
			if not stage:
				w.notice="Сверь метки на мерной скобе, прежде чем ставить ушко."
			elif mode==bolt_side(s):
				w.Night.close(w,s,mode)
				return
			else:
				w.notice="Крепление сдвигается в пазу. Проверь вторую выемку."
		_:return
	w.progress[BOLT]=stage
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var r=s.reader
	var seen:bool=w.progress.get(BOLT,0)>0
	r._fit(h,BOLT_TITLE,m.x,m.y+42,582,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Дурин держит мерную скобу у пролёта. Нужно выбрать, как закрепить новое ушко, чтобы верхолаз не сорвался с настила.",p+Vector2(42,74),574,110)
	var note:String=["Короткая метка подходит для личной привязи.","Глубокая метка оставлена под запасной трос."][bolt_side(s)]
	r._fit(h,note if seen else "Метка ещё под мерной скобой",m.x,m.y+210,574,h.IVORY,h.BODY,20)
	w.button(h,m,"measure","Приложить скобу",0,270,419,seen)
	w.button(h,m,"belt","Закрепить привязь",-145,355,273)
	w.button(h,m,"line","Запасной трос",145,355,273)
	r._fit(h,w.notice,m.x,m.y+435,584,h.GOLD,h.BODY,19)

class Art extends "res://craft24/geometry.gd":
	func joint(side:int,stage:int)->Mesh:
		rng.seed=996+side
		ashlar(Vector3(0.,.163,0.),Vector3(1.28,.32,.59),.057,STONE_GREY,STONE)
		ashlar(Vector3(-.05,.405,.025),Vector3(1.24,.29,.29),.045,OAK,WOOD)
		if side==0:
			box(-.08,.47,.05,.077,.16,.31,SOOT,WOOD)
			for x:float in [-.30,.35]:
				if stage==2:band(x,0,.453,.197,.09,IRON,METAL,12)
				else:rod(Vector3(x,.34,.19),Vector3(x+.028,.339,-.19),.033,IRON,METAL,8)
		else:
			for i in 10:
				var a:=i*TAU/10.
				var b:=(i+1)*TAU/10.
				rod(Vector3(.20*cos(a),.54+.20*sin(a),.14),Vector3(.20*cos(b),.54+.20*sin(b),.14),.036,IRON,METAL,8)
			if stage==2:rod(Vector3(.02,.53,.18),Vector3(.72,.38,.25),.058,BEAM,CLOTH,10)
		return finish()
