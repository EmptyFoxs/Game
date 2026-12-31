extends RefCounted

# One shot down the dry moat. Both controls can be re-set before the release.
# Each occupies one ternary digit. Zero is the safe position.
const ID:=151
const KEY:=605
const REGION:=2
const SITES:=["flash151_shutter","flash151_mirror","flash151_release"]
const EXPOSURE:=["закрыто","короткая","длинная"]
const AIM:=["вниз","ров","башня"]
const AFTER:=[
	"С башни спустили красный вымпел. Смена уже у бойниц, прежний расчёт отдыхает в казематах.",
	"Из сухого рва вытянули дозорного. Его крюк и бухта верёвки остались у спуска."
]

static func live(s)->bool:
	return s.active and s.current()==ID and s.tracing and not s.receipt and not s.ready() and not s.witness.history.has(KEY)

static func in_room(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==REGION and l.level==0 and not l.vault and not l.annex

static func stage(s)->int:
	var n:int=s.witness.progress.get(KEY,0)
	return n if n>=0 and n<9 else 0

@warning_ignore("integer_division")
static func aim(n:int)->int:
	return n/3

static func result(n:int)->int:
	if n==7:return 0 # Short signal aimed at the tower.
	if n==5:return 1 # Long signal into the moat.
	return -1

static func hint(s)->String:
	var n:=stage(s)
	if result(n)==0:return "Короткая на башню. Нажми спуск у тайника для смены расчёта или измени наводку."
	if result(n)==1:return "Длинная в ров. Нажми спуск у тайника для спасения дозорного или измени наводку."
	return "Затвор у входа · %s. Зеркало у сундука · %s. На башню дай короткую вспышку, в ров — длинную."%[EXPOSURE[n%3],AIM[aim(n)]]

static func route(l)->String:
	if not in_room(l) or not l.sites.has_all(SITES):return ""
	var s=l.g.saga
	if not live(s):return ""
	var n:=stage(s)
	if result(n)>=0:return SITES[2]
	if n==0:return SITES[int(s.witness.history.get(600)==[20,"dungeon",1])]
	return SITES[1] if aim(n)==0 else SITES[0]

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"dungeon",-1])[2]
	if side<0 and not live(s):
		for key in SITES:
			if not l.sites.has(key):continue
			if l.target==key:l.stop()
			l.sites[key].node.free()
			l.sites.erase(key)
		return
	var n:=stage(s) if side<0 else (7 if side==0 else 5)
	var release:="Проверить спуск"
	if side>=0:release="Красный вымпел" if side==0 else "Спасательный крюк"
	elif result(n)>=0:release="Сменить расчёт" if n==7 else "Вывести дозорного"
	var labels:=["Затвор · "+EXPOSURE[n%3],"Зеркало · "+AIM[aim(n)],release]
	var state:=[n%3,aim(n),n+9*(side+1)]
	var points:Array[Vector2]=[]
	if not l.sites.has_all(SITES):
		points=s.witness.Lock148.around(l,[l.data.start,l.sites.chest.pos,l.sites.secret.pos])
		if points.size()!=3:return
	for i in 3:
		var key:String=SITES[i]
		if not l.sites.has(key):
			var part:=MeshInstance3D.new()
			part.name=key
			part.material_override=l.hollows._material
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			part.position=Vector3(points[i].x,0.,points[i].y)
			l.root.add_child(part)
			l.sites[key]={"key":key,"node":part,"pos":points[i],"state":-1}
		var d:Dictionary=l.sites[key]
		if d.state==state[i]:continue
		d.node.mesh=Art.new().build(i,n,side)
		d.title=labels[i]
		d.state=state[i]

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not in_room(l) or not l.near(key):return
	var s=l.g.saga
	if s.witness.history.has(KEY):
		l.g.note(AFTER[s.witness.history[KEY][2]],6.)
		return
	if not live(s):return
	var n:=stage(s)
	if i==2 and result(n)<0:
		l.g.note("Спуск заперт. "+hint(s),7.)
		return
	if i==0:n=3*aim(n)+(n+1)%3
	elif i==1:n=(n+3)%9
	else:
		var side:=result(n)
		s.witness.history[KEY]=[REGION,"dungeon",side]
		s.witness.progress.erase(KEY)
		s.signal_event("dungeon",REGION,"0")
		install(l)
		l.g.note(AFTER[side],6.)
		l.g.trail.speech.say(l.g.trail,AFTER[side],"Тянь-Лун")
		l.g.save_game()
		if s.ready():s.open()
		return
	s.witness.progress[KEY]=n
	install(l)
	var prompt:=hint(s)
	l.g.note(prompt,7.)
	l.g.trail.speech.say(l.g.trail,prompt,"Тянь-Лун")
	l.g.save_game()

class Art extends "res://craft24/geometry.gd":
	const GLINT:=Color("86e1eb")
	const VELVET:=Color("761d38")
	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=1510+i
		ashlar(U*.12,Vector3(.49,.12,.41),.065,STONE_GREY,STONE)
		band(0,0,.245,.315,.074,BRONZE,METAL,12)
		match i:
			0:shutter(n%3)
			1:mirror(floori(n/3.))
			2:lever(side,n==5 or n==7)
		return finish()

	func shutter(opening:int):
		for x:float in S:
			stem([Vector3(.28*x,.3,0),Vector3(.43*x,.64,0),Vector3(.43*x,1.44,0)],[.09,.064,.052],BRONZE,METAL,8)
			jewel(.43*x,1.48,0,.084,BRASS)
		var old:=start(U*.968)
		frame=frame.rotated_local(X,1.03)
		band(0,0,-.121,.416,.139,BRASS,METAL,20)
		band(0,0,.019,.347,.016,GLINT,LIGHT,20)
		for x:float in S:
			var edge:=x*(.187+.103*opening)
			box(edge,.072,0,.371,.067,.669,IRON,METAL)
			for j in 4:box(edge,.115,-.24+j*.16,.37,.031,.045,BRONZE,METAL)
			box(edge-x*.151,.12,0,.042,.026,.667,BRASS,METAL)
		frame=old
		for j in opening:jewel(-.067+j*.134,.332,.285,.054,GLINT,LIGHT)

	func mirror(target:int):
		for x:float in S:
			stem([Vector3(x*.18,.296,0),Vector3(x*.47,.76,0),Vector3(x*.47,1.1,0)],[.079,.047,.036],IRON,METAL,7)
			jewel(.473*x,1.1,0,.082,BRASS)
		rod(Vector3(-.47,1.1,0),Vector3(.47,1.1,0),.037,BRASS,METAL,7)
		var old:=start(U*1.1)
		frame=frame.rotated_local(X,[.08,.62,1.22][target])
		band(0,0,-.048,.428,.09,BRONZE,METAL,24)
		band(0,0,.043,.363,.016,GLINT if target else IRON,GLASS,24)
		for j in 8:
			var p:=polar(0,.057,0,.39,TAU*j/8.)
			jewel(p.x,p.y,p.z,.03,BRASS)
		rod(Vector3(-.19,.068,.16),Vector3(.19,.068,-.16),.022,IVORY,METAL,5)
		frame=old

	func lever(side:int,armed:bool):
		band(0,0,.309,.192,.413,IRON,METAL,10)
		band(0,0,.691,.284,.093,BRASS,METAL,10)
		var grip:=Vector3(.254 if side>=0 else -.254,1.12,.045)
		rod(U*.76,grip,.05,BRONZE,METAL,7)
		jewel(grip.x,grip.y,grip.z,.107,GLINT if armed and side<0 else ROSE)
		if side==0:
			rod(Vector3(.35,.19,-.2),Vector3(.35,1.69,-.2),.04,BRASS,METAL,8)
			jewel(.35,1.73,-.2,.065,IVORY)
			for j in 6:
				box(.282-.126*j,1.39+.034*sin(j),-.2+.059*sin(j),.133,.414-.052*j,.063,VELVET if j%2 else ROSE,CLOTH)
		if side==1:
			var base:=Vector3(-.28,.255,.149)
			for j in 3:
				for k in 12:
					var p:=polar(0,j*.075,0,.218,TAU*k/12.)
					var q:=polar(0,j*.075,0,.218,TAU*(k+1)/12.)
					rod(base+p,base+q,.043,OAK,CLOTH,5)
			stem([base+U*.18,base+U*.7,base+Vector3(-.11,.82,0),base+Vector3(-.26,.766,0),base+Vector3(-.3,.642,0)],[.046,.054,.049,.04,.008],IVORY,METAL,8)
