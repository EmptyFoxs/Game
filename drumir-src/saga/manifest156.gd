extends RefCounted

const ID:=156
const KEY:=624
const REGION:=3
const SITES:=["manifest156_sheet","manifest156_whole","manifest156_broken","manifest156_cart"]
const RETURN_NOTE:=["Печать цела. Улики у Стаса.","Чары сняты. Проводник на свободе."]
const AFTER:=[
	"Стас опечатал партию. По клейму полка нашли склад, а под сургучом — план водосброса над каньоном.",
	"В тисках остались обломки. Чары спали, и освобождённый проводник показал Стасу водосброс над каньоном."
]

static func valid(n:int)->bool:return n in [0,1,2,3,7,15]

static func stage(s)->int:
	var n:int=s.witness.progress.get(KEY,0)
	return n if valid(n) else 0

static func live(s)->bool:
	return s.active and s.current()==ID and not s.tracing and not s.oath and not s.scout and not s.receipt and not s.ready() and not s.witness.history.has(KEY)

static func in_room(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==REGION and l.level==0 and not l.vault and not l.annex

static func hint(s)->String:
	match stage(s):
		0:return "В Западной арке под Потерянным городом сравни целый ящик с разбитым. Начни с любого."
		1:return "Под пломбой две скобы. Проверь, что осталось у тисков в разбитом ящике."
		2:return "На сколе следы чар. Сними оттиск с целого ящика."
		3:return "Номера совпали. Вскрой двойную печать на накладной." + (" Под медной петлёй спрятан знак полка." if s.witness.history.has(621) else "")
		7:return "Накладная вскрыта. Забери партию ошейников со стойки."
	return "Отвези ошейники к целому ящику как улику или раздави их в тисках у разбитого. На стойке груз можно оставить."

static func route(l)->String:
	if not in_room(l) or not l.sites.has_all(SITES) or not live(l.g.saga):return ""
	return SITES[{0:1,1:2,2:1,3:0,7:3,15:1}[stage(l.g.saga)]]

static func positions(l)->Array[Vector2]:
	var anchors:=[l.sites.chest.pos,l.sites.secret.pos,l.data.start,l.sites.exit.pos]
	for i in 4:
		var points:Array[Vector2]=l.g.saga.witness.Lock148.around(l,anchors)
		if points.size()==4:return points
		anchors.append(anchors.pop_front())
	return []

static func title(i:int,n:int,side:int)->String:
	if side==0:return ["План водосброса","Улики под печатью","Пустые тиски","Стойка"][i]
	if side==1:return ["Путь проводника","Снятые пломбы","Обломки ошейников","Стойка"][i]
	if n==15:return ["Знак полка","Опечатать улики","Сломать ошейники","Вернуть груз"][i]
	return ["Вскрыть печать" if n==3 else "Накладная","Оттиск снят" if n&1 else "Целый ящик","След чар" if n&2 else "Разбитый ящик","Забрать груз" if n==7 else "Стойка"][i]

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"dungeon",-1])[2]
	if side<0 and not live(s):
		for k in SITES:
			if not l.sites.has(k):continue
			if l.target==k:l.stop()
			l.sites[k].node.queue_free()
			l.sites.erase(k)
		return
	var n:=stage(s)
	if not l.sites.has_all(SITES):
		var points:=positions(l)
		if points.size()!=4:return
		for i in 4:
			var key:String=SITES[i]
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(points[i].x,0.,points[i].y)
			node.material_override=l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"key":key,"node":node,"pos":points[i],"state":-1}
	for i in 4:
		var item:Dictionary=l.sites[SITES[i]]
		var mark:=n|((side+1)<<5)
		if item.state==mark:continue
		item.title=title(i,n,side)
		item.node.mesh=Art.new().build(i,n,side)
		item.state=mark
		if i!=3:continue
		var cargo=item.node.get_node_or_null("Load")
		if cargo==null:
			cargo=MeshInstance3D.new()
			cargo.name="Load"
			cargo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			cargo.material_override=l.hollows._material
			cargo.mesh=Art.new().build(4,0,-1)
			item.node.add_child(cargo)
		cargo.visible=side<0
		cargo.position=Vector3.UP*.35
		tick(l,0.)

static func tick(l,dt:float):
	if not in_room(l) or not l.sites.has(SITES[3]) or stage(l.g.saga)!=15:return
	var item:Dictionary=l.sites[SITES[3]]
	var rack=item.node
	var cargo=rack.get_node("Load")
	var p:Vector2=l._pos()
	var last:Vector2=item.get("last",p)
	item.last=p
	var start:Vector2=l.g.xz(cargo.position+rack.position)
	# Follow the previous wheel position. When the drawbar grazes a corner,
	# roll towards the previous footstep before rounding it with the hero.
	var next:=p+(start-p).limit_length(.76)
	if dt<=0.:
		next=p+Vector2(-.62,.36)
		if not l.clear_path(p,next,.26):next=p
	elif not l.clear_path(p,next,.31):
		var step:=maxf(.1,p.distance_to(last)*1.5)
		next=start.move_toward(last,step)
		if not l.clear_path(p,next,.25):
			var along:Vector2=l.slide(start,p-last,.25)
			if l.clear_path(p,along,.25):next=along
			else:
				while next!=last and not l.clear_path(p,next,.25):
					next=next.move_toward(last,step)
				if not l.clear_path(p,next,.24):next=p
	cargo.position=Vector3(next.x,0.,next.y)-rack.position

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not in_room(l) or not l.sites.has(key) or not l.near(key):return
	var s=l.g.saga
	if s.witness.history.has(KEY):
		l.g.note(RETURN_NOTE[s.witness.history[KEY][2]],6.)
		return
	if not live(s):return
	var n:=stage(s)
	if n==15 and i in [1,2]:
		var side:=i-1
		s.witness.history[KEY]=[REGION,"dungeon",side]
		s.witness.progress.erase(KEY)
		s.signal_event("chest",REGION,key)
		install(l)
		l.g.note(AFTER[side],7.)
		l.g.trail.speech.say(l.g.trail,AFTER[side],"Стас")
		l.g.save_game()
		if s.ready():s.open()
		return
	if i in [1,2] and n<3:n|=i
	elif i==0 and n==3:n=7
	elif i==3 and n in [7,15]:n^=8
	if n!=stage(s):
		s.witness.progress[KEY]=n
		install(l)
		l.g.save_game()
	l.g.note(hint(s),7.)
	l.g.trail.speech.say(l.g.trail,hint(s),"Стас")

class Art extends "res://craft24/geometry.gd":
	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=1560+i
		if i==4:
			ashlar(U*.28,Vector3(.45,.08,.29),.03,OAK,WOOD)
			for x in S:
				rod(Vector3(.35*x,.2,-.32),Vector3(.35*x,.2,.32),.19,Color("443932"),METAL,10)
			for j in 3:band(.0,.0,.38+.11*j,.26,.08,BRASS,METAL,10)
		else:
			ashlar(U*.29,Vector3(.53,.28,.39),.05,OAK,WOOD)
			if i==0:
				ashlar(U*.61,Vector3(.4,.024,.32),.01,Color("e4d7ad"),CLOTH)
				for j in 4:rod(Vector3(-.3,.65,.09*j-.2),Vector3(.28,.65,.09*j-.2),.012,OAK,WOOD,4)
				if n<7 and side<0:band(.22,.2,.65,.097,.053,Color("c44232"),METAL,9)
			elif i==1:
				for x in S:ashlar(Vector3(.33*x,.59,0.),Vector3(.05,.042,.4),.02,BRASS,METAL)
				if side==0 or n&1:band(0.,0.,.59,.15,.07,Color("b43025"),METAL,9)
			elif i==2:
				for x in S:
					rod(Vector3(.33*x,.54,-.23),Vector3(.52*x,.88,-.3),.082,OAK,WOOD,5)
					ashlar(Vector3((.1 if side==1 else .24)*x,.73,0.),Vector3(.08,.16,.23),.02,Color("697280"),METAL)
					if side==1:rod(Vector3(.21*x,.61,.28),Vector3(.42*x,.67,.35),.04,BRASS,METAL,6)
			else:
				for x in S:rod(Vector3(.52*x,.1,-.27),Vector3(.52*x,1.,-.27),.047,BRASS,METAL,7)
		return finish()
