extends "wrist28.gd"
# Replay the 168-frame side view. This is a measurement aid, not an
# anatomical pass/fail threshold. Never read the screen-space projection
# as a bone length. X and Y are in the actor's local metric frame.
var previous:=Vector3.INF
var maximum:=0.
var at_peak:=-1
var release:=-1
var maximum_step:=0.

func joint(rig:Skeleton3D,base:Transform3D,part:String)->Vector3:
	return base*rig.get_bone_global_pose(rig.find_bone(part+".r")).origin

func close_up(centre:Vector3,arm:Vector3):
	if count>=72:
		var rig:Skeleton3D=g.hero._rig
		var base:Transform3D=g.hero.global_transform.affine_inverse()*rig.global_transform
		var shoulder:=joint(rig,base,"upperarm")
		var elbow:=joint(rig,base,"lowerarm")
		var wrist:=joint(rig,base,"wrist")
		var reach:=elbow-shoulder
		var forward:=wrist-elbow
		var height:=rad_to_deg(reach.angle_to(Vector3.DOWN))
		var flexion:=rad_to_deg((-reach).angle_to(forward))
		if g.hero_hit.done and release<0:release=count
		if height>maximum:
			maximum=height
			at_peak=count
		if previous.is_finite():maximum_step=maxf(maximum_step,rad_to_deg(previous.angle_to(reach)))
		previous=reach
		var sample:=[count,g.state,height,flexion,reach.x,reach.y,reach.z,forward.y]
		check(reach.is_finite() and forward.is_finite() and is_finite(height) and is_finite(flexion),"arm frame "+str(count))
		print("ARM28 ",JSON.stringify(sample))
	await super(centre,arm)

func sequence():
	check(g.hero._job==1,"use VOYAGE=mage")
	await super()
	check(release>=72 and at_peak>=72,"missing cast")
	print("SHOULDER28 peak ",at_peak," degrees ",maximum," release ",release," step ",maximum_step)
