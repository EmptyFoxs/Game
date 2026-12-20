extends RefCounted

# Slots follow wild/geo.gd. All transforms are local to the work site, so
# moving the camera or streaming the adjacent tile cannot move an impact.
const CONTACT=[.68,.59,1.04,.57,.91,1.21]
const TONES=[Color("c17e54"),Color("e5a95b"),Color("c2824d"),Color("b4d16a"),Color("4ad7eb"),Color("d989ff")]
const FACETS=[Color("f5c974"),Color("ffdd9a"),Color("edc796"),Color("fff5d6"),Color("c4fffc"),Color("ffd6ff")]
const CUT=[-.28,-.31,-.04,-.18,-.22,.0]
const RAISE=[1.03,1.02,.41,.48,.89,.49]
const CAPACITY:=36
const IMPACT:=.093
var root:Node3D
var tool:MeshInstance3D
var flakes:MultiMesh
var slot:=0
var _bank:={}
var _shard:ArrayMesh
var _lit:StandardMaterial3D
var _chips:StandardMaterial3D
var _rng:=RandomNumberGenerator.new()
var _clock:=0.
var _time:=1.
var _pending:=false
var _good:=false
var _perfect:=false
var _swing:=1.
var _height:=0.
var _distance:=0.
var _loose:Array=[]
var _tip:=Vector3.ZERO
var _point:=Vector3.ZERO
var _prop:MeshInstance3D
var _working:MeshInstance3D
var _original:=Transform3D.IDENTITY
var _fall:=0.

func clear():
	if is_instance_valid(_prop):_prop.show()
	_prop=null
	_working=null
	_fall=0.
	if is_instance_valid(root):
		root.hide()
		root.queue_free()
	root=null
	tool=null
	flakes=null
	_pending=false
	_loose.clear()
	_clock=0.
	_time=1.

func begin(g,site:Dictionary):
	clear()
	if not is_instance_valid(g.wild.root) or g.wild.root.is_queued_for_deletion():return
	slot=site.get("slot",-1)
	if slot<0 or slot>=6 or not site.has("pos"):return
	var target:Vector3=g.floor_pos(site.pos)
	var toward:=target-Vector3(g.hero.position)
	toward.y=0.
	_distance=toward.length()
	var tangent:Vector3=g.camera.global_transform.basis.x
	tangent.y=0.
	tangent=tangent.normalized()
	# Keep the tool readable almost end-on. The head always makes contact
	# on the near edge, even if the hero is standing right over the deposit.
	if _distance<.44:toward=tangent
	toward=toward.normalized()
	var dot:=toward.dot(tangent)
	if absf(dot)<.46:
		toward=(toward+tangent*(.46-absf(dot))*(-1. if dot<0. else 1.)).normalized()
	root=Node3D.new()
	root.name="Gathering"
	g.wild.root.add_child(root)
	root.transform=Transform3D(Basis(toward,Vector3.UP,toward.cross(Vector3.UP)),target)
	_height=CONTACT[slot]
	_point=Vector3(-.21,_height,.0)
	if slot==1:
		# Centre the blow on the stacked logs in the rotated timber model.
		_point=root.basis.inverse()*(Basis(Vector3.UP,-.54)*Vector3(.21,_height,.21))
	elif slot==2:
		_point=root.basis.inverse()*Vector3(.09,_height,.13)
	_rng.seed=hash(site.pos)+slot
	if _lit==null:_materials()
	if not _bank.has(slot):_bank[slot]=Smith.new().make(slot)
	_tip=_bank[slot][1]
	tool=MeshInstance3D.new()
	tool.name="Implement"
	tool.mesh=_bank[slot][0]
	tool.material_override=_lit
	root.add_child(tool)
	var cloud:=MultiMeshInstance3D.new()
	cloud.name="Fragments"
	cloud.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flakes=MultiMesh.new()
	flakes.transform_format=MultiMesh.TRANSFORM_3D
	flakes.use_colors=true
	flakes.mesh=_shard
	flakes.instance_count=CAPACITY
	flakes.visible_instance_count=0
	flakes.custom_aabb=AABB(Vector3(-3,-.3,-3),Vector3(6,4,6))
	cloud.multimesh=flakes
	cloud.material_override=_chips
	root.add_child(cloud)
	_prepare_prop(site.get("node"))
	_swing=1.
	_pose()

# Work on the same mesh with a private copy of its shader parameters.
# The normal building cutaway would hide a deposit at arm's length.
# The authoritative site remains owned and streamed by the world.
func _prepare_prop(holder):
	if not is_instance_valid(holder):return
	for child in holder.get_children():
		if not (child is MeshInstance3D and child.visible and child.material_override is ShaderMaterial):continue
		_prop=child
		var mat:ShaderMaterial=child.material_override.duplicate()
		mat.set_shader_parameter("focus",Vector2(10000.,10000.))
		_working=MeshInstance3D.new()
		_working.mesh=_prop.mesh
		_working.material_override=mat
		root.add_child(_working)
		_working.global_transform=_prop.global_transform
		_original=_working.transform
		_prop.hide()
		return

func _prop_pose(dt:float):
	if not is_instance_valid(_working):return
	var used:bool=not is_instance_valid(_prop) or not is_instance_valid(_prop.get_parent()) or not _prop.get_parent().visible
	if used and _time>=IMPACT:_fall=minf(1.,_fall+dt/.225)
	if _fall>=1.:
		_working.hide()
		return
	var frame:=_original
	var age:=maxf(0.,_time-IMPACT)
	var shake:=sin(age*45.)*(1.-smoothstep(.0,.19,age))*(.042 if _good else .014)
	frame.origin+=Vector3(shake,-.12*_fall,0)
	frame.basis=Basis(Vector3.BACK,shake)*frame.basis.scaled_local(Vector3.ONE*(1.-smoothstep(.0,1.,_fall)))
	_working.transform=frame

func _materials():
	_lit=StandardMaterial3D.new()
	_lit.vertex_color_use_as_albedo=true
	_lit.vertex_color_is_srgb=true
	_lit.cull_mode=BaseMaterial3D.CULL_DISABLED
	_lit.metallic=.22
	_lit.roughness=.43
	_chips=StandardMaterial3D.new()
	_chips.vertex_color_use_as_albedo=true
	_chips.vertex_color_is_srgb=true
	_chips.cull_mode=BaseMaterial3D.CULL_DISABLED
	_chips.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	var shape:=Smith.new()
	shape.jewel(0.,0.,0.,1.,Color.WHITE)
	_shard=shape.finish()

func strike(good:bool,perfect:bool):
	if not is_instance_valid(root):return
	if _pending:_burst()
	_good=good or perfect
	_perfect=perfect
	_swing=-_swing
	_pending=true
	_time=0.
	_pose()

func tick(dt:float):
	if not is_instance_valid(root) or root.is_queued_for_deletion():return
	_clock+=dt
	_time+=dt
	if _pending and _time>=IMPACT:
		_pending=false
		_burst()
	_pose()
	_prop_pose(dt)
	if not _loose.is_empty():_drift(dt)

func _pose():
	var t:=_time
	var strike_angle:float=CUT[slot]
	var ready:float=RAISE[slot]+.026*sin(_clock*3.9)
	var wind:=smoothstep(.0,IMPACT,t)
	var recover:=smoothstep(IMPACT+.047,.4,t)
	var load:=wind*(1.-recover)
	var swing:=lerpf(ready,strike_angle,load)
	swing+=sin(PI*recover)*.155
	var slide:=.0
	var yaw:=0.
	if slot in [2,3]:
		# Pull the scraper across the hide or reap the stems sideways.
		var sweep:=(1.-2.*smoothstep(.0,.225,t))*(1.-recover)
		sweep*=smoothstep(.0,.044,t)
		yaw=.66*sweep*_swing
		slide=.17*sweep*_swing
	elif slot==5:
		yaw=.08*sin(_clock*3.)
	var windup:=Basis(Vector3.UP,yaw)*Basis(Vector3.BACK,swing)
	var grip:=_point-Basis(Vector3.BACK,strike_angle)*_tip
	grip+=Vector3(-.11*(1.-load),.044*sin(_clock*3.)*(1.-load),slide)
	if not _good and _time<.4:grip+=Vector3(-.13,.12,.08)*load
	# Short follow-through and recoil are independent of the gathering timer.
	var age:=maxf(0.,t-IMPACT)
	grip.y+=.045*sin(age*44.)*maxf(0.,1.-age/.19)
	tool.transform=Transform3D(windup,grip)

func _burst():
	var amount:=19 if _perfect else (12 if _good else 4)
	for i in amount:
		if _loose.size()>=CAPACITY:_loose.pop_front()
		var angle:=TAU*i/amount+_rng.randf_range(-.24,.24)
		var speed:=_rng.randf_range(1.35,3.16)*(1. if _good else .53)
		var lift:=_rng.randf_range(1.65,3.93)
		if slot==5:lift*=.66
		var axis:=Vector3(cos(angle),0.,sin(angle))
		var velocity:=axis*speed+Vector3.UP*lift
		var r:=_rng.randf_range(.036,.073)
		var size:=Vector3(r,r*1.31,r)
		if slot in [1,2,3]:size=Vector3(r*.56,r*2.28,r*.36)
		if slot in [4,5]:size=Vector3(r*.69,r*1.87,r*.69)
		var hue:Color=FACETS[slot] if i%3==0 else TONES[slot]
		if _perfect and i%4==0:
			hue=Color("ffed9d")
			size=Vector3(.023,.154,.023)
		elif not _good:hue=hue.darkened(.4)
		_loose.append({"p":_point+axis*.095+Vector3.UP*.08,"v":velocity,"size":size,"age":.0,"life":_rng.randf_range(.28,.52),
			"axis":axis,"spin":_rng.randf_range(-17.,17.),"hue":hue})

func _drift(dt:float):
	for i in range(_loose.size()-1,-1,-1):
		var f:Dictionary=_loose[i]
		f.age+=dt
		if f.age>=f.life:
			_loose.remove_at(i)
			continue
		if slot==5:
			f.v=f.v.rotated(Vector3.UP,dt*6.7)
			f.v.y+=dt*1.1
		else:f.v.y-=dt*(6. if slot==3 else 13.6)
		f.p+=f.v*dt
		if f.p.y<.045:
			f.p.y=.045
			f.v.y=absf(f.v.y)*.23
			f.v*=.64
	for i in _loose.size():
		var f:Dictionary=_loose[i]
		var fade:=1.-smoothstep(.36,1.,f.age/f.life)
		var spin:=Basis(f.axis,f.spin*f.age).scaled_local(f.size*fade)
		flakes.set_instance_transform(i,Transform3D(spin,f.p))
		flakes.set_instance_color(i,f.hue)
	flakes.visible_instance_count=_loose.size()

class Smith extends "res://wild/places/atelier.gd":
	const EDGE:=Color("e5f6fb")
	const BLUE:=Color("607e96")
	const GRIP:=Color("603025")
	const HONEY:=Color("d49449")

	func _shaft(length:float):
		rod(Vector3(-.18,0,0),Vector3(length,0,0),.049,HONEY,WOOD,8,.062)
		rod(Vector3(-.18,0,0),Vector3(.144,0,0),.058,GRIP,WOOD,7)
		for x in [-.18,.123,length-.13]:
			rod(Vector3(x,0,0),Vector3(x+.046,0,0),.071,BRASS,METAL,8)
		jewel(-.179,0,0,.07,BRASS)

	func _blade(x:float,top:float,bottom:float,w:float):
		for s in S:
			var z:float=s*.071
			face([Vector3(x-.092,top,z),Vector3(x+.09,top,z),Vector3(x+w,bottom,z*.43),Vector3(x-w,bottom,z*.43)],BLUE,METAL)
			face([Vector3(x-w,bottom,z*.43),Vector3(x+w,bottom,z*.43),Vector3(x+w+.01,bottom-.062,0.),Vector3(x-w-.01,bottom-.062,0.)],EDGE,METAL)
			face([Vector3(x+s*.09,top,.07),Vector3(x+s*.09,top,-.07),Vector3(x+s*w,bottom,-.03),Vector3(x+s*w,bottom,.03)],IRON,METAL)

	func make(kind:int)->Array:
		var length:float=[.88,.78,.62,.62,.68,.76][kind]
		_shaft(length)
		var head:=Vector3(length,0,0)
		var tip:=head
		match kind:
			0: # pick with a tapered steel point
				box(length,0,0,.17,.24,.177,IRON,METAL)
				for s in S:
					var mid:=head+Vector3(-.049,.242*s,0.)
					var end:=head+Vector3(-.17,.43*s,0.)
					rod(head,mid,.119,BLUE,METAL,6,.073)
					rod(mid,end,.073,EDGE,METAL,6,.012)
					if s<0.:tip=end
				jewel(length,0,.117,.062,BRASS)
				jewel(length,0,-.117,.062,BRASS)
			1: # bearded felling axe
				box(length,.074,0,.23,.222,.174,IRON,METAL)
				_blade(length,.037,-.264,.238)
				rod(head+Vector3(0,0,-.099),head+Vector3(0,0,.099),.061,BRASS,METAL,6)
				tip=head+Vector3(.14,-.326,0.)
			2: # broad drawknife
				box(length,.0,0,.18,.12,.13,BRONZE,METAL)
				_blade(length,.023,-.149,.262)
				tip=head+Vector3(0,-.211,0.)
			3: # curved sickle
				var prev:=head
				for i in range(1,11):
					var angle:=i*.408
					var p:=head+Vector3(sin(angle),cos(angle)-1.,0.)*.217
					rod(prev,p,.072-i*.0056,EDGE if i>4 else BLUE,METAL,5,.065-i*.0056)
					if i==8:tip=p
					prev=p
			4: # jeweller's hammer
				box(length,.03,0,.231,.442,.204,BLUE,METAL)
				for s in S:box(length,s*.225,0,.29,.095,.26,EDGE,METAL)
				box(length,.0,0,.26,.13,.237,BRASS,METAL)
				for s in S:jewel(length,0,s*.124,.078,Color("50effa"))
				tip=head+Vector3(0,-.27,0.)
			5: # forked focus with a suspended amethyst
				for s in S:
					var prong:=head+Vector3(.127,.174*s,0.)
					rod(head,prong,.054,BRASS,METAL,6)
					rod(prong,head+Vector3(.31,.119*s,0.),.051,IVORY,METAL,6,.015)
				tip=head+Vector3(.213,0,0.)
				jewel(tip.x,.0,.0,.119,Color("d980fb"))
		return [finish(),tip]
