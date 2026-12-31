extends RefCounted

const ID:=150
const KEY:=601
const REGION:=20
# Walking from the unweathered print (0) to the frozen one (1) rewinds the
# messenger. Passing through that same pair backwards brings him forward.
const SITES:=["yesterday150_fresh","yesterday150_frozen"]
const NAMES:=["Свежий след","След подо льдом"]
const AFTER:=[
	"Вчерашний гонец прочёл твою надпись и обошёл лёд. На ступенях остался его красный шарф.",
	"Нынешний гонец дождался своего двойника. Под стеклом часов видны две разные даты."
]
const HINT:=[
	"Выбери первый след. От свежего к замёрзшему время идёт вспять, в обратную сторону — вперёд.",
	"След ещё тёплый. Коснись замёрзшего, чтобы отправить весть во вчерашний день.",
	"Лёд треснул. Найди свежий след, чтобы столкнуть двух гонцов у часов.",
	"Песок поднимается. У памятника можно предупредить вчерашнего гонца.",
	"Песок сыплется вниз. У памятника можно назначить встречу двух гонцов."
]

static func live(s)->bool:
	return s.active and s.current()==ID and s.tracing and not s.ready() and not s.receipt

static func stage(s)->int:
	return s.witness.progress.get(KEY,0)

static func route(l)->String:
	if not l.active or l.region!=REGION or l.kind!="city":return ""
	var s=l.g.saga
	if not live(s):return ""
	match stage(s):
		0:return SITES[int(s.witness.history.get(596)==[33,"city",1])]
		1:return SITES[1]
		2:return SITES[0]
		_:return "landmark"

static func place(l):
	if not l.active or l.region!=REGION or l.kind!="city" or not l.sites.has("landmark"):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"city",-1])[2]
	var active:=live(s) and side<0
	var n:=stage(s)
	var anchors:Array[Vector2]=[]
	# Always plan the pair together. The remaining prop must be in its
	# original spot when this chapter is resumed or the city is revisited.
	if active or side>=0:
		for j in 2:anchors.append(s.witness.Palms80.place(l,l.sites.landmark.pos,2*j+1,anchors,SITES))
	for i in 2:
		var key:String=SITES[i]
		var state:=-1
		if active:state=int(n==i+1 or n>=3)
		elif side==1-i:state=2
		if l.sites.has(key):
			if l.sites[key].stage==state:continue
			if state<0 and l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		if state<0:continue
		var pos:=anchors[i]
		var model:=MeshInstance3D.new()
		model.name=key
		model.mesh=Art.new().printstone(i,state)
		model.material_override=l.streets._material._material
		model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		model.position=Vector3(pos.x,0.,pos.y)
		model.rotation.y=-(anchors[1-i]-pos).angle()
		l.root.add_child(model)
		var title:String=NAMES[i] if state!=2 else ("Красный шарф" if side==0 else "Часы гонцов")
		l.sites[key]={"key":key,"title":title,"node":model,"pos":pos,"stage":state}

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or l.kind!="city" or not l.sites.has(key) or not l.near(key):return
	var s=l.g.saga
	if l.sites[key].stage==2:
		l.g.note(AFTER[1-i],6.)
		return
	if not live(s):return
	var n:=stage(s)
	# Repeated touches on the same stone cannot flip time. Walking back
	# to the other stone reverses the last leg, even after a save.
	if n==0:n=i+1
	elif n!=i+1:n=4-i
	s.witness.progress[KEY]=n
	s.plaza.problem=""
	place(l)
	l.g.note(HINT[n],6.)
	l.g.save_game()

static func act(p,s,cmd:String):
	if not live(s) or not p.here(s) or cmd not in ["rewind150","meet150"]:return
	var side:=int(cmd=="meet150")
	var n:=stage(s)
	if n<3:p.problem="Сначала пройди между следами на площади."
	elif n!=side+3:p.problem="Для этого пройди между следами в обратную сторону."
	else:
		p.problem=""
		s.witness.history[KEY]=[REGION,"city",side]
		s.witness.progress.erase(KEY)
		s.signal_event("landmark",REGION,"")
		p.decorate(s.g.locals)
		s.g.trail.speech.say(s.g.trail,AFTER[side],"Хронос")
	s.g.hud.queue_redraw()

static func draw(p,h,s,o:Vector2):
	var n:=stage(s)
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Шаг в другой день",m.x,m.y+42,570,h.GOLD,h.TITLE,31)
	r._paragraph(h,HINT[n],o+Vector2(43,69),575,101)
	for i in 2:
		var at:=m+Vector2((i*2-1)*178,224)
		var hue:Color=h.GOLD if i==0 else Color("8ad5ff")
		h.draw_arc(at,51.,0.,TAU,40,hue,3.)
		for j in 2:
			var t:=at+Vector2(20*j-10,13-26*j)
			h.draw_circle(t,8.,hue)
			h.draw_rect(Rect2(t+Vector2(-7,10),Vector2(14,7)),hue)
		r._fit(h,NAMES[i],at.x,m.y+302,260,hue,h.BODY,20)
	if n>0:
		var direction:=1 if n in [1,3] else -1
		var tip:=m+Vector2(98*direction,224)
		var hue:Color=h.GOLD if n>=3 else Color("8396a6")
		h.draw_line(tip-Vector2(196*direction,0),tip,hue,5.)
		for dy in [-18,18]:h.draw_line(tip-Vector2(20*direction,dy),tip,hue,5.)
	p.button(h,m,"rewind150","Предупредить",-145,369,273,n==3)
	p.button(h,m,"meet150","Свести гонцов",145,369,273,n==4)
	r._fit(h,p.problem if p.problem!="" else "Последний переход определяет направление времени.",m.x,m.y+441,573,h.GOLD,h.BODY,19)

class Art extends "res://craft24/geometry.gd":
	func printstone(i:int,state:int)->Mesh:
		rng.seed=1500+i
		ashlar(Vector3(0,.12,0),Vector3(.63,.14,.41),.057,IRON,STONE)
		ashlar(Vector3(0,.257,0),Vector3(.56,.035,.364),.023,SNOW if not i else Color("83c0d4"),TILE)
		for j in 2:
			var foot:=Vector3(.38*j-.19,.31,.27*j-.135)
			var color:=BRASS if state else SOOT
			stone(foot,Vector3(.129,.024,.078),color,METAL,8)
			box(foot.x-.177,.31,foot.z,.074,.036,.129,color,METAL)
		if state==2 and i:
			for x:float in S:rod(Vector3(x*.45,.28,.12),Vector3(x*.45,1.16,.12),.048,OAK,WOOD,7)
			rod(Vector3(-.53,1.1,.12),Vector3(.53,1.1,.12),.056,BEAM,WOOD,7)
			for j in 6:
				var x:=j*.142-.355
				var h:=.49+.047*j
				box(x,1.1-.5*h,.117,.148,h,.055,ROSE,CLOTH)
				rod(Vector3(x,1.16-h,.15),Vector3(x,1.04-h,.15),.017,IVORY,CLOTH,5)
		elif state==2:
			band(0,0,.282,.09,.55,BRONZE,METAL,10)
			rod(Vector3(-.25,.735,0),Vector3(.25,.735,0),.043,BRONZE,METAL,8)
			for x:float in S:
				var v:=Vector3(.25*x,.863,0)
				rod(v-.057*Z,v+.075*Z,.25,BRASS,METAL,12)
				rod(v+.075*Z,v+.093*Z,.207,IVORY,TILE,12)
				rod(v+.11*Z,v+.11*Z+.14*x*X+.059*U,.019,SOOT,METAL,6)
		else:
			for j in 3:
				var h:=.25+.09*j
				rod(Vector3(-.42+j*.13,.28,-.295),Vector3(-.42+j*.13,h+.16,-.295),.06,Color("64cceb") if i else BRASS,GLASS,5,.006)
		return finish()
