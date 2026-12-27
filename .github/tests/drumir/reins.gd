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
	h.free()
	host.free()
	print("REINS ",hands," hands, ",contacts," planted frames, hand/seat/hoof max (m) ",peak," failures ",errors)
	quit(int(errors>0))
