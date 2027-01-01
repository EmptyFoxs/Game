extends RefCounted

const ID:=189
const REGION:=35
const KEY:=756
const TRACE:=757
const SITES:=["chain189_horn","chain189_drum","chain189_arch","chain189_pawl","chain189_ring","chain189_bar"]
const AFTER:=[
	"От горна до барабана дошёл ровный стук колёс. Под аркой прошла первая тройка.",
	"Лилим отвела псов от колеи. Головная повозка прошла под поднятой поперечиной."
]
const SIGNS:=[
	"Цепь провисла. Зажатая повозка вышла без сломанной оси.",
	"Цепь псов зацеплена за боковое кольцо. За поворотом свободно."
]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=6) or (k==TRACE and n<=4))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready() and result(s,TRACE if s.tracing else KEY)<0
static func victory(s):
	if applies(s) and not stage(s) and result(s,KEY)<0 and s.g.siege.won and s.g.siege.region==REGION and not s.g.siege.defending:
		s.witness.progress[KEY]=1

static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return -1
	if l.kind=="city":return KEY
	if l.kind=="dungeon" and not l.level and not l.vault and not l.annex and l.sites.has_all(["secret","chest"]):return TRACE
	return -1

static func hint(s)->String:
	if s.tracing:
		var l=s.g.locals
		if room(l)!=TRACE or not l.done("secret"):return "Открой решётку Застывшего караула на первом ярусе."
		return ["Ослабь цепь рычагом или перекинь цепь псов на кольцо.",
			"Для повозки отпусти ещё одно звено рычагом.",
			"Два звена свободны. Выбей чеку у арки.",
			"Три звена провисли. Подтяни одно кольцом.",
			"У кольца поймай провис цепи и затяни петлю."][stage(s,TRACE)]
	return ["У Лилим начни штурм. Разбей ворота и удержи знамя.",
		"Позови возниц горном или подведи повозку к арке вручную.",
		"У барабана ударь по золотой метке дважды в такт.",
		"Следующий взмах! Ударь ещё раз на золотой метке.",
		"Повозки в строю. Открой путь у арки.",
		"Встань на левый край золотой колеи. Толкай повозку вправо.",
		"Колёса под аркой. Вынь стопор и пропусти людей."][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION:return ""
	if s.tracing:
		if l.kind=="city":return "dungeon"
		if room(l)!=TRACE:return "exit"
		if not l.done("secret"):return "secret"
		return SITES[[3,3,5,4,4][stage(s,TRACE)]]
	if room(l)!=KEY:return "exit"
	if not stage(s):return "companion"
	return SITES[[0,0,1,1,2,2,2][stage(s)]]

static func labels(k:int,n:int,side:int)->Array:
	if k==TRACE:
		if side>=0:return ["Рычаг","Кольцо","Свободная ось" if side==0 else "Псы на цепи"]
		return ["Ослабить",["Накинуть","Подтянуть","Подтянуть","Подтянуть","Ждать провиса"][n],"Выбить чеку" if n==2 else "Чека"]
	if side>=0:return ["Горн","Барабан","Колонна" if not side else "Повозка"]
	return ["Трубить","Барабан",["Арка","Толкать","Толкать","Толкать","Дать ход","К колее","Снять стопор"][n]]

static func install(l):
	var k:=room(l)
	if k<0:return
	var s=l.g.saga
	var n:=stage(s,k)
	var side:=result(s,k)
	if side<0 and (not s.active or not applies(s) or (k==KEY and n==0)):return
	var keys:=SITES.slice(0,3) if k==KEY else SITES.slice(3)
	var points:Array=[]
	if k==TRACE and not l.sites.has_all(keys):
		points=s.witness.Lock148.around(l,[l.sites.secret.pos,l.data.start,l.sites.chest.pos],SITES)
		if points.size()!=3:return
	var names:=labels(k,n,side)
	for j in 3:
		var key:String=keys[j]
		var i:=j if k==KEY else j+3
		if not l.sites.has(key):
			var p:Vector2=s.witness.Unicorn188.spot(l,j) if k==KEY else points[j]
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material if k==KEY else l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			var part:=MeshInstance3D.new()
			node.add_child(part)
			# The city cutaway hides props between the camera and hero. Keep the moving cue visible.
			if i in [1,4]:
				var brass:=StandardMaterial3D.new()
				brass.vertex_color_use_as_albedo=true
				brass.roughness=.35
				brass.emission_enabled=true
				brass.emission=Color("c27923")
				part.material_override=brass
			else:part.material_override=node.material_override
			part.cast_shadow=node.cast_shadow
			part.mesh=Art.new().part(i)
			l.sites[key]={"node":node,"pos":p,"key":key,"part":part}
		var item:Dictionary=l.sites[key]
		if item.get("mark",[])==[n,side]:continue
		item.mark=[n,side]
		item.title=names[j]
		item.node.mesh=Art.new().model(i,n,side)
		item.phase=0.
		item.open=false
		item.part.visible=side<0 and ((i==1 and n in [2,3]) or (i==4 and n==4))
		item.part.position=Vector3(0.,1.5,-.19 if k==KEY else 0.)
		if i==2:
			item.part.visible=true
			item.part.position=Vector3(.95 if n==6 or side>=0 else -.95,0.,.36)
		if i==5:
			item.part.visible=side!=0
			item.part.position.y=1.35-.22*minf(n,3) if side<0 else 1.39

static func change(l,k:int,n:int,side:int=-1):
	var s=l.g.saga
	var line:String
	if side<0:
		s.witness.progress[k]=n
		line=hint(s)
	else:
		s.witness.progress.erase(k)
		s.witness.history[k]=[REGION,l.kind,side]
		if k==KEY:s.signal_event("siege",REGION,"attack")
		else:s.signal_event("secret",REGION,"")
		line=AFTER[side] if k==KEY else SIGNS[side]
		l.g.trail.speech.say(l.g.trail,line,"Лилим")
	install(l)
	l.g.note(line,6.)
	l.g.save_game()
	if side>=0 and s.ready():s.open()

static func tick(l,dt:float):
	var k:=room(l)
	if k<0 or l.g.page!="" or l.g.hp<=0.:return
	var s=l.g.saga
	if not live(s) or s.tracing!=(k==TRACE):return
	var n:=stage(s,k)
	var key:String=SITES[4 if k==TRACE else (2 if n==5 else 1)]
	if not l.sites.has(key):return
	var item:Dictionary=l.sites[key]
	var support:int=result(s,752)
	if k==KEY and n==5:
		var offset:Vector2=l._pos()-item.pos
		var cart:Node3D=item.part
		# Keep pressure from behind. Walking ahead or across the tracks never pulls the cart.
		if absf(offset.y-1.1)>(.63 if support==1 else .46):return
		if offset.x<cart.position.x-.42 or offset.x>cart.position.x+.32:return
		cart.position.x=maxf(cart.position.x,minf(offset.x+.15,cart.position.x+dt*6.5))
		if cart.position.x>=.84:change(l,KEY,6)
		return
	if (k==KEY and n in [2,3]) or (k==TRACE and n==4):
		var rate:=2.6 if k==KEY else 3.8
		item.phase+=dt
		var arc:=cos(TAU*item.phase/rate)
		item.part.position.y=(1.94+.46*arc) if k==KEY else (1.72+.33*arc)
		var gap:float=.51 if k==KEY and support==0 else .36
		item.open=arc<(-1.+gap if k==KEY else -.74)
		if k==TRACE:
			item.title="Стянуть!" if item.open else "Ждать провиса"
		else:
			item.title="Удар!" if item.open else "Ждать взмаха"
			if n==3 and item.phase>=rate:change(l,KEY,2)

static func use(l,key:String):
	var i:=SITES.find(key)
	var k:=room(l)
	if k<0 or i<0 or (i>=3)!=(k==TRACE) or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or s.tracing!=(k==TRACE):return
	var n:=stage(s,k)
	if k==TRACE:
		if not l.done("secret"):l.g.note(hint(s),6.)
		elif i==3 and n<3:change(l,k,n+1)
		elif i==3 and n==4:change(l,k,1)
		elif i==4 and n==0:change(l,k,4)
		elif i==4 and n==4 and l.sites[key].open:change(l,k,0,1)
		elif i==4 and n in [1,2,3]:change(l,k,n-1)
		elif i==5 and n==2:change(l,k,0,0)
		else:l.g.note(hint(s),6.)
	elif i==0 and n in [1,5]:change(l,k,2)
	elif i==1 and n in [2,3] and l.sites[key].open:change(l,k,n+1)
	elif i==1 and n==3:change(l,k,2)
	elif i==2 and n in [1,2,3]:change(l,k,5)
	elif i==2 and n in [4,6]:change(l,k,0,int(n==6))
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func part(i:int)->Mesh:
		if i==2:
			box(0.,.47,0.,.76,.33,.94,OAK,WOOD)
			band(0.,0.,.64,.31,.37,IVORY,CLOTH)
			for d:float in S:
				for z:float in S:rod(X*.34*d+U*.26+Z*.31*z,X*.47*d+U*.26+Z*.31*z,.24,IRON,METAL,10)
		elif i==5:
			box(0.,0.,0.,.17,.67,.13,BRASS,METAL)
		else:jewel(0.,0.,0.,.18,BRASS,LIGHT)
		return finish()

	func model(i:int,n:int,side:int)->Mesh:
		rng.seed=1890+i
		if i in [2,5]:
			for d:float in S:
				box(d*.93,.98,-.27,.26,1.96,.34,STONE_GREY)
				box(d*.93,1.92,-.27,.39,.18,.44,BRONZE,METAL)
			box(0.,2.07,-.27,2.37,.22,.41,IVORY)
			if i==2:
				box(0.,.03,1.1,2.75,.045,.55,BRASS,METAL)
				if side>=0:box(.78,1.53,.08,.59,.64,.1,ROSE if side else WATER_BLUE,CLOTH)
			else:
				for a in 10:
					var x:float=a*.18-.81
					var sag:=.16*minf(n,3) if side<0 else .23
					box(x,1.58-sag*(1.-x*x),.03,.21,.11,.09,BRASS if a%2 else IRON,METAL)
			return finish()
		for d:float in S:box(d*.31,.46,0.,.12,.92,.54,BEAM,WOOD)
		box(0.,.83,0.,1.1,.14,.69,OAK,WOOD)
		match i:
			0:
				rod(-X*.54+U*1.04,X*.57+U*1.46,.065,BRASS,METAL,10,.32)
				rod(X*.57+U*1.46,X*.6+U*1.47,.28,SOOT,METAL,10)
			1:
				band(0.,0.,.9,.49,.33,ROSE,CLOTH)
				band(0.,0.,1.23,.49,.055,IVORY,CLOTH)
				for d:float in S:rod(X*.5*d+U*.9,X*.5*d+U*1.4,.04,BRASS,METAL,7)
			3:
				rod(U*.95,U*1.55+X*(-.42+.28*minf(3,n)),.096,IRON,METAL,8)
				for a in 3:box((a-1)*.29,1.,.19,.21,.11,.11,BRASS if n>a else SOOT,METAL)
			4:
				for a in 12:
					var v:=Vector3.RIGHT.rotated(Z,TAU*a/12.)
					rod(U*1.39+.44*v,U*1.39+.44*v.rotated(Z,TAU/12.),.07,BRONZE,METAL,7)
		return finish()
