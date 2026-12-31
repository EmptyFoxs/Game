extends RefCounted

# Yavanna's descending cage. The capstan and the belay line are alternatives.
# Only the current load or the last knot is saved, never a node reference.
const ID:=160
const REGION:=32
const KEY:=640
const SITES:=["cradle160_brake","cradle160_bollard","cradle160_porter","cradle160_weights"]
const SPOTS:=[Vector2(5.74,5.36),Vector2(-.69,7.79),Vector2(-6.4,5.91),Vector2(4.18,-2.98)]
const AFTER:=[
	"Гири опустились до упора. На пустом настиле блестит кольцо. Павший читает на нём своё имя — Пашка.",
	"Носильщик вытянул последний вьюк по страховке. Макария сняла с узла кольцо. Павший шепчет своё имя — Пашка."
]
const LOADED:=1
const LINE:=5
const HITCH:=6
const TIED:=7

static func stage(s)->int:return s.witness.progress.get(KEY,0)
static func valid(n:int)->bool:return n>=0 and n<=TIED
static func live(s)->bool:
	return s.active and s.current()==ID and not s.receipt and not s.tracing and not s.oath and not s.scout and not s.ready() and not s.witness.history.has(KEY)
static func here(l)->bool:return l.active and l.region==REGION and l.kind=="city" and l.sites.has("landmark")
static func weights(s)->int:return 1 if s.witness.history.get(637)==[32,"dungeon",0] else 2
static func slack(s)->bool:return s.witness.history.get(637)==[32,"dungeon",1]

static func hint(s)->String:
	var n:=stage(s)
	if n==LINE:
		if slack(s):return "Крюки сброшены. Длинного троса хватит прямо до носильщика."
		return "Короткий трос. Закрепи его на кнехте, иначе конец вырвет из рук."
	if n==HITCH:return "От кнехта веди трос к носильщику. Не отходи далеко."
	if n==TIED:return "Носильщик держит конец. У люльки отпусти тормоз."
	if n:
		var need:=weights(s)
		if n==1+need:return "Короба на одной высоте. У люльки отпусти тормоз."
		if n>1+need:return "Перевес! Сними гири у противовеса и развесь груз заново."
		return "Добавь гирю у противовеса. Сейчас %d из %d. %s"%[n-1,need,"Люлька снизу легче." if need==1 else "Смотри на короба."]
	return "У противовеса развесь вьюки или возьми трос у люльки и веди его к носильщику."

static func route(l)->String:
	if not here(l) or not live(l.g.saga) or not l.sites.has_all(SITES):return ""
	var s=l.g.saga
	var n:=stage(s)
	if n==LINE and not slack(s):return SITES[1]
	if n in [LINE,HITCH]:return SITES[2]
	if n in [TIED,weights(s)+1]:return SITES[0]
	return SITES[3]

static func title(i:int,n:int,side:int,goal:int)->String:
	if side>=0:
		if i==0:return "Кольцо у тормоза" if side==0 else "Пустая люлька"
		return ["","Кнехт","Узел Макарии" if side else "Носильщик","Гири на земле" if not side else "Сложенные гири"][i]
	match i:
		0:
			if n==TIED or n==1+goal:return "Отпустить тормоз"
			if n in [LINE,HITCH]:return "Вернуть трос"
			return "Взять трос" if not n else "Проверить уклон"
		1:return "Обвести кнехт" if n==LINE else "Кнехт"
		2:return "Передать конец" if n in [LINE,HITCH] else "Носильщик"
	if not n or n>=LINE:return "Развесить вьюки"
	if n>goal+1:return "Снять гири"
	return "Гиря · %d из %d"%[n-1,goal]

static func install(l):
	if not here(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"city",-1])[2]
	var n:=stage(s)
	for i in SITES.size():
		var k:String=SITES[i]
		if side<0 and not live(s):
			if l.sites.has(k):
				if l.target==k:l.stop()
				l.sites[k].node.queue_free()
				l.sites.erase(k)
			continue
		if not l.sites.has(k):
			var part:=MeshInstance3D.new()
			part.name=k
			part.material_override=l.streets._material._material
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			part.position=Vector3(SPOTS[i].x,0.,SPOTS[i].y)
			l.root.add_child(part)
			l.sites[k]={"key":k,"node":part,"pos":SPOTS[i],"mark":-1}
			if i==2:l.g.castbook.spawn(part,"Носильщик",Vector2(-.43,.08))
		var item:Dictionary=l.sites[k]
		var mark:=n+16*(side+1)
		if item.mark==mark:continue
		item.mark=mark
		item.title=title(i,n,side,weights(s))
		item.node.mesh=Art.new().build(i,n,side,weights(s))
	draw_line(l,n,side)

# Two reusable segments follow the hero without regenerating a mesh per step.
static func draw_line(l,n:int,side:int):
	if not l.sites.has(SITES[0]):return
	var base:MeshInstance3D=l.sites[SITES[0]].node
	var fixed:=side==1 or n==TIED
	var routed:=fixed or n==HITCH
	for i in 2:
		var key:="Handline"+str(i)
		var span:=base.get_node_or_null(key) as MeshInstance3D
		if not (fixed or n in [LINE,HITCH]) or (i==1 and not routed):
			if span:span.hide()
			continue
		if span==null:
			span=MeshInstance3D.new()
			span.name=key
			span.mesh=Art.new().cord()
			span.material_override=base.material_override
			span.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			base.add_child(span)
		var a:Vector2=SPOTS[i]
		var b:Vector2=l._pos()
		if fixed or (i==0 and routed):b=SPOTS[i+1]
		var delta:=Vector3(b.x-a.x,0.,b.y-a.y)
		span.visible=delta.length_squared()>.01
		if span.visible:
			var axis:=Basis.looking_at(delta,Vector3.UP).scaled_local(Vector3(1.,1.,delta.length()))
			span.transform=Transform3D(axis,Vector3(a.x-SPOTS[0].x,.88,a.y-SPOTS[0].y))

static func tick(l):
	if not l.sites.has(SITES[0]) or not here(l):return
	var s=l.g.saga
	var n:=stage(s)
	if n not in [LINE,HITCH] or not live(s):return
	var limit:=14. if slack(s) else 8.
	if l._pos().distance_to(SPOTS[int(n==HITCH)])>limit:
		s.witness.progress.erase(KEY)
		install(l)
		l.g.note("Трос выскользнул. Возьми снова и обведи кнехт.",5.)
		l.g.save_game()
	else:draw_line(l,n,-1)

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not here(l) or not l.near(key):return
	var s=l.g.saga
	if s.witness.history.has(KEY):
		l.g.note(AFTER[s.witness.history[KEY][2]],6.)
		return
	if not live(s):return
	var n:=stage(s)
	var side:=-1
	match i:
		0:
			if n==TIED:side=1
			elif n==weights(s)+1:side=0
			elif n in [LINE,HITCH]:n=0
			elif not n:n=LINE
		1:
			if n==LINE:n=HITCH
		2:
			if n==HITCH or (n==LINE and slack(s)):n=TIED
		3:
			if n>=LINE or not n:n=LOADED
			elif n>weights(s)+1:n=0
			else:n+=1
	if side>=0:
		s.witness.progress.erase(KEY)
		s.witness.history[KEY]=[REGION,"city",side]
		s.signal_event("city",REGION,"")
	elif n:s.witness.progress[KEY]=n
	else:s.witness.progress.erase(KEY)
	install(l)
	var msg:String=AFTER[side] if side>=0 else hint(s)
	l.g.note(msg,5.)
	l.g.trail.speech.say(l.g.trail,msg,"Макария")
	l.g.save_game()
	if side>=0 and s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func cord()->Mesh:
		rod(Vector3.ZERO,-Z,.042,BRASS,CLOTH,6)
		return finish()
	func build(i:int,n:int,side:int,goal:int)->Mesh:
		rng.seed=1600+i
		if i==0:
			for d:float in S:
				box(d*.77,1.,0.,.15,2.,.2,BEAM,WOOD)
				box(d*.77,.15,0.,.35,.3,.48,IRON,METAL)
			box(0,1.97,0.,1.94,.17,.22,OAK,WOOD)
			var y:=.15 if side>=0 else .56
			for d:float in S:
				rod(Vector3(d*.6,y,0.),Vector3(0.,1.94,0.),.046,BRASS,CLOTH,6)
				box(0.,y+.17,d*.37,1.34,.34,.08,OAK,WOOD)
			box(0.,y,0.,1.36,.11,.76,BEAM,WOOD)
			if side<0 and (n==0 or n>=LINE):
				sack(Vector3(-.29,y+.35,0),PINE)
				sack(Vector3(.29,y+.35,0),ROSE)
			if side==0:jewel(.26,y+.27,0.,.13,BRASS,METAL)
		elif i==1:
			band(0.,0.,0.,.23,1.04,BEAM,WOOD,10)
			for j in 3:band(0.,0.,.69+.095*j,.27,.065,BRASS if n in [HITCH,TIED] or side==1 else IRON,METAL,10)
			box(0.,1.,0.,.93,.1,.1,OAK,WOOD)
		elif i==2:
			barrel(.38,.0,.0,.82)
			if side==1 or n==TIED:
				sack(Vector3(.39,.94,0.),PINE)
				jewel(.39,1.21,0.,.09,BRASS,METAL)
		else:
			box(0.,.82,.0,.15,1.64,.18,BEAM,WOOD)
			var load:=n-1 if n>0 and n<LINE else 0
			var tilt:=.15*(goal-load) if side<0 and n>0 and n<LINE else 0.
			for d:float in S:
				var x:=d*.65
				var y:=.49+tilt*d
				if side==0:y=.09
				rod(Vector3(x,y,0.),Vector3(x,1.57+tilt*d,0.),.034,IVORY,CLOTH)
				box(x,y,0.,.66,.12,.63,OAK,WOOD)
				if d>0.:
					for j in load:band(x,.0,y+.07+.13*j,.23,.12,IRON,METAL,10)
				elif n>0 and n<LINE:sack(Vector3(x,y+.31,0.),ROSE)
			rod(Vector3(-.77,1.57-tilt,0.),Vector3(.77,1.57+tilt,0.),.084,BRASS,METAL,6)
			if side==0:band(.65,0.,.17,.23,.31,IRON,METAL,10)
		return finish()

	func sack(at:Vector3,c:Color):
		stone(at,Vector3(.26,.31,.24),c,CLOTH,8)
		band(at.x,at.z,at.y+.22,.1,.08,IVORY,CLOTH,8)
