extends SceneTree
## Probe the actual folk skeletons after marching and tool animation. Read
## contacts in torso space so both the walking and planted cases use the same
## tolerances. No rendering or audio services required.
const R=preload("res://company23/relief28.gd")
const Gear=preload("res://company23/regalia28.gd")
const NPC=preload("res://folk/npc.gd")
const HALF_HEAD:=.118
var checks:=0
var failures:=0
var worst:=0.
var boot_error:=0.
var samples:=0
var where:=""

func _initialize():
	call_deferred("run")

func check(ok:bool,note:String):
	checks+=1
	if ok:return
	failures+=1
	if failures<20:printerr("RELIEF ",where," ",note)

func move(m:Dictionary,i:int,dt:float,walk:bool):
	if walk:m.node.position.z+=1.69*dt
	m.act=maxf(0.,m.act-dt)
	R.animate(m,i,dt,walk)
	samples+=1

func bone(n,k:int)->Transform3D:
	return n._rig.get_bone_global_pose(n._bones[k])

func trial(n,i:int,hz:int,walk:bool,answer:int)->Array:
	where="%s %d Hz walk=%s answer=%d"%[n._look24,hz,walk,answer]
	var dt:=1./hz
	var m:={"node":n,"answer":answer,"act":0.,"reply":false}
	n._time=.71
	n._first=true
	for k in hz/2:move(m,i,dt,walk)
	var duration:=R.HELP if answer<0 else R.REPLY
	R.cue(m,Vector2(.2,1.8),answer>=0)
	check(m.act==duration and m.action_at==Vector2(.2,1.8),"cue")
	var feet:=[bone(n,9).origin,bone(n,12).origin]
	var signature:=[]
	var contacts:=[0,0]
	var free:=true
	var before:=0.
	var after:=0.
	var hit:=0.
	var clearance:=INF
	var separation:=INF
	var min_drum:=INF
	var fingers:=INF
	for k in range(1,ceili(duration*hz)+2):
		move(m,i,dt,walk)
		var t:=float(k)/hz
		var body:=bone(n,1).affine_inverse()
		var right:=body*bone(n,4)
		var left:=body*bone(n,6)
		var head:=(body*bone(n,2))*Vector3(0,.112,.03)
		var grip:=right*(Gear.Artisan.R*.001)
		var palm:=left*(Gear.Artisan.L*.001)
		fingers=minf(fingers,grip.distance_to(palm))
		if not walk:
			for j in 2:
				var slide:=bone(n,9+3*j).origin.distance_to(feet[j])
				boot_error=maxf(boot_error,slide)
		if k in [roundi(.52*hz),roundi(.91*hz),roundi(1.22*hz)]:
			signature.append_array([grip,palm,head])
		if i==2:
			var hammer:=right*(Gear.Artisan.R*.001+Vector3.BACK*.35)
			var face:=hammer-right.basis.y*HALF_HEAD
			var top:=hammer+right.basis.y*HALF_HEAD
			var axis:=Geometry3D.get_closest_point_to_segment(head,face,top)
			clearance=minf(clearance,axis.distance_to(head))
			if k==roundi(.26*hz):before=hammer.y
			if k==roundi(R.STRIKE*hz):hit=face.z
			if k==roundi(.66*hz):after=face.z
		elif i==3:
			var roll:=grip+right.basis.z*.079
			clearance=minf(clearance,roll.distance_to(head))
			if k==roundi(.46*hz):before=roll.z
			if k==roundi(R.HEAL*hz):
				hit=roll.z
				separation=roll.distance_to(palm)
			if k==roundi(1.4*hz):after=roll.z
		else:
			for j in 2:
				var tip:Vector3=(palm if j else grip)+(left if j else right).basis*(Gear.Artisan.BEAT*.001)
				var height:=tip.y-.025-(Gear.Artisan.DRUM.y+143.)*.001
				var radius:=Vector2(tip.x,tip.z-Gear.Artisan.DRUM.z*.001).length()
				min_drum=minf(min_drum,height)
				clearance=minf(clearance,tip.distance_to(head))
				if height<.002 and radius>=.165:free=false
				if answer>=0:continue
				for index in R.BEATS.size():
					if index%2!=j and index!=5:continue
					if k==ceili(R.BEATS[index]*hz-.00001):
						contacts[j]+=1
						worst=maxf(worst,absf(height))
						check(absf(height)<.0005 and radius<.165,"missed strike %d"%index)
	check(m.act==0. and not m.has("transition"),"cue did not finish")
	check(clearance>.211,"tool at face %f"%clearance)
	check(fingers>.095,"overlapping palms %f"%fingers)
	if i==4:check(min_drum>-.0005 and free,"mallet clipping drum")
	if answer<0:
		if i==2:check(before>.62 and hit>.63 and hit-after>.071,"swing or recoil %f %f %f"%[before,hit,after])
		if i==3:check(hit-before>.09 and hit>.416 and hit-after>.09 and separation<.21,"offer and support %f %f %f %f"%[before,hit,after,separation])
		if i==4:check(contacts==[4,3],"five alternating strikes and one accent")
	if walk:check(n._gait>.95 and n._advance>.95,"walk interrupted")
	return signature

func interrupt(n,i:int):
	var m:={"node":n,"act":0.,"answer":0}
	n._first=true
	R.cue(m,Vector2.ONE,true)
	for k in 52:move(m,i,1./60.,false)
	var start:=bone(n,4)*(Gear.Artisan.R*.001)
	R.cue(m,Vector2.DOWN)
	move(m,i,1./60.,false)
	var end:=bone(n,4)*(Gear.Artisan.R*.001)
	check(start.distance_to(end)<.032,"popped on interruption")
	for k in 15:move(m,i,1./60.,false)
	check(not m.has("transition") and m.act>0. and not m.reply,"transition did not yield to combat")

func run():
	var factory:=Gear.new()
	for i in [2,3,4]:
		var n:=NPC.new()
		NPC._resident=1
		root.add_child(n)
		n.setup(["smith","priest","citizen"][i-2])
		n.set_process(false)
		for level in 4:
			set_meta(&"sculpt24",level)
			n.refit_sculpt24()
			factory.dress(n,i,level)
			for walk in [false,true]:
				var seen:=[]
				for a in range(-1,4):
					var sig:=trial(n,i,[30,60,90,120][level],walk,a)
					for other in seen:
						var difference:=0.
						for j in sig.size():difference+=sig[j].distance_to(other[j])
						check(difference>.05,"same gesture as a previous cue")
					seen.append(sig)
			interrupt(n,i)
		n.free()
	check(boot_error<.004,"planted boot slipped %f"%boot_error)
	print("RELIEF10 %d checks, %d samples, %.3f mm max drum error, %.3f mm max boot drift, %d failures"%[checks,samples,worst*1000.,boot_error*1000.,failures])
	quit(1 if failures else 0)
