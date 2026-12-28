extends RefCounted
## In guard the sword hand advances without moving the shield contact
## socket. A split stance gives the blow a path into the trailing boot.
## The hip, knee and sole solve in the same rig space as ordinary steps.

static func brace(a,_dt:float):
	if a._state in ["idle","run"]:
		# Turn the torso into a fencing guard as the last step settles.
		# The head follows the target. Leave all support-foot and pivot
		# solutions untouched and unwind the twist on the first stride.
		var ready:float=(1.-smoothstep(.01,.74,a._gait_weight))*(1.-a._crouch)
		if ready>.0:
			a._offset_rotation(a._spine,Vector3(.015,-.106,-.017)*ready)
			a._offset_rotation(a._chest,Vector3(.027,-.142,-.042)*ready)
			a._offset_rotation(a._head,Vector3(-.024,.207,.028)*ready)
			# Advance the sword elbow just enough to show the wrist from
			# above while keeping the bracer away from the belly.
			var r:Skeleton3D=a._rig
			var shoulder:=r.get_bone_global_pose(a._arm_r).basis
			var lower:=r.find_bone("lowerarm.r")
			var forearm:=r.get_bone_global_pose(lower).basis
			a._set_orientation(a._arm_r,Basis(Vector3.FORWARD,.18*ready)*shoulder)
			a._set_orientation(lower,Basis(Vector3.UP,.19*ready)*Basis(Vector3.RIGHT,-.15*ready)*forearm)
		return
	if a._state!="block" or a._taking_step or a._gait_weight>.05:return
	var r:Skeleton3D=a._rig
	var t:float=a._progress
	var pressure:=smoothstep(0.,.17,t)*(1.-smoothstep(.77,1.,t))
	if pressure<=0.:return
	var frame:=r.get_bone_global_pose(a._hips)
	for i in 2:
		var leg:PackedInt32Array=a._legs[i]
		var heel:=r.get_bone_global_pose(leg[2]).origin
		# The shield foot glides out first. Keep the leading right boot
		# visible below the sword elbow and clear of the trailing cloak.
		var wider:=Vector3(.246,.119,-.258) if i==0 else Vector3(-.350,.119,.149)
		if a.ground_height.is_valid():
			wider.y=a._ankle_floor(wider)
		var foot:=heel.lerp(wider,pressure)
		foot.y+=(.019 if i==0 else .038)*sin(pressure*PI)
		# On a steep descent shorten the reach rather than lose contact.
		var hip:=frame*r.get_bone_pose_position(leg[0])
		var length:float=a._thigh+a._shin-.002
		var span:=sqrt(maxf(.0,length*length-(hip.y-foot.y)*(hip.y-foot.y)))
		var step:=Vector2(foot.x-hip.x,foot.z-hip.z).limit_length(span)
		foot.x=hip.x+step.x
		foot.z=hip.z+step.y
		var sole:=r.get_bone_global_pose(leg[2]).basis.get_rotation_quaternion().slerp(a._sole(0.,.28 if i==0 else -.32),pressure)
		a._solve_leg(leg,frame,foot,sole,1.)
	# Match the advancing shoulder and elbow as a pair. Compute both
	# axes before posing the parent, so the wrist keeps the free roll
	# of its animation clip and the grip correction can still run last.
	var elbow:=r.find_bone("lowerarm.r")
	var shoulder:=r.get_bone_global_pose(a._arm_r).basis
	var forearm:=r.get_bone_global_pose(elbow).basis
	var kick:=sin(clampf(a._guard_time34/.28,0.,1.)*PI)
	var upper:=Vector3(-.79,-.51+.12*kick,.34).normalized()
	var lower:=Vector3(.04,.43+.16*kick,.91).normalized()
	var lift:=Quaternion(shoulder.y.normalized(),upper)
	var advance:=Quaternion(forearm.y.normalized(),lower)
	a._set_orientation(a._arm_r,Basis(Quaternion.IDENTITY.slerp(lift,pressure))*shoulder)
	a._set_orientation(elbow,Basis(Quaternion.IDENTITY.slerp(advance,pressure))*forearm)
