extends "res://hunt/sculpt.gd"

# Share a single additional mesh per silhouette. Attach the straps to the
# animated chest so the crest follows a parry as well as a running stride.
const STEEL=Color("314355")
const GILT=Color("eeaf5c")
const TINT=[Color("69eddc"),Color("ff8566")]

func dress(actor,bear:bool,path:int):
	if path not in [0,1] or DisplayServer.get_name()=="headless":return
	var id:="OathMantle%d%d"%[int(bear),path]
	if bear:
		part(actor.body,id,_cut.bind(true,path))
	else:
		var rig:Skeleton3D=actor._rig
		var anchor:=BoneAttachment3D.new()
		rig.add_child(anchor)
		anchor.bone_name="chest"
		var mesh:=part(anchor,id,_cut.bind(false,path))
		mesh.transform=rig.get_bone_global_rest(anchor.bone_idx).affine_inverse()

func _cut(bear:bool,path:int):
	var gem:Color=TINT[path]
	var base:=Vector3(0,1.36,.34) if bear else Vector3(0,1.54,-.22)
	var width:=.51 if bear else .37
	for s in [-1.,1.]:
		var shoulder:=base+Vector3(s*width,-.18 if bear else -.035,.0)
		shaft(base,shoulder,.05,.077,GILT)
		oval(shoulder,Vector3(.158,.103,.195),STEEL,.73)
		if path==0:
			for i in 3:
				var p:=shoulder+Vector3(.067*s,-.106*i,.017*i)
				oval(p,Vector3(.11,.099,.184-i*.023),GILT if i==1 else STEEL,.78)
			oval(shoulder+Vector3(s*.163,0,0),Vector3(.052,.105,.092),gem,.84,.72,6)
		else:
			for i in 3:
				var p:=shoulder+Vector3(0,0,.112*(1-i))
				var edge:=p+Vector3(s*(.19+.078*i),.43-.104*i,-.165)
				fang(p,edge,.099,GILT if i==1 else STEEL)
				fang(p+Vector3(.064*s,.031,0),edge+Vector3(.025*s,0,0),.052,gem,.68)
	oval(base,Vector3(.128,.16,.11),GILT,.85)
	oval(base+Vector3.UP*.079+Vector3.FORWARD*.065,Vector3(.09,.124,.08),gem,.9,.76,6)
