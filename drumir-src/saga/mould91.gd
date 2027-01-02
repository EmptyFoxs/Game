extends RefCounted

const ID:=91
const KEY:=365
const TITLE:="Мокрая глина"
const AFTER:=["Общий стол для лепки","Защищённый слепок"]
const GUIDE:=["Оттиск оставили открытым для учеников. Слева видна кромка, которую надо подпереть в кузнице.","Слепок обернули промасленным полотном для Умки. На ткани видна риска под правый упор."]
const CUES:=["Короткая насечка. Веди валик вдоль стола.","Вытянутая борозда. Веди валик поперёк стола."]
const TABLE:=Vector2(0,1.57)
const SITES:=["mould91_water","mould91_linen"]
const POS:=[Vector2(-3.84,4.16),Vector2(3.97,4.16)]
const NAMES:=["Чаша для учеников","Полотно для Умки"]
const INSPECT:=1
const WET:=2
const DONE:=4
const CLOTH:=8
# Pre-existing saves record only the hammer mark and wetness.
const CHOSEN:=16

static func pattern(s)->int:
	return s.witness.history.get(s.witness.Stamp90.HAMMER,[12,"forge",0])[2]

static func live(s)->bool:
	return s.current()==ID and s.tracing and s.active and not s.receipt and not s.ready()

static func state(s)->int:
	var n:int=s.witness.progress.get(KEY,0)
	if n in [0,1,3,7]:
		return n|(CLOTH if n&WET and pattern(s) else 0)
	if (n&~CLOTH) in [WET|CHOSEN,WET|CHOSEN|INSPECT,WET|CHOSEN|INSPECT|DONE]:return n
	return 0

static func method(s)->int:
	return int(bool(state(s)&CLOTH))

static func axis(s)->Vector2:
	var v:=Vector2.DOWN if pattern(s) else Vector2.RIGHT
	return -v if method(s) else v

static func lane(s)->Vector2:
	# Pull the tool from beside the bench, never through it.
	return TABLE+(Vector2.RIGHT*1.08 if pattern(s) else Vector2.DOWN*.93)

static func route(l)->String:
	var s=l.g.saga
	var stage:=state(s)
	if stage&INSPECT and not stage&WET:return SITES[pattern(s)]
	return "witness34"

static func clear_tools(l):
	for k in SITES:
		if l.sites.has(k):
			if l.target==k:l.stop()
			l.sites[k].node.queue_free()
			l.sites.erase(k)

static func part(l,shape:Mesh,at:Vector3)->MeshInstance3D:
	var mesh:=MeshInstance3D.new()
	mesh.mesh=shape
	mesh.material_override=l.streets._material._material
	mesh.position=at
	mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mesh

static func install(l):
	var table:Dictionary=l.sites.witness34
	if table.result>=0:return
	for i in 2:
		var pos:Vector2=POS[i]
		var prop:=part(l,Art.new().supply(i),Vector3(pos.x,0.,pos.y))
		l.root.add_child(prop)
		var key:String=SITES[i]
		l.sites[key]={"key":key,"title":NAMES[i],"node":prop,"pos":pos}
	table.roller=part(l,Art.new().roller(),Vector3.ZERO)
	table.node.add_child(table.roller)
	table.marker=part(l,Art.new().arrows(),Vector3.ZERO)
	table.node.add_child(table.marker)
	table.held=false
	position_roller(table,l.g.saga,1. if state(l.g.saga)&DONE else 0.)

static func position_roller(table:Dictionary,s,f:float):
	var v:=axis(s)
	var offset:=v*(f-.5)*.44
	table.roller.rotation.y=0. if pattern(s) else PI*.5
	table.marker.visible=(state(s)&7)==3
	table.marker.rotation.y=-v.angle()
	var edge:=lane(s)-TABLE
	table.marker.position=Vector3(edge.x,.088,edge.y)
	table.roller.position=Vector3(.21+offset.x,1.139,.085+offset.y)

static func use(l,key:String)->bool:
	var i:=SITES.find(key)
	if i<0:return false
	var s=l.g.saga
	if not live(s) or not l.near(key):return true
	if state(s)&DONE:
		l.g.note("Слепок готов. Сними его со стола.",4.)
		return true
	s.witness.progress[KEY]=(state(s)&INSPECT)|WET|CHOSEN|(CLOTH if i else 0)
	var table:Dictionary=l.sites.witness34
	table.held=false
	position_roller(table,s,0.)
	l.g.note(hint(s),6.)
	l.g.save_game()
	return true

static func hint(s)->String:
	var stage:=state(s)
	if not stage&INSPECT:return "Осмотри скол на столе между скамьями."
	if not stage&WET:return "У дверей слева чаша для учеников, справа полотно для Умки. Выбери одно."
	if stage&DONE:return "Сними готовый оттиск со стола."
	var direction:String=[["слева направо","справа налево"],["от алтаря к выходу","от выхода к алтарю"]][pattern(s)][method(s)]
	return "Пройди по стрелкам у стола "+direction+". Веди валик до конца."

static func tick(l):
	var s=l.g.saga
	if not live(s) or (state(s)&7)!=3 or not l.sites.has("witness34"):return
	var t:Dictionary=l.sites.witness34
	if not t.has("roller"):return
	var d:Vector2=l._pos()-lane(s)
	var v:=axis(s)
	var a:=d.dot(v)
	if l.g.page!="" or l.target!="" or l.g.hp<=0. or absf(d.cross(v))>.49 or absf(a)>1.45:
		if t.held:
			t.held=false
			position_roller(t,s,0.)
			t.title=TITLE
		return
	if a<-.53:t.held=true
	if not t.held:return
	t.title="Веди валик"
	position_roller(t,s,clampf((a+.53)/1.06,0.,1.))
	if a<.53:return
	s.witness.progress[KEY]=state(s)|DONE|CHOSEN
	t.marker.visible=false
	t.title="Снять слепок"
	l.g.note(hint(s),4.)
	l.g.save_game()

static func act(w,s,action:String):
	if not live(s) or not w.here(s):return
	var n:=state(s)
	w.notice=""
	match action:
		"inspect":
			w.progress[KEY]=n|INSPECT|(CHOSEN if n&WET else 0)
			position_roller(s.g.locals.sites.witness34,s,1. if n&DONE else 0.)
			w.notice=CUES[pattern(s)]
			s.g.save_game()
		"lift":
			if (n&7)==7:
				w.Night.close(w,s,method(s))
				return
			w.notice="Оттиск ещё не готов."
		_:return
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var center:=p+Vector2(329,0)
	var n:=state(s)
	var r=s.reader
	r._fit(h,TITLE,center.x,center.y+42,578,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Вода оставит открытый оттиск для учеников. Промасленная ткань позволит Умке снять зеркальную копию и унести её.",p+Vector2(42,68),574,108)
	r._paragraph(h,hint(s),p+Vector2(42,182),574,83)
	r._fit(h,["Вода из чаши","Масло на ткани"][method(s)] if n&WET else "Сухая форма",center.x,center.y+279,546,h.IVORY,h.BODY,21)
	w.button(h,center,"inspect","Рассмотреть скол",-144,354,273,bool(n&INSPECT))
	w.button(h,center,"lift","Снять форму",144,354,273,bool(n&DONE))
	r._fit(h,w.notice,center.x,center.y+427,578,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func arrows()->Mesh:
		for x:float in [-.56,0.,.56]:
			for side:float in [-1.,1.]:
				rod(Vector3(x-.15,0.,.155*side),Vector3(x+.115,0.,0.),.043,IVORY,STONE,6)
		return finish()

	func roller()->Mesh:
		rod(Vector3(-.25,0.,0.),Vector3(.25,0.,0.),.06,BRASS,METAL,12)
		rod(Vector3(-.35,0.,0.),Vector3(.35,0.,0.),.027,OAK,WOOD,10)
		return finish()

	func supply(i:int)->Mesh:
		rng.seed=911+i
		band(0.,0.,0.,.34,.112,STONE_GREY,STONE,12)
		band(0.,0.,.112,.24,.74,STONE_GREY,STONE,12)
		band(0.,0.,.85,.38,.11,IVORY,STONE,14)
		if i:
			for j in 3:
				box(0.,.99+.085*j,0.,.56,.08,.39,Color("cc9961") if j==1 else IVORY,CLOTH)
			rod(Vector3(-.18,1.21,.07),Vector3(.18,1.21,.07),.075,OAK,WOOD)
		else:
			band(0.,0.,.96,.35,.22,BRASS,METAL,16)
			band(0.,0.,1.181,.307,.013,Color("5db6c9"),GLASS,16)
		return finish()

	func tray(result:int)->Mesh:
		rng.seed=918
		for x:float in [-.52,.52]:box(x,.45,.05,.13,.9,.66,BEAM,WOOD)
		ashlar(Vector3(0.,.90,.055),Vector3(1.34,.14,.76),.042,OAK,WOOD)
		band(-.43,.14,.982,.138,.113,Color("887668"),STONE,16)
		band(-.43,.14,1.084,.115,.018,Color("487278"),GLASS,16)
		ashlar(Vector3(.24,.998,.066),Vector3(.59,.09,.48),.048,Color("805b50"),STONE)
		for i in 6:
			var x:=-.006+.067*i
			var z:=.10+.046*cos(float(i))
			box(x,1.058,z,.067,.02,.029,Color("563d43"),STONE)
		if result==0:rod(Vector3(-.26,1.035,-.16),Vector3(-.05,1.041,.23),.041,BRASS,WOOD,12)
		elif result==1:ashlar(Vector3(.24,1.096,.06),Vector3(.609,.065,.49),.031,IVORY,WOOD)
		if result==0:
			for x:float in [-.45,-.21]:stone(Vector3(x,.997,-.22),Vector3(.106,.074,.113),Color("b88565"),STONE,12,.017)
		return finish()
