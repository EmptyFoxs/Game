extends RefCounted

# Seconds are local to this world. A menu, an arena restart or another
# character must never inherit a time scale from the previous encounter.
const JADE=Color("99fae2")
const GOLD=Color("ffcc7e")
var g
var slow:=0.
var shafts:=[]
var wood:StandardMaterial3D
var fletching:StandardMaterial3D
const RAMP=.32

func _init(game):g=game

func reset():
	slow=0.
	for arrow in shafts:
		if is_instance_valid(arrow.node):arrow.node.queue_free()
	shafts.clear()

func focus():
	if g.arena14.active:return
	slow=RAMP
	g.sound.play("chime")
	var p:Vector2=g.xz(g.hero.position)
	g.ring(p,.68,JADE,.28)
	g.sparks(p,JADE)

func tick(dt:float)->float:
	var lost:=0.
	if slow>0.:
		var part:=minf(slow,dt)
		lost=part*.61*smoothstep(0.,.155,slow-part*.5)
		slow-=part
	for i in range(shafts.size()-1,-1,-1):
		var a=shafts[i]
		if not is_instance_valid(a.node):
			shafts.remove_at(i)
			continue
		a.life-=dt-lost
		if a.life<.4:a.node.scale=Vector3.ONE*maxf(.001,a.life/.4)
		if a.life<=0.:
			a.node.queue_free()
			shafts.remove_at(i)
	return dt-lost

func hud(h):
	if slow<=0. or g.hp<=0. or not is_instance_valid(g.hero):return
	var c:Vector2=g.camera.unproject_position(g.hero.position+Vector3.UP*.94)
	var age:=1.-slow/RAMP
	var col:=Color(JADE,.64*sin(PI*age))
	for i in 12:
		var a:=PI*i/6.+age*.21
		var d:=Vector2.from_angle(a)
		var r:=58.+age*65.
		h.draw_arc(c,r,a,a+.36,10,col,1.6,true)
		h.draw_line(c+d*(r+2),c+d*(r+9.+(9 if i%3==0 else 0)),col,2.,true)

func _shaft(parent:Node3D,from:Vector3,to:Vector3,r:float,material:Material):
	var node:=MeshInstance3D.new()
	var mesh:=CylinderMesh.new()
	mesh.height=from.distance_to(to)
	mesh.top_radius=r
	mesh.bottom_radius=r
	mesh.radial_segments=6
	mesh.rings=0
	mesh.material=material
	node.mesh=mesh
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	node.position=(from+to)*.5
	node.quaternion=Quaternion(Vector3.UP,from.direction_to(to))

func lodge(dir:Vector2):
	var hero=g.hero
	if g.build.job!=0 or hero._shield<0 or not is_instance_valid(hero._rig):return
	if wood==null:
		wood=StandardMaterial3D.new()
		wood.albedo_color=Color("ab7741")
		fletching=StandardMaterial3D.new()
		fletching.albedo_color=Color("ead8a9")
	# Follow the live hand socket. Coordinates in shield space, derived
	# from the same centre as the inlaid shield boss in insignia.gd.
	var pin:=BoneAttachment3D.new()
	hero._rig.add_child(pin)
	pin.bone_idx=hero._shield
	var n:=shafts.size()
	var base:=Vector3(.044+cos(n*2.4)*.13,sin(n*2.4)*.145,.24)
	var tail:=base+Vector3(g.face.cross(-dir)*.51,(n-1.)*.063,.69)
	_shaft(pin,base,tail,.013,wood)
	_shaft(pin,base.lerp(tail,.81),tail,.03,fletching)
	if n>=3:
		var old=shafts.pop_front()
		if is_instance_valid(old.node):old.node.queue_free()
	shafts.append({"node":pin,"life":5.8})
	g.sparks(g.xz(hero.position)+g.face*.46,GOLD)
	g.effects.back().height=1.13

func interrupt(f,amount:float,strong:bool):
	if amount<1. or f.dead or f.wind<=f.duration*.34 or f.style not in ["sigil","shot"]:return
	if f.kind=="boss" or g.arena14.active or g.hunts14.active:return
	# A forceful hit or a precise hit in the last fifth of a wind-up.
	if not strong and (f.wind>f.duration*.49 or amount<maxf(4.,f.maximum*.04)):return
	f.wind=0.
	f.stun=maxf(.43,f.stun)
	f.cool=maxf(.85,f.cool)
	var p:Vector2=g.xz(f.node.position)
	g.ring(p,1.06,GOLD,.36)
	g.floating.append({"p":p,"text":"Срыв заклинания" if f.style=="sigil" else "Сбит прицел","life":.87,"color":GOLD})

func break_cast(smash:bool):
	if not smash or not g.cast or g.state!="attack" or g.phase>=g.CAST_POINT or g.hero_hit.get("done",false):return
	g.state="idle"
	g.cast=false
	g.phase=0.
	g.buffer=0.
	g.hero_hit.clear()
	g.floating.append({"p":g.xz(g.hero.position),"text":"Заклинание сорвано","life":1.03,"color":Color("ff996d")})

# Only a genuine impulse through an exposed edge can topple an enemy.
# Rail constraints still apply to normal walking and player dodges.
func _drop(p:Vector2,v:Vector2)->bool:
	if g.locals.active or g.siege.active or g.trail.active or g.expedition.active or g.arena14.active or g.hunts14.active or g.in_city:return false
	if v.length_squared()<10.5:return false
	var ahead:=p+v.normalized()*.86
	if g.wild.active:
		if not g.wild.data.land(p):return false
		if not g.wild.data.land(ahead):return true
		var rim:=p+v.normalized()*1.95
		return g.wild.scenery.elevation(p)-g.wild.scenery.elevation(rim)>1.38
	return absf(p.y)<4.95 and absf(p.x)>g.RAIL-.64 and signf(p.x)*v.x>3.05

func over_edge(f)->bool:
	if f.dead or f.kind=="boss" or not _drop(g.xz(f.node.position),f.shove):return false
	var dir:Vector2=f.shove.normalized()
	f.over_edge=true
	var p:Vector2=g.xz(f.node.position)
	g.damage_foe(f,f.maximum*8.+64.,dir,true)
	if not f.dead:
		f.erase("over_edge")
		return false
	g.floating.append({"p":p,"text":"За край","life":.8,"color":JADE})
	return true

func launch(f,dir:Vector2,strong:bool):
	if g.arena14.active or g.hunts14.active or f.kind=="boss":return
	var p:Vector2=g.xz(f.node.position)
	var drop:bool=f.get("over_edge",false) or _drop(p,f.shove)
	if not strong and not drop:return
	var v:Vector2=f.shove if not f.shove.is_zero_approx() else dir*3.
	if drop:v=dir.normalized()*4.6
	var vel:=Vector3(v.x,2.5 if drop else minf(2.3,v.length()*.42),v.y)
	var dc:float=g.xz(-f.node.basis.z).cross(dir)
	var shadow=f.node.get_node_or_null("Contact")
	if drop and shadow!=null:shadow.hide()
	f.fall={"v":vel,"side":dc,"edge":drop,"joints":[],"base":f.node.position.y}
	if f.node.creature==null and is_instance_valid(f.node._rig) and g.quality!=0:
		var rig:Skeleton3D=f.node._rig
		for name in ["upperarm.l","upperarm.r","upperleg.l","upperleg.r"]:
			var joint:=rig.find_bone(name)
			if joint<0 or rig.get_bone_children(joint).is_empty():continue
			var child:=rig.get_bone_children(joint)[0]
			var a:Vector3=(rig.global_transform*rig.get_bone_global_pose(joint)).origin
			var b:Vector3=(rig.global_transform*rig.get_bone_global_pose(child)).origin
			f.fall.joints.append({"a":joint,"b":child,"p":b,"v":vel.rotated(Vector3.UP,.36 if name.ends_with("l") else -.36),"r":a.distance_to(b)})

# A driven death animation supplies the pelvis. Each limb end is a
# constrained particle with independent inertia, gravity and ground contact.
# Rotate its parent toward the simulated endpoint after sampling the clip.
func _ragdoll(f,dt:float):
	if f.fall.joints.is_empty():return
	var rig:Skeleton3D=f.node._rig
	var blend:=smoothstep(0.,.09,f.clock)*(1.-smoothstep(.64,1.09,f.clock))
	if blend<=0.:return
	for j in f.fall.joints:
		var basis:Transform3D=rig.global_transform*rig.get_bone_global_pose(j.a)
		var endpoint:Vector3=(rig.global_transform*rig.get_bone_global_pose(j.b)).origin
		if j.r<.001:continue
		var before:Vector3=j.p
		j.v.y-=12.*dt
		j.p+=j.v*dt
		if not f.fall.edge:j.p.y=maxf(j.p.y,f.node.position.y+.06)
		j.p=basis.origin+basis.origin.direction_to(j.p)*j.r
		j.v=((j.p-before)/maxf(.0001,dt)).limit_length(7.)*exp(-dt*3.)
		var current:Vector3=basis.origin.direction_to(endpoint)
		var desired:Vector3=basis.origin.direction_to(j.p)
		if current.length_squared()<.99 or desired.length_squared()<.99:continue
		var local:=basis.basis.orthonormalized().inverse()
		var offset:=Quaternion((local*current).normalized(),(local*desired).normalized())
		var strength:=minf(blend,.78/maxf(.001,absf(offset.get_angle())))
		rig.set_bone_pose_rotation(j.a,(rig.get_bone_pose_rotation(j.a)*Quaternion.IDENTITY.slerp(offset,strength)).normalized())

func tumble(f,dt:float)->bool:
	if not f.has("fall"):return false
	var data:Dictionary=f.fall
	if f.clock>1.55:
		if data.edge:
			f.node.hide()
			return true
		return false
	if dt<=0.:return true
	f.node.pose(dt,"dead",minf(f.clock*1.19,1.))
	var pos:Vector3=f.node.position
	var v:Vector3=data.v
	var delta:=v*dt-Vector3.UP*8.*dt*dt
	v.y-=16.*dt
	if data.edge:
		f.node.position+=delta
		f.node.rotate_y((1.+data.side)*dt)
		f.node.rotate_x(-dt*2.)
	else:
		var q:Vector2=g.slide(g.xz(pos),g.xz(delta),.32)
		var surface:Vector3=g.floor_pos(q)
		f.node.position=Vector3(q.x,maxf(surface.y,pos.y+delta.y),q.y)
		if f.node.position.y<=surface.y+.001:
			v.y=-v.y*.16 if v.y< -1.8 else 0.
			v=v.move_toward(Vector3(0.,v.y,0.),dt*17.)
		else:v*=exp(-dt*1.8)
		f.node.rotate_y(data.side*dt*v.length()*.7)
	data.v=v
	_ragdoll(f,dt)
	return true
