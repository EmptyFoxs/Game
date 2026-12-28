extends "res://sculpt24/person.gd"
## Gnolls at the pass. The original skeleton still drives the body and all
## gameplay sockets. Children of the head only affect the new face.
const JOINTS28:=[&"Jaw28",&"EarRight28",&"EarLeft28"]
const PIVOTS28:=[Vector3(0,.039,.127),Vector3(-.133,.239,.062),Vector3(.133,.239,.062)]
const MUZZLE:=Color("2e2024")
const CHALK:=Color("f9e3b4")
const INSET:=Color("16131c")
static var suits28:={}
static var skins28:={}
var distant:=PackedInt32Array()
var far_indices:=PackedInt32Array()

# A second, coarse index buffer uses representative vertices at 42 mm
# intervals for miniature silhouettes. Never collapse across bone boundaries.
func _distant28():
	var sample:={}
	var refs:=PackedInt32Array()
	refs.resize(pos.size())
	refs.fill(-1)
	for i in range(0,distant.size(),3):
		for j in 3:
			var id:=distant[i+j]
			if refs[id]>=0:continue
			var grid:Vector3i=Vector3i((pos[id]/.042).round())
			var key:=Vector4i(grid.x,grid.y,grid.z,bones[id*4]*10+int(aux[id].x))
			refs[id]=sample.get_or_add(key,id)
		var a:=refs[distant[i]]
		var b:=refs[distant[i+1]]
		var c:=refs[distant[i+2]]
		if a!=b and a!=c and b!=c:
			far_indices.append(a)
			far_indices.append(b)
			far_indices.append(c)

var fur:Color
var mane:Color
var cheek:Color

# Filter only the index buffers. Reusing the imported vertex attributes,
# tangent frames, compression, per-bone bounds and all levels of detail
# avoids expanding or retessellating the whole suit for the three head swaps.
static func _keep(indices:PackedByteArray,joints:PackedInt32Array,head:int,stride:int)->PackedByteArray:
	var kept:=PackedByteArray()
	var start:=0
	var end:=3*stride
	for i in range(0,indices.size(),end):
		# Decimation can merge the head with adjoining geometry. Check all
		# three endpoints, including those outside the initial vertex group.
		var remove:=false
		for j in range(i,i+end,stride):
			var v:=indices.decode_u16(j) if stride==2 else indices.decode_u32(j)
			if joints[4*v]==head:
				remove=true
				break
		if not remove:continue
		if i>start:kept.append_array(indices.slice(start,i))
		start=i+end
	if start<indices.size():kept.append_array(indices.slice(start))
	return kept

static func _body(source:ArrayMesh,head:int)->ArrayMesh:
	var surfaces:Array=source.get("_surfaces")
	for i in range(surfaces.size()-1,-1,-1):
		var part:Dictionary=surfaces[i]
		var joints:PackedInt32Array=source.surface_get_arrays(i)[Mesh.ARRAY_BONES]
		if not joints.has(head):continue
		var stride:int=part.index_data.size()/part.index_count
		part.index_data=_keep(part.index_data,joints,head,stride)
		if part.index_data.is_empty():
			# The knight and archer have an eyes-only last material. The
			# warden shares that material with the jewel in his axe.
			surfaces.remove_at(i)
			continue
		part.index_count=part.index_data.size()/stride
		var levels:Array=part.get("lods",[])
		var lower:=[]
		for j in range(0,levels.size(),2):
			var triangles:=_keep(levels[j+1],joints,head,stride)
			if not triangles.is_empty():
				lower.append(levels[j])
				lower.append(triangles)
		part.lods=lower
	var outfit:=ArrayMesh.new()
	outfit.set("_surfaces",surfaces)
	return outfit

static func refit28(a,level:int):
	var item:MeshInstance3D=a._parts[0]
	var rig:Skeleton3D=a._rig
	var kind:String=a._loadout
	if level<2:
		if item.has_meta(&"harness28"):
			item.mesh=item.get_meta(&"harness28")
			item.skin=item.get_meta(&"skin28")
			item.remove_meta(&"harness28")
			item.remove_meta(&"skin28")
		return
	if item.has_meta(&"harness28"):return
	item.set_meta(&"harness28",item.mesh)
	item.set_meta(&"skin28",item.skin)
	if not suits28.has(kind):
		var first:Skin=item.skin.duplicate()
		var head:=-1
		for i in first.get_bind_count():
			if first.get_bind_name(i)==&"head":head=i
		suits28[kind]=_body(item.mesh,head)
		for j in JOINTS28.size():
			var pivot:=Transform3D(Basis.IDENTITY,-PIVOTS28[j])
			first.add_named_bind(JOINTS28[j],pivot*first.get_bind_pose(head))
		skins28[kind]=first
	if rig.find_bone(JOINTS28[0])<0:
		for i in JOINTS28.size():
			var child:=rig.add_bone(JOINTS28[i])
			rig.set_bone_parent(child,a._head)
			rig.set_bone_rest(child,Transform3D(Basis.IDENTITY,PIVOTS28[i]))
			rig.reset_bone_pose(child)
	item.skin=skins28[kind]
	item.mesh=suits28[kind]
	pose28(a,a._state,a._stride_phase)

static func pose28(a,state:String,phase:float):
	var rig:Skeleton3D=a._rig
	var jaw:=rig.find_bone(JOINTS28[0])
	if jaw<0:return
	var time:float=a._time
	var pace:=sin(TAU*2.*phase-.42) if state=="run" else 0.
	var flinch:=sin(PI*a._progress) if state=="hit" else 0.
	var snarl:=0.
	if state=="attack":
		# Anticipation, release and recovery use the same normalized combat
		# clock even when the bow, axe and sword have different clip lengths.
		snarl=smoothstep(.12,.56,a._progress)*(1.-smoothstep(.66,.93,a._progress))
	var gap:=.061+.018*sin(time*3.2)+.036*pace+(.52 if a._kind=="boss" else .33)*snarl+.17*flinch
	var flatten:=.72*snarl+.38*flinch+.075*pace
	if a._kind=="knight" and a._rebound_time34>0.:
		# Pin both ears and bare the teeth briefly at steel contact.
		var shock:=smoothstep(.0,.16,a._rebound_time34)
		flatten+=.47*shock
		gap+=.22*shock
	var twitch:=.17*sin(time*15.)*smoothstep(.83,1.,cos(time*1.72))
	if state=="dead":
		gap=.12
		flatten=.55
		twitch=0.
	rig.set_bone_pose_rotation(jaw,Quaternion(Vector3.RIGHT,gap))
	for i in 2:
		var s:=2.*i-1.
		rig.set_bone_pose_rotation(jaw+i+1,Quaternion.from_euler(Vector3(-flatten+twitch*s,.23*s*flatten,-s*.44*flatten)))

func _save_form(first:int):
	distant.append_array(index.slice(first))

func _ear(s:float,leader:bool,hunt:bool):
	var i:=1 if s<0. else 2
	_use(JOINTS28[i])
	var first:=index.size()
	var h:=233. if hunt else (161. if leader else 188.)
	var r:=91. if leader else 76.
	# Cuplike rim. Offset the tip backward and crease the warmer inner ear.
	var segments:=14 if fine else 9
	var steps:=7 if fine else 5
	for j in steps+1:
		var t:=j/float(steps)
		var width:=r*(.64+.65*sin(PI*t))*(1.-.98*t*t)
		var origin:=Vector3(s*(21.+96.*t),h*t-23.,-47.*t*t+25.)
		for k in segments+1:
			var u:=k/float(segments)
			var c:=cos(u*TAU)
			var side:=sin(u*TAU)
			var groove:=pow(maxf(0.,c),4.)
			var p:=origin+Vector3(width*side, -s*width*side*.44, width*(.55*c-.58*groove))
			var n:=Vector3(side*(1.-2.*groove),.2,c).normalized()
			var color:Color=fur.lerp(Color("883f36"),smoothstep(.04,.75,groove)).lerp(mane,smoothstep(.52,.96,t))
			_v(p,n,color,HAIR,Vector2(u,t))
		if j:stitch(segments+1)
	_save_form(first)
	var p:=Vector3(48*s,54,23)
	tube(p,Vector3(102*s,87,51),Vector3(101*s,h*.76,-1),17.,3.,cheek,HAIR,6)
	if s<0.:
		# One punched copper ear cuff, visible in profile.
		oval(Vector3(-98,41,20),Vector3(21,25,24),BRASS,METAL24,10)
		tube(Vector3(-98,40,25),Vector3(-121,-35,31),Vector3(-118,-66,46),9.,2.,CHALK,SKIN,5)

func _face28(leader:bool,hunt:bool):
	var first:=index.size()
	_use("head")
	lathe(Vector3.ZERO,[
		Vector4(-58,42,70,65),Vector4(-25,117,127,82),Vector4(38,165,161,80),
		Vector4(104,186,174,77),Vector4(171,183,178,65),Vector4(229,161,167,47),
		Vector4(278,125,133,26),Vector4(312,88,102,5),Vector4(324,1,1,0)],fur,HAIR,26)
	# Brow mask recedes into the skull. The nose and muzzle are sculpted
	# separately so the upper lip stays still when the animal snarls.
	lathe(Vector3.ZERO,[
		Vector4(45,34,41,308),Vector4(49,87,89,305),Vector4(70,98,111,308),
		Vector4(114,90,115,300),Vector4(144,70,109,270),Vector4(178,58,87,217),
		Vector4(216,32,31,190)],MUZZLE,HAIR,20)
	oval(Vector3(0,111,407),Vector3(66,41,39),INSET,SKIN,16)
	oval(Vector3(0,35,287),Vector3(86,32,114),INSET,SKIN,14)
	for s:float in S:
		var eye:=Vector3(79*s,165,228)
		oval(eye,Vector3(64,53,34),MUZZLE,HAIR,14,s*.29)
		oval(eye+Z*27,Vector3(33,16,14),Color("ff7f2e") if leader else Color("ffc458"),EYE,12,s*.26)
		oval(eye+Z*38-X*s*4,Vector3(9,14,6),INSET,EYE,9)
		tube(Vector3(23*s,174,251),Vector3(105*s,230,263),Vector3(161*s,210,97),17.,25.,mane,HAIR,8)
		oval(Vector3(s*72,83,319),Vector3(48,38,81),cheek,HAIR,12)
		tube(Vector3(s*76,65,363),Vector3(s*85,3,378),Vector3(s*89,-27,346),17.,1.,CHALK,SKIN,6)
		for j in 4:
			var p:=Vector3(s*(131+j*6),134-j*33,115)
			tube(p,p+Vector3(100*s,10,57),p+Vector3(s*(177-j*18),-42-j*20,-69),53.,2.,cheek.lerp(fur,j*.21),HAIR,7)
	_save_form(first)
	for s:float in S:
		oval(Vector3(31*s,113,438),Vector3(16,12,8),Color("090710"),SKIN,9,s*.48)
		oval(Vector3(73*s,170,273),Vector3(5,5,4),CHALK,EYE,7)
		tube(Vector3(44*s,145,249),Vector3(99*s,130,263),Vector3(162*s,151,154),5.,12.,cheek,HAIR,7)
		tube(Vector3(86*s,55,329),Vector3(121*s,48,263),Vector3(128*s,74,191),8.,2.,INSET,SKIN,6)
		for j in (5 if fine else 3):
			var a:=Vector3(s*(104+3*j),84.-5*j,362.-13*j)
			tube(a,a+Vector3(55*s,24,15),a+Vector3((141-j*7)*s,14-j*11,-48),2.6,.6,CHALK,HAIR,6)
		if fine:
			for j in 4:
				var p:=Vector3(s*(69-j*15),52,384+j*2)
				tube(p,p-Y*16,p-Y*(21+j),9.,3.,CHALK,SKIN,3)
	_use(JOINTS28[0])
	first=index.size()
	oval(Vector3(0,-29,142),Vector3(98,43,123),fur.darkened(.26),HAIR,16)
	oval(Vector3(0,-2,152),Vector3(88,22,121),INSET,SKIN,14)
	oval(Vector3(0,12,179),Vector3(58,12,72),Color("95444a"),SKIN,12)
	for s:float in S:
		tube(Vector3(54*s,-9,243),Vector3(65*s,15,262),Vector3(66*s,39,259),10.,2.,CHALK,SKIN,5)
	_save_form(first)
	for s:float in S:_ear(s,leader,hunt)

func _crest28(leader:bool,hunt:bool):
	_use("head")
	var first:=index.size()
	var crown:=Color("8a251c") if leader else mane
	# Broken stripes along a swept mane. The quarry worker has a single
	# ridge, the archer a swept-back crest, the warden a broad double ruff.
	for j in (7 if fine else 5):
		var u:=float(j)/(6. if fine else 4.)
		var p:=Vector3(0,272-u*u*180,89-213*u)
		var rise:=(169. if hunt else 201.)+88.*float(leader)
		if not hunt and not leader:
			rise+=37.*sin(u*PI)-13.*cos(j*1.7)
		var top:=p+Vector3(17.*sin(j),rise,-121.-100.*float(hunt))
		var tail:=p+Vector3(29.*sin(2*j),rise*.66-u*176,-205.-119.*float(hunt))
		if not hunt and not leader:
			tail+=Vector3(22.*sin(j),29.*u,-95.-22.*cos(j))
		tube(p,top,tail,74.,1.5,crown.lightened(.025*(j%3)),HAIR,9,.84)
	for s:float in S:
		var brow:=Vector3(s*132,178,116)
		if leader:
			# Warden's horns curve outward. The ivory tip returns towards the
			# face leaving a gap over the ear, recognizable even from behind.
			var horn:=Vector3(s*415,334,-61)
			tube(brow,Vector3(s*407,137,123),horn,72.,49.,Color("b2683d"),SUEDE,9)
			tube(horn,Vector3(s*454,513,-149),Vector3(s*298,572,-181),51.,2.,CHALK,SKIN,10)
			tube(Vector3(0,230,202),Vector3(114*s,281,220),Vector3(194*s,195,100),22.,35.,BRASS,METAL24,9)
		elif hunt:
			tube(brow,Vector3(183*s,276,150),Vector3(136*s,285,-95),24.,8.,Color("287c81"),WEAVE,7)
		else:
			tube(Vector3(0,221,218),Vector3(133*s,282,219),Vector3(180*s,198,79),24.,28.,Color("513328"),SUEDE,8)
			tube(Vector3(8*s,193,241),Vector3(85*s,241,269),Vector3(172*s,232,140),14.,24.,Color("68727a"),METAL24,7,.64)
	_save_form(first)
	if not hunt:
		# Miner lamp vs. the warden's enamel eye.
		var p:=Vector3(0,252,226)
		oval(p,Vector3(61,62,28),IRON,METAL24,17)
		oval(p+Z*15,Vector3(48,48,28),BRASS if leader else Color("896549"),METAL24,16)
		oval(p+Z*32,Vector3(34,34,21),Color("9d221c") if leader else Color("d48d44"),EYE,14)
		if fine:
			for i in 6:
				var a:=i*TAU/6.
				oval(p+Vector3(sin(a)*49,cos(a)*49,23),Vector3.ONE*6,TRIM24,METAL24,7)
	if leader:
		for s:float in S:
			tube(Vector3(s*385,219,14),Vector3(s*398,244,-1),Vector3(s*408,266,-17),72.,65.,BRASS,METAL24,4)
			for i in 3:
				var p:=Vector3(s*(404+3*i),264+i*23,-17.-i*14)
				var d:=Vector3(2*s,11,-7.)
				tube(p,p+d*.5,p+d,60.-i*2,60.-i*2,TRIM24,METAL24,3)

func _shoulder28(s:float,leader:bool,hunt:bool):
	_use("chest")
	var bare:=hunt and s>0.
	var first:=index.size()
	var knight34:=not hunt and not leader
	var plate:=Color("3a4955") if not leader else Color("4e282b")
	if knight34:plate=Color("4a5056")
	var sash:=Color("247575") if hunt else (Color("971e21") if leader else Color("783627"))
	var width:=(382. if leader else (258. if hunt else 311.))
	var joint28:=Vector3(width*s,119,20)
	var furrow:=Vector3(s*125,134,168)
	if s<0.:
		lathe(Vector3.ZERO,[Vector4(0,39,48,210),Vector4(49,159,93,167),
			Vector4(107,243,150,108),Vector4(184,216,168,59)],sash.darkened(.24),WEAVE,20)
	# Collar and leather mantle around the original chest.
	tube(furrow,Vector3(s*193,80,265),Vector3(0,20,263),47.,29.,sash,WEAVE,9,.69)
	tube(furrow,Vector3(s*194,51,279),Vector3(0,0,281),6.,5.,BRASS,METAL24,8)
	if knight34:
		# One raised spaulder faces the hero. Cut away the sword side
		# at the neck to expose the teeth through the swing.
		var lift:=1. if s>0. else .71
		lathe(joint28,[Vector4(-90,166,209,0),Vector4(-70,205,245,0),
			Vector4(-50,206,249,0),Vector4(4,207,255,0),Vector4(89*lift,190,224,0),
			Vector4(140*lift,158,177,-8),Vector4(175*lift,119,145,-15),Vector4(191*lift,74,98,-16),
			Vector4(196*lift,1,1,-17)],plate,METAL24,22)
		lathe(joint28,[Vector4(-80,187,223,0),Vector4(-69,212,256,0),
			Vector4(-49,212,256,0),Vector4(-38,205,248,0)],Color("634232"),SUEDE,22)
		lathe(joint28,[Vector4(-42,206,250,0),Vector4(-35,211,255,0),
			Vector4(-26,206,251,0)],Color("997753"),METAL24,18)
	elif not bare:
		lathe(joint28,[Vector4(-90,165,208,0),Vector4(-68,204,246,0),
			Vector4(-53,206,249,0),Vector4(22,204,255,0),Vector4(115,184,233,0),
			Vector4(186,159,189,0),Vector4(225,136,157,0),Vector4(252,98,105,0),
			Vector4(266,1,1,0)],sash if hunt else plate,SUEDE if hunt else METAL24,22)
		lathe(joint28,[Vector4(-78,190,224,0),Vector4(-69,210,253,0),
			Vector4(-54,211,253,0),Vector4(-45,205,248,0)],BRASS,METAL24,22)
	_save_form(first)
	if not bare:
		for j in (7 if fine else 4):
			var u:=j/(6. if fine else 3.)
			var p:=joint28+Vector3(161*s,45 if knight34 else 89,227*u-113)
			tube(p,p+Vector3(86*s,19,65*u-40),p+Vector3(148*s,-180.+54*sin(u*PI),100*u-31),38.,2.,cheek.lerp(mane,.18+.31*u),HAIR,7)
			var theta:=u*PI*.62
			var rivet:=joint28+Vector3(s*210.*sin(theta),-60.,253.*cos(theta))
			oval(rivet,Vector3.ONE*11,Color("947a5c") if knight34 else TRIM24,METAL24,8)
	for j in (6 if fine else 3):
		var u:=j/(5. if fine else 2.)
		var p:=Vector3(s*(107+136*u),133,-119)
		var m:=p+Vector3(115*s,135-12*u,-155)
		tube(p,m,m+Vector3(s*(120+37*u),-151-j*11,-86),62.,1.,fur.lerp(mane,u*.7),HAIR,7)
	if not bare:
		oval(joint28+Vector3(s*43,29,243 if knight34 else 253),Vector3(46,57,18),Color("aa8760") if knight34 else BRASS,METAL24,13)
		oval(joint28+Vector3(s*43,29,252 if knight34 else 262),Vector3(32,42,19),sash,SUEDE if knight34 else EYE,13)

func knight(source:Skin,kind:String,race:int,ultra:bool):
	skin=source
	fine=ultra
	seed24=race
	var hunt:=kind=="archer"
	var leader:=kind=="boss"
	fur=Color("607f82") if hunt else (Color("b56a42") if leader else Color("955634"))
	cheek=Color("d4d7bf") if hunt else (Color("deb681") if leader else Color("d7ac78"))
	mane=Color("1b3544") if hunt else (Color("571f22") if leader else Color("332325"))
	_face28(leader,hunt)
	_crest28(leader,hunt)
	for s:float in S:
		_shoulder28(s,leader,hunt)
		_hand(s)
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=pos
	arrays[Mesh.ARRAY_NORMAL]=normal
	arrays[Mesh.ARRAY_COLOR]=colors
	arrays[Mesh.ARRAY_TEX_UV]=finish
	arrays[Mesh.ARRAY_TEX_UV2]=aux
	arrays[Mesh.ARRAY_INDEX]=index
	arrays[Mesh.ARRAY_BONES]=bones
	arrays[Mesh.ARRAY_WEIGHTS]=weights
	var mesh:=ArrayMesh.new()
	_distant28()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{.022:distant,.048:far_indices})
	mesh.surface_set_name(0,"Gnoll28")
	return mesh
