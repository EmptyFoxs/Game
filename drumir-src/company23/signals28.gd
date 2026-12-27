extends RefCounted
## A short cue uses the same simulation clock as the march, even at 30 Hz.
## The two models have different root orientations. In *bind* coordinates
## both faces look down +Z. Apply the gesture after the ordinary stride.

const HELP:=1.52
const REPLY:=1.94

static func cue(m:Dictionary,at:Vector2,reply:=false):
	m.action_at=at
	m.reply=reply
	m.act=REPLY if reply else HELP

static func animate(m:Dictionary,i:int,dt:float,walk:bool):
	var n=m.node
	var phase:float=1.-m.act/(REPLY if m.reply else HELP)
	var strength:=smoothstep(.06,.31,phase)*(1.-smoothstep(.72,1.,phase))
	if i==0:
		n.walking(walk)
		n._process(dt)
		if strength>0.:_master(n,m.reply,strength,phase)
	elif i==1:
		n.pose(dt,"run" if walk else "idle",0.)
		_guide(n,m,strength,phase)

static func _master(n,reply:bool,w:float,t:float):
	var r:Skeleton3D=n._rig
	if reply:
		# Measure the missing tooth between both palms, then nod.
		var gap:=smoothstep(.37,.54,t)*(1.-smoothstep(.59,.87,t))
		n._add(1,.065*w,.11*w)
		n._add(2,w*(.16+.14*sin(t*16.)),-.11*w)
		for j in 2:
			var side:=1.-j*2.
			n._add(3+2*j,-.49*w,side*(.21-.15*gap)*w,-side*.12*w)
			n._add(4+2*j,w*(-1.01-.18*gap),side*.17*w)
		return
	# Keep both boots planted while squatting to unhook the tripwire.
	# In motion shorten the bend and let the stride drive the legs.
	var kneel:float=w*(1.-n._gait)
	if kneel>0.:
		var hip:=r.get_bone_pose_position(n._bones[0])
		hip.y-=.274*kneel
		for j in 2:
			var index:=7+3*j
			var foot:=r.get_bone_global_pose(n._bones[index+2]).origin
			foot-=Vector3(hip.x+(-.111 if j==0 else .111),.098,0.)
			n._leg(index,foot,hip.y)
		r.set_bone_pose_position(n._bones[0],hip)
	var pull:=smoothstep(.41,.6,t)
	n._add(1,.34*w+.49*kneel,-.11*w)
	n._add(2,.27*w,.13*w)
	n._add(3,w*(-.49+.14*pull),.23*w,-.22*w)
	n._add(4,-w*(.37+.82*pull),.19*w)
	n._add(5,-.88*w,.04*w,.61*w)
	n._add(6,-.22*w)

static func _guide(n,m:Dictionary,w:float,t:float):
	var rig:Skeleton3D=n._rig
	# The archer's left arm used to stay braced around a crossbow.
	# Give the scout a free swinging arm in the same stride phase.
	var stride:float=sin(n._stride_phase*TAU)*n._gait_weight
	var rest:=Vector3(.32,-.94,.04+.34*stride)
	_arm(rig,n._arm_l,rest,Vector3(-.14,-.46,.85),1.,1.)
	_arm(rig,n._arm_r,Vector3(-.44,-.91,.03-.24*stride),Vector3(.06,-.32,.93),-1.,1.)
	if w<=.0:return
	var target:Vector2=m.action_at
	var aim:=rig.to_local(Vector3(target.x,rig.global_position.y,target.y))
	aim.y=0.
	var bearing:=atan2(aim.x,aim.z)
	# If we have just run past the sign, wait for the torso to turn.
	w*=1.-smoothstep(.76,1.36,absf(bearing))
	var angle:=clampf(bearing,-.7,.7)
	var talk:bool=m.reply
	var beat:=sin(t*18.)
	var pitch:float=.15*beat if talk else .1
	n._offset_rotation(n._chest,Vector3(.05*w,(angle*.28+.17)*w,-.046*w))
	n._offset_rotation(n._head,Vector3(pitch*w,(angle*.62-.15)*w,.09*w*beat))
	var a:=Vector3(-.45,-.58,.73) if talk else Vector3(-.18,-.21,.96)
	var b:=Vector3(.31,.43+.21*beat,.75) if talk else Vector3(.06,.16-.09*smoothstep(.35,.52,t),.99)
	# Rotate the whole reach, with a small bend, rather than twisting a
	# wrist or spinning the item independently of the fingers.
	_arm(rig,n._arm_r,a.rotated(Vector3.UP,angle),b.rotated(Vector3.UP,angle),-1.,w)
	var jaw:=rig.find_bone(&"Jaw28")
	if jaw>=0:
		if talk and m.get("spoken",true):n._offset_rotation(jaw,Vector3(w*(.13+.11*beat),0.,0.))
		n._offset_rotation(jaw+1,Vector3(.29*w,.06*w,.08*w))
		n._offset_rotation(jaw+2,Vector3(.13*w,-.11*w,-.18*w))

static func _arm(r:Skeleton3D,upper:int,a:Vector3,b:Vector3,side:float,w:float):
	var lower:=r.get_bone_children(upper)[0]
	var normal:=Vector3(side,0.,0.)
	var parent:=r.get_bone_global_pose(r.get_bone_parent(upper)).basis.orthonormalized()
	for bone in [upper,lower]:
		var y:Vector3=(a if bone==upper else b).normalized()
		var x:=y.cross(normal).normalized()
		var desired:=Basis(x,y,x.cross(y))
		var q:=(parent.transposed()*desired).get_rotation_quaternion()
		r.set_bone_pose_rotation(bone,r.get_bone_pose_rotation(bone).slerp(q,w))
		parent=desired
