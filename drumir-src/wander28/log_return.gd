extends RefCounted

const Resident=preload("res://folk/npc.gd")
const Yard=preload("res://wander28/log_yard.gd")
const Atelier=preload("res://sculpt24/atelier.gd")

# Stesha's blue kerchief, linen apron and winding shuttle share a single
# skinned surface. The spool stays with the hand as she shows it to Domna.
class Sailmaker extends Atelier:
	const SEA=Color("147f99")
	const HEM=Color("68d2cc")
	const FLAX=Color("f3d9a1")
	const OCHRE=Color("d47836")
	static var pattern:ArrayMesh
	static var cloth:StandardMaterial3D

	func _cut():
		_use("head")
		lathe(Vector3.ZERO,[Vector4(162,149,166,-14),Vector4(195,153,179,-18),
			Vector4(237,137,156,-18),Vector4(307,85,96,-46),Vector4(322,3,5,-60)],SEA,WEAVE,24)
		lathe(Vector3.ZERO,[Vector4(163,151,170,-14),Vector4(178,154,176,-14)],HEM,WEAVE,24)
		oval(Vector3(61,187,145),Vector3(26,28,12),BRASS,METAL24)
		oval(Vector3(61,188,155),Vector3(15,17,7),OCHRE,WEAVE)
		for s:float in S:
			tube(Vector3(137*s,159,0),Vector3(143*s,76,-40),Vector3(121*s,-71,-94),32.,19.,Color("6d3926"),HAIR)
			oval(Vector3(124*s,-57,-91),Vector3(26,17,24),BRASS,METAL24)
		_use("body")
		for s:float in S:
			tube(Vector3(99*s,532,83),Vector3(161*s,430,269),Vector3(104*s,208,206),27.,23.,OCHRE,SUEDE,8,.35)
		# A curved bib and a wide hem. The chain of lozenges echoes the
		# enamel on the fish at the turning to Copper Hollow.
		for i in 9:
			var u:float=i/8.
			var x:=u*2.-1.
			for row in [Vector3(247,114,215),Vector3(119,168,223),Vector3(-36,189,233),Vector3(-239,206,251),Vector3(-280,210,254)]:
				var p:=Vector3(row.y*x,row.x,row.z-x*x*47.+sin(x*14.)*5.)
				_v(p,Vector3(.32*x,0.,1.).normalized(),SEA if row.x> -250 else HEM,WEAVE,Vector2(u,row.x*.002))
			if i:stitch(5)
		for s:float in S:
			var tip:=Vector3(80*s,133,224)
			strap(Vector3(0,194,225),tip,10.,FLAX,WEAVE)
			strap(tip,Vector3(0,72,232),10.,FLAX,WEAVE)
		oval(Vector3(0,134,227),Vector3(24,33,12),OCHRE,WEAVE)
		_use("handR")
		var grip:=Vector3(-22,-232,161)
		var axis:=Vector3(-.25,-.53,.81).normalized()
		var up:=axis.cross(X).normalized()
		for s:float in S:
			tube(grip-axis*126.,grip+up*83.*s,grip+axis*248.,14.,12.,OCHRE,SUEDE,10)
		strap(grip-axis*63.,grip+axis*205.,19.,BRASS,METAL24)
		strap(grip+axis*75.,grip+axis*152.,44.,FLAX,WEAVE)
		strap(grip+axis*94.,grip+axis*109.,46.,SEA,WEAVE)

	func dress(actor:Resident):
		var source:=actor._attire24
		if not pattern:
			skin=source.skin
			_cut()
			pattern=final_mesh()
			cloth=StandardMaterial3D.new()
			cloth.vertex_color_use_as_albedo=true
			cloth.cull_mode=BaseMaterial3D.CULL_DISABLED
			cloth.roughness=.81
		var gear:=MeshInstance3D.new()
		gear.name="ShuttleAndApron"
		gear.mesh=pattern
		gear.skin=source.skin
		gear.skeleton=source.skeleton
		gear.transform=source.transform
		gear.material_override=cloth
		gear.visibility_range_end=32.
		source.get_parent().add_child(gear)

# The cell owns the clock and the actors. Never retain a character reference
# across a change of day, a new water route, or a cell unload.
class Family extends Node3D:
	var water:=0
	var who:=-1
	var delay:=0.
	var elapsed:=0.
	var phase:=0.
	var weight:=[0.,0.]

	func mother()->Resident:
		return get_node_or_null("../Spring28/Domna" if water else "WithoutWater/Domna") as Resident

	func speak(id:int):
		who=id
		delay=0.
		phase=0.
		var mom:=mother()
		if mom:
			mom.distant=id<0
			mom.attend(0.,id==0,id==1,"market" if id<0 else "")
			if id<0:mom._pose()
		var girl:=get_node_or_null("Stesha") as Resident
		if girl:
			girl.distant=id<0
			girl.attend(0.,id==1,id==0,"")
		if id<0:weight.fill(0.)
		_process(.016)

	func _process(dt:float):
		elapsed+=dt
		if elapsed<delay:return
		dt=minf(elapsed,.25)
		elapsed=0.
		delay=.22
		if is_queued_for_deletion() or not is_visible_in_tree():return
		var girl:=get_node_or_null("Stesha") as Resident
		var mom:=mother()
		if not mom:return
		var camera:=get_viewport().get_camera_3d()
		if who<0:
			# The original spring conversation has its own gestures.
			if not girl:return
			var distance:=camera.global_position.distance_squared_to(global_position) if camera else 0.
			girl.visible=distance<35.*35.
			if not girl.visible:return
			delay=.08 if distance>18.*18. else .03
		else:
			if girl:girl.show()
			delay=0.
		phase+=dt
		var side:=1. if water==1 else -1.
		if girl:
			girl._time+=dt
			girl._pose()
			var showing:float=move_toward(weight[1],float(who==1),dt*3.1)
			weight[1]=showing
			var pulse:=sin(phase*3.8)
			var listen:=float(who==0)
			# Turn from mother towards the listener, lift the shuttle and
			# briefly tip it forward so that the thread catches the light.
			girl._add(1,.038*listen,side*.23*showing)
			girl._add(2,.084*pulse*showing+.11*listen*sin(phase*2.6),side*(.33*showing-.42*listen),-.08*listen)
			girl._add(3,-.24-.31*showing,0.,-.11)
			girl._add(4,-.43-(.49+.12*pulse)*showing,.15*showing)
			girl._add(5,-.06-.22*listen,0.,.12)
			girl._add(6,-.18-(.46+.085*sin(phase*2.))*listen)
		if who<0:return
		# Rebuild from the planted stance before offsetting the hand with
		# the linen. The resident advances its own clock while travel pauses.
		mom._pose()
		var speaking:float=move_toward(weight[0],float(who==0),dt*3.4)
		weight[0]=speaking
		var across:=(1.-speaking)*side
		var nod:=sin(phase*3.1)
		mom._add(1,.054*speaking,side*(.22+.21*(1.-speaking)))
		mom._add(2,.082*nod,side*.29+.49*across,.04*nod)
		mom._add(5,-.21-.31*speaking,0.,.16)
		mom._add(6,-.28-(.49+.13*nod)*speaking,-.21)
		mom._add(4,-.13-.19*absf(across))

func _ground(w,node:Node3D,x:float,z:float):
	node.position=Vector3(x,0.,z)
	var p:=node.global_position
	node.position.y=w.scenery.elevation(Vector2(p.x,p.z))-p.y

func build(w,parent:Node3D,water:int,ending:int,reunited:bool):
	var old:=parent.get_node_or_null("LogReturn28") as Family
	if old:
		if old.who>=0:old.speak(-1)
		parent.remove_child(old)
		old.queue_free()
	if ending not in [1,2]:return
	var family:=Family.new()
	family.name="LogReturn28"
	family.water=water
	family.process_mode=Node.PROCESS_MODE_ALWAYS
	family.process_priority=8
	parent.add_child(family)
	if water==0:
		var wait:=Node3D.new()
		wait.name="WithoutWater"
		wait.position=Vector3(-1.38,0.,.83)
		family.add_child(wait)
		w.wander.grotto.plant(w,wait)
	var mother:=family.mother()
	if not mother:return
	var spot:=mother.global_position-parent.global_position
	var side:=1. if water==1 else -1.
	var sign:=Yard.new().build(family,w.g.detail_quality(),ending+2)
	_ground(w,sign,spot.x+.55*side,spot.z-1.42)
	sign.rotation.y=-.14*side
	if not reunited:return
	var girl:=Resident.new()
	girl.name="Stesha"
	var resident:=Resident._resident
	Resident._resident=1
	girl.setup("citizen")
	Resident._resident=resident
	girl._time=.53
	girl.walking(false)
	girl.distant=true
	girl.rotation.y=-.53*side
	Sailmaker.new().dress(girl)
	family.add_child(girl)
	_ground(w,girl,spot.x+1.09*side,spot.z+.06)
	girl.set_process(false)
	family._process(0.)

func _family(a)->Family:
	var item=a.w.objs.get("ferry28_1" if a.grotto.choice==1 else "ferry28_0")
	if item==null or not is_instance_valid(item.node) or item.node.is_queued_for_deletion():return null
	return item.node.get_node_or_null("LogReturn28") as Family

func frame(a,who:int):
	var family:=_family(a)
	if not family:return
	var mom:=family.mother()
	if not mom:return
	var girl:=family.get_node_or_null("Stesha") as Resident
	var center:=mom.global_position
	if girl:center=center.lerp(girl.global_position,.55 if who==1 else .45)
	center.y+=1.05
	var camera:Camera3D=a.g.camera
	var side:=1. if family.water==1 else -1.
	camera.position=center+Vector3((-.52 if who==1 else .37)*side,.28,4.07)
	camera.look_at(center)
	var height:=2.*tan(deg_to_rad(camera.fov*.5))*camera.position.distance_to(center)
	camera.translate_object_local(Vector3(height*.401,0.,0.))
	family.speak(1 if who==1 and girl else 0)

func release(a):
	var family:=_family(a)
	if family and family.who>=0:family.speak(-1)
