extends RefCounted

const ID:=213
const REGION:=16
const KEY:=852
const TRACE:=853
const SITES:=["hearth213_coals","hearth213_niche","hearth213_shutter","hearth213_block","hearth213_birch","hearth213_pine"]
const HOUSE:=[Vector2(0.,.89),Vector2(2.19,-.62),Vector2(-2.53,-.87)]
const AFTER:=[
	"За каменной стенкой огонь ровный. В тени ветвей под нишей слышен стук.",
	"Гости греются у очага. Из-под пола доносится стук."
]
const SIGNS:=[
	"Из расколотой чурки вышла долгая лучина. На имя Лаита она отзывается искрами.",
	"Смола пропитала бересту. Мастер оставил у колоды запас растопки для соседей."
]

# House: draft visible, shutter unlatched, shutter bolted, brazier in hand.
# City: one bit per bark, 4 for an axe raised over an untouched block.
static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n>=0 and n<=4
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func hint(s)->String:
	if s.tracing:return [
		"У кузницы занеси топор над колодой. Или сними кору с двух поленниц.",
		"Береста есть. Сними смолистую кору с сосны.",
		"Смола есть. Сними светлую бересту.",
		"На колоде заверни смолистую кору в бересту.",
		"Ударь, когда лезвие окажется над зарубкой на чурке."
	][stage(s,TRACE)]
	return [
		"В старом доме подуй на угли в жаровне.",
		"Неси жаровню вправо или закрой ставню слева.",
		"От ставни двигайся вдоль рамы к латунной скобе и опусти засов.",
		"Сквозняка нет. Установи очаг посреди дома.",
		"Укрой жаровню в правой нише или верни на подставку."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if s.tracing:return SITES[[3,5,4,3,3][stage(s,TRACE)]] if l.kind=="city" else "exit"
	if l.kind=="city":return "house"
	return SITES[[0,0,2,0,1][stage(s)]] if l.kind=="house" else "exit"

static func title(i:int,n:int,side:int)->String:
	if side>=0:return ["Зола" if side==0 else "Общий очаг","Тихий очаг" if side==0 else "Ниша","Ставня","Лучина" if side==0 else "Растопка","Берёза","Сосна"][i]
	match i:
		0:return ["Раздуть угли","Взять жаровню","Сквозняк","Поставить очаг","Вернуть жаровню"][n]
		1:return "Укрыть огонь" if n==4 else "Каменная ниша"
		2:return ["Ставня","Взять за ручку","Тяни к скобе","Засов","Ставня"][n]
		3:return ["Занести топор","Нужна смола","Нужна береста","Свернуть кору","Целься в зарубку"][n]
		4:return "Берёза" if n&1 else "Снять бересту"
		_:return "Сосна" if n&2 else "Снять смолу"

static func place(l,i:int)->Vector2:
	if i<3:return HOUSE[i]
	# Use the actual forge door as the workshop yard's origin in each city layout.
	var center:Vector2=l.sites["forge"].pos
	for r:float in [3.,4.8,6.6,8.4,10.2,12.]:
		for j in 24:
			var p:=center+Vector2.from_angle((j+8*(i-3))*TAU/24.)*r
			if not l.valid(p,.81):continue
			var clear:=true
			for k in l.sites:
				if k.begins_with("citizen") or k.begins_with("guard") or k.begins_with("neighbor_") or k=="merchant1":continue
				if l.sites[k].pos.distance_to(p)<2.68:
					clear=false
					break
			if clear and not l.nav.plan(l.data.start,p).is_empty():return p
	return Vector2.INF

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","house"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var k:=KEY if l.kind=="house" else TRACE
	var n:=stage(s,k)
	var side:=result(s,k)
	for i in (range(3) if k==KEY else range(3,6)):
		var key:String=SITES[i]
		if side<0 and (not live(s) or k!=job(s)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:=place(l,i)
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
			if i in [0,2,3]:
				var part:=MeshInstance3D.new()
				part.mesh=Art.new().part(i)
				# The town cutaway hides walls near the hero. Keep the hand tools readable.
				var tool:=StandardMaterial3D.new()
				tool.vertex_color_use_as_albedo=true
				part.material_override=tool if i==3 else node.material_override
				part.cast_shadow=node.cast_shadow
				node.add_child(part)
				l.sites[key].part=part
				if i==0:
					var pan:=MeshInstance3D.new()
					pan.mesh=Art.new().pan()
					pan.material_override=tool
					pan.cast_shadow=node.cast_shadow
					node.add_child(pan)
					l.sites[key].pan=pan
		var item:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if item.state==mark:continue
		item.state=mark
		item.title=title(i,n,side)
		item.node.mesh=Art.new().build(i,n,side)
		item.age=0.
		item.aligned=false
		if i==0:
			item.part.visible=side<0 and n in [1,2,3]
			item.pan.visible=side<0 and n==4
			item.part.position.y=.69
			if side==1:
				for sign_x:float in [-1.,1.]:
					var guest:Node3D=l.streets._actor("citizen",item.pos+Vector2(1.12*sign_x,.41),-sign_x*1.95)
					guest.reparent(item.node)
		if i==2:item.part.position.z=.69 if n==3 or side==1 else -.44
		if i==3:
			item.part.visible=n==4
			item.part.position=Vector3(.54,1.68,0.)

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	if s.tracing:
		if l.kind!="city" or not l.sites.has(SITES[3]):return
		var block:Dictionary=l.sites[SITES[3]]
		if not block.part.visible or not l.near(SITES[3]):
			block.aligned=false
			return
		block.age+=dt
		var offset:=cos(float(block.age)*2.25)
		block.part.position=Vector3(.54*offset,1.68,0.)
		block.aligned=absf(offset)<.41
		block.title="Руби!" if block.aligned else "Целься в зарубку"
		return
	if l.kind!="house" or not l.sites.has_all(SITES.slice(0,3)):return
	var smoke:Dictionary=l.sites[SITES[0]]
	var n:=stage(s)
	if n==4:
		var at:Vector2=l._pos()-smoke.pos
		smoke.pan.position=Vector3(at.x+.65,1.05,at.y+.09)
		return
	smoke.age+=dt
	smoke.part.rotation.z=(-.87 if n in [1,2] else 0.)+.08*sin(smoke.age*4.)
	if n!=2:return
	var shutter:Dictionary=l.sites[SITES[2]]
	var delta:Vector2=l._pos()-shutter.pos
	shutter.part.position.z=clampf(delta.y-.39,-.44,.69) if absf(delta.x)<.85 else -.44
	shutter.aligned=shutter.part.position.z>.48 and delta.y<1.34
	shutter.title="Опустить засов" if shutter.aligned else "Тяни к скобе"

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
	if k==KEY:s.signal_event("room",REGION,"house")
	else:s.signal_event("landmark",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Оркус")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.danger() or l.g.hp<=0.:return
	if l.kind!=("house" if i<3 else "city"):return
	var s=l.g.saga
	var k:=KEY if i<3 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	var item:Dictionary=l.sites[key]
	if i==0 and n==0:advance(l,1)
	elif i==0 and n==3:finish_job(l,1)
	elif i==0 and n==1:advance(l,4)
	elif i==0 and n==4:advance(l,1)
	elif i==1 and n==4:finish_job(l,0)
	elif i==2 and n==1:advance(l,2)
	elif i==2 and n==2 and item.aligned:advance(l,3)
	elif i>3:advance(l,(n&3)|(i-3))
	elif i==3:
		if n==3:finish_job(l,1)
		elif item.part.visible and item.aligned:
			l.g.sound.play("parry")
			finish_job(l,0)
		elif n==0:advance(l,4)
		elif n==4:l.g.note("Лезвие скользнуло мимо. Дождись зарубки и повтори удар.",5.)
		else:l.g.note(hint(s),6.)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func bowl(h:float):
		ring(0.,0.,h,.24,h+.19,.43,IRON,METAL)
		band(0.,0.,h+.19,.44,.05,BRONZE,METAL)
		for j in 7:
			var a:=TAU*j/7.
			jewel(.23*cos(a),h+.24,.23*sin(a),.124,FIRE if j%2 else ROSE,LIGHT)

	func pan()->Mesh:
		bowl(0.)
		return finish()

	func flame(h:float):
		for d:float in S:
			rod(U*h-X*d*.22,U*(h+.59)+X*d*.24,.066,BEAM,WOOD)
			ring(.11*d,0.,h,.16,h+(.64 if d>0. else .46),.01,FIRE,LIGHT)
		ring(0.,.13,h,.14,h+.39,.01,IVORY,LIGHT)

	func part(i:int)->Mesh:
		rng.seed=2130+i
		match i:
			0:
				for j in 7:
					var w:=.067+j*.018
					stone(U*(.04+j*.19)+X*.078*sin(j*1.6),Vector3(w,.14,w),IVORY.lerp(STONE_GREY,j*.11),CLOTH,6)
			2:
				for j in 5:box(0.,.81,.22*j-.44,.12,1.49,.21,OAK if j%2 else BEAM,WOOD)
				for d:float in S:box(.072,.82+d*.49,0.,.1,.11,1.11,IRON,METAL)
				box(.17,.79,.32,.29,.085,.18,BRASS,METAL)
			3:
				rod(Z*.86+U*.33,-Z*.14,.059,OAK,WOOD)
				box(0.,0.,0.,.19,.19,.32,IRON,METAL)
				box(0.,-.17,0.,.057,.19,.43,IVORY,METAL)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=2130+i
		match i:
			0:
				band(0.,0.,.025,.65,.14,STONE_GREY)
				band(0.,0.,.165,.48,.265,SOOT)
				if n!=4 and side!=0:bowl(.43)
				if side==1:flame(.68)
			1:
				ashlar(U*.17,Vector3(.62,.17,.57),.048,STONE_GREY,STONE)
				for j in 4:
					ashlar(Vector3(-.52,.49+j*.29,0.),Vector3(.15,.14,.56),.039,vary(STONE_GREY),STONE)
					ashlar(Vector3(.08,.49+j*.29,-.46),Vector3(.45,.14,.1),.039,vary(STONE_GREY),STONE)
				if side==0:
					bowl(.34)
					flame(.59)
			2:
				for d:float in S:
					box(0.,.85,.58+d*.58,.16,1.7,.13,BEAM,WOOD)
					box(0.,.85+.794*d,.05,.18,.15,2.51,BEAM,WOOD)
				box(.15,.73,1.16,.26,.34,.19,BRASS,METAL)
				if n==3 or side==1:box(.245,.75,.94,.12,.13,.81,IRON,METAL)
			3:
				band(0.,0.,0.,.54,.61,BEAM,WOOD)
				band(0.,0.,.61,.51,.025,OAK,WOOD)
				if side==1:
					for j in 5:box(-.22+.11*j,.71,0.,.095,.14,.63,IVORY if j%2 else OAK,WOOD)
				elif side==0:
					for d:float in S:box(.24*d,.82,0.,.16,.36,.48,IVORY,WOOD)
					rod(U*.65+Z*.26,U*1.41-X*.12+Z*.25,.044,BRASS,WOOD)
				else:
					band(0.,0.,.635,.247,.54,OAK,WOOD)
					box(0.,1.19,0.,.076,.045,.5,IVORY,WOOD)
			_:
				for j in 3:
					for a in (3-j):
						var p:=Vector3((a-1.+j*.5)*.39,.2+j*.34,0.)
						rod(p-Z*.59,p+Z*.59,.187,IVORY if i==4 else BEAM,WOOD,9)
						rod(p+Z*.58,p+Z*.61,.153,OAK,WOOD,9)
				if side<0 and not (n&(i-3)):box(0.,1.11,.19,.19,.061,.72,IVORY if i==4 else BRASS,WOOD)
		return finish()
