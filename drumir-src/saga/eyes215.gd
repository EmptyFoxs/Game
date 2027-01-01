extends RefCounted

const ID:=215
const REGION:=16
const KEY:=860
const TRACE:=861
const SITES:=["eyes215_tree","eyes215_grain","eyes215_perch","eyes215_slab","eyes215_well","eyes215_chute"]
const AFTER:=[
	"Золотой след лапок ведёт Лаита к Яслям.",
	"В новом гнезде лежит тёплое семечко Древа."
]
const SIGNS:=[
	"Плита поднята. Сквозь корни виден домашний очаг.",
	"Вода смыла глину. В каплях видна дорога к Яслям."
]

static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n>=0 and n<=4
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0
static func room(l)->bool:
	return l.active and l.region==REGION and l.kind=="dungeon" and not l.level and not l.vault and not l.annex and l.sites.has_all(["exit","secret","chest"])

static func hint(s)->String:
	if s.tracing:
		var l=s.g.locals
		if not room(l) or not l.done("secret"):return "Под Изначальным городом открой решётку тайника на первом ярусе."
		return [
			"Осмотри плиту у решётки. Под ней что-то шевелится.",
			"Возьми у колодца лом или направь сухой желоб к корням.",
			"Подсунь лом под плиту у корня.",
			"Встань на бронзовую пятку рычага и надави.",
			"У колодца открой верхний желоб. Вода сама промоет корень."
		][stage(s,TRACE)]
	return [
		"Понаблюдай за Древом или возьми зерно из мешка.",
		"Коснись Древа, когда птица взлетит, а её тень ещё сидит.",
		"Отнеси первое перо на насест и покажи Лаиту живую ветку.",
		"Насыпь зерно у Древа и отступи на синий камень.",
		"Постой на синем камне. Когда птица сядет, подбери семечко."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if not s.tracing:return SITES[[0,0,2,0,0][stage(s)]] if l.kind=="city" else "exit"
	if l.kind=="city":return "dungeon"
	if not room(l):return "exit"
	if not l.done("secret"):return "secret"
	return SITES[[3,4,3,3,4][stage(s,TRACE)]]

static func title(i:int,n:int,side:int)->String:
	if side>=0:return ["Живая ветка" if side==0 else "Гнездо","Пшено","Насест","Корень","Колодец","Жёлоб"][i]
	match i:
		0:return ["Следить за тенью","Жди взлёта","Древо","Насыпать зерно","Не спугни"][n]
		1:return "Взять зерно" if n<2 else "Пшено"
		2:return "Показать перо" if n==2 else "Насест"
		3:return ["Плита у корней","Корень","Поддеть плиту","Встань на пятку","Корень"][n]
		4:return "Открыть воду" if n==4 else "Взять лом" if n==1 else "Колодец"
		_:return "Повернуть желоб" if n in [1,2] else "Нижний желоб"

static func install(l):
	if not l.active or l.region!=REGION or not l.sites.has("exit") or (l.kind!="city" and not room(l)):return
	var s=l.g.saga
	var k:=KEY if l.kind=="city" else TRACE
	var n:=stage(s,k)
	var side:=result(s,k)
	var active:bool=side>=0 or (live(s) and k==job(s))
	var points:Array=[]
	if k==TRACE and active and not l.sites.has_all(SITES.slice(3)):
		points=s.witness.Lock148.around(l,[l.sites.secret.pos,l.data.start,l.sites.chest.pos],SITES)
		if points.size()!=3:return
	for j in 3:
		var i:=j if k==KEY else 3+j
		var key:String=SITES[i]
		if not active:
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,[4,1,2][j]) if k==KEY else points[j]
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material if k==KEY else l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
			if i==0:
				l.sites[key].birds=[]
				# The moving silhouettes are gameplay cues, outside the town cutaway.
				var feathers:=StandardMaterial3D.new()
				feathers.vertex_color_use_as_albedo=true
				for b in 2:
					var bird:=MeshInstance3D.new()
					bird.mesh=Art.new().bird(b==1)
					bird.material_override=feathers
					bird.cast_shadow=node.cast_shadow
					node.add_child(bird)
					l.sites[key].birds.append(bird)
		var it:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if it.state==mark:continue
		it.state=mark
		it.title=title(i,n,side)
		it.node.mesh=Art.new().build(i,n,side)
		it.age=0.
		it.landed=false
		if i==0:
			it.birds[0].position=Vector3(-.79,1.47,.22)
			it.birds[1].position=Vector3(.79,1.47,.22)
			it.birds[1].visible=side<0 and n<2
			if side==1:it.birds[0].position=Vector3(.19,.56,.62)
			if side==0:it.birds[0].visible=false

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	if s.tracing:
		if not room(l) or not l.sites.has(SITES[3]) or stage(s,TRACE)!=3:return
		var slab:Dictionary=l.sites[SITES[3]]
		slab.landed=l._pos().distance_to(slab.pos+Vector2.RIGHT*.48)<.22
		slab.title="Нажать рычаг" if slab.landed else "Встань на пятку"
		return
	if l.kind!="city" or not l.sites.has(SITES[0]):return
	var tree:Dictionary=l.sites[SITES[0]]
	var n:=stage(s)
	if n==1:
		tree.age=fmod(tree.age+dt,4.)
		var lead:=clampf((float(tree.age)-.46)/1.45,0.,1.)
		var echo:=clampf((float(tree.age)-1.43)/1.45,0.,1.)
		tree.birds[0].position.y=1.47+sin(PI*lead)
		tree.birds[1].position.y=1.47+sin(PI*echo)
		tree.landed=lead>.19 and echo==0.
		tree.title="Первый взлёт!" if tree.landed else "Жди взлёта"
	elif n==4:
		var quiet:bool=l._pos().distance_to(tree.pos+Vector2.RIGHT*1.05)<.37
		tree.age=minf(tree.age+dt,1.7) if quiet else 0.
		tree.birds[0].position=Vector3(-.79,1.47,.22).lerp(Vector3(.19,.38,.62),tree.age/1.7)
		tree.landed=tree.age>=1.7
		tree.title="Взять семечко" if tree.landed else "Не спугни"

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
	s.signal_event("city" if k==KEY else "secret",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Лаит")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.danger() or l.g.hp<=0.:return
	if (i<3 and l.kind!="city") or (i>=3 and not room(l)):return
	var s=l.g.saga
	var k:=KEY if i<3 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	if k==TRACE and not l.done("secret"):
		l.g.note(hint(s),6.)
		return
	var n:=stage(s,k)
	if i==0 and n==0:advance(l,1)
	elif i==0 and n==1 and l.sites[key].landed:advance(l,2)
	elif i==2 and n==2:finish_job(l,0)
	elif i==1 and n<2:advance(l,3)
	elif i==0 and n==3:advance(l,4)
	elif i==0 and n==4 and l.sites[key].landed:finish_job(l,1)
	elif i==3 and n==0:advance(l,1)
	elif i==4 and n==1:advance(l,2)
	elif i==3 and n==2:advance(l,3)
	elif i==3 and n==3 and l.sites[key].landed:finish_job(l,0)
	elif i==5 and n in [1,2]:advance(l,4)
	elif i==4 and n==4:finish_job(l,1)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func bird(shade:bool)->Mesh:
		rng.seed=2150
		var c:=SOOT if shade else IVORY
		stone(U*.16,Vector3(.28,.16,.16),c,CLOTH,8)
		stone(U*.32+X*.15,Vector3(.14,.14,.14),c,CLOTH,8)
		rod(U*.31+X*.25,U*.3+X*.41,.068,BRASS,METAL,5,.01)
		jewel(.19,.35,.127,.042,FIRE if shade else SOOT)
		for d:float in S:
			rod(U*.21+Z*.088*d,-X*.39+U*.27+Z*.235*d,.116,IRON if shade else WATER_BLUE,CLOTH,5,.022)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=2150+i
		match i:
			0:
				rod(Vector3.ZERO,U*1.92,.238,BEAM,WOOD,9,.102)
				for d:float in S:
					rod(Vector3.ZERO,X*.82*d+Z*.19,.19,BEAM,WOOD,7,.03)
					rod(U*.78,U*1.33+X*.63*d+Z*.21,.133,BEAM,WOOD,7)
					rod(U*1.33+X*.63*d+Z*.21,U*1.39+X*1.19*d+Z*.21,.098,OAK,WOOD,7,.032)
					rod(U*1.22,U*2.+X*.54*d-Z*.26,.1,BEAM,WOOD,7,.04)
					for j in 5:
						stone(U*(1.99+.36*sin(j*.83))+X*d*(.18+j*.18)-Z*.42,Vector3(.37,.31,.35),vary(PINE,.89,1.38),CLOTH,8)
					if side==0 and d<0.:
						for j in 3:jewel(-.57-j*.18,1.46,.22,.069,BRASS,LIGHT)
				if n==4 or side==1:
					band(.19,.62,.06,.42,.17,OAK,WOOD)
					for j in 7:jewel(.19+.21*sin(j),.26,.62+.22*cos(j),.063,BRASS)
					if n==4:band(1.05,0.,.044,.36,.063,WATER_BLUE,GLASS)
					else:ring(.19,.62,.23,.19,.43,.36,BEAM,WOOD)
			1:
				ring(0.,0.,0.,.43,.84,.31,IVORY,CLOTH)
				band(0.,0.,.72,.34,.06,ROSE,CLOTH)
				for j in 9:jewel(.18*sin(j),.85,.18*cos(j),.106,BRASS)
			2:
				band(0.,0.,0.,.42,.17,STONE_GREY)
				rod(U*.1,U*1.27,.09,OAK,WOOD)
				rod(U*1.27-X*.58,U*1.27+X*.58,.092,BEAM,WOOD)
				if side==0:rod(U*1.28,U*1.82+X*.17,.105,WATER_BLUE,CLOTH,6,.03)
			3:
				for d:float in S:
					rod(-X*.96+U*.12,X*.89+U*.14+Z*d*.49,.135,BEAM,WOOD,7)
					jewel(.57,.24,.41*d,.106,BRASS,LIGHT)
					if side==1:stone(X*.38+U*.33+Z*d*.43,Vector3(.25,.23,.15),PINE,CLOTH,7)
				ashlar(Vector3(-.38,.42 if side!=0 else .83,0.),Vector3(.53,.2,.58),.046,STONE_GREY,STONE)
				if n==3 or side==0:
					rod(-X*.64+U*(.67 if side==0 else .28),X*.48+U*(.11 if side==0 else .64),.066,IRON,METAL)
					band(.48,0.,.11 if side==0 else .61,.19,.09,BRASS,METAL)
			4:
				band(0.,0.,0.,.56,.64,STONE_GREY)
				band(0.,0.,.64,.43,.03,WATER_BLUE,GLASS)
				if n<2 and side<0:rod(-X*.52+U*.07,-X*.29+U*1.56,.075,IRON,METAL)
			5:
				var old:=start(Vector3.ZERO,PI*.5 if n==4 or side==1 else 0.)
				for d:float in S:box(0.,.42,.26*d,1.64,.35,.098,BEAM,WOOD)
				box(0.,.27,0.,1.63,.12,.45,OAK,WOOD)
				if side==1:box(0.,.35,0.,1.63,.09,.43,WATER_BLUE,GLASS)
				frame=old
		return finish()
