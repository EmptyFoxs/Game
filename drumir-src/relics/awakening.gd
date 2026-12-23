extends "res://arms20/ornaments.gd"

# Shapes are built once per form in the weapon's local frame and follow the
# animated grip. No changes to the blade sockets, reach, or the original mesh.
const MOUNT:="SoulForge"
const FLARE:=[Color("72e6ff"),Color("ff658f"),Color("cda4ff")]
const CORE:=[Color("204571"),Color("892451"),Color("633693")]
const HALO:=[Color("ffce7a"),Color("8effd3"),Color("d2b4ff")]

func wear(body,level:int,oath:int,route:=0,eater:=false):
	if not is_instance_valid(body) or not is_instance_valid(body._rig):return
	var rig:Skeleton3D=body._rig
	var old=rig.get_node_or_null(MOUNT)
	var job:int=body._job
	var key:=Vector3i(job,level,(oath if level==3 else 0)+3*route+9*int(eater))
	# Replace the conventional guard, never layer two guards on the grip.
	var workshop=rig.get_node_or_null("EquippedPiece0")
	if workshop:workshop.visible=route==0 or level<=0
	if old and (level==0 or old.get_meta("design")!=key):
		old.free()
		old=null
	if level<=0 or job<0:return
	var color:Color=FLARE[job] if level<3 else HALO[oath].lerp(FLARE[job],.40)
	if route>0:color=tint(route,eater)
	body._garb["Edge"].albedo_color=CORE[job].lerp(color,.16+.11*level)
	body._garb["Rune"].emission=color
	body._garb["Rune"].albedo_color=color
	if is_instance_valid(body._stave_light):body._stave_light.light_color=color
	if old:return
	if route>0:
		cache[key]=legendary(job,route,level,eater)
	elif not cache.has(key):
		light=Color("cbdfed") if level<3 else HALO[oath]
		mid=CORE[job]
		gem=color
		if job==1:_talon(level)
		else:_tines(level,job==2)
		var mesh:=_finish()
		var mat=mesh.surface_get_material(0)
		mat.metallic=.36
		mat.roughness=.27
		mat.emission_enabled=true
		mat.emission=color
		mat.emission_energy_multiplier=.095+.055*level
		cache[key]=mesh
	var mount:=BoneAttachment3D.new()
	mount.name=MOUNT
	mount.set_meta("design",key)
	rig.add_child(mount)
	mount.bone_name="weapon"
	var jewel:=MeshInstance3D.new()
	jewel.mesh=cache[key]
	jewel.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mount.add_child(jewel)
	if job==1 and level>=2:
		# Retractable adamant point on the staff. Open at the cast frame.
		if not cache.has("fang"):
			light=Color("fff2bf")
			_leaf(Vector3.ZERO,Vector3.UP*220,40,Vector3.BACK,Color("ef3965"))
			_leaf(Vector3.ZERO,Vector3.UP*220,40,Vector3.FORWARD,Color("ef3965"))
			var point:=_finish()
			var crystal=point.surface_get_material(0)
			crystal.emission_enabled=true
			crystal.emission=Color("ff4979")
			crystal.emission_energy_multiplier=.84
			cache["fang"]=point
		var fang:=MeshInstance3D.new()
		fang.name="Fang"
		fang.mesh=cache["fang"]
		fang.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fang.position=Vector3(0,1.187,0)
		mount.add_child(fang)
		fang.scale.y=.22

func _tines(level:int,thin:bool):
	var base:=193 if thin else 160
	for s in [-1,1]:
		var start:=Vector3(0,base,63*s)
		_jewel(start,48,82,s)
		_rod(start+Vector3.UP*50,Vector3(0,827,24*s),11,2,gem,5)
		for i in level:
			var k:=Vector3(0,base+129+i*155,45*s)
			var end:=k+Vector3((44 if thin else 69)*s,54,-10*s)
			_rod(k,end,9,6,light,5)
			_rod(end,k+Vector3(0,107,-6*s),6,1,gem,5)
		if level>=2:
			var wing:=Vector3((216 if thin else 300)*s,base+112,69*s)
			_leaf(start,wing,48,Vector3.BACK,mid)
			_leaf(wing-Vector3(s*62,51,0),wing+Vector3(s*14,138,0),28,Vector3.BACK,gem)
			_rod(wing,wing+Vector3(0,0,s*19),33,11,light,6)
			if thin:_arc(wing,Vector3(169*s,-28,87*s),Vector3(0,-115,0),17,5,light,7)
			if level==3:
				for j in 3:
					var q:=start.lerp(wing,.81-j*.22)
					_leaf(q,q+Vector3(97*s,(176 if thin else 210)-j*33,-17),33,Vector3.BACK,gem if j==0 else light)
				_arc(wing,Vector3(153*s,412,63*s),Vector3(0,535,27*s),10,3,light)
	_rod(Vector3(0,-93,0),Vector3(0,-189,0),28,14,light,6)
	_pearl(Vector3(0,-181,0),34.+9*level)

func _talon(level:int):
	for s in [-1,1]:
		var root:=Vector3(0,685,0)
		var horn:=Vector3((120+22*level)*s,1098,71*s)
		_arc(root,Vector3(218*s,831,122*s),horn,31,13,mid)
		_leaf(horn-Vector3(0,96,0),horn+Vector3(-111*s,119,16*s),41,Vector3.BACK,gem)
		_jewel(Vector3(0,786,66*s),52,99,s)
		if level>=2:
			_arc(root,Vector3(341*s,967,-55*s),Vector3(71*s,1202,0),14,3,light)
			_leaf(Vector3(0,1145,0),Vector3(69*s,1236,0),28,Vector3.BACK,light)
		if level==3:
			for j in 3:
				var knot:=horn-Vector3(j*17*s,83*j,0)
				_leaf(knot,knot+Vector3((154-j*17)*s,119-j*58,-31),39,Vector3.BACK,light if j==1 else gem)
			_pearl(horn,42.)
	for i in level:
		var loop:=Vector3(0,655-i*138,0)
		_rod(loop,loop+Vector3.UP*29,49,49,light,8)
		_rod(loop+Vector3.UP*6,loop+Vector3.UP*22,53,53,gem,8)
