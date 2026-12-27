extends SceneTree
# Rebuild the GPU's weighted cape vertices in the moving deck/saddle
# frame. Check the imported two-joint cloak and both fine meshes.
const Actor=preload("res://actors/actor.gd")
const Ship=preload("res://mounts/ship.gd")
const Beast=preload("res://mounts/beast.gd")
var checks:=0
var failures:=0
var samples:=0
var min_gap:=Vector4.ONE*99.
var h:Actor
var rig:Skeleton3D
var skin:Skin
var points:=PackedVector3Array()
var weights:=PackedFloat32Array()
var joints:=PackedInt32Array()
var names:=PackedInt32Array()
var transforms:Array[Transform3D]=[]

func _initialize():
	run.call_deferred()

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		if failures<9:printerr("FAIL ",label)

func pattern():
	var item:MeshInstance3D=h.cape28.cloth if h.cape28 else h._parts[0]
	rig=item.get_node(item.skeleton)
	skin=item.skin
	points.clear()
	weights.clear()
	joints.clear()
	names.clear()
	transforms.resize(skin.get_bind_count())
	for i in skin.get_bind_count():
		names.append(skin.get_bind_bone(i) if skin.get_bind_bone(i)>=0 else rig.find_bone(skin.get_bind_name(i)))
	for i in item.mesh.get_surface_count():
		var a:=item.mesh.surface_get_arrays(i)
		var b:PackedInt32Array=a[Mesh.ARRAY_BONES]
		var w:PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
		var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
		for k in v.size():
			if not h.cape28 and names[b[k*4]] not in [h._mantle,h._hem]:continue
			points.append(v[k])
			for j in 4:
				weights.append(w[k*4+j])
				joints.append(b[k*4+j])
	check(points.size()>30,"cape vertices")

func sample(frame:Transform3D,ship:Ship,label:String):
	var x:=frame.affine_inverse()*rig.global_transform
	for i in names.size():
		transforms[i]=x*rig.get_bone_global_pose(names[i])*skin.get_bind_pose(i)
	var gap:=Vector4.ONE*99.
	var lamp:=ship._at(.63,1.,1.) if ship else Vector3.ZERO
	var offset:=Vector2(lamp.x,lamp.z)
	var rim:=PackedVector3Array()
	if ship:
		for n in 10:rim.append(ship._at(n/9.,1.,1.))
	var nearest:=Vector3.ZERO
	for k in points.size():
		var point:=points[k]
		var p:=Vector3.ZERO
		for j in range(4*k,4*k+4):
			if weights[j]>0.:p+=(transforms[joints[j]]*point)*weights[j]
		samples+=1
		if ship:
			var q:=absf(p.z)/float(Ship.LENGTH[ship.hull])
			var section:=minf(q*9.,8.99999)
			var row:=floori(section)
			var side:=rim[row].lerp(rim[row+1],section-row)
			# Include the brass rod radius, the planking and both aft lamps.
			var border:=maxf(side.x-.046-absf(p.x),p.y-side.y-.046)
			if border<gap.x:nearest=p
			gap.x=minf(gap.x,border)
			gap.y=minf(gap.y,p.y-ship.deck_edge[row].lerp(ship.deck_edge[row+1],section-row).y)
			gap.z=minf(gap.z,maxf(Vector2(absf(p.x),p.z).distance_to(offset)-.117,p.y-lamp.y-.54))
		elif p.z<.83 and absf(p.x)<.346:
			gap.w=minf(gap.w,p.y-1.53)
	min_gap=min_gap.min(gap)
	check(gap.x>0. and gap.y>0. and gap.z>0. and gap.w>0.,label+" gap "+str(gap)+" "+str(nearest))

func water(ship:Ship,dt:float,label:String):
	ship.dock()
	var f:=Vector2.UP
	var pos:=Vector2(3.,-9.)
	for j in 81:
		var run:=j>0 and j<61
		var elapsed:=dt if j>0 else 0.
		if run:
			f=f.rotated((3.8 if j<30 else -3.8)*dt)
			pos+=f*8.*dt
		h.rotation.y=-Vector2.UP.angle_to(f)
		h.position=Vector3(pos.x,0.,pos.y)
		if h.cape28:h.cape28.weather((1. if j<32 else 0.),0.,(1. if j<46 else 0.),j*dt,dt,true)
		var motion:=ship.motion(elapsed,run,pos,f,1.,j*dt,8. if run else 0.)
		ship.boat.transform=h.transform*motion
		h.sit(elapsed,motion.translated_local(Ship.SEAT),false,ship.steering,ship.force)
		if j in [0,1,13,28,37,44,53,60,72,80]:sample(ship.boat.global_transform,ship,label+" boat %d frame %d"%[ship.hull,j])
	h.pose(.016,"idle",0.)
	check(h._rig.get_bone_pose_scale(h._mantle).is_equal_approx(Vector3.ONE),"landing unfolds garment")
	if h.cape28:check(not h.cape28.gathered,"rails released")

func ride(beast:Beast,label:String):
	var dt:=1./60.
	for j in 48:
		h.rotation.y+=.058
		beast.mount.transform=h.transform
		var seat:=beast.motion(dt if j>0 else 0.,dt*6.,Vector2(.2,-.14))
		var sway:=clampf(beast.bend-(beast.body.rotation.x-beast.lean.x)*12.,-1.2,1.2)
		h.sit(dt if j>0 else 0.,seat,true,sway,beast.weight)
		if j in [0,2,14,47]:sample(beast.body.global_transform,null,label+" ride %d"%j)
	h.pose(.016,"idle",0.)

func steer():
	var c=h.cape28
	c.clear_weather()
	var offsets:=[]
	for direction in [-1.,1.]:
		var t:=Transform3D(Basis.IDENTITY,Ship.SEAT)
		h._time=0.
		for j in 60:
			h.sit(1./60.,t,false,direction,1.)
		offsets.append(c.bends[6].z)
		h.pose(0.,"idle",0.)
	check(offsets[0]>.005 and offsets[1]<-.005,"spring lags the rudder towards the outside")
	check(not c.gathered and c.rig.get_bone_pose_position(4).is_equal_approx(c.rig.get_bone_rest(4).origin),"rest width on shore")

func run():
	var host:=Node3D.new()
	root.add_child(host)
	var ships:Array[Ship]=[]
	for i in 3:
		var ship:=Ship.new()
		ship.build(host,i,2)
		ships.append(ship)
	var beast:=Beast.new()
	beast.build(host,1,2)
	h=Actor.new()
	root.add_child(h)
	h.setup("hero")
	for job in 3:
		for race in 3:
			h.outfit(race,job,job)
			for tier in [0,1,2,3]:
				set_meta(&"sculpt24",tier)
				h.refit_sculpt24()
				h._time=1.25
				pattern()
				var label:="job %d race %d tier %d"%[job,race,tier]
				for ship in ships:water(ship,1./(30. if tier%2 else 60.),label)
				ride(beast,label)
				if h.cape28:steer()
	h.free()
	host.free()
	print("GUNWALE28 ",checks," checks, ",samples," vertices, clearance ",min_gap," failures ",failures)
	quit(int(failures>0))
