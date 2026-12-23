extends SceneTree

# The checks read the ankle joints of the actual skinned meshes after
# animation, inverse kinematics and model scaling. Camera movement and
# the nominal target position cannot mask a skating boot.
const Actor=preload("res://actors/actor.gd")
const Citizen=preload("res://folk/npc.gd")
var checks:=0
var errors:=[]
var max_slide:=0.
var held:=0

func _initialize():
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		errors.append(label)
		push_error(label)

func ground(p:Vector2)->float:
	return .11*sin(.75*p.x)+.05*cos(.64*p.y)

func gait(a,hz:int,mode:String,civilian:=false)->int:
	var dt:=1./hz
	var tag:="%s %s @%d"%[a.role if civilian else a._loadout,mode,hz]
	var prior:=[Vector3.ZERO,Vector3.ZERO]
	var supports:=[false,false]
	var samples:=0
	var strike:=0
	var drift:=0.
	var clearance:=0.
	var speed_peak:=0.
	var legal:=true
	var swept:=false
	var marked_floor:=0.
	var sole_height:float=a._rig.global_basis.y.length()*(.098 if civilian else .119)
	a.position=Vector3.ZERO
	a.rotation.y=0.
	if civilian:
		a.walking(true)
		a._process(0.)
	else:
		a.ground_height=ground
		a.pose(0.,"idle",0.)
	for i in 3*hz:
		var t:=i*dt
		var forward:=Vector3.BACK if civilian else Vector3.FORWARD
		var speed:=1.33 if civilian else 3.4
		match mode:
			"curve":
				a.rotation.y+=dt*1.24
				speed*=.92+.48*sin(6.76*t)
			"back":forward*=-1.
			"side":forward=Vector3.RIGHT
			"pivot":
				a.rotation.y+=dt*3.1
				speed=0.
			"cut":
				if fposmod(t,.66)<.33:forward=Vector3.RIGHT
				a.rotation.y+=dt*1.33
		a.position+=a.basis.orthonormalized()*forward*speed*dt
		if civilian:a._process(dt)
		else:
			a.position.y=ground(Vector2(a.position.x,a.position.z))
			a.pose(dt,"run",0.)
			strike+=int(a.stepped)
		if i<hz/2:continue
		for side in 2:
			var id:int=a._bones[9+3*side] if civilian else a._legs[side][2]
			var pose:Transform3D=a._rig.global_transform*a._rig.get_bone_global_pose(id)
			var foot:=pose.origin
			legal=legal and pose.is_finite()
			var y:=foot.y-(0. if civilian else ground(Vector2(foot.x,foot.z)))
			clearance=maxf(clearance,y-sole_height)
			var old:Vector3=prior[side]
			if i>hz/2:speed_peak=maxf(speed_peak,foot.distance_to(old)/dt)
			if a._planted[side] and supports[side]:
				var slide:=Vector2(old.x-foot.x,old.z-foot.z).length()
				drift=maxf(drift,slide)
				marked_floor=maxf(marked_floor,absf(y-sole_height))
				samples+=1
			supports[side]=a._planted[side]
			prior[side]=foot
			if not a._planted[side] and y>sole_height+.048:swept=true
	held+=samples
	max_slide=maxf(max_slide,drift)
	check(legal,tag+" finite joints")
	check(samples>hz*.20,tag+" supported steps "+str(samples))
	check(drift<.001,tag+" planted drift "+str(drift))
	check(marked_floor<.045,tag+" heel height "+str(marked_floor))
	check(clearance>.05 and swept,tag+" toes lift")
	check(speed_peak<19.,tag+" controlled transfer "+str(speed_peak))
	if mode=="pivot":
		check(absf(a.position.x)+absf(a.position.z)<.00001 and strike==0,tag+" no forward steps")
		if not civilian:check(not a._taking_step and a._state=="idle",tag+" stationary turn")
	return strike

func transitions(a):
	a.ground_height=Callable()
	a.pose(.016,"idle",0.)
	for i in 42:
		a.position-=a.basis.z*.051
		a.pose(1./60.,"run",0.)
	var phase:float=a._stride_phase
	for i in 24:a.pose(1./60.,"run",0.)
	check(not a.stepped and not a._taking_step and a._stride_phase==phase,"blocked feet settle")
	check(not a._planted.has(true) and not a._under_way.has(true),"no old anchors at rest")
	a.position+=Vector3.RIGHT*18.
	a.pose(1./60.,"run",0.)
	check(not a.stepped and not a._planted.has(true),"relocation is not a stride")
	if a._kind=="hermit":return
	for action in ["attack","hit","dead"]:
		a.position-=a.basis.z*.04
		a.pose(1./60.,"run",0.)
		a.pose(1./60.,action,.52,0,a._job==1)
		check(not a._planted.has(true) and a._pivot_weight==0.,action+" releases stance")
		check(a._state==action and a.blade_points()[1].is_finite(),action+" live socket")
	if a._kind=="hero":
		for mounted in [true,false]:
			a.sit(1./60.,Transform3D.IDENTITY,mounted)
			check(a._seated and not a.stepped and not a._planted.has(true),"saddle and deck")
			a.pose(1./60.,"idle",0.)
			check(not a._seated and not a._taking_step,"dismount")

func run():
	var a=Actor.new()
	root.add_child(a)
	for model in ["hero","mage","duelist","archer","knight","boss","hermit"]:
		a.setup(model)
		if model in Actor.PROFESSIONS:
			var job:=Actor.PROFESSIONS.find(model)
			a.outfit(job,job,0)
		var contacts:=[]
		for hz in [30,60,120]:
			contacts.append(gait(a,hz,"curve"))
			gait(a,hz,"side")
			gait(a,hz,"pivot")
		check(contacts.max()-contacts.min()<=1,model+" consistent footfalls "+str(contacts))
		gait(a,60,"back")
		gait(a,60,"cut")
		transitions(a)
	a.free()
	for model in ["citizen","guard","merchant","smith"]:
		var n=Citizen.new()
		root.add_child(n)
		n.setup(model)
		n.set_process(false)
		n.scale=Vector3(.96,1.04,.96)
		for mode in ["curve","back","pivot","side","cut"]:
			gait(n,60,mode,true)
		n.walking(false)
		var phase:float=n._phase
		for i in 21:n._process(1./60.)
		check(n._phase==phase and not n._planted.has(true) and n._gait==0.,"citizen halted")
		n.free()
	print("GAIT21 ",checks," checks, ",held," support samples, drift ",max_slide," m, ",errors.size()," failures")
	quit(int(not errors.is_empty()))
