extends RefCounted

const Resident=preload("res://wander28/kin_actor.gd")
const Yard=preload("res://wander28/log_yard.gd")
const Parcel=preload("res://wander28/fourth.gd")

# Coordinates are local to this streamed cell. Follow both pinches rather
# than the centre of a wrist. Only the live conversation needs a thread.
class Family extends Node3D:
	var water:=0
	var who:=-1
	var delay:=0.
	var elapsed:=0.
	var phase:=0.
	var beat:=0
	var promise:=0
	var parcel:=0
	var travel:=0.
	var cord:=MeshInstance3D.new()
	var mesh:=ImmediateMesh.new()
	var from:Vector3
	var to:Vector3

	func _init():
		add_child(cord)
		cord.name="BlueThread"
		cord.mesh=mesh
		var flax:=StandardMaterial3D.new()
		flax.cull_mode=BaseMaterial3D.CULL_DISABLED
		flax.albedo_color=Color("31cafe")
		flax.emission_enabled=true
		flax.emission=Color("0759a5")
		cord.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cord.material_override=flax
		cord.hide()

	func mother()->Resident:
		return get_node_or_null("../Spring28/Domna" if water else "WithoutWater/Domna") as Resident

	func speak(id:int,line:=0,choice:=0,bundle:=0):
		who=id
		beat=line
		promise=choice
		parcel=bundle
		delay=0.
		phase=0.
		if id<0:
			cord.hide()
			travel=0.
		var mom:=mother()
		if mom:
			mom.distant=id<0
			mom.attend(0.,id==0,id==1,"market" if id<0 else "")
			mom.set_process(id<0)
		var girl:=get_node_or_null("Stesha") as Resident
		if girl:
			girl.distant=id<0
			girl.attend(0.,id==1,id==0,"")
		_process(.016)

	func _strand(start:Vector3,end:Vector3,sag:float):
		var delta:=end-start
		if delta.length_squared()<.00001:return
		var normal:=delta.cross(Vector3.UP).normalized()
		if normal.is_zero_approx():normal=Vector3.BACK
		# Two crossed, double-sided ribbons stay visible in profile.
		for axis in [normal,normal.cross(delta).normalized()]:
			var edge:Vector3=axis*.005
			var prior:=start
			for j in range(1,13):
				var t:=j/12.
				var point:=start+delta*t-Vector3.UP*(4.*t*(1.-t)*sag)
				for p in [prior-edge,prior+edge,point+edge,point+edge,point-edge,prior-edge]:
					mesh.surface_set_normal(Vector3.BACK)
					mesh.surface_add_vertex(p)
				prior=point

	func _wind(girl:Resident,mom:Resident,dt:float):
		cord.visible=beat>0
		if not cord.visible:return
		mesh.clear_surfaces()
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		from=girl.position+girl.thread_tip
		_strand(girl.position+girl.spool,from,.052)
		var taking:=promise==1 and beat>=2
		if taking:travel=minf(1.,travel+dt*1.22)
		to=from.lerp(to_local(mom.to_global(mom.thread_tip)),smoothstep(0.,1.,travel))
		if taking:_strand(from,to,.044*travel)
		mesh.surface_end()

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
		var distance:=camera.global_position.distance_squared_to(global_position) if camera else 0.
		var game=mom._world.get_ref()
		if not game:return
		var quality:int=game.detail_quality()
		phase+=dt
		if who<0:
			# Domna also has an independent conversation at the spring.
			if not girl:return
			girl.visible=distance<35.*35.
			if not girl.visible:return
			delay=.12 if distance>18.*18. else .033
			girl.detail(quality,distance<18.*18.)
			girl.act(dt,.47+.34*sin(phase*.81),.13,0.,0.,.2,0.)
			return
		delay=0.
		mom.detail(quality,true)
		mom.time_left=maxf(0.,mom.time_left-dt)
		if not girl:
			mom.act(dt,-.84,.21,0.,.33,0.,-.45)
			return
		girl.show()
		girl.detail(quality,true)
		girl.time_left=maxf(0.,girl.time_left-dt)
		var join:=promise==2 and beat>=2
		var taking:=promise==1 and beat>=2
		var ready:=smoothstep(.05,.72,phase)
		var nod:=sin(minf(phase,1.4)*4.49)
		var home:=beat==4 and parcel==Parcel.HOME
		var sent:=beat==4 and parcel==Parcel.SENT
		var packed:=beat==4 and parcel==Parcel.PACKED
		var warmth:=.78 if beat>=3 else .14
		var offer:=.21 if beat==0 else .24+.51*ready if beat==1 else .95
		var receive:=.32+.64*ready if taking and beat==2 else .96 if taking else .52 if join else .25
		mom.act(dt,-.6 if sent else .1 if home else .95,receive,0.,1. if home or (join and beat==3) else .0,warmth,nod if beat>=3 else 0.)
		girl.act(dt,-.9 if sent else -.3 if packed else .82,offer,1. if join else 0.,.92 if packed or sent else 0.,warmth,nod*.48 if beat<=1 else 0.)
		_wind(girl,mom,dt)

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
	girl.dress(w,false,-int(side))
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
	if girl:center=center.lerp(girl.global_position,.5)
	center.y+=1.24
	var camera:Camera3D=a.g.camera
	var side:=1. if family.water==1 else -1.
	camera.position=center+Vector3(.16*side,.24,3.56)
	camera.look_at(center)
	var height:=2.*tan(deg_to_rad(camera.fov*.5))*camera.position.distance_to(center)
	camera.translate_object_local(Vector3(height*.401,0.,0.))
	family.speak(1 if who==1 and girl else 0,a.village.beat,a.village.promised,a.village.fourth.state)

func release(a):
	var family:=_family(a)
	if family and family.who>=0:family.speak(-1)
