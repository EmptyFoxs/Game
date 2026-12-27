extends SceneTree
# Test skinned fingers in the running character, including the left hand
# when the shield socket shrinks. Do not infer a visible palm from an IK
# target: transform the indexed vertices through the active bind table.
const Actor=preload("res://actors/actor.gd")
const Grip=preload("res://tailor28/grip.gd")
const Ship=preload("res://mounts/ship.gd")
const STEP:=1./60.
var hero:Actor
var rig:Skeleton3D
var failures:=[]
var checks:=0
var peak:=0
var fingers:=0
var max_error:=0.
var court=preload("res://light22/hero.gd").new()

func _initialize():
	run.call_deferred()

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		if failures.size()<8:printerr("FAIL ",label)
		failures.append(label)

func quality(tier:int):
	court.apply(self,tier>0)
	set_meta(&"rounded23",tier>0)
	set_meta(&"sculpt24",tier)
	hero.refit_armour23()
	hero.refit_sculpt24()

func glove(item:MeshInstance3D,side:float,low:bool,label:String):
	var tag:=".l" if side>0. else ".r"
	var slot:=rig.find_bone("handslot"+tag)
	var f:=rig.get_bone_global_pose(slot)
	var socket:=Transform3D(f.basis.orthonormalized(),f.origin).affine_inverse()
	var skin:=item.skin
	var bind:=-1
	for j in skin.get_bind_count():
		var name:=String(hero._parts[0].skin.get_bind_name(j))
		if name==("hand.l" if low else "handslot"+tag):bind=j
	check(bind>=0,label+" grip joint")
	if bind<0:return
	var k:=rig.find_bone(skin.get_bind_name(bind))
	if hero._seated and side>0:check(k!=hero._shield,label+" left hand carries no shield")
	var transform:=socket*rig.get_bone_global_pose(k)*skin.get_bind_pose(bind)
	var bound:=AABB()
	var used:=0
	var inside:=0
	var far:=0
	var cut:=.0294 if hero._job==1 and side<0 else .0236
	var a:=item.mesh.surface_get_arrays(0)
	var j:PackedInt32Array=a[Mesh.ARRAY_BONES]
	var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
	var faces:PackedInt32Array=a[Mesh.ARRAY_INDEX]
	var seen:=PackedByteArray()
	seen.resize(v.size())
	for n in faces:
		if seen[n] or j[n*4]!=bind:continue
		seen[n]=1
		var p:=transform*v[n]
		if p.length()>.16:
			far+=1
			continue
		if absf(p.y)<.05 and Vector2(p.x,p.z).length()<cut:inside+=1
		bound=bound.expand(p)
		used+=1
	check(not hero._seated or far==0,label+" shield decoration left on wheel")
	check(used>40 and bound.size.x>.085 and bound.size.y>.077 and bound.size.z>.072,label+" visible volume "+str(bound))
	if not low:check(inside==0,label+" the grip has space for a shaft "+str(inside)+"/"+str(used))

func verify_contact(turn:float,label:String):
	var base:=Transform3D(Basis(Vector3.BACK,turn*.28),Vector3(0,.855,-.23))
	for side in [1.,-1.]:
		var idx:=rig.find_bone("handslot.l" if side>0 else "handslot.r")
		var live:=rig.global_transform*rig.get_bone_global_pose(idx)
		var err:=live.origin.distance_to(base*Vector3(-.21*side,0,0))
		max_error=maxf(max_error,err)
		check(err<.009 and live.basis.y.normalized().dot(base.basis.y)>.999,label+" rim error "+str(err))

# The cuff can miss the shaft yet enter the side of the glove. Measure
# both landmarks in the socket where the actual glove was modelled.
func staff_grip():
	hero.outfit(0,1,1)
	rig=hero._rig
	var elbow:=rig.find_bone("lowerarm.r")
	var wrist:=rig.find_bone("wrist.r")
	var hand:=rig.find_bone("hand.r")
	var slot:=rig.find_bone("handslot.r")
	var poses:=0
	var max_bend:=0.
	var idle_bend:=0.
	var max_gap:=0.
	var max_turn:=0.
	for race in 3:
		hero.outfit(race,1,1)
		for tier in 4:
			quality(tier)
			for state in ["idle","run","attack","block","dodge","hit","dead"]:
				for i in 16:hero.pose(STEP,"idle",0.)
				var previous:=Quaternion.IDENTITY
				for f in 61:
					if state=="run":hero.position.z-=.055
					hero.pose(STEP,state,f/60.,0,true)
					var socket:=rig.get_bone_global_pose(slot)
					var cuff:=rig.get_bone_global_pose(wrist).origin
					var palm:=rig.get_bone_global_pose(hand).origin
					var fore:=rig.get_bone_global_pose(elbow).origin
					var inv:=socket.affine_inverse()
					var gap:=maxf((inv*cuff).distance_to(Vector3(-.103,0,.023)),(inv*palm).distance_to(Vector3(-.057,0,.023)))
					var bend:=rad_to_deg(fore.direction_to(cuff).angle_to(cuff.direction_to(socket.origin)))
					max_gap=maxf(max_gap,gap)
					max_bend=maxf(max_bend,bend)
					if state=="idle":idle_bend=maxf(idle_bend,bend)
					if state=="attack":
						var rotation:=socket.basis.get_rotation_quaternion()
						if f>0:max_turn=maxf(max_turn,rad_to_deg(rotation.angle_to(previous)))
						previous=rotation
						var crystal:=rig.global_transform*socket*Vector3(0,1.077,0)
						check(hero.cast_origin().distance_to(crystal)<.0001,"cast leaves crystal")
						if f==33:check(socket.basis.y.dot(Vector3.BACK)>.95,"cast points downrange")
					poses+=1
	check(max_gap<.001,"mage wrist and palm enter glove at heel")
	check(idle_bend<22. and max_bend<36.,"mage forearm to grip bend")
	check(max_turn<16.,"mage socket flips during cast")
	print("STAFF28 ",poses," poses, idle ",idle_bend," peak ",max_bend," socket error ",max_gap," cast step ",max_turn)

func run():
	hero=Actor.new()
	root.add_child(hero)
	hero.setup("hero")
	for job in 3:
		for race in 3:
			hero.outfit(race,job,race)
			rig=hero._rig
			var text:="%d/%d "%[job,race]
			var look:=Grip.new()
			look.skin=hero._parts[0].skin
			look.fine=true
			look.cut28=hero._loadout
			look._hand(-1.)
			look._hand(1.)
			fingers=maxi(fingers,look.index.size()/3)
			check(look.index.size()<=4150*3,text+" palm budget")
			for tier in [2,3]:
				quality(tier)
				var item:MeshInstance3D=hero.sculpt24.detail
				var base:=item.mesh
				peak=maxi(peak,base.surface_get_array_index_len(0)/3)
				check(peak<24000,text+" silhouette budget")
				for chain in 2:
					hero.pose(STEP,"attack",.43,chain,job==1)
					for s in [-1.,1.]:glove(item,s,false,text+"swing "+str(chain))
				hero.sit(STEP,Transform3D(Basis.IDENTITY,Ship.SEAT),false,.9,.65)
				for s in [-1.,1.]:glove(item,s,false,text+"helm")
				hero.pose(STEP,"idle",0.)
				check(item.mesh==base and item.skin==hero._parts[0].skin,text+" dismount")
			hero.sit(STEP,Transform3D.IDENTITY,true)
			for tier in [3,0,1,2,0,3]:
				quality(tier)
				var item:MeshInstance3D=hero.sculpt24.detail if tier>1 else hero._detail
				var mesh:=item.mesh
				for turn in [-1.,0.,1.]:
					hero.sit(STEP,Transform3D(Basis.IDENTITY,Ship.SEAT),false,turn,.85)
					verify_contact(turn,text)
				check(item.mesh==mesh and item.mesh.get_surface_count()==1,text+" cached single draw")
				glove(item,1.,tier<2,text+" tier "+str(tier))
			hero.pose(STEP,"idle",0.)
			check(not hero._detail.has_meta(Grip.ORIGINAL28) and not hero.sculpt24.detail.has_meta(Grip.ORIGINAL28),text+" restored mesh")
	staff_grip()
	hero.free()
	print("GRIP28 ",checks," checks, peak ",peak," triangles, fingers ",fingers,", rim error ",max_error," failures ",failures.size())
	quit(int(not failures.is_empty()))
