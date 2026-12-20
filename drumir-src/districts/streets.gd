extends RefCounted

# A district owns the small mesh cache, route grid and actors of one active
# map only. The caller owns its root, and may discard it on every transition.
const Wards = preload("res://districts/wards.gd")
const Front = preload("res://districts/architecture.gd")
const Patterns = preload("res://districts/patterns.gd")
const Chronicle = preload("res://districts/chronicle.gd")
const Standard = preload("res://districts/colors.gd")
const Rooms = preload("res://districts/rooms.gd")
const Paving = preload("res://districts/paving.gd")
const Places = preload("res://wild/places.gd")
const Folk = preload("res://folk/npc.gd")
const SHOPS = {"temple":"chapel","forge":"smithy","market":"shop"}
const SPECIAL = {0:"easel",2:"skull",15:"skull",19:"skull",27:"skull",28:"cat",29:"stone_tree",30:"skull",35:"statue"}
const GUIDES = [
	"У ворот всегда держат свободный проход для караванов.",
	"Проверь снаряжение до спуска. Вернуться из подземелья бывает сложнее, чем попасть туда.",
	"На площади стоит летописец. Спроси его о тех, кто пришёл сюда до тебя."
]
var _parent:Node3D
var _palette:int
var _veil:ShaderMaterial
var _province:int
var _kind:String
var _castle:Transform3D
var _board:Vector2
var _standard:MeshInstance3D
var _livery:Dictionary
var _theme:String
var _map:Dictionary
var _models:Dictionary
var _walkers:Array[Dictionary]
var _material:=Places.new()
var _rng:=RandomNumberGenerator.new()
var _routes:=preload("res://journey/navigation.gd").new()

func _init_map(parent:Node3D,region:int,title:String,half:Vector2,start:Vector2):
	_parent=parent
	_province=region
	_livery={}
	_standard=null
	_veil=null
	_models={}
	_walkers=[]
	_map={"title":title,"bounds":Rect2(-half,half*2.),"start":start,"walls":[] as Array[Rect2],"sites":[] as Array[Dictionary]}
	_palette=Wards.LIST[region][1]
	_theme=Wards.LIST[region][3]
	_rng.seed=2331+region*191
	_material.set_focus(start)

func _piece(kind:String,p:Vector2,angle:=0.,scale:=1.,indoor:=false)->MeshInstance3D:
	if not _models.has(kind):
		var builder=Rooms.new() if indoor else Front.new()
		builder.province=_province
		_models[kind]=builder.build(_palette,_theme,kind)
	var mesh:=MeshInstance3D.new()
	mesh.mesh=_models[kind]
	mesh.material_override=_material._material
	mesh.position=Vector3(p.x,0,p.y)
	mesh.rotation.y=angle
	mesh.scale=Vector3.ONE*scale
	if kind in ["outside","square","rug","runner"]:mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_parent.add_child(mesh)
	return mesh

func _light(p:Vector2,h:float,col:Color,energy:=.873,r:=4.76):
	var lamp:=OmniLight3D.new()
	lamp.light_color=col
	lamp.light_energy=energy
	lamp.omni_range=r
	lamp.position=Vector3(p.x,h,p.y)
	_parent.add_child(lamp)

func _wall(p:Vector2,size:Vector2):
	_map.walls.append(Rect2(p-size*.5,size))

func _site(key:String,p:Vector2,title:="")->Dictionary:
	var entry:={"key":key,"pos":p,"title":Wards.LABEL.get(key,key) if title.is_empty() else title}
	_map.sites.append(entry)
	return entry

func _actor(role:String,p:Vector2,angle:=0.)->Node3D:
	var npc:=Folk.new()
	_parent.add_child(npc)
	npc.setup(role)
	npc.position=Vector3(p.x,0,p.y)
	npc.rotation.y=angle
	return npc

func _front(key:String,p:Vector2,quarter:int):
	var angle:=quarter*PI*.5
	var size:Vector2=Wards.SIZE[key]
	var building:=_piece(SHOPS.get(key,key),p,angle)
	building.name="Front_"+key
	if key=="castle":_castle=building.transform
	if key=="board":_board=p
	_wall(p,Vector2(size.y,size.x) if quarter%2 else size)
	var door:=p+Vector2(-.84 if key=="forge" else 0.,size.y*.5+1.).rotated(-angle)
	_site(key,door)
	if key=="portal":
		_veil=Patterns.veil(building,_province)
		_light(p+Vector2.DOWN*.89,1.52,Color(Patterns.STYLES[_province][3]),1.178,5.73)
	if key=="forge":_light(door,1.47,Color("ff891e"))
	if key=="saga":_actor("herald",p+Vector2.UP*.219)

func _perimeter(region:int):
	_piece("outside",Vector2.ZERO)
	var gallery:=str(Wards.LIST[region][4]).split(" ")
	for side in 4:
		var rot:=side*PI*.5
		for i in 4:
			var p:=Vector2((i-1.5)*10,-20.3).rotated(-rot)
			var panel:=_piece("wall",p,rot)
			if side==2 and i in [1,2]:
				panel.scale.x=.64
				panel.position.x=signf(panel.position.x)*6.8
			for j in 2:
				var prop:=gallery[_rng.randi_range(0,gallery.size()-1)]
				if _theme=="dock":prop="barge"
				elif _theme=="wood":prop="tree"
				elif _theme=="ash":prop="vent"
				elif _theme=="ice" and j==0:prop="bastion"
				elif region==35:prop="statue"
				elif region==29:prop="stone_tree"
				var q:=p+Vector2((j-.5)*5.,-_rng.randf_range(3.,6.)).rotated(-rot)
				var yaw:=rot+_rng.randf_range(-.37,.37)
				var width:=_rng.randf_range(.85,1.29)
				# Only eight buildings immediately outside the walls need
				# full detail. The rest are part of the horizon batch.
				if j==1 or i%2:continue
				var item:=_piece(prop,q,yaw,width)
				if prop=="barge":item.position.y=-1.
	_piece("arch",Vector2(0,19.37),PI)
	# Reserve the embrasures at all times. Siege fires and repair debris
	# never appear under a hero already standing in the district.
	for s in [-1,1]:
		_wall(Vector2(2.92*s,19.17),Vector2(1.71,1.65))
		_wall(Vector2(11.781*s,19.863),Vector2(16.632,1.486))
		if region==2:_wall(Vector2(19.768*s,0),Vector2(1.464,40))
	if region==2:_wall(Vector2(0,-19.768),Vector2(40,1.464))
	_site("exit",Vector2(0,17.41))

func _clear(rect:Rect2)->bool:
	for occupied in _map.walls:
		if occupied.intersects(rect.grow(1.49)):return false
	for site in _map.sites:
		if rect.grow(1.62).has_point(site.pos):return false
	return true

func _street_details(region:int):
	var props:=str(Wards.LIST[region][4]).split(" ")
	# Keep open approaches to all doors. Put local crafts, statuary, wells
	# and lights in the gaps left by the main buildings.
	var n:=0
	var spots:=[Vector2(-4,-5),Vector2(4,6),Vector2(-4,7),Vector2(4,-6)]
	for i in 73:
		var side:=1. if i%2 else -1.
		spots.append(Vector2(_rng.randf_range(5.5,17.9)*side,_rng.randf_range(-17.7,16.9)))
	for p in spots:
		if n>=15:break
		var kind:String=props[n%props.size()]
		if n==0:kind=SPECIAL.get(region,props[0] if _theme in ["wood","crystal","ash"] else "hearth")
		elif n==1:kind="hearth" if SPECIAL.has(region) else "street"
		elif n%3==0:kind="street"
		elif region==35:kind="statue"
		elif region==29:kind="stone_tree"
		elif _theme=="wood":kind="tree"
		if kind=="barge":kind="nets"
		# Do not hide the chronicler and board behind a foreground crown.
		if kind=="tree" and p.x>0. and p.x<8. and p.y>1. and p.y<10.:
			kind="timber_heap"
		var scale:=.78 if n>1 else .96
		var r:float={"street":.22,"hearth":.95,"stockade":1.58}.get(kind,Places.RADIUS.get(kind,1.19))
		var size:=Vector2.ONE*2.*r*scale
		var rect:=Rect2(p-size*.5,size)
		if not _clear(rect):continue
		_piece(kind,p,_rng.randf_range(.08,.761),scale)
		_wall(p,size)
		n+=1

func city(root:Node3D,region:int)->Dictionary:
	region=clampi(region,0,Wards.LIST.size()-1)
	var ward:Array=Wards.LIST[region]
	_init_map(root,region,ward[0],Vector2(20,20),Vector2(0,3.8))
	var plan:int=ward[2]
	_perimeter(region)
	var plaza:Array=Wards.PLAZAS[plan]
	_kind="city"
	_piece("square",Vector2.ZERO,.091*plan,1.-.027*plan).name="Piazza"
	Patterns.air(root,region)
	var sight:=_piece("relic",Vector2.ZERO,.518)
	sight.name="Landmark"
	_wall(Vector2.ZERO,Vector2(2.49,2.49))
	var entry:=_site("landmark",Vector2(.792,1.976),Chronicle.PLACES[region][0])
	entry.say=Chronicle.PLACES[region][1]
	if _theme=="ash":_light(Vector2(0,1.02),.967,Color("ff5513"),2.29,4.71)
	_front("portal",plaza[0],0)
	_front("board",plaza[1],0)
	_front("saga",plaza[2],0)
	var order:String=Wards.ORDERS[region]
	for i in 9:
		var lot:Array=Wards.BLOCKS[plan][i]
		var point:=Vector2(lot[0],lot[1])
		# Independent frontages avoid repeating the same aligned streets.
		point.x+=.563*sin(region*.57+i*2.39)
		point.y+=.647*cos(region*.96+i*1.63)
		_front(Wards.LOTS[plan][int(order[i])],point,lot[2])
	_street_details(region)
	var border:=MeshInstance3D.new()
	border.name="Verges"
	border.mesh=preload("res://districts/verges.gd").new().build(region,_map)
	border.material_override=_material._material
	border.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(border)
	if _theme!="ash":_light(Vector2(1.09,1.261),1.683,Color(Patterns.STYLES[region][3]),.651,4.161)
	Paving.new().lay(root,_map,_theme,"")
	_patrol(region)
	return _map

func _patrol(region:int):
	_routes.setup(_map)
	var ward:Array=Wards.LIST[region]
	_walker("citizen1",ward[5],"citizen",ward[6],["board","market","house","temple"],1.06)
	_walker("citizen2","Горожанин","citizen","Видал сегодня гонца у таверны. Что-то привезли с большой дороги.",["inn","saga","stable"],.94)
	_walker("merchant1","Караванщик","merchant","Уезжаю после торга. Пока лошади отдыхают, ещё успею заглянуть к кузнецу.",["stable","forge","market","inn"],.977)
	_walker("guard1","Дозорный","guard",GUIDES[region%3],["exit","castle","portal"],1.32)
	_walker("guard2","Стражник","guard",GUIDES[(region+1)%3],["dungeon","board","temple","castle"],1.19)
	_routes.grids.clear()

func _walker(key:String,title:String,role:String,say:String,stops:Array,speed:float):
	var points:=PackedVector2Array()
	var stops_at:=PackedVector2Array()
	for stop in stops:
		for site in _map.sites:
			if site.key==stop:
				stops_at.append(site.pos)
				break
	# Begin in the middle of the first leg. The player can enter from
	# any door, including the dungeon or the stable on a loaded save.
	for i in stops_at.size():
		var a:=stops_at[i]
		var b:=stops_at[(i+1)%stops_at.size()]
		var segment:=_routes.plan(a,b,.436)
		if segment.is_empty():return
		points.append_array(segment)
	if points.size()<2:return
	var origin:=stops_at[0].lerp(points[0],.49)
	# Keep the arrival point clear even when a short cut crosses it.
	if origin.distance_to(_map.start)<2.39:
		origin=stops_at[0].lerp(points[0],.134)
	var actor:=_actor(role,origin)
	var info:=_site(key,origin,title)
	info.node=actor
	info.say=say
	_walkers.append({"actor":actor,"site":info,"points":points,"next":0,"stops":stops_at,"speed":speed,"pause":0.})

func tick(dt:float,focus:Vector2):
	_material.set_focus(focus)
	if _veil!=null:_veil.set_shader_parameter("focus",focus)
	for w in _walkers:
		if not is_instance_valid(w.actor):continue
		var p:Vector2=w.site.pos
		var ahead:Vector2=w.points[w.next]
		var close:=focus.distance_squared_to(p)<1.55
		var moving:bool=not close and w.pause<=0.
		w.actor.walking(moving)
		var d:Vector2=focus-p if close else ahead-p
		if d.length_squared()>.001:
			w.actor.rotation.y=lerp_angle(w.actor.rotation.y,atan2(d.x,d.y),minf(1,dt*8.))
		if not moving:
			w.pause-=dt
			continue
		p=p.move_toward(ahead,w.speed*dt)
		w.actor.position=Vector3(p.x,0,p.y)
		w.site.pos=p
		if p.is_equal_approx(ahead):
			w.next=(w.next+1)%w.points.size()
			if ahead in w.stops:w.pause=_rng.randf_range(.7,1.81)

func interior(root:Node3D,region:int,kind:String)->Dictionary:
	region=clampi(region,0,Wards.LIST.size()-1)
	if not Wards.HOST.has(kind):kind="house"
	_init_map(root,region,Wards.LABEL[kind],Vector2(7.8,6.5),Vector2(0,3.34))
	_kind=kind
	_piece("room_"+kind,Vector2.ZERO,0.,1.,true)
	_site("exit",Vector2(0,5.53),"На улицу")
	var host:Array=Wards.HOST[kind]
	_site(kind,Vector2(0,-1.47),host[0])
	if kind not in ["house","cellar"]:_actor(host[1],Vector2(0,-3.48 if kind!="castle" else -2.47))
	match kind:
		"inn":
			_actor("citizen",Vector2(-2.39,.68),-PI*.563)
			_actor("citizen",Vector2(2.54,.48),PI*.47)
		"market":
			_actor("merchant",Vector2(-6.48,2.13),PI*.539)
			_actor("citizen",Vector2(3.66,-1.11),PI*.53)
		"castle":
			for s in [-1,1]:_actor("guard",Vector2(2.36*s,-1.92),-.639*s)
		"temple":_actor("citizen",Vector2(2.47,3.54),PI)
	for entry in Rooms.layout(kind):
		var p:=Vector2(entry[1],entry[2])
		var item:=_piece(entry[0],p,entry[5]*PI*.5,1.,true)
		if entry.size()>6:item.name=entry[6]
		if entry[3]>0.:_wall(p,Vector2(entry[3],entry[4]))
	var accent:Array=Front.LOCAL_COLORS.get(region,Front.HERALDRY[_palette])
	var shrine:=kind=="temple" and region in [18,30,32,34]
	_light(Vector2(-3.75,-1.65),2.1,Color(accent[3]) if shrine else Color("ffb151"),1.291,6.87)
	_light(Vector2(3.43,-3.25),2.6,Color(accent[3]),1.213,7.23)
	Paving.new().lay(root,_map,_theme,kind)
	return _map

func present(state:Dictionary):
	if _kind not in ["city","castle"] or not is_instance_valid(_parent):return
	if is_instance_valid(_standard) and _livery==state:return
	if not is_instance_valid(_standard):
		_standard=MeshInstance3D.new()
		_standard.name="ClanStandard"
		_standard.material_override=_material._material
		_parent.add_child(_standard)
	_livery=state.duplicate()
	_standard.mesh=Standard.new().banner(state,_castle,_board,_kind=="castle")
	_standard.set_meta("clan",str(state.get("clan","")))
	_standard.set_meta("owner",int(state.get("owner",-1)))
