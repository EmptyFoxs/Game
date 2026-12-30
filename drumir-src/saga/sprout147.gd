extends RefCounted

const ID:=147
const REGION:=33
const KEY:=588
const SITES:=["shoot147_shield","shoot147_spout","shoot147_basin"]
const OFFSETS:=[Vector2(-7.4,10.5),Vector2(7.7,8.15),Vector2(0.,6.)]
const AFTER:=["Йаванна унесла семена. У стены сушат новые стручки.","Вода пошла по пеплу. У стены зацвела роща Приблуды."]
const SHADE:=1
const WATERED:=2
const BOTH:=SHADE|WATERED
# Each actuator has three settings: untouched, facing the beds or away.
# The upper pair of bits retains the two misaligned states over a save.
const GLARE:=SHADE<<2
const LEAK:=WATERED<<2

static func valid(n:int)->bool:
	return n>=0 and n<16 and (n&(n>>2))==0

static func applies(s)->bool:
	return s.current()==ID and not s.tracing and not s.oath and not s.scout

static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready()

static func stage(s)->int:return s.witness.progress.get(KEY,0)

static func guide(s)->int:
	var n:=stage(s)
	var watch:int=s.witness.history.get(s.witness.Ladder.KEY,[REGION,"city",0])[2]
	if n==BOTH:
		var trail:int=s.witness.history.get(s.witness.Tackle.KEY,[REGION,"city",watch])[2]
		return 2*trail
	if n&GLARE:return 0
	if n&LEAK:return 1
	if n&SHADE:return 1
	if n&WATERED:return 0
	return watch

static func target(w)->Vector2:
	var job:=guide(w.g.saga)
	var inside:=Vector2((1-job*2)*1.56,0.) if job!=2 else Vector2.ZERO
	if job==0 and stage(w.g.saga)==BOTH:inside.x=-1.56
	return w.center(REGION)+OFFSETS[job]+inside

static func hint(s)->String:
	var n:=stage(s)
	if n==BOTH:return "Обойди щит снаружи и сними стручок для города или открой каменную чашу у стены для рощи."
	if n&GLARE:return "Щит отбрасывает тень в поле. Обойди росток и наклони щит со стороны желоба."
	if n&LEAK:return "Вода уходит в золу. Обойди желоб и поверни носик со стороны щита."
	if n&SHADE:return "Росток в тени. Подойди к восточному желобу со стороны щита и направь воду к корням."
	if n&WATERED:return "Корни напились. Подойди к западной грядке со стороны желоба и наклони щит."
	return "Встань между грядками. Слева наклони обломок щита над ростком, справа поверни желоб к корням."

static func anchors(w,k:Vector2i,center:Vector2,spots:Array,objects:Array):
	if k!=w.data.CELLS[REGION]:return
	for j in SITES.size():
		spots.append(OFFSETS[j])
		objects.append({"key":SITES[j],"kind":"sprout147","title":"Грядка у стен","pos":center+OFFSETS[j],"job":j})

static func visible(s,_item:Dictionary)->bool:
	return live(s) or s.witness.history.has(KEY)

static func create(w,_item:Dictionary,holder:Node3D):
	var sprout:=MeshInstance3D.new()
	sprout.name="AshGarden"
	sprout.material_override=w.scenery._style(false)
	sprout.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(sprout)

static func refresh(s,item:Dictionary):
	var state:int=16+s.witness.history[KEY][2] if s.witness.history.has(KEY) else stage(s)
	if state==item.get("garden_state",-1):return
	item.garden_state=state
	if state==16:item.title=["Стручки для посева","Родник у стены","Сушилка семян"][item.job]
	elif state==17:item.title=["Роща Приблуды","Цветущий берег","Вода у корней"][item.job]
	elif state==BOTH:item.title=["Собрать семена","Осмотреть желоб","Напоить рощу"][item.job]
	elif item.job==0:item.title="Проверить тень" if state&SHADE else "Наклонить щит"
	elif item.job==1:item.title="Проверить струю" if state&WATERED else "Повернуть желоб"
	else:item.title="Каменная чаша"
	item.node.get_node("AshGarden").mesh=Art.new().model(item.job,state)

static func use(w,item:Dictionary):
	var s=w.g.saga
	if not live(s):
		if visible(s,item):w.g.note(AFTER[s.witness.history[KEY][2]],5.)
		return
	var n:=stage(s)
	if n==BOTH and (item.job==2 or (item.job==0 and w.pos().x<item.pos.x-.5)):
		var result:=int(item.job==2)
		s.witness.progress.erase(KEY)
		s.witness.history[KEY]=[REGION,"city",result]
		s.signal_event("gather",REGION,item.key)
		w.g.trail.speech.say(w.g.trail,AFTER[result],"Йаванна")
		if s.ready():s.open()
		w.g.save_game()
		return
	if item.job!=2 and n!=BOTH:
		var direction:float=(w.pos().x-item.pos.x)*(1-2*item.job)
		var bit:=1<<int(item.job)
		if absf(direction)>.5:
			var adjusted:=(n&~(bit|(bit<<2)))|(bit if direction>0. else bit<<2)
			if n!=adjusted:
				s.witness.progress[KEY]=adjusted
				w.g.save_game()
	w.g.note(hint(s),5.)

class Art extends "res://craft24/geometry.gd":
	# Scatter uses its own finish slots. Only leaves and petals sway.
	const TIMBER:=2
	const PLATE:=6
	const GREEN:=10
	const BLOOM:=12
	const POOL:=5

	func plant(at:Vector3,h:float,growing:bool,flower:bool):
		var top:=at+Vector3(.085,h,.042)
		rod(at,top,.031,Color("7c9b38"),GREEN,5,.013)
		for j in 6:
			var d:=X.rotated(U,2.4*j)
			var axis:=d.cross(U)*h*.116
			var root:=at.lerp(top,.24+.095*j)
			var rib:=root+(d*.32+U*.18)*h
			var tip:=root+(d*.49+U*(.31 if growing else -.13))*h
			var col:=Color("9cc738") if growing else Color("d69445")
			for sign_x in S:
				var cuff:Vector3=rib+axis*sign_x-U*h*.075
				face([root,cuff,rib],col.darkened(.22),GREEN)
				face([rib,cuff,tip],col.lightened(.06*j),GREEN)
		if flower:
			for j in 7:
				var dir:=X.rotated(U,TAU*j/7.)
				var edge:=top+dir*.126+U*.057
				var wing:=dir.cross(U)*.067
				face([top,edge+wing,top+dir*.21+U*.128,edge-wing],Color("ffd6a7") if j%2 else Color("fffada"),BLOOM)
			jewel(top.x,top.y+.08,top.z,.074,BRASS,POOL)

	func shade(turn:int):
		var foot:=-X*.48
		var tip:=foot+U*.93+X*.45*turn
		for z in S:
			rod(foot+Z*z*.33,tip+Z*z*.33,.041,OAK,TIMBER,6)
		var radius:=Vector3(.38*turn,.19,.0) if turn!=0 else U*.41
		for j in 9:
			var a:=TAU*j/9.
			var b:=TAU*(j+1)/9.
			var left:=tip+radius*cos(a)+Z*.49*sin(a)
			var right:=tip+radius*cos(b)+Z*.49*sin(b)
			face([tip+U*.09,left,right],Color("386e69") if j%2 else Color("275152"),PLATE)
			rod(left,right,.032,BRASS,PLATE,5)
		jewel(tip.x,tip.y+.105,0.,.102,BRASS,PLATE)

	func spout(turn:int):
		var head:=Vector3(.75,.68,0.)
		var out:=head-U*.21+(-X*.68*turn if turn else Z*.65)
		var wall:=Z if turn else X
		ashlar(head-U*.35,Vector3(.23,.34,.23),.055,STONE_GREY,STONE)
		for z in S:
			rod(head+wall*.12*z,out+wall*.12*z,.061,OAK,TIMBER,5)
		rod(head-U*.045,out-U*.045,.135,BEAM,TIMBER,5)
		if turn:
			rod(head+U*.056,out+U*.056,.072,Color("64dcf8"),POOL,6)
			rod(out+U*.056,out-U*.37,.043,Color("a0e7eb"),POOL,6)
			stone(out-U*.39,Vector3(.32,.038,.28),Color("498cbc"),POOL,9)

	func model(job:int,state:int)->Mesh:
		rng.seed=147+job
		var n:=state if state<16 else BOTH
		stone(U*.012,Vector3(.94,.1,.7),Color("5e4c50"),STONE,11)
		for j in 7:
			var p:=X.rotated(U,j*TAU/7.)*Vector3(.86,0.,.65)
			stone(p+U*.062,Vector3(.18,.12,.14),vary(STONE_GREY),STONE,6)
		if job==0:shade(1 if n&SHADE else (-1 if n&GLARE else 0))
		if job==1:spout(1 if n&WATERED else (-1 if n&LEAK else 0))
		if job==2:
			ring(0.,0.,.09,.39,.41,.54,STONE_GREY,STONE,12)
			band(0.,0.,.41,.55,.055,BRONZE,PLATE,12)
			band(0.,0.,.462,.47,.02,Color("6bc8e0") if n&WATERED else SOOT,POOL if n&WATERED else STONE,12)
			if state==16:
				for x in S:rod(X*x*.65,X*x*.65+U*.92,.041,BEAM,TIMBER,6)
				rod(-X*.76+U*.93,X*.76+U*.93,.047,OAK,TIMBER,6)
				for j in 7:
					var p:=Vector3(.16*(j-3),.92,0.)
					rod(p,p-U*rng.randf_range(.18,.38),.069,vary(BRASS),BLOOM,5,.024)
		else:
			var healthy:=bool(n&(1<<job))
			plant(U*.1+Z*.16,.7 if healthy else .48,healthy,n==BOTH)
		if state==17:
			for j in 5:
				var root:=X.rotated(U,TAU*j/5.)*.65+U*.08
				plant(root,rng.randf_range(.54,1.08),true,j%2==0)
		return finish()
