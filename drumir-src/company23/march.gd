extends RefCounted
const Resident=preload("res://folk/npc.gd")
const Voices=preload("voices.gd")
const BRASS=Color("cb954e")
const HIDE=Color("653825")
const IRON=Color("43485d")
const CORD=Color("ebc38e")
var badges:={}
var members:={}
var forward:=Vector2.UP
var last:=Vector2.ZERO
var started:=false

func clear():
	for i in members.keys():dismiss(i)
	started=false

func dismiss(i:int):
	if members.has(i):
		var n=members[i].node
		if is_instance_valid(n):
			n.hide()
			n.queue_free()
		members.erase(i)

# One baked, shaded mesh per trade. The pieces use the folk rig's local bone
# coordinates and move with the spine or head instead of sliding over clothes.
func _rod(st:SurfaceTool,a:Vector3,b:Vector3,r:float,col:Color,top:=-1.):
	var cyl:=CylinderMesh.new()
	cyl.radial_segments=18 if r>.04 else 8
	cyl.rings=0
	cyl.bottom_radius=r
	cyl.top_radius=top if top>0 else r
	cyl.height=a.distance_to(b)
	var data:=cyl.get_mesh_arrays()
	var turn:=Quaternion(Vector3.UP,a.direction_to(b))
	for index in data[Mesh.ARRAY_INDEX]:
		st.set_color(col)
		st.set_normal(turn*data[Mesh.ARRAY_NORMAL][index])
		st.add_vertex((a+b)*.5+turn*data[Mesh.ARRAY_VERTEX][index])

func _badge(i:int)->ArrayMesh:
	if badges.has(i):return badges[i]
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.roughness=.64
	mat.metallic=.16
	st.set_material(mat)
	var col:Color=Voices.COLORS[i]
	match i:
		0: # Hammered lamp-band, ribbed housing and amber lens.
			_rod(st,Vector3.UP*.134,Vector3.UP*.188,.176,HIDE,.155)
			var p:=Vector3(0,.161,-.143)
			_rod(st,p,p+Vector3.FORWARD*.071,.086,BRASS,.069)
			_rod(st,p,p+Vector3.FORWARD*.081,.058,col,.048)
			_rod(st,p,p+Vector3.FORWARD*.087,.033,Color("fff2ba"))
		1: # Chalk stubs tied to a turquoise headband, in the gnoll's bind space.
			_rod(st,Vector3(0.,1.872,.024),Vector3(0.,1.956,.024),.227,col.darkened(.26),.215)
			for side in [-1.,1.]:
				var start:=Vector3(.195*side,1.917,.06)
				var tip:=Vector3(.32*side,2.084,-.067)
				_rod(st,start,tip,.036,BRASS,.047)
				_rod(st,start.lerp(tip,.76),tip+Vector3.UP*.083,.043,Color("efe9cd"),.029)
				_rod(st,start,Vector3(.33*side,1.706,-.044),.034,col,.015)
		2: # The smith's long punch and wrapped haft.
			var p:=Vector3(.206,.567,.207)
			_rod(st,Vector3(-.25,-.063,.202),p,.031,HIDE)
			_rod(st,p+Vector3(-.107,-.149,0),p,.036,col)
			_rod(st,p+Vector3(-.14,.103,0),p+Vector3(.133,-.095,0),.063,IRON,.083)
			_rod(st,p+Vector3(.101,-.072,0),p+Vector3(.13,-.092,0),.085,BRASS)
		3: # Brass sun disc and crossed blue stole.
			for sign_x in [-1.,1.]:
				_rod(st,Vector3(.16*sign_x,.43,-.094),Vector3(0,.25,-.191),.018,BRASS)
			var p:=Vector3(0,.23,-.177)
			_rod(st,p,p+Vector3.FORWARD*.043,.093,BRASS)
			_rod(st,p,p+Vector3.FORWARD*.063,.083,col,.052)
			for j in 8:
				var ray:=Vector3.UP.rotated(Vector3.BACK,j*PI/4.)
				_rod(st,p+ray*.085,p+ray*.126,.016,BRASS,.004)
		4: # Rope-tensioned drum slung over one shoulder.
			var p:=Vector3(0.,-.012,-.343)
			_rod(st,Vector3(-.162,.43,-.082),p+Vector3(.14,.08,0),.026,HIDE)
			_rod(st,p-Vector3.UP*.127,p+Vector3.UP*.127,.214,Color("923e43"))
			for sign_y in [-1.,1.]:
				var rim:Vector3=p+Vector3.UP*sign_y*.128
				_rod(st,rim-Vector3.UP*.024,rim+Vector3.UP*.024,.229,BRASS)
			_rod(st,p,p+Vector3.UP*.155,.212,CORD)
			for j in 12:
				var a:=Vector3.RIGHT.rotated(Vector3.UP,j*PI/6.)*.223
				var b:=a.rotated(Vector3.UP,PI/12.)
				_rod(st,p+a+Vector3.UP*.122,p+b-Vector3.UP*.127,.009,CORD)
	st.index()
	badges[i]=st.commit()
	return badges[i]

func _spawn(t,i:int,at:Vector2):
	var g=t.g
	var n
	if i==1:
		n=g.make_actor("archer",at)
		n.scale=Vector3.ONE*.91
		n.ground_height=g.hero.ground_height
	else:
		n=Resident.new()
		g.units.add_child(n)
		var old:=Resident._resident
		Resident._resident=2 if i==0 else 1
		n.setup(["citizen","","smith","priest","citizen"][i])
		Resident._resident=old
		var contact:=MeshInstance3D.new()
		contact.mesh=g.shadow_mesh
		contact.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		contact.position.y=.052
		n.add_child(contact)
		n.position=g.floor_pos(at)
	var socket:=BoneAttachment3D.new()
	n._rig.add_child(socket)
	socket.bone_name="head" if i in [0,1] else "body"
	var item:=MeshInstance3D.new()
	item.mesh=_badge(i)
	if i==1:item.transform=n._rig.get_bone_global_rest(socket.bone_idx).affine_inverse()
	socket.add_child(item)
	n.name="Companion"+str(i)
	g.aim(n,forward)
	members[i]={"node":n,"velocity":Vector2.ZERO,"act":0.}

func move(t,party:Array,dt:float):
	var g=t.g
	var here:Vector2=g.xz(g.hero.position)
	if not started:
		forward=g.face.normalized()
		if forward.is_zero_approx():forward=Vector2.UP
		started=true
	elif last.distance_squared_to(here)>.00001:
		var target:=last.direction_to(here)
		forward=forward.rotated(clampf(forward.angle_to(target),-dt*4.,dt*4.))
	last=here
	for slot in party.size():
		var i:int=party[slot]
		var offset:=forward.orthogonal()*(1.28 if slot==0 else -1.28)-forward*1.6
		var goal:Vector2=g.slide(here,offset,.4)
		if goal.distance_squared_to(here)<.87:goal=g.slide(here,-offset,.4)
		if not members.has(i):_spawn(t,i,goal)
		var m:Dictionary=members[i]
		var n=m.node
		var p:Vector2=g.xz(n.position)
		var speed:Vector2=((goal-p)*3.4).limit_length(7.)
		if t.voyage.active and not g.clear_path(p,goal,.4):
			speed=g.direction_to(p,goal,.4)*minf(7.,p.distance_to(goal)*3.4)
		for other in [g.hero,t.convoy]:
			if not is_instance_valid(other):continue
			var diff:Vector2=p-g.xz(other.position)
			if diff.length()<1.:speed+=diff.normalized()*(1.-diff.length())*9.
		for other in members:
			if other==i:continue
			var diff:Vector2=p-g.xz(members[other].node.position)
			if diff.length()<1.1:speed+=diff.normalized()*(1.1-diff.length())*6.
		m.velocity=m.velocity.move_toward(speed.limit_length(7.),dt*19.)
		var next:Vector2=g.slide(p,m.velocity*dt,.4)
		var walk:=p.distance_squared_to(next)>.0225*dt*dt
		var look:=p.direction_to(next if walk else here)
		if not look.is_zero_approx():
			n.rotation.y=rotate_toward(n.rotation.y,atan2(-look.x,-look.y),dt*6.)
		n.position=g.floor_pos(next)
		m.act=maxf(0.,m.act-dt)
		if i==1:
			n.pose(dt,"run" if walk else "idle",0.)
		else:
			n.walking(walk)
			n.attend(0.,false,m.act>0.,["forge","","smith","temple","herald"][i] if m.act>0. else "")
