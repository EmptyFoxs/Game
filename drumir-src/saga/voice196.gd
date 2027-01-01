extends RefCounted

const Figure=preload("res://portraits/figure.gd")
const ID:=196
const REGION:=25
const KEY:=784
const TRACE:=785
const SITES:=["voice196_reel","voice196_brake","voice196_stone","voice196_gleb","voice196_short","voice196_long"]
# The stove, the vial and the threshold from 186 remain usable in the same room.
const HOUSE:=[Vector2(-2.23,-.29),Vector2(2.17,-.64),Vector2(0.,.76)]
const AFTER:=[
	"Катя услышала Лаита. Семь серебряных витков держат связь. Лаит остался у камня.",
	"Катя ответила на зов. Под камнем остался обруч, с которого можно говорить даже с оборванной нитью."
]
const SIGNS:=[
	"Катя узнала голос Глеба. Он вызвался придержать конец нити, на барабане уже есть один виток.",
	"Катя повторила условный знак. По её ответу на полу проступит широкое кольцо резонанса."
]

# 0..8 turns on the spool, 9 listening, 10 resonance locked.
static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=10) or (k==TRACE and n<=3))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready() and result(s,TRACE if s.tracing else KEY)<0

static func hint(s)->String:
	if s.tracing:return [
		"На площади позови Глеба или передай знак двумя рожками. Начни с короткого.",
		"На вдохе, когда меха раскроются, поднеси трубу Глебу.",
		"Короткий гудок слышен у воды. Теперь подуй в длинный рожок.",
		"Ответ пришёл. Закрой позывной коротким гудком."
	][stage(s,TRACE)]
	var n:=stage(s)
	if n==0:return "В доме навей семь витков серебра на катушку или послушай сам камень без нити."
	if n==7 or n==10:return "Катя на связи. Поднеси камень Лаиту, пока ветер стих."
	if n==9:return "Встань на золотой обруч вокруг камня и замри. Нить заменит твой голос."
	return "На катушке %d из семи витков. Катушка добавляет три, скоба справа снимает два. Больше восьми не войдёт."%n

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION or not l.active:return ""
	if s.tracing:
		return SITES[[3,3,5,4][stage(s,TRACE)]] if l.kind=="city" else "exit"
	if l.kind=="city":return "house"
	if l.kind!="house":return "exit"
	var n:=stage(s)
	if n==7 or n>=9:return SITES[2]
	return SITES[int(n>=5)]

static func title(i:int,n:int,side:int)->String:
	match i:
		0:return ("Серебряная нить" if side>=0 else ("Крутить заново" if n==9 else "Витки %d/7 · +3"%mini(8,n)))
		1:return "Скоба · −2" if side<0 else "Скоба"
		2:return "Ответ Кати" if side>=0 else ("Дать Лаиту" if n in [7,10] else "Слушать камень")
		3:return "Глеб" if side>=0 else "Позвать Глеба"
		4:return "Короткий рожок"
		_:return "Длинный рожок"

static func width(s)->float:return .48 if result(s,TRACE)==1 else .27

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["house","city"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var k:=KEY if l.kind=="house" else TRACE
	var side:=result(s,k)
	var n:=stage(s,k)
	for i in (range(3) if k==KEY else range(3,6)):
		var key:String=SITES[i]
		if side<0 and (not live(s) or s.tracing!=(k==TRACE)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=HOUSE[i] if i<3 else s.witness.Ribbon190.place(l,i-3)
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.position=Vector3(p.x,0.,p.y)
			node.name=key
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
			if i in [2,3]:
				var moving:=MeshInstance3D.new()
				moving.mesh=Art.new().motion(i)
				moving.material_override=node.material_override
				moving.cast_shadow=node.cast_shadow
				node.add_child(moving)
				l.sites[key].moving=moving
				var actor:Node3D
				if i==2:
					var lait:=Figure.new()
					node.add_child(lait)
					lait.make("Лаит")
					lait.position=Vector3(-.74,0.,-.54)
					lait.rotation.y=.85
					actor=lait
				else:
					actor=l.streets._actor("citizen",p+Vector2(-.74,-.54),.85)
					actor.reparent(node)
				l.sites[key].person=actor
		var item:Dictionary=l.sites[key]
		var mark:=n+12*(side+1)+36*(result(s,TRACE)+1)
		if item.state==mark:continue
		item.state=mark
		item.age=0.
		item.lit=false
		item.title=title(i,n,side)
		item.node.mesh=Art.new().build(i,n,side,width(s))
		if i==2:
			item.person.visible=side!=1
			item.moving.visible=n==9
			item.moving.position.y=1.14
		if i==3:
			item.moving.visible=n==1
			item.moving.position.y=.85

static func change(l,n:int,msg:=""):
	var s=l.g.saga
	s.witness.progress[TRACE if s.tracing else KEY]=n
	install(l)
	l.g.note(hint(s) if msg.is_empty() else msg,6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=TRACE if s.tracing else KEY
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	if k==KEY:s.signal_event("room",REGION,"house")
	else:
		if side==0 and not s.witness.history.has(KEY) and stage(s)==0:s.witness.progress[KEY]=1
		s.signal_event("meet",REGION,s.speaker())
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Лаит")
	l.g.save_game()
	if s.ready():s.open()

static func tick(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0.:return
	var s=l.g.saga
	if not live(s):return
	if l.kind=="house" and not s.tracing and stage(s)==9 and l.sites.has(SITES[2]):
		var item:Dictionary=l.sites[SITES[2]]
		var p:Vector2=l._pos()
		var inside:=absf(p.distance_to(item.pos)-1.27)<=width(s)
		if not inside or p.distance_to(item.get("still",Vector2.INF))>.12:
			item.still=p
			item.age=0.
		elif inside:item.age+=dt
		item.moving.position.y=1.14+item.age*.69
		item.title="Держи звук…" if inside else "Встать на обруч"
		if item.age>=1.25:
			l.g.sound.play("chime")
			change(l,10)
	elif l.kind=="city" and s.tracing and stage(s,TRACE)==1 and l.sites.has(SITES[3]):
		var item:Dictionary=l.sites[SITES[3]]
		item.age+=dt
		var air:=.5-.5*cos(item.age*2.2)
		item.moving.scale.y=.2+air
		item.lit=air>.78
		item.title="Дать трубу!" if item.lit else "Ждать вдоха"

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or l.kind!=("house" if i<3 else "city") or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=KEY if i<3 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or s.tracing!=(k==TRACE):return
	var n:=stage(s,k)
	match i:
		0:
			if n==9:change(l,3)
			elif n<6:change(l,n+3)
			else:l.g.note("Не тянется. Сними два витка скобой или послушай камень.",5.)
		1:
			if n>=2 and n<=8:change(l,n-2)
			else:l.g.note(hint(s),5.)
		2:
			if n in [7,10]:finish_job(l,int(n==10))
			elif n<9:change(l,9)
			else:l.g.note(hint(s),5.)
		3:
			if n!=1:change(l,1)
			elif l.sites[key].lit:finish_job(l,0)
			else:l.g.note("Ветер уносит слова. Подожди, пока меха наберут воздух.",4.)
		4:
			l.g.sound.play("reply")
			if n==3:finish_job(l,1)
			else:change(l,2)
		5:
			l.g.sound.play("chime")
			if n==2:change(l,3)
			elif n==3:change(l,0,"Лишний гудок. Повтори с короткого.")
			else:l.g.note(hint(s),5.)

class Art extends "res://craft24/geometry.gd":
	func motion(i:int)->Mesh:
		if i==2:jewel(0.,0.,0.,.16,BRASS,LIGHT)
		else:
			for j in 4:band(0.,0.,.12*j,.31 if j%2 else .36,.12,BRONZE if j%2 else ROSE,CLOTH)
		return finish()

	func build(i:int,n:int,side:int,w:float)->Mesh:
		rng.seed=1960+i
		match i:
			0:
				band(0.,0.,.02,.48,.37,OAK,WOOD)
				band(0.,0.,.39,.18,.95,BEAM,WOOD)
				for j in [0,1]:band(0.,0.,.38+j*.86,.41,.09,BRONZE,METAL)
				for j in (7 if side==0 else n if n<=8 else 0):band(0.,0.,.49+j*.093,.29,.065,SNOW,METAL)
			1:
				box(0.,.4,0.,.68,.8,.54,BEAM,WOOD)
				for d:float in S:rod(X*d*.26+U*.76,X*d*.26+U*1.24,.05,IRON,METAL)
				rod(-X*.26+U*1.24,X*.26+U*1.24,.06,BRASS,METAL)
			2:
				band(0.,0.,.05,.35,.64,STONE_GREY,STONE)
				jewel(0.,.91,0.,.28,WATER_BLUE if n in [7,10] or side>=0 else IVORY,LIGHT)
				if side==0:
					for j in 3:band(0.,0.,.29+.11*j,.41,.06,SNOW,METAL)
				elif side==1 or n in [9,10]:
					ring(0.,0.,.055,1.27+w,.055,1.27-w,BRASS if n==9 else WATER_BLUE,LIGHT,32)
			3:
				band(0.,0.,.02,.4,.83,BEAM,WOOD)
				if side==0:jewel(0.,1.03,0.,.21,WATER_BLUE,LIGHT)
			4,5:
				band(0.,0.,.0,.33,.64,BRONZE,METAL)
				var reach:=.57 if i==4 else 1.11
				stem([U*.65,U*.82+X*.16,U*.94+X*reach],[.08,.11,.31],BRASS,METAL,12)
				if side==1:
					for j in 3:box(.24*j-.24,.44,.32,.08,.41 if j==1 else .2,.08,SNOW,CLOTH)
		return finish()
