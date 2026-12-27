extends "res://sculpt24/person.gd"

# The original glove and plate are rigid little ellipsoids. They share a
# surface with the sash, grips and shield, so excise their faces only.
static func unglove(a:Array,skin28:Skin,title:String):
	var pts:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
	var ids:PackedInt32Array=a[Mesh.ARRAY_BONES]
	var faces:PackedInt32Array=a[Mesh.ARRAY_INDEX]
	var glove:=PackedByteArray()
	glove.resize(pts.size())
	var left:=-1
	var right:=-1
	for b in skin28.get_bind_count():
		if skin28.get_bind_name(b)==&"handslot.l":left=b
		if skin28.get_bind_name(b)==&"handslot.r":right=b
	for v in pts.size():
		var b:=ids[4*v]
		if b!=left and b!=right:continue
		# The duellist's left dagger has a leather winding at
		# radius 23 mm. The fist shell lies between 49 and 60.
		var d:float=(skin28.get_bind_pose(b)*pts[v]).length()
		if d<.079 and (title=="Plate" or (d>.047 and d<.062)):glove[v]=1
	# Reuse the existing index array. Keep vertex channels and materials.
	var count:=0
	for f in range(0,faces.size(),3):
		if glove[faces[f]] and glove[faces[f+1]] and glove[faces[f+2]]:continue
		if f!=count:
			faces[count]=faces[f]
			faces[count+1]=faces[f+1]
			faces[count+2]=faces[f+2]
		count+=3
	faces.resize(count)
	a[Mesh.ARRAY_INDEX]=faces

var cut28:=""
func knight(source:Skin,kind:String,race:int,ultra:bool)->ArrayMesh:
	cut28=kind
	return super.knight(source,kind,race,ultra)

func _hand(s:float):
	_use("handslot.l" if s>0 else "handslot.r")
	# In grip space the shaft runs up Y and the wrist enters at +X
	# on the left hand. Four fingers roll over +Z towards the palm.
	var mage:=cut28=="mage"
	var guard:=cut28=="hero"
	var leather:=Color("443645") if mage else (Color("4d3833") if guard else Color("7b402b"))
	var rim:=Color("adc9e1") if mage else TRIM24
	var radius:=29. if mage and s<0 else 22.
	var plate:=Color.WHITE if guard else (Color("9cb9cb") if mage else Color("b56836"))
	var finish28:=STEEL24 if guard else METAL24
	# Heel of the palm, a wide flattened metacarpal pad and wrist gusset.
	oval(Vector3((32+radius)*s,-1,17),Vector3(28,53,39),leather,SUEDE,8)
	oval(Vector3(18*s,0,radius+15),Vector3(46,52,17),leather,SUEDE,8)
	# A flexion crease stays on the hand, not on the turning socket.
	# The wrist can turn through a right angle on the block track.
	_use("hand.l" if s>0 else "hand.r")
	oval(Vector3(0,-8,0),Vector3(47,40,45),leather.darkened(.16),SUEDE,8)
	_use("handslot.l" if s>0 else "handslot.r")
	for j in 4:
		var y:float=39.-26.*j
		var size:float=[13.,14.,13.,11.][j]
		var r:=radius+size
		var curl:float=[.89,1.,.93,.72][j]
		var ridge:=Vector3(-s*.62*r,y,.89*r)
		var crook:=Vector3(-s*r,y-2,-.28*r)
		var pad:=Vector3(s*r*(curl-.68),y-6,-r)
		tube(Vector3(s*39,y,r),Vector3(-s*6,y+3,r+8),ridge,size,size,leather,SUEDE,4)
		tube(ridge,Vector3(-s*1.17*r,y,.59*r),crook,size,size*.94,leather,SUEDE,4)
		tube(crook,Vector3(-s*.8*r,y-4,-1.07*r),pad,size*.95,size*.74,leather,SUEDE,4)
		oval(pad,Vector3(size*.84,size*.76,size*.78),leather,SUEDE,7)
		oval(ridge+Vector3(-6*s,0,9),Vector3(16,size,10),plate,finish28,7)
		if fine:
			var p:=Vector3(14*s,y,r+14)
			tube(p+X*s*19,p+Z*6,p-X*s*28,3.,1.,rim,METAL24,3)
	# Opposed thumb crosses index and middle fingertips on the near side.
	var tip:=Vector3(-s*17,15,-radius-31)
	tube(Vector3((radius+24)*s,28,13),Vector3(s*(radius+42),65,-radius-24),tip,23.,14.,leather,SUEDE,10)
	oval(tip,Vector3(17,13,14),leather,SUEDE,8)
	oval(tip-Z*8.,Vector3(16,11,8),plate,finish28,7,.42*s)
	var seal:=Vector3(s*46,6,53)
	oval(seal,Vector3(20,22,7),rim,METAL24,8)
	oval(seal+Z*4,Vector3(15,17,7),IRON if guard else Color.WHITE,METAL24 if guard else DYE,7)
	if fine:
		oval(seal+Z*10,Vector3(6,11,4),Color("79d5df") if mage else rim,EYE if mage else METAL24,8)

# handslot.l also carries the shield/dagger. It shrinks at the helm or in
# the saddle, while hand.l, its animated parent, keeps its full scale. Reuse
# the same vertices with a different bind table only for the seated wearer.
static var seated_skins:={}
static var seated_meshes:={}
const ORIGINAL28:=&"grip_source28"

static func _seat_skin(s:Skin)->Skin:
	var key:=s.get_instance_id()
	if not seated_skins.has(key):
		var dst:Skin=s.duplicate()
		var parent:=-1
		var socket:=-1
		for b in s.get_bind_count():
			if s.get_bind_name(b)==&"hand.l":parent=b
			if s.get_bind_name(b)==&"handslot.l":socket=b
		dst.set_bind_name(socket,&"hand.l")
		dst.set_bind_bone(socket,s.get_bind_bone(parent))
		dst.set_bind_pose(socket,s.get_bind_pose(parent))
		seated_skins[key]=dst
	return seated_skins[key]

static func _wheel_mesh(source:ArrayMesh,s:Skin,low:bool)->ArrayMesh:
	var key:=source.get_instance_id()
	if seated_meshes.has(key):return seated_meshes[key]
	var a:=source.surface_get_arrays(0)
	if low:
		# No additional draw on small phones. Add just the missing left
		# mitten to the armour's material and bind it to the live hand.
		var glove:=preload("res://sculpt24/person.gd").new()
		glove.skin=s
		glove._use("handslot.l")
		glove.oval(Vector3(17,0,11),Vector3(72,57,48),BELT,SUEDE,11)
		glove.oval(Vector3(23,28,-30),Vector3(41,21,21),BELT,SUEDE,8)
		glove._use("hand.l")
		var offset:int=a[Mesh.ARRAY_VERTEX].size()
		for v in glove.pos.size():
			glove.bones[4*v]=glove.joint
			glove.finish[v]=Vector2(SOFT,1.)
		for j in glove.index.size():glove.index[j]+=offset
		a[Mesh.ARRAY_TANGENT]=null
		a[Mesh.ARRAY_VERTEX].append_array(glove.pos)
		a[Mesh.ARRAY_NORMAL].append_array(glove.normal)
		a[Mesh.ARRAY_BONES].append_array(glove.bones)
		a[Mesh.ARRAY_WEIGHTS].append_array(glove.weights)
		a[Mesh.ARRAY_COLOR].append_array(glove.colors)
		a[Mesh.ARRAY_TEX_UV].append_array(glove.finish)
		a[Mesh.ARRAY_INDEX].append_array(glove.index)
	else:
		# Only the guard shares this socket with ornamental shield wings.
		var pts:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
		var ids:PackedInt32Array=a[Mesh.ARRAY_BONES]
		var faces:PackedInt32Array=a[Mesh.ARRAY_INDEX]
		var keep:=PackedInt32Array()
		for f in range(0,faces.size(),3):
			var v:=faces[f]
			var b:=ids[v*4]
			if s.get_bind_name(b)==&"handslot.l" and (s.get_bind_pose(b)*pts[v]).z>.13:continue
			keep.append(faces[f])
			keep.append(faces[f+1])
			keep.append(faces[f+2])
		a[Mesh.ARRAY_INDEX]=keep
	var result:=ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	result.surface_set_name(0,source.surface_get_name(0))
	result.surface_set_material(0,source.surface_get_material(0))
	seated_meshes[key]=result
	return result

static func _switch(item:MeshInstance3D,on:bool,low:bool):
	if item.has_meta(ORIGINAL28):
		var old:Array=item.get_meta(ORIGINAL28)
		if item.mesh==old[1]:
			if on:return
			item.mesh=old[0]
		item.remove_meta(ORIGINAL28)
	if on:
		var mesh:=_wheel_mesh(item.mesh,item.skin,low)
		item.set_meta(ORIGINAL28,[item.mesh,mesh])
		item.mesh=mesh

static func mount(a,seated:bool):
	if a._job<0 or not is_instance_valid(a._detail):return
	var detail:MeshInstance3D=a.sculpt24.detail
	_switch(a._detail,seated and not is_instance_valid(detail),true)
	if not is_instance_valid(detail):return
	var skin28:Skin=a._parts[0].skin
	if a._job==0:_switch(detail,seated,false)
	var next:=_seat_skin(skin28) if seated else skin28
	if detail.skin!=next:detail.skin=next
