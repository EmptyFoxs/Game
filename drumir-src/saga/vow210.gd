extends RefCounted

const Figure=preload("res://portraits/figure.gd")
const ID:=210
const REGION:=19
const KEY:=842
const SITES:=["vow210_voice","vow210_girl","vow210_first","vow210_second","vow210_third"]
const AFTER:=[
	"Девочка дорисовала восьмого. Он сам окликнул её с площади.",
	"Возница отозвался. Теперь на площади поют вчетвером."
]
const VOICES:=["Я слышал два удара в дверь.","А потом ещё один, потише.","Так стучал наш возница!"]
const INN:=[Vector2(-2.1,3.5),Vector2(2.1,3.5),Vector2(0.,1.1)]
const LIGHT_SPOT:=Vector2(.96,0.)

# 1: drawing, 2: eighth shadow. The three replies in the inn are
# independent bits stored as 2 + mask. The last knock is transient.
static func valid(k:int,n:int)->bool:return k==KEY and n>=0 and n<=9
static func stage(s,k:int=KEY)->int:
	var n:int=s.witness.progress.get(k,0)
	if n and (not valid(k,n) or int(n>2)!=s.promise(ID)):return 0
	return n
static func result(s,k:int=KEY)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and s.oath and not s.tracing and not s.scout and s.promise(ID)>=0
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s)<0

static func hint(s)->String:
	var n:=stage(s)
	if n==9:return "На площади стукни дважды. Выжди паузу и стукни снова."
	if s.promise(ID):return "Расспроси троих у очага в трактире. Начни с любого."
	return ["В доме девочка рисует на стене семерых. Подойди к ней.",
		"Встань на золотой след справа и обведи тень.",
		"Покажи рисунок безмолвному на площади."][n]

static func route(l)->String:
	var s=l.g.saga
	if not l.active or not live(s) or l.region!=REGION:return ""
	var n:=stage(s)
	if n in [2,9]:return SITES[0] if l.kind=="city" else "exit"
	var room:="inn" if s.promise(ID) else "house"
	if l.kind!=room:return room if l.kind=="city" else "exit"
	if room=="house":return SITES[1]
	for i in 3:
		if not (maxi(0,n-2)&(1<<i)):return SITES[2+i]
	return "exit"

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","house","inn"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var done:=result(s)>=0
	var side:=result(s) if done else int(s.promise(ID))
	var n:=stage(s)
	for i in ([0] if l.kind=="city" else ([1] if l.kind=="house" else [2,3,4])):
		var key:String=SITES[i]
		if (not done and not live(s)) or (i and int(i>1)!=side):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,4) if not i else (Vector2(-2.23,-.29) if i==1 else INN[i-2])
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.position=Vector3(p.x,0.,p.y)
			node.name=key
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			var part:=MeshInstance3D.new()
			part.material_override=node.material_override
			part.cast_shadow=node.cast_shadow
			node.add_child(part)
			var actor:Node3D
			if i==1:
				actor=Figure.new()
				node.add_child(actor)
				actor.make("Алёнка")
				actor.position=Vector3(-.97,0.,.28)
				actor.rotation.y=.95
			else:
				var offset:=Vector2(-1.1,-.14) if i==0 else Vector2(.74,-.58)
				actor=l.streets._actor("citizen",p+offset,.8 if i==0 else -.25)
				actor.reparent(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1,"actor":actor,"part":part}
		var a:Dictionary=l.sites[key]
		var mark:=n+10*side+20*int(done)
		if a.state==mark:continue
		a.state=mark
		var heard:bool=done or (i>=2 and (maxi(n-2,0)&(1<<(i-2)))!=0)
		a.node.mesh=Art.new().build(i,heard or (i==1 and n==2))
		a.part.visible=false
		a.open=false
		a.knocks=0
		a.waited=0.
		if i==1:
			a.title="Восемь теней" if done or n==2 else ("Рисунок" if n else "Девочка")
			a.part.mesh=Art.new().shadow()
		elif i>1:
			a.title="Вспомнил" if heard else "Из амбара · %d"%(i-1)
		else:
			a.title=("Возница" if side else "Голос вернулся") if done else ("Показать рисунок" if n==2 else ("Постучать" if n==9 else "Безмолвный"))
			a.part.mesh=Art.new().hoop()
			a.part.position=Vector3(1.08,1.17,0.)

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.hp<=0. or l.g.page!="":return
	var s=l.g.saga
	if not live(s):return
	if stage(s)==1 and l.sites.has(SITES[1]):
		var a:Dictionary=l.sites[SITES[1]]
		a.open=l._pos().distance_to(a.pos+LIGHT_SPOT)<.42
		a.part.visible=a.open
		a.title="Обвести тень" if a.open else "Встань справа"
	elif stage(s)==9 and l.sites.has(SITES[0]):
		var a:Dictionary=l.sites[SITES[0]]
		if not a.knocks:return
		a.waited+=dt
		if not l.near(SITES[0]) or a.waited>3.:
			a.knocks=0
			a.title="Постучать"
		a.part.visible=a.knocks==2
		if a.knocks==2:
			a.part.scale=Vector3.ONE*maxf(.65,1.77-a.waited)
			if not a.open and a.waited>=1.12:l.g.note("Стукни в третий раз!",1.85)
			a.open=a.waited>=1.12
			a.title="Ещё раз!" if a.open else "Выжди паузу"

static func use(l,key:String):
	if not l.active or l.region!=REGION or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if result(s)>=0:
		l.g.note(AFTER[result(s)],6.)
		return
	if not live(s):return
	var side:int=s.promise(ID)
	var n:=stage(s)
	var i:=SITES.find(key)
	var a:Dictionary=l.sites[key]
	if i>1 and side:
		var mask:=maxi(n-2,0)
		var bit:=1<<(i-2)
		l.g.trail.speech.say(l.g.trail,VOICES[i-2],"Из амбара")
		if not (mask&bit):
			s.witness.progress[KEY]=2+(mask|bit)
			install(l)
			l.g.save_game()
		l.g.note(hint(s) if stage(s)==9 else VOICES[i-2],7.)
		return
	if key!=route(l) or (n==1 and not a.open):
		l.g.note(hint(s),6.)
		return
	if i==1:
		s.witness.progress[KEY]=n+1
		install(l)
		l.g.note(hint(s),6.)
		l.g.save_game()
		return
	if i!=0 or n not in [2,9]:return
	if side:l.g.sound.play("reply" if a.knocks==2 and a.open else "heavy")
	if side and (a.knocks<2 or not a.open):
		a.knocks=1 if a.knocks!=1 or a.waited>1. else 2
		a.waited=0.
		a.open=false
		a.part.visible=a.knocks==2
		a.title="Снова!" if a.knocks==1 else "Выжди паузу"
		l.g.note("Тук!" if a.knocks==1 else "Тук-тук… Теперь выжди паузу.",3.)
		return
	s.witness.progress.erase(KEY)
	s.witness.history[KEY]=[REGION,"city",side]
	install(l)
	s.signal_event("room",REGION,"inn" if side else "house")
	l.g.note(AFTER[side],6.)
	l.g.trail.speech.say(l.g.trail,AFTER[side],"Мира")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func hoop()->Mesh:
		ring(0.,0.,.01,.43,0.,.54,BRASS,LIGHT,16)
		return finish()

	func silhouette(j:int):
		var x:float=-1.+.28*j
		var shoulder:float=1.08+.12*sin(j*4.)
		var ink:=ROSE if j==7 else SOOT
		var waist:=Vector3(x,.81,-.86)
		rod(waist,Vector3(x,shoulder,-.86),.066,ink,CLOTH,6)
		jewel(x,shoulder+.11,-.86,.096,ink,CLOTH)
		for d:float in S:
			rod(waist,Vector3(x+d*.066,.57,-.86),.029,ink,CLOTH)
			rod(Vector3(x,shoulder,-.86),Vector3(x+d*.12,1.03,-.86),.027,ink,CLOTH)

	func shadow()->Mesh:
		silhouette(7)
		return finish()

	func build(i:int,lit:bool)->Mesh:
		if i==1:
			box(.05,1.,-.96,2.5,1.5,.12,IVORY,CLOTH)
			for d:float in S:
				box(.05+1.23*d,.89,-.96,.067,1.78,.14,OAK,WOOD)
				box(.05,1.+.74*d,-.96,2.55,.07,.14,OAK,WOOD)
			for j in 7:silhouette(j)
			if lit:silhouette(7)
			else:ring(.96,0.,.05,.29,.03,.42,BRASS,LIGHT,16)
		elif not i:
			band(1.08,0.,0.,.39,.87,OAK,WOOD)
			band(1.08,0.,.87,.43,.045,IVORY,CLOTH)
			for height:float in [.09,.78]:band(1.08,0.,height,.41,.08,BRASS,METAL)
			for j in 9:
				var a:=TAU*j/9.
				rod(polar(1.08,.12,0.,.4,a),polar(1.08,.82,0.,.4,a+.34),.024,ROSE,CLOTH)
			if lit:
				for k in 2:rod(Vector3(.72,.96,-.11+.24*k),Vector3(1.36,.96,-.39+.24*k),.035,BEAM,WOOD)
		else:
			band(.3,0.,0.,.31,.76,OAK,WOOD)
			band(.3,0.,.67,.34,.08,BRASS,METAL)
			for j in (i-1):
				jewel(.3+.18*(j-.5*(i-2)),.91,0.,.1,BRASS if lit else SOOT,LIGHT if lit else CLOTH)
		return finish()
