extends RefCounted

# The spool follows the signed turn around the bowl. Walking back along
# the same arc unwinds it. The alternative is a coupled pair of mirrors.
const ID:=165
const KEY:=660
const REGION:=16
const SITES:=["hearth165_spindle","hearth165_west","hearth165_east"]
const SPOTS:=[Vector2(0.,1.1),Vector2(-3.5,4.3),Vector2(4.,2.8)]
const AFTER:=[
	"Яд остался на катушке. Боец открыл глаза и указал на плиту дроу.",
	"Нить рассыпалась в свете зеркал. На дне чаши блестит морская раковина."
]
const MID:=33
const TURN:=24

static func valid(n:int)->bool:return n>=0 and n<=MID+TURN
static func stage(s)->int:return s.witness.progress.get(KEY,0)
static func live(s)->bool:
	return s.active and s.current()==ID and not s.tracing and not s.receipt and not s.oath and not s.scout and not s.ready() and not s.witness.history.has(KEY)

static func in_room(l)->bool:
	return l.active and l.region==REGION and l.kind=="temple" and l.sites.has("temple")

static func focus(s)->int:
	return 7 if s.witness.history.get(652)==[10,"forge",1] else 5

static func wound(n:int)->bool:return n>=9 and absi(n-MID)==TURN

static func hint(s)->String:
	var n:=stage(s)
	if wound(n):return "Нить намотана. У чаши сними катушку."
	if n>=9:return "Обойди чашу по кругу · %d из 24. Обратный ход распускает нить."%absi(n-MID)
	if n==focus(s):return "Оба луча на нити. Подними чашу к свету."
	if not n:return "Возьми нить у чаши и обойди её. Или сведи лучи зеркал."
	return "Риски %d и %d. Нужны %d и %d. Запад крутит оба, восток одно."%[n%3,n/3,focus(s)%3,focus(s)/3]

static func route(l)->String:
	if not in_room(l) or not live(l.g.saga) or not l.sites.has_all(SITES):return ""
	var s=l.g.saga
	var n:=stage(s)
	if n>=9 or n==focus(s):return SITES[0]
	if not n and focus(s)==5:return SITES[0]
	return SITES[1 if n%3!=focus(s)%3 else 2]

static func title(i:int,n:int,side:int,s)->String:
	if side>=0:return ["Нить на катушке" if not side else "Раковина в чаше","Зеркало заката","Зеркало рассвета"][i]
	if i>0:
		var at:=0 if n>=9 else (n%3 if i==1 else n/3)
		return ("Запад" if i==1 else "Восток")+" · %d → %d"%[at,focus(s)%3 if i==1 else focus(s)/3]
	if wound(n):return "Снять катушку"
	if n>=9:return "Отпустить нить"
	if n==focus(s):return "Поднять чашу"
	return "Зацепить нить"

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"temple",-1])[2]
	var n:=stage(s)
	for i in SITES.size():
		var key:String=SITES[i]
		if side<0 and not live(s):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var node:=MeshInstance3D.new()
			node.name=key
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.material_override=l.streets._material._material
			node.position=Vector3(SPOTS[i].x,0.,SPOTS[i].y)
			l.root.add_child(node)
			l.sites[key]={"key":key,"node":node,"pos":SPOTS[i],"mark":-1,"last":Vector2.INF,"arc":0.}
		var item:Dictionary=l.sites[key]
		var mark:=n+64*(side+1)
		if item.mark==mark:continue
		item.mark=mark
		item.title=title(i,n,side,s)
		item.node.mesh=Art.new().build(i,n,side,focus(s))

static func tick(l):
	if not in_room(l) or not l.sites.has(SITES[0]):return
	var s=l.g.saga
	var n:=stage(s)
	if n<9 or wound(n) or not live(s):return
	var spool:Dictionary=l.sites[SITES[0]]
	var v:Vector2=l._pos()-SPOTS[0]
	var prev:Vector2=spool.last
	spool.last=v
	# Reset the reference pose on entry, shortcuts across the hub, walks
	# outside the ring or discontinuities. None can earn a partial turn.
	if v.length()<.54 or v.length()>2.35:
		spool.last=Vector2.INF
		return
	if not prev.is_finite() or prev.distance_to(v)>.5:return
	spool.arc+=prev.angle_to(v)*TURN/TAU
	var step:=int(spool.arc)
	if not step:return
	spool.arc-=step
	n=clampi(n+step,MID-TURN,MID+TURN)
	s.witness.progress[KEY]=n
	if (n-MID)%6==0 or wound(n):
		var item:Dictionary=l.sites[SITES[0]]
		item.node.mesh=Art.new().build(0,n,-1,focus(s))
		item.title=title(0,n,-1,s)
		item.mark=n
		l.g.note(hint(s),4.)
		l.g.save_game()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not in_room(l) or not l.near(key) or l.g.hp<=0.:return
	var s=l.g.saga
	if s.witness.history.has(KEY):
		l.g.note(AFTER[s.witness.history[KEY][2]],6.)
		return
	if not live(s):return
	var n:=stage(s)
	var side:=-1
	if i==0:
		if wound(n):side=0
		elif n==focus(s):side=1
		else:
			n=0 if n>=9 else MID
			l.sites[key].last=Vector2.INF
			l.sites[key].arc=0.
	elif n>=9:
		l.g.note("Сначала отпусти нить у чаши.",4.)
		return
	else:
		var west:=(n%3+int(i==1))%3
		var east:=(n/3+1)%3
		n=west+3*east
	if side>=0:
		s.witness.progress.erase(KEY)
		s.witness.history[KEY]=[REGION,"temple",side]
		s.signal_event("room",REGION,"temple")
	elif n:s.witness.progress[KEY]=n
	else:s.witness.progress.erase(KEY)
	install(l)
	var message:String=AFTER[side] if side>=0 else hint(s)
	l.g.note(message,6.)
	l.g.trail.speech.say(l.g.trail,message,"Гестия")
	l.g.save_game()
	if side>=0 and s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func build(i:int,n:int,side:int,target:int)->Mesh:
		rng.seed=1650+i
		band(0.,0.,.11,.46,.22,STONE_GREY,STONE,10)
		band(0.,0.,.27,.33,.10,BRASS,METAL,10)
		if i:
			var value:=target if side==1 else (0 if n>=9 else n)
			var step:=value%3 if i==1 else value/3
			var at:=target%3 if i==1 else target/3
			var axis:=Vector3(.7*(1. if i==1 else -1.),.3,1.).rotated(U,(step-at)*.63).normalized()
			rod(U*.28,U*1.39,.09,BRONZE,METAL,8)
			rod(U*1.39-axis*.07,U*1.39+axis*.08,.54,BRASS,METAL,14)
			for d in S:
				rod(U*1.39+axis*.08*d,U*1.39+axis*.09*d,.455,IVORY if step==at else WATER_BLUE,LIGHT if step==at else GLASS,14)
			for j in 3:
				box((j-1)*.19,.44,.28,.14,.18,.07,FIRE if j==step else DARK,LIGHT if j==step else METAL)
			return finish()
		band(0.,0.,.5,.21,.45,BRONZE,METAL,10)
		ring(0.,0.,.83,.31,.64,.32,BRASS,METAL,15)
		band(0.,0.,.99,.54,.02,WATER_BLUE,WATER,15)
		if side==1:
			for j in range(-3,4):
				rod(U*1.03,U*1.05+Vector3(.34*sin(j*.33),.5*cos(j*.33),0.),.064,IVORY,CLOTH,6,.082)
		else:
			rod(U*.99,U*1.71,.095,OAK,WOOD,8)
			for h in [1.06,1.62]:band(0.,0.,h,.235,.08,BRASS,METAL,10)
			var wraps:=4 if side==0 else (absi(n-MID)/6 if n>=9 else 0)
			for j in 4:
				band(0.,0.,1.15+j*.125,.19 if j<wraps else .115,.11,ROSE if j<wraps else OAK,CLOTH,10)
			if side<0:
				for j in 6:
					var p:=Vector3(.48,1.02,0.).rotated(U,j*TAU/6.)
					rod(p,U*1.14,.02,ROSE,CLOTH,4)
				if n==target:
					for d in S:rod(U*1.21,U*2.+X*d*.68,.033,IVORY,LIGHT,5)
		return finish()
