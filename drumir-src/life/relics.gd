extends "res://workshop/outfit.gd"

# Joint-local additions to the workshop kit. The game already owns the
# animation, collision and attack sockets. Relics only add visible geometry.
const ANCHORS=["weapon","chest","chest"]

func wear(body,items:Array):
	if not is_instance_valid(body) or not is_instance_valid(body._rig):return
	var rig:Skeleton3D=body._rig
	for i in 3:
		var marker:="CityRelic%d"%i
		var prev=rig.get_node_or_null(marker)
		var key:int=body._job if i==0 else i+2
		if prev:
			if items[i]==2 and prev.get_meta("design")==key:continue
			prev.free()
		if items[i]!=2 or body._job<0:continue
		if not cache.has(key):
			light=Color("fbd693")
			mid=Color("2a8c94")
			gem=Color("66ffe5")
			match i:
				0:_blade(body._job)
				1:_steel()
				2:_charm()
			cache[key]=_finish()
		var mount:=BoneAttachment3D.new()
		mount.name=marker
		mount.set_meta("design",key)
		rig.add_child(mount)
		mount.bone_name=ANCHORS[i]
		var mesh:=MeshInstance3D.new()
		mesh.mesh=cache[key]
		mount.add_child(mesh)

func _blade(job:int):
	if job==1:
		# Two gilt crescents around the staff's existing casting socket.
		for s in [-1,1]:
			var p:=Vector3(0,746,0)
			var tip:=Vector3(98*s,1274,-42)
			_arc(p,Vector3(553*s,948,-79),tip,31,9,light,10)
			_arc(p,Vector3(491*s,940,-87),tip,21,6,mid,10)
			_jewel(tip,31,62)
		_rod(Vector3(0,448,0),Vector3(0,516,0),42,53,light,8)
		_rod(Vector3(0,460,0),Vector3(0,500,0),52,54,mid,8)
	else:
		gem=Color("ff9454") if job==0 else Color("c489fa")
		var rise:=156 if job==0 else 186
		var width:=258 if job==0 else 153
		for s in [-1,1]:
			var pin:=Vector3(0,rise,0)
			var end:=Vector3(s*width,rise+109,-15)
			_arc(pin,Vector3(s*width,rise-110,2),end,29,2,light)
			_leaf(pin,Vector3(s*width,rise+52,0),43,Vector3.BACK,mid)
			_jewel(pin+Vector3(0,4,43*s),46,73,s)
			_rod(Vector3(0,rise+118,27*s),Vector3(0,749,10*s),13,3,gem,5)
		_rod(Vector3(0,-95,0),Vector3(0,-155,0),34,54,light)
		_pearl(Vector3(0,-159,0),47)

func _steel():
	for s in [-1,1]:
		var root:=Vector3(s*164,154,-98)
		_arc(root,Vector3(s*336,452,-58),Vector3(s*432,181,-53),28,11,light,8)
		for n in 3:
			var start:=root+Vector3(42*s*n,40,-n*20)
			var tip:=Vector3((299+86*n)*s,392-35*n,-99-17*n)
			_leaf(start,tip,54,Vector3.BACK,mid)
			_rod(start,tip,9,3,light,5)
			_jewel(tip,16,24,-1.)
		_arc(Vector3(s*184,181,-69),Vector3(s*373,342,-32),Vector3(s*363,93,-170),19,11,mid)

func _charm():
	gem=Color("93e85d")
	for s in [-1,1]:
		var branch:=Vector3(s*185,157,127)
		var pendant:=Vector3(0,-72,271)
		_arc(branch,Vector3(151*s,65,278),pendant,8,7,light,9)
		_leaf(pendant,Vector3(s*119,-26,267),33,Vector3.BACK,Color("3c9163"))
		_leaf(pendant,Vector3(s*74,-148,247),29,Vector3.BACK,Color("245c51"))
	_jewel(Vector3(0,-75,282),49,65)
