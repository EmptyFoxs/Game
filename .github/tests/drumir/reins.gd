extends SceneTree

# Start and stop on a repeated bend. Compare the imported hand sockets
# with the ends of the two reins throughout the stride. Headless Godot
# has no MultiMesh readback, so use the saddle target there.
const Actor=preload("res://actors/actor.gd")
const Beast=preload("res://mounts/beast.gd")
const EPS:=.001
var errors:=0
var hands:=0
var contacts:=0
var peak:=Vector3.ZERO
const GRADE:=Vector2(.19,-.36)
var hero:Actor
var court=preload("res://light22/hero.gd").new()
var hill_hands:=0
var hill_contacts:=0
var hill_peak:=Vector4.ZERO
var max_stretch:=0.
var max_step:=0.
var brake_gap:=1.

func _initialize():
	run.call_deferred()

func check(ok:bool,label:String):
	if ok:return
	if errors<5:push_error(label)
	errors+=1

func course(h:Actor,b:Beast,hz:int):
	var dt:=1./hz
	h.transform=Transform3D.IDENTITY
	var r:Skeleton3D=h._rig
	var sockets:=[r.find_bone("handslot.l"),r.find_bone("handslot.r")]
	var previous:=[Vector3.INF,Vector3.INF,Vector3.INF,Vector3.INF]
	var holds:=[0,0,0,0]
	for k in 4*hz:
		var t:=k*dt
		var speed:=smoothstep(0.,.85,t)*7.*(1.-smoothstep(3.1,3.7,t))
		h.rotation.y=2.1*smoothstep(.5,1.6,t)-3.2*smoothstep(1.7,3.5,t)
		h.position-=h.basis.z*speed*dt
		b.mount.transform=h.transform
		var tick:=dt if k else 0.
		var seat:=b.motion(tick,speed*dt,Vector2.ZERO)
		var sway:=clampf(b.bend-(b.body.rotation.x-b.lean.x)*12.,-1.2,1.2)
		h.sit(tick,seat,true,sway,b.weight)
		for i in 2:
			var side:=1. if i else -1.
			var hand:Vector3=r.global_transform*r.get_bone_global_pose(sockets[i]).origin
			var end:=b.SEAT+Vector3(.15*side,.31,-.52)
			if DisplayServer.get_name()!="headless":
				end=b.reins.get_instance_transform(i*5+4)*Vector3.UP
				var bit:=b.neck.transform*Vector3(.152*side,.497,-.88)
				check(bit.distance_to(b.reins.get_instance_transform(i*5).origin)<EPS,"loose rein at bit")
			peak.x=maxf(peak.x,hand.distance_to(b.body.global_transform*end))
			hands+=1
		var hips:Vector3=r.global_transform*r.get_bone_global_pose(h._hips).origin
		peak.y=maxf(peak.y,hips.distance_to(b.body.global_transform*b.SEAT))
		for i in 4:
			if not b.planted[i]:
				previous[i]=Vector3.INF
				continue
			var hoof:Vector3=b.legs[i][5].global_position
			if previous[i].is_finite():
				peak.z=maxf(peak.z,hoof.distance_to(previous[i]))
				holds[i]+=1
				contacts+=1
			previous[i]=hoof
	check(holds.min()>2 and b.weight<.001,"feet never held or failed to stop")
	h.pose(dt,"idle",0.)
	check(not h._seated,"still seated after dismount")

# Ascend, traverse, descend and check the mount at the bottom of a bend.
# The incline exceeds the old +/-29 cm contact clamp on several long steps.
func hillside(p:Vector2)->float:
	return GRADE.dot(p)

func trace(b:Beast,index:int,side:float)->Vector3:
	var hand:=b.SEAT+Vector3(.15*side,.31,-.52)
	if DisplayServer.get_name()=="headless":return hand
	var bit:=b.neck.transform*Vector3(side*.152,.497,-.88)
	var end:=bit
	for j in 5:
		var link:=b.reins.get_instance_transform(index*5+j)
		check(link.origin.distance_to(end)<EPS,"open trace")
		end=link*Vector3.UP
		if j==2:
			var mid:=bit.lerp(hand,.6)
			var drop:float=(b.body.basis*(mid-end)).y
			check(drop>.001 and drop<.19,"rein no longer underneath hand and bit")
	return end

func hill(b:Beast,hz:int,wet:float)->float:
	var dt:=1./hz
	var rig:Skeleton3D=hero._rig
	var sockets:=[rig.find_bone("handslot.l"),rig.find_bone("handslot.r")]
	var previous:=[Vector3.INF,Vector3.INF,Vector3.INF,Vector3.INF]
	var steps:=[Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO]
	var toes:=[Vector3.INF,Vector3.INF,Vector3.INF,Vector3.INF]
	var holds:=[0,0,0,0]
	var evidence:=0
	var load:=0.
	var slack:=1.
	b.time=0.
	b.phase=0.
	hero.transform=Transform3D.IDENTITY
	for k in 6*hz:
		var t:=k*dt
		var pace:=(2.95*smoothstep(0.,.95,t)+4.48*smoothstep(1.65,2.35,t))*(1.-smoothstep(4.5,4.81,t))
		hero.rotation.y=-2.62*smoothstep(.8,2.08,t)+4.24*smoothstep(2.82,4.33,t)
		var forward:=-hero.basis.z
		var across:=hero.basis.x
		hero.position+=forward*pace*dt
		hero.position.y=hillside(Vector2(hero.position.x,hero.position.z))
		b.mount.transform=hero.transform
		var grade:=Vector2(GRADE.dot(Vector2(forward.x,forward.z)),GRADE.dot(Vector2(across.x,across.z)))
		var tick:=dt if k else 0.
		var seat:=b.motion(tick,pace*dt,grade,wet)
		var sway:=clampf(b.bend-(b.body.rotation.x-b.lean.x)*12.,-1.2,1.2)
		hero.sit(tick,seat,true,sway,b.weight,b.rider_load())
		check(hero._seated and not hero.stepped,"walking while mounted")
		var hips:Vector3=rig.global_transform*rig.get_bone_global_pose(hero._hips).origin
		hill_peak.y=maxf(hill_peak.y,hips.distance_to(b.body.global_transform*b.SEAT))
		for i in 2:
			var tip:=trace(b,i,1. if i else -1.)
			var palm:Vector3=rig.global_transform*rig.get_bone_global_pose(sockets[i]).origin
			hill_peak.x=maxf(hill_peak.x,palm.distance_to(b.body.global_transform*tip))
			hill_hands+=1
		for i in 4:
			var leg=b.legs[i]
			var knee:Vector3=leg[3].transform*(Vector3.DOWN*leg[1])
			var ankle:Vector3=leg[4].transform*(Vector3.DOWN*leg[2])
			check(knee.distance_to(leg[4].position)<EPS and ankle.distance_to(leg[5].position)<EPS,"detached knee or hoof")
			if k>0:max_step=maxf(max_step,leg[5].position.distance_to(steps[i])*hz)
			steps[i]=leg[5].position
			max_stretch=maxf(max_stretch,leg[3].scale.y)
			if not b.planted[i]:
				previous[i]=Vector3.INF
				continue
			var hoof:Vector3=leg[5].global_position
			var toe:Vector3=leg[5].global_basis.z
			var normal:=Vector3(-GRADE.x,1.,-GRADE.y).normalized()
			check(leg[5].global_basis.y.distance_to(normal)<EPS,"sole not aligned to slope")
			var y:=hillside(Vector2(hoof.x,hoof.z))
			hill_peak.w=maxf(hill_peak.w,absf(hoof.y-y-.1))
			if absf(y-hero.position.y)>.30:evidence|=1
			if previous[i].is_finite():
				hill_peak.z=maxf(hill_peak.z,hoof.distance_to(previous[i]))
				check(toe.distance_to(toes[i])<EPS,"planted hoof turned")
				holds[i]+=1
				hill_contacts+=1
			previous[i]=hoof
			toes[i]=toe
		if b.lean.x>.18 and pace>.4:evidence|=2
		if b.lean.x<-.1 and pace>5.:evidence|=4
		if absf(b.lean.y)>.12 and pace>2.:evidence|=8
		if b.bend>.25 and b.sag.y<b.sag.x-.012:evidence|=16
		if b.bend<-.25 and b.sag.x<b.sag.y-.012:evidence|=32
		if t>=4.5 and t<5.:
			load=maxf(load,b.brace)
			slack=minf(slack,b.sag.x+b.sag.y)
	check(evidence==63 and holds.min()>5,"missing slope or turn "+str(evidence))
	check(load>.35 and b.brace<.015 and b.weight<.001,"braking or recovery")
	check(slack<.126 and b.sag.x+b.sag.y>.26,"rein did not tighten/relax")
	hero.pose(dt,"idle",0.)
	return load

func hills(host:Node3D):
	for m in [1,2]:
		var b:=Beast.new()
		b.ground=hillside
		b.build(host,m,2)
		for race in 3:
			for tier in 4:
				var job:=(race+tier)%3
				hero.outfit(race,job,job)
				court.apply(self,tier>0)
				set_meta(&"rounded23",tier>0)
				set_meta(&"sculpt24",tier)
				hero.refit_armour23()
				hero.refit_sculpt24()
				var hz:int=[30,60,120][(2*race+tier)%3]
				var dry:=hill(b,hz,0.)
				var wet:=hill(b,hz,1.)
				brake_gap=minf(brake_gap,wet-dry)
		b.mount.free()
	check(hill_hands==40320 and hill_contacts>10000,"hill coverage")
	check(hill_peak.is_finite() and hill_peak.x<EPS and hill_peak.y<EPS and hill_peak.z<EPS and hill_peak.w<EPS,"hillside slip")
	check(max_stretch<1.11 and max_step<13.,"overextended limb or hoof snap")
	check(brake_gap>.15,"no wet reaction")
	print("HILLS28 ",hill_hands," hands, ",hill_contacts," planted frames, hand/seat/hoof/terrain max (m) ",hill_peak," stretch ",max_stretch," peak m/s ",max_step," brake gap ",brake_gap," failures ",errors)

func run():
	var h:=Actor.new()
	root.add_child(h)
	h.setup("hero")
	var host:=Node3D.new()
	root.add_child(host)
	for m in [1,2]:
		var b:=Beast.new()
		b.build(host,m,2)
		for race in 3:
			for job in 3:
				h.outfit(race,job,job)
				for hz:int in [30,60,120]:
					course(h,b,hz)
		b.mount.free()
	check(hands==30240 and peak.is_finite() and peak.x<EPS and peak.y<EPS and peak.z<EPS,"contact slip")
	hero=h
	hills(host)
	h.free()
	host.free()
	print("REINS ",hands," hands, ",contacts," planted frames, hand/seat/hoof max (m) ",peak," failures ",errors)
	quit(int(errors>0))
