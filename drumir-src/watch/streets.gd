extends RefCounted

# Only the district in view needs meshes. Patrol phase follows the clock
# across cell eviction, a saved game, and the player's trips underground.
const Person=preload("res://folk/npc.gd")
var refresh:=false
var root
var key:=""
var patrol:=[]
var cooldown:=0.
var marker
var scan:=0.
var route:=PackedVector2Array()

func clear():
	if is_instance_valid(root):
		root.hide()
		root.queue_free()
	root=null
	key=""
	marker=null
	patrol.clear()
	route.clear()
	refresh=false
	scan=0.
	cooldown=0.

func _piece(parent,p:Vector3,size:Vector3,color:Color,light:=false):
	var n:=MeshInstance3D.new()
	var shape:=BoxMesh.new()
	shape.size=size
	n.mesh=shape
	var surface:=StandardMaterial3D.new()
	surface.albedo_color=color
	if light:
		surface.emission_enabled=true
		surface.emission=color
		surface.emission_energy_multiplier=1.35
	n.material_override=surface
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(n)
	n.position=p
	return n

func _torch(parent,p:Vector3,tint:Color):
	_piece(parent,p+Vector3.UP*.81,Vector3(.09,1.62,.09),Color("563b2b"))
	_piece(parent,p+Vector3.UP*1.65,Vector3(.245,.36,.245),tint,true)
	_piece(parent,p+Vector3.UP*1.88,Vector3(.34,.09,.34),Color("372f29"))

func _actor(g,p:Vector2,kind:String):
	var a:=Person.new()
	root.add_child(a)
	a.setup(kind)
	a.position=g.floor_pos(p)
	var shade:=MeshInstance3D.new()
	shade.mesh=g.shadow_mesh
	shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shade.position=Vector3.UP*.04
	a.add_child(shade)
	return a

func _motion(w,i:int):
	var g=w.g
	var land=g.wild
	var c:Vector2=land.center(i)
	# Choose a traversable spoke to the outer road. Ports often have
	# just one unobstructed route. Never draw a patrol crossing the sea.
	var best:=0.
	for j in 18:
		var d:=Vector2.RIGHT.rotated(j*2.39996323+i*.312)
		var a:=c+d*7.
		if not land.valid(a,.52) or not land.data.land(a):continue
		for k in range(10,44,3):
			var b:=c+d*k
			if not land.data.land(b) or not land.clear(a,b,.58):break
			if k>best:
				best=k
				route=PackedVector2Array([a,b])
		if best>=40.:break
	if route.size()<2:return
	var hue:Color=g.politics.color(g.politics.owner(i))
	var watch_count:=1 if g.politics.damage[i]>=60 else 2
	if g.world26.enabled(i) and g.world26.contracts.get(i,-1)==w.day():watch_count+=1
	for j in watch_count:
		var a=_actor(g,route[0],"guard")
		_piece(a,Vector3(.31,1.65,.21),Vector3(.04,1.73,.04),Color("54402d"))
		_piece(a,Vector3(.51,2.31,.21),Vector3(.426,.32,.045),hue,true)
		a.walking(true)
		patrol.append(a)

func _dress(w,i:int):
	var g=w.g
	var camp:Vector2=w.merchant()
	var base:Vector2=Vector2(20,-2) if g.in_city else (g.wild.center(i)+Vector2(1,4) if g.wild.active else g.locals.data.start)
	var dark:bool=w.night()
	var damaged:int=g.politics.damage[i]
	if dark:
		_torch(root,g.floor_pos(camp+Vector2(.74,-.45)),Color("ffb64d"))
		marker=_actor(g,camp+Vector2(-1.38,.33),"merchant")
		marker.rotation.y=1.43
		_piece(marker,Vector3(0,2.13,0),Vector3(.22,.22,.22),Color("8ce6d5"),true).rotation.z=PI*.25
	if dark or w.lanterns&(1<<i):_torch(root,g.floor_pos(base+Vector2(1.7,-1.7)),Color("ffc366"))
	if damaged>0:
		for j in mini(9,ceili(damaged*.095)):
			var q:Vector2=base+Vector2(-1.07+(j%4)*.63,-1.36-floori(j*.25)*.36)
			var n=_piece(root,g.floor_pos(q,.18),Vector3(.6,.35,.36),Color("69544b") if j%2 else Color("534b49"))
			n.rotation=Vector3(.23,(j*17)%10*.15,-.21)
		var beam=_piece(root,g.floor_pos(base+Vector2(.1,-2.),.53),Vector3(2.92,.17,.22),Color("704321"))
		beam.rotation.z=.21
		if damaged>=60:
			var black=_piece(root,g.floor_pos(base+Vector2(-.8,-1.87),1.),Vector3(.21,2.25,.25),Color("302d31"))
			black.rotation.z=-.42
			_piece(root,g.floor_pos(base+Vector2(-.64,-1.39),.37),Vector3(.19,.13,.24),Color("e65927"),true)
	elif g.in_city and g.trail.ending()>=0:
		var end:int=g.trail.ending()
		var witness=_actor(g,base+Vector2(-1.55,-.56),["herald","guard","citizen","gravekeeper"][end])
		witness.rotation.y=.6
		_piece(root,witness.position+Vector3(-.72,1.2,0),Vector3(.072,2.4,.072),Color("473b30"))
		_piece(root,witness.position+Vector3(-1.,2.,0),Vector3(.64,.75,.05),[Color("8ce8ce"),Color("e7a74f"),Color("65b7ef"),Color("b884ce")][end])
	if g.in_city and g.trail.name27.charter>=0:_charter(g,base)
	if g.wild.active:_motion(w,i)


func _emblem34(g,scene,mode:int):
	var p=preload("res://cinema23/pieces.gd").new()
	match mode:
		0:
			for s in [-1.,1.]:
				for i in 3:p.box(.314*s,1.374,.213+.013*i,.607,.72-.017*i,.034,p.WINE if not i else p.IVORY,p.CLOTH)
				for j in 6:p.box(.307*s,1.587-j*.085,.268,.41 if j!=5 else .27,.015,.024,p.BEAM,p.WOOD)
			p.box(0,1.365,.276,.061,.749,.033,p.BRONZE,p.METAL)
			p.jewel(.562,1.064,.288,.071,p.WINE,p.CLOTH)
		1:
			for s in [-1.,1.]:
				var metal:Color=p.BRASS if s>0 else p.CHALK
				var x:float=s*.274
				p._hoop(Vector3(x,1.533,.276),.173,.046,.056,metal,19)
				p.rod(Vector3(x,1.389,.276),Vector3(x,.767,.276),.047,metal,p.METAL,11)
				for y in [.826,.965]:p.box(x+s*.092,y,.276,.18,.054,.07,metal,p.METAL)
		2:
			for k in 3:
				var x:float=(k-1)*.698
				p.box(x,.405,.412,.639,.121,.553,p.BEAM,p.WOOD)
				for s in [-1.,1.]:
					p.band(x+s*.219,.461,.021,.053,.353,p.OAK,p.WOOD,9)
					p.band(x+s*.222,.221,.433,.044,.552,p.OAK,p.WOOD,9)
				p.box(x,.825,.233,.584,.263,.079,p.OAK,p.WOOD)
				p.jewel(x,.824,.283,.079,p.PALE,p.GLASS)
		3:
			for s in [-1.,1.]:
				for j in 4:
					var x:float=s*(.129+.196*j)
					p.rod(Vector3(x,1.169,.146),Vector3(x+s*.071,1.793,.318),.086,p.BRONZE if j%2 else p.IRON,p.METAL,9)
					p.jewel(x+s*.071,1.794,.327,.084,p.FIRE,p.LIGHT)
				p.rod(Vector3(.092*s,1.387,.266),Vector3(.842*s,1.387,.266),.046,p.BRASS,p.METAL,9)
	g.trail.weigh.scenery.part(scene,p,["OpenBook","TwinKeys","Benches","Shutters"][mode])

func _charter(g,base:Vector2):
	var tale:Array=g.trail.name27.city(g.trail)
	if tale.is_empty():return
	var scene:=Node3D.new()
	scene.name="NewCharter"
	scene.set_meta("contract",tale[0])
	root.add_child(scene)
	scene.position=g.floor_pos(base+Vector2(1.65,2.5))
	var joined:bool=tale[3]
	var color:=Color("80bfa3") if joined else Color("d29868")
	_piece(scene,Vector3(0,.55,0),Vector3(1.36,1.1,.22),Color("564033"))
	_piece(scene,Vector3(0,1.04,.15),Vector3(1.18,.35,.055),color)
	_emblem34(g,scene,g.trail.name27.charter)
	if g.trail.name27.charter!=2:_piece(scene,Vector3(.75,.23,.52),Vector3(1.2,.13,.33),Color("79573b"))
	var speaker=_actor(g,base+Vector2(1.85,1.57),tale[2])
	speaker.name="CharterKeeper"
	speaker.rotation.y=1.24
	if joined:
		var second=_actor(g,base+Vector2(2.68,2.37),"guard")
		second.name="CharterWitness"
		second.rotation.y=-.78
		_piece(scene,Vector3(0,1.56,0),Vector3(.98,.52,.06),color)
	else:
		for x in [-.85,.85]:
			_piece(scene,Vector3(x,.8,-.44),Vector3(.12,1.6,.12),Color("544338"))
			_piece(scene,Vector3(x,1.52,-.4),Vector3(.18,.19,.16),color,true)


func tick(w,dt:float):
	var g=w.g
	var i:int=w.area()
	var hero:Vector2=g.xz(g.hero.position)
	cooldown=maxf(0.,cooldown-dt)
	if g.wild.active and (g.wild.sail() or hero.distance_squared_to(g.wild.center(i))>62.*62.):
		if root!=null:clear()
		return
	var current:="%d:%d:%d:%d:%d:%d:%d"%[i,int(w.night()),g.politics.owner(i),g.politics.damage[i],g.trail.ending(),int(g.wild.active),int(g.world26.contracts.get(i,-1)==w.day())]
	if key!=current or refresh or not is_instance_valid(root):
		var lock:=cooldown
		clear()
		key=current
		cooldown=lock
		root=Node3D.new()
		root.name="DistrictWatch"
		(g.town.root if g.in_city else (g.wild.root if g.wild.active else g.locals.root)).add_child(root)
		_dress(w,i)
	if is_instance_valid(marker):
		var v:Vector2=hero-g.xz(marker.position)
		if v.length()<5.:
			marker.rotation.y=rotate_toward(marker.rotation.y,atan2(v.x,v.y),3.7*dt)
			marker.attend(0.,true,false,"merchant")
	if patrol.is_empty():return
	var origin:Vector2=route[0]
	var target:Vector2=route[1]
	var length:=origin.distance_to(target)
	var dir:=origin.direction_to(target)
	var distance:=fposmod((w.time()+i*9.3)*(1.38 if w.night() else 1.57),length*2.)
	var p:=origin+dir*pingpong(distance,length)
	var face:=dir if distance<length else -dir
	for j in patrol.size():
		var a=patrol[j]
		var at:=p+dir.orthogonal()*(j-.5)*.81
		a.position=g.floor_pos(at)
		a.rotation.y=atan2(face.x,face.y)
		a.distant=hero.distance_squared_to(at)>250.
		a.visible=hero.distance_squared_to(at)<29.*29.
	# Suppression only. Patrols never take a kill or start a quest fight.
	scan-=dt
	if scan>0. or cooldown>0. or p.distance_squared_to(hero)>100.:return
	scan=.24
	if g.politics.treaties[g.politics.owner(i)]==-1:return
	for f in g.foes:
		if f.dead or not f.active or not f.has("pack") or f.pack.story or f.kind=="boss":continue
		var b:Vector2=g.xz(f.node.position)
		if b.distance_squared_to(p)>49. or not g.clear_path(p,b,.08):continue
		f.stun=maxf(f.stun,1.22 if g.politics.allied(i) else .76)
		f.wind=0.
		var color:Color=g.politics.color(g.politics.owner(i))
		g.ring(b,1.44,color,.56)
		g.ring(p,1.44,color,.56)
		g.note("Прикрыл дозор · "+g.politics.clan(g.politics.owner(i)),1.5)
		cooldown=9.
		break
