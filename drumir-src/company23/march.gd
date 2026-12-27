extends RefCounted
const Resident=preload("res://folk/npc.gd")
const Signals=preload("signals28.gd")
const BRASS=Color("cb954e")
const HIDE=Color("653825")
const IRON=Color("43485d")
const CORD=Color("ebc38e")
var gear=preload("gear28.gd").new()
var formation=preload("formation28.gd").new()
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
	var col:Color=preload("voices.gd").COLORS[i]
	match i:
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
	if i==0:n.set_process(false) # advances with the march, before the gesture
	if i<2:
		gear.dress(n,i,g.get_tree().get_meta(&"sculpt24",1))
	else:
		var socket:=BoneAttachment3D.new()
		n._rig.add_child(socket)
		socket.bone_name="body"
		var item:=MeshInstance3D.new()
		item.mesh=_badge(i)
		if i in [3,4]:item.rotation.y=PI
		socket.add_child(item)
	n.name="Companion"+str(i)
	g.aim(n,forward if i==1 else -forward)
	members[i]={"node":n,"velocity":Vector2.ZERO,"act":0.,"action_at":at,"reply":false}

func move(t,party:Array,dt:float):
	if dt<=0.:return
	var g=t.g
	var here:Vector2=g.xz(g.hero.position)
	if not started:
		forward=g.face.normalized()
		if forward.is_zero_approx():forward=Vector2.UP
	forward=formation.update(t,here,last,forward,not started,dt)
	last=here
	started=true
	var first:=Vector2.INF
	for slot in party.size():
		var i:int=party[slot]
		var goal:Vector2=formation.place(g,here,forward,slot,first)
		first=goal
		if not members.has(i):_spawn(t,i,goal)
		var m:Dictionary=members[i]
		var n=m.node
		var p:Vector2=g.xz(n.position)
		var peer:=Vector2.INF
		if party.size()==2 and members.has(party[1-slot]):
			peer=g.xz(members[party[1-slot]].node.position)
		var next:Vector2=formation.step(g,m,p,goal,here,peer,forward,slot,dt)
		var walk:bool=m.velocity.length_squared()>(.0225 if m.get("walk",false) else .0625)
		var look:=p.direction_to(next) if walk else next.direction_to(here)
		var acting:bool=i<2 and m.act>0. and m.has("action_at") and m.velocity.length_squared()<3.24
		if acting:look=next.direction_to(m.action_at)
		if not look.is_zero_approx():
			# Folk rigs face +Z, while Mel uses the gnoll warrior's -Z.
			var yaw:=atan2(look.x,look.y)+(PI if i==1 else 0.)
			n.rotation.y=rotate_toward(n.rotation.y,yaw,dt*(10. if acting else 6.))
		n.position=g.floor_pos(next)
		m.walk=walk
		m.look=Vector2(sin(n.rotation.y),cos(n.rotation.y))*(-1. if i==1 else 1.)
		m.act=maxf(0.,m.act-dt)
		if i<2:
			Signals.animate(m,i,dt,walk)
		else:
			n.walking(walk)
			n.attend(0.,false,m.act>0.,["forge","","smith","temple","herald"][i] if m.act>0. else "")
