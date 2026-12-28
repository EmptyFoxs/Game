extends RefCounted
# Only the portrait uses these four channels. Wardrobe swaps, props and
# the original imported Attire keep their unmodified skin and sockets.
const CHANNELS:=[&"Lids28",&"Gaze28",&"Brows28",&"Lip28"]
const CENTRE:=Vector3(0,.133,.105)
static var faces:={}
var first:=-1

func equip(item:MeshInstance3D,kind:String)->Skin:
	var rig:=item.get_node(item.skeleton) as Skeleton3D
	var neck:=rig.find_bone(&"head")
	first=rig.find_bone(CHANNELS[0])
	if first<0:
		first=rig.get_bone_count()
		for i in CHANNELS.size():
			var id:=rig.add_bone(CHANNELS[i])
			rig.set_bone_parent(id,first if i==1 else neck)
			rig.set_bone_rest(id,Transform3D(Basis.IDENTITY,Vector3.ZERO if i==1 else CENTRE))
			rig.reset_bone_pose(id)
	if not faces.has(kind):
		var skin:Skin=item.skin.duplicate()
		var rest:=rig.get_bone_global_rest(first).affine_inverse()
		for channel in CHANNELS:skin.add_named_bind(channel,rest)
		faces[kind]=skin
	return faces[kind]

# The pupils move with the eyelids. Closing a lid flattens the lashes,
# whites and iris together, stopping just short of a singular basis.
func pose(rig:Skeleton3D,t:float,look:float,attention:float,voice:float,mood:float,timed_voice:=false):
	if first<0:return
	var phase:=fposmod(t,4.93)
	var shut:=1.-smoothstep(.008,.104,minf(absf(phase-.39),absf(phase-3.59)))
	var glance:=clampf(look*1.45+.19*sin(t*2.2)*(1.-attention),-1.,1.)
	var speech:=voice if timed_voice else voice*(.57+.32*sin(16.*t)+.11*sin(29.*t))
	rig.set_bone_pose_scale(first,Vector3(1.,1.-.94*shut,1.))
	rig.set_bone_pose_position(first+1,Vector3(.006*glance,.0018*attention,0))
	rig.set_bone_pose_position(first+2,CENTRE+Vector3(0,.005*attention+.004*speech+.006*mood-.003*shut,0))
	rig.set_bone_pose_rotation(first+2,Quaternion(Vector3.BACK,.051*mood))
	rig.set_bone_pose_position(first+3,CENTRE+Vector3(0,-.008*speech,.0015*speech))
