extends RefCounted

# The first wave can open the same gate from a protected winch. The
# usual ram and engine stay available, including when the winch is damaged.
const ID:=69
const METHOD:=276
const SECOND_WAVE:=139
const HUB:=7
const WHEEL:="Tower69Winch"
const NOTE:="Tower69Record"
const DRAIN_REPORT:=["Подняли решётку и вывели застрявших. Спасённый страж теперь держится возле нашего строя.","Пятёрка прошла по осушённому водостоку. Она входит во двор сразу за проломом."]
const STORY:=["Резерв нашёл путь по меткам у ворота. Умка вывел раненых вдоль стены.","После тарана остались обломки створок. Умка держит людей в стороне от двора."]
var teeth:=0
var delay:=0.
var played:=false
var sortie:=-1
var reserve:Node3D
var handle:MeshInstance3D

func available(s)->bool:
	return s.region==HUB and not s.defending and s.g.saga.targets("siege",HUB) and s.g.saga.current()==ID

func point(s)->Vector2:
	return Vector2(-s.fort.width-1.43,2.86)

func mount(s):
	if not available(s):return
	var story=s.g.saga
	sortie=story.decision if story.fittings.archive.has(SECOND_WAVE) else -1
	if sortie==0:
		s._ally(s.hero_pos()+Vector2(1.7,-.83))
		reserve=s.squad.back().node
		reserve.name="Tower69Rescued"
	var site:=point(s)
	if not s.g.locals.valid(site,.46):return
	s.fort._piece(Art.new().build(0),site,WHEEL)
	handle=s.fort._piece(Art.new().build(2),site,WHEEL+"Handle")
	handle.position.y=.76
	s.g.locals.sites["tower69"]={"key":"tower69","title":"Ворот под башней","pos":site}

func ready(s)->bool:
	return available(s) and s.phase==0 and s.g.locals.sites.has("tower69") and teeth<3

func turn(s):
	if not ready(s) or not s.g.locals.near("tower69"):return
	if delay>0.:return
	for foe in s.g.foes:
		if not foe.dead and s.hero_pos().distance_to(s.g.xz(foe.node.position))<2.6:
			s.g.note("Оттесни бойца от ворота.",1.8)
			return
	teeth+=1
	delay=1.25
	handle.rotation.z=-teeth*TAU/3.
	s.g.sound.play("heavy")
	s.g.note("Ворот держит · %d / 3"%teeth,1.4)
	if teeth==3:
		played=true
		s._gate_hit(s.gate_hp)

func tick(dt:float):
	delay=maxf(0.,delay-dt)

func support_breach(s):
	if sortie!=1 or is_instance_valid(reserve):return
	s._ally(Vector2(-s.fort.width+1.05,-2.19))
	reserve=s.squad.back().node
	reserve.name="Tower69Flank"
	s.g.note(DRAIN_REPORT[1],3.)

func keep(s):
	if not available(s):return
	s.g.saga.witness.history[METHOD]=[HUB,"castle",int(not played)]

static func castle(l):
	if l.kind!="castle" or l.region!=HUB:return
	var s=l.g.saga
	if not s.witness.history.has(METHOD):return
	var side:int=s.witness.history[METHOD][2]
	if s.current()<ID or side not in [0,1]:return
	var title:="Знак у поднятой решётки" if side==0 else "Обломок дубовой створки"
	var at:Vector2=s.witness.spot(l)
	var node:=MeshInstance3D.new()
	node.name=NOTE
	node.mesh=Art.new().build(3+side)
	node.position=Vector3(at.x,0,at.y)
	node.material_override=l.streets._material._material
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	l.root.add_child(node)
	l.sites[NOTE]={"key":NOTE,"title":title,"pos":at,"node":node}

static func drain_mask(s)->int:
	return 5 if s.traces.get(68,0)==0 else 6

static func work(board,s,a:Array,cmd:String):
	if cmd in ["0","1","2"]:
		a[1]^=1<<int(cmd)
		a[2]=0
	elif cmd=="check":
		if a[1]==drain_mask(s):
			a[2]=1
			board.notice="Слышен сухой стук. Водосток освободился."
		else:board.notice="Под створкой ещё течёт вода. Закрой непомеченное окно."
	elif cmd=="lift":
		if a[2]==1:
			board.finish(s,s.g.locals,a)
			s.g.save_game()
			return
		board.notice="Проверь отвод воды, прежде чем поднять внутреннюю решётку."
	elif cmd=="reset":
		a[1]=0
		a[2]=0
	board.work[SECOND_WAVE]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw_drain(board,h,s,p:Vector2,a:Array):
	var m:=p+Vector2(329,0)
	s.reader._fit(h,"Вторая волна",m.x,m.y+42,586,h.HIGHLIGHT,h.TITLE,33)
	s.reader._paragraph(h,"Алексей отметил два окна. Открой их, проверь отвод воды и подними внутреннюю решётку. Если вода осталась, людей не пропускай.",p+Vector2(42,71),574,92)
	for j in 3:
		var at:=m+Vector2((j-1)*154,192)
		h.draw_rect(Rect2(at-Vector2(32,16),Vector2(64,32)),Color("538da2") if a[1]&(1<<j) else Color("323b3b"))
		if drain_mask(s)&(1<<j):h.draw_arc(at,40.,0.,PI,16,h.GOLD,3.)
		board.btn(h,m,j,3,str(j),["Левое","Среднее","Правое"][j])
	board.btn(h,m,0,2,"check","Проверить отвод",351)
	board.btn(h,m,1,2,"lift","Поднять решётку",351)
	s.reader._fit(h,board.notice if board.notice!="" else "Окна с золотой дугой выводят воду наружу.",m.x,m.y+420,594,h.GOLD,h.BODY,21)

class Art extends "res://wild/places/atelier.gd":
	func build(mode:int)->Mesh:
		rng.seed=690+mode
		if mode==2:
			for i in 6:
				var a:=i*TAU/6.
				var q:=polar(0,0,0,.44,a)
				var r:=polar(0,0,0,.44,a+TAU/6.)
				rod(Vector3(q.x,q.z,0),Vector3(r.x,r.z,0),.051,BRASS,METAL,7)
				rod(Vector3.ZERO,Vector3(q.x,q.z,0),.031,BEAM,WOOD,6)
		elif mode==0:
			for x:float in [-.49,.49]:
				box(x,.47,0,.141,.94,.17,BEAM,WOOD)
				box(x,.76,0,.177,.15,.19,IRON,METAL)
			rod(Vector3(-.52,.76,-.05),Vector3(.52,.76,-.05),.084,IRON,METAL,8)
			rod(Vector3(0,.78,0),Vector3(0,1.63,-.4),.029,IVORY,CLOTH,7)
		elif mode==5:
			for j in 3:
				var x:=(j-1)*.45
				box(x,.42,0,.37,.81,.19,BEAM,WOOD)
				box(x,.84,.10,.4,.161,.21,IRON,METAL)
				jewel(x,.63,.13,.071,BRASS)
			rod(Vector3(-.73,.98,.08),Vector3(.73,.98,.08),.057,IRON,METAL,9)
		elif mode==3:
			for x:float in [-.48,.48]:box(x,.49,0,.13,.98,.17,BEAM,WOOD)
			rod(Vector3(-.54,.94,0),Vector3(.54,.94,0),.039,IRON,METAL,8)
			flag(-.39,.97,0,.76,.73,WATER_BLUE)
		else:
			for i in 4:box((i-1.5)*.28,.46+i*.09,.06,.22,.83+i*.16,.17,BEAM,WOOD)
			rod(Vector3(-.59,.55,.12),Vector3(.58,.82,.12),.066,IRON,METAL,7)
		return finish()
