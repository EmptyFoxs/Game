extends RefCounted

const ID:=247
const REGION:=35
const KEY:=988
const TRACE:=989
const ROOMS:=["city","market","forge"]
const SITES:=["gear247_briar","gear247_buckles","gear247_rig"]
const AFTER:=[
	"Гамми расправил плечи. Обе лямки с запасом на рост. Из рюкзака скатилась капля сока Древа, и к ней потянулись тени.",
	"Щит на груди Гамми принял первый удар. За спиной у медвежонка блестит капля сока Древа. На запах идут тени."
]
const SIGNS:=[
	"Пластины наплечников скользят одна под другой. Даже если Гамми ещё подрастёт, ему хватит места.",
	"Авось снял гирю. Обе пряжки выдержали вес полного рюкзака, ни один зубец не погнулся."
]
static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=6) or (k==TRACE and n<=4))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func hint(s)->String:
	if s.tracing:return [
		"В кузнице осмотри раму с латами Ава.",
		"Слева поставь наплечники на шарниры. Справа испытай пряжки гирей.",
		"Слева дождись, пока отверстия в пластинах совпадут. Вбей первую ось.",
		"Справа поймай второе отверстие и вбей ось.",
		"Справа гиря идёт вверх, слева вниз. На 50–75% встань по центру, выжди и сними гирю."
	][stage(s,TRACE)]
	return [
		"У городских ворот помоги Аву снять мерку с рюкзака Гамми.",
		"Найди на рынке пряжки. Для широкой лямки нужна левая, с двумя зубцами.",
		"Возьми справа узкую пряжку с одним зубцом и вернись к Гамми.",
		"Слева от Гамми можно удлинить лямки, справа перенести щит на грудь.",
		"Слева проведи пряжку вдоль лямки сверху вниз и закрепи у нижней метки.",
		"Теперь вытягивай правую лямку сверху вниз. Закрепи вторую пряжку.",
		"Заведи щит со спины на грудь. Начни сверху, обойди Гамми справа по дуге и застегни щит внизу."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not l.active or l.region!=REGION or not live(s):return ""
	var i:=2 if s.tracing else int(stage(s) in [1,2])
	if l.kind==ROOMS[i]:return SITES[i]
	return ROOMS[i] if l.kind=="city" else "exit"

# The city already contains keepsakes from two earlier books. Search from the actual gate.
static func gate(l)->Vector2:
	for r:float in [3.,4.5,6.,7.5,9.,10.5,12.,15.]:
		for j in 24:
			var p:Vector2=l.sites.exit.pos+Vector2.from_angle(TAU*j/24.)*r
			if not l.valid(p,1.32):continue
			var clear:=true
			for k in l.sites:
				if k.begins_with("citizen") or k.begins_with("guard") or k.begins_with("neighbor_") or k=="merchant1":continue
				if l.sites[k].pos.distance_to(p)<2.88:
					clear=false
					break
			if clear and not l.nav.plan(l.data.start,p).is_empty():return p
	return Vector2.INF

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ROOMS or not l.sites.has("exit"):return
	var s=l.g.saga
	var i:=ROOMS.find(l.kind)
	var key:String=SITES[i]
	var k:=TRACE if i==2 else KEY
	var n:=stage(s,k)
	var side:=result(s,k)
	if not ((side>=0 and i!=1) or (live(s) and k==job(s) and (i!=1 or n in [1,2]))):
		if l.sites.has(key):
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has(key):
		var p:=gate(l) if not i else Vector2(2.73,.04 if i==1 else .51)
		if not p.is_finite():return
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(p.x,0.,p.y)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		var tool:=MeshInstance3D.new()
		tool.material_override=node.material_override
		tool.cast_shadow=node.cast_shadow
		node.add_child(tool)
		l.sites[key]={"node":node,"tool":tool,"key":key,"pos":p,"state":-1}
	var a:Dictionary=l.sites[key]
	var gone:bool=not i and s.paid>ID
	var stamp:=n+10*(side+1)+30*int(gone)
	if stamp==a.state:return
	a.state=stamp
	a.node.mesh=Art.new().stand(i,n,side,gone)
	a.title=["Гамми","Пряжки","Латы"][i] if side<0 else (["Лямки","Щит"] if not i else ["Шарниры","Гиря"])[side]
	a.age=0.
	a.load=0.
	a.step=0
	a.ready=false
	a.tool.position=Vector3.ZERO
	a.tool.rotation=Vector3.ZERO
	a.tool.visible=side<0 and ((i==2 and n>=2) or (not i and n>=4))
	if a.tool.visible:a.tool.mesh=Art.new().tool(i,n)
	# Once the hunters arrive, the cub wears the fitted armour at their station.
	if gone:
		for part in ["smith","cub"]:
			if a.has(part):
				a[part].queue_free()
				a.erase(part)
	elif not i:
		if not a.has("cub"):
			a.smith=l.g.castbook.spawn(a.node,"Авось",Vector2(-1.01,-.8))
			a.cub=MeshInstance3D.new()
			a.cub.material_override=a.node.material_override
			a.cub.cast_shadow=a.node.cast_shadow
			a.node.add_child(a.cub)
		a.cub.mesh=Art.new().bear(side,n)

static func hand(p:Vector2)->int:
	return int(signf(p.x)) if absf(p.x)>.32 and p.length()<1.1 else 0

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var key:=route(l)
	if key not in SITES or not l.sites.has(key):return
	var s=l.g.saga
	var n:=stage(s,job(s))
	var a:Dictionary=l.sites[key]
	var p:Vector2=l._pos()-a.pos
	var edge:=hand(p)
	if l.kind=="market":
		a.title=["Два зубца","К краю","Один зубец"][1+edge]
	elif s.tracing:
		if n==1:a.title=["Шарниры","К краю","Гиря"][1+edge]
		elif n in [2,3]:
			a.age+=dt
			var gap:=.32*cos(2.3*a.age)
			a.ready=edge==2*n-5 and absf(gap)<.14
			a.tool.position=Vector3(.48*(2*n-5),1.2+gap,-.31)
			a.title="Вбить ось" if a.ready else ("Левее" if n==2 else "Правее") if edge!=2*n-5 else "Жди"
		elif n==4:
			if p.length()>1.23:a.load=0.
			a.load=clampf(a.load+edge*dt*.37,0.,1.)
			var centered:=absf(p.x)<.32 and absf(p.y)<.75
			a.age=a.age+dt if a.load>=.5 and a.load<=.75 and centered else 0.
			a.ready=a.age>=.85
			var direction:="вправо" if a.load<.5 else "влево" if a.load>.75 else "жди" if centered else "к центру"
			a.title="Снять гирю" if a.ready else "%d%% %s"%[roundi(a.load*100.),direction]
			a.tool.position=Vector3(.0,.27+a.load*1.18,-.27)
	elif n==3:a.title=["Удлинить","К краю","На грудь"][1+edge]
	elif n in [4,5]:
		var x:=.55*(2*n-9)
		if absf(p.x-x)>.32 or absf(p.y)>.94:a.step=0
		elif p.y<-.37:a.step=1
		a.ready=a.step>0 and p.y>.37
		a.title="Закрепить" if a.ready else "Вниз" if a.step else "Вверх"
		a.tool.position=Vector3(x,.82,.0 if a.step==0 else clampf(p.y,-.59,.59))
	elif n==6:
		var angle:=Vector2.UP.angle_to(p)
		if p.length()<.38 or p.length()>1.09 or p.x<-.29:a.step=0
		elif p.y<-.45 and absf(p.x)<.3:a.step=1
		elif a.step==1 and p.x>.47 and absf(p.y)<.3:a.step=2
		a.ready=a.step==2 and p.y>.45 and absf(p.x)<.3
		a.title="Застегнуть" if a.ready else ["За спину","Вправо","На грудь"][a.step]
		a.tool.rotation.y=PI-angle if a.step else PI

static func advance(l,n:int):
	var s=l.g.saga
	s.witness.progress[job(s)]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=job(s)
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	if k==TRACE:s.signal_event("room",REGION,"forge")
	else:s.signal_event("gather",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Авось")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or l.kind!=ROOMS[i] or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=TRACE if i==2 else KEY
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	var p:Vector2=l._pos()-a.pos
	var edge:=hand(p)
	if route(l)!=key:l.g.note(hint(s),6.)
	elif not n:advance(l,1)
	elif i==1 and edge==2*n-3:advance(l,n+1)
	elif n==(1 if i==2 else 3) and edge:advance(l,n+(1 if edge<0 else 3))
	elif not a.ready:l.g.note(hint(s),6.)
	elif (i==2 and n==2) or (not i and n==4):advance(l,n+1)
	else:finish_job(l,int(n==4 if i==2 else n==6))

class Art extends "res://craft24/geometry.gd":
	func buckle(x:float,y:float,z:float,wide:bool):
		var w:=.19 if wide else .125
		for d:float in S:
			box(x+w*d,y,z,.047,.27,.052,BRASS,METAL)
			box(x,y+.12*d,z,2.*w,.042,.052,BRASS,METAL)
		for j in (2 if wide else 1):box(x+(j-.5)*.13 if wide else x,y,z+.019,.036,.23,.042,IVORY,METAL)

	func plate(z:float):
		var d:=signf(z)
		for j in 4:
			var w:=.8-.125*j
			var y:=.89-.124*j
			box(0.,y,z,w,.13,.078,IRON if j%2 else WATER_BLUE,METAL)
			for t:float in S:jewel(t*(w*.5-.055),y,z+.049*d,.042,BRASS)
		jewel(.0,.765,z+.07*d,.119,BRASS)
		jewel(.0,.765,z+.128*d,.081,ROSE,GLASS)

	func harness(side:int,n:int):
		box(0.,.7,-.42,.63,.59,.25,BEAM,CLOTH)
		box(0.,1.,-.42,.66,.16,.29,OAK,CLOTH)
		for d:float in S:
			var long:bool=side==0 or (n==5 and d<0.)
			var low:=.43 if long else .68
			var x:=.27*d
			rod(Vector3(x,.94,-.53),Vector3(x,1.04,.26),.074,BRONZE,CLOTH)
			rod(Vector3(x,1.04,.26),Vector3(x,low,.425),.074,BRONZE,CLOTH)
			if side>=0 or long:
				var previous:=start(Vector3(x,low,.435),0.,.67)
				buckle(.0,.0,.0,d<0.)
				frame=previous
		if n!=6:plate(.51 if side==1 else -.577)

	func bear(side:int,n:=0)->Mesh:
		rng.seed=247
		var fur:=Color("bf593d")
		stone(Vector3(0.,.64,.0),Vector3(.43,.51,.37),fur,CLOTH,14,.035)
		stone(Vector3(0.,1.205,.1),Vector3(.463,.369,.387),fur,CLOTH,16,.029)
		for d:float in S:
			stone(Vector3(.36*d,1.468,.03),Vector3(.145,.163,.09),fur,CLOTH,9,.032)
			stone(Vector3(.36*d,1.471,.102),Vector3(.092,.095,.039),BRONZE,CLOTH,9)
			stone(Vector3(.173*d,1.273,.438),Vector3(.041,.055,.044),DARK,GLASS,9)
			jewel(.173*d-.012,1.292,.484,.015,IVORY)
			stone(Vector3(.206*d,.182,.11),Vector3(.188,.185,.28),fur,CLOTH,10,.036)
			stone(Vector3(.433*d,.71,.02),Vector3(.155,.298,.218),fur,CLOTH,10,.032)
			for j in 3:jewel(.207*d-.08+.08*j,.14,.368,.041,IVORY)
		stone(Vector3(.0,1.118,.405),Vector3(.212,.148,.156),IVORY,CLOTH,10,.029)
		stone(Vector3(.0,1.168,.548),Vector3(.103,.064,.054),DARK,CLOTH,10,.02)
		harness(side,n)
		return finish()

	func stand(i:int,n:int,side:int,gone:bool)->Mesh:
		if not i:
			for d:float in S:
				for j in 3:
					var base:=Vector3(.48*d,.04,-.83+.39*j)
					var tip:=base+Vector3(.58*d,.64-.14*j if side<0 else .12,-.14)
					rod(base,tip,.058,BEAM,WOOD,6,.017)
					for t in 4:
						var b:=base.lerp(tip,.29+t*.16)
						rod(b,b+Vector3(.04*d,.126,.084*(-1 if t%2 else 1)),.051,PINE,WOOD,4,.0)
			if gone:
				band(.0,.0,.0,.45,.13,OAK,WOOD)
				box(.0,.55,.0,.16,1.1,.17,BEAM,WOOD)
				box(.0,.97,.0,.96,.11,.22,OAK,WOOD)
				harness(side,0)
			if side>=0:jewel(.68,.17,.3,.152,FIRE,GLASS)
			if n in [4,5]:
				var x:=.55*(2*n-9)
				box(x,.041,.0,.12,.035,1.2,BRONZE,CLOTH)
				for d:float in S:band(x,.59*d,.062,.102,.033,BRASS,METAL)
			elif n==6:
				for j in 9:band(.78*sin(j*PI/8.),-.78*cos(j*PI/8.),.043,.072,.031,BRASS,METAL)
		elif i==1:
			box(0.,.54,-.58,1.65,1.08,.33,BEAM,WOOD)
			box(0.,1.07,-.58,1.8,.112,.42,OAK,WOOD)
			for d:float in S:
				if d<0. and n==2:continue
				var x:=.48*d
				box(x,.79,-.39,.321 if d<0. else .19,.64,.04,WATER_BLUE if d<0. else ROSE,CLOTH)
				buckle(x,.79,-.334,d<0.)
		else:
			for d:float in S:
				box(.81*d,.824,-.68,.12,1.65,.18,BEAM,WOOD)
				box(.81*d,.12,-.68,.29,.24,.67,IRON,METAL)
			box(0.,1.72,-.68,1.79,.16,.23,OAK,WOOD)
			if n==4 or side==1:
				box(0.,.85,-.52,.094,1.65,.16,BRONZE,METAL)
				box(.0,1.009,-.457,.85,.297,.08,WATER_BLUE,METAL)
				for d:float in S:
					buckle(.48*d,1.466,-.545,d<0.)
					box(.48*d,1.553,-.58,.103,.31,.072,BRONZE,CLOTH)
				if side==1:band(.0,-.28,.0,.26,.37,IRON,METAL)
			else:
				for d:float in S:
					var x:=.48*d
					for j in 3:
						box(x-.053*d*j,1.2-.16*j,-.53,.543,.25,.075,IRON if j%2 else WATER_BLUE,METAL)
					jewel(x,1.2,-.439,.117,DARK)
					if side==0 or (n==3 and d<0.):jewel(x,1.2,-.356,.132,BRASS)
		return finish()

	func tool(i:int,n:int)->Mesh:
		if not i:
			if n==6:plate(.623)
			else:buckle(.0,.0,.0,n==4)
		elif n==4:
			band(.0,.0,-.17,.198,.34,IRON,METAL)
			band(.0,.0,-.029,.209,.058,BRASS,METAL)
		else:
			for d:float in S:
				box(.136*d,.0,.0,.06,.321,.076,BRASS,METAL)
				box(.0,.136*d,.0,.26,.06,.076,BRASS,METAL)
		return finish()
