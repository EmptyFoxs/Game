extends "res://workshop/outfit.gd"

# Millimetres in the folk skeleton's bind pose. Each accessory is batched
# per joint and its mesh reused in every district and the dialogue portrait.
const People=preload("res://residents/people.gd")
const WOOD=Color("895334")
const BRASS=Color("e5ad5c")
const LINEN=Color("f7dfb0")
const IRON=Color("56697a")
const PALE=Color("c4e6f4")

func fit(actor,kind:int):
	light=BRASS
	mid=People.COLORS[kind] if kind<12 else [Color("bb5e36"),Color("498c92"),Color("cea65e"),Color("5cadc8"),Color("ea7655")][kind-12]
	gem=mid.lightened(.3)
	shade=mid.darkened(.5)
	_mount(actor._rig,kind,"head")
	if kind<12:_mount(actor._rig,kind,["body","body","handR","handR","handL","body","handL","body","body","body","handL","handR"][kind])

func _mount(rig:Skeleton3D,kind:int,joint:String):
	var key:=joint+str(kind)
	if not cache.has(key):
		if joint=="head":_hat(kind)
		else:_tool(kind)
		cache[key]=_finish()
	var bone:=BoneAttachment3D.new()
	bone.name="Trade_"+joint
	rig.add_child(bone)
	bone.bone_name=joint
	var item:=MeshInstance3D.new()
	item.mesh=cache[key]
	item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bone.add_child(item)

func _band(y:int,r:float,h:float,col:Color,top:float):
	_rod(Vector3(0,y,-12),Vector3(0,y+h,-12),r,top,col,12)

func _hat(k:int):
	match k:
		0:
			_band(192,163,36,shade,190)
			_rod(Vector3(0,218,-15),Vector3(65,270,-24),204,202,mid,12)
			_rod(Vector3(65,270,-24),Vector3(60,347,-13),202,17,mid.darkened(.19),12)
			_leaf(Vector3(-144,242,42),Vector3(-282,493,-84),53,Vector3.BACK,LINEN)
		1,13:
			_band(194,164,45,mid,175)
			_band(236,175,102,shade,19)
			for s in [-1,1]:
				for j in 3:_leaf(Vector3(s*142,209,22),Vector3(s*(218+j*40),372-48*j,-70),34,Vector3.BACK,LINEN)
		2,5:
			_band(187,221,24,shade,217)
			_band(208,177,76,BRASS if k==2 else IRON,147)
			_band(278,148,55,BRASS.darkened(.16),8)
			if k==5:
				_rod(Vector3(0,244,138),Vector3(0,244,220),75,72,shade,9)
				_rod(Vector3(0,244,214),Vector3(0,244,239),62,49,LINEN,9)
			else:_jewel(Vector3(0,199,210),37,41)
		3,11,12:
			_band(206,179,39,shade,175)
			for i in 11:
				var p:=Vector3(sin(i*TAU/11.)*175,232,cos(i*TAU/11.)*175)
				_leaf(p,p+Vector3(p.x*.28,63+(i%3)*15,p.z*.16),37,Vector3.BACK,mid)
				if i%2==0:_pearl(p,24)
		4,6:
			_band(202,316,34,mid.darkened(.35) if k==4 else Color("cc9c52"),288)
			_band(234,288,139,mid.darkened(.53) if k==4 else Color("f6c67a"),68)
			_band(234,237,19,mid,207)
		7,14:
			_band(188,233,27,shade,204)
			_band(214,157,157,shade,181)
			_band(238,172,40,mid,175)
			_jewel(Vector3(0,260,165),34,53)
		8:
			for i in 12:
				var a:=Vector3(sin(i*TAU/12.)*214,279+cos(i*TAU/12.)*133,-77)
				var b:=Vector3(sin((i+1)*TAU/12.)*214,279+cos((i+1)*TAU/12.)*133,-77)
				_rod(a,b,13,13,BRASS,5)
				_leaf(a,a+Vector3(a.x*.25,76,-40),22,Vector3.BACK,mid)
		9:
			_band(212,173,84,shade,147)
			_rod(Vector3(0,295,0),Vector3(11,417,-191),147,10,mid.darkened(.27),10)
			_leaf(Vector3(-98,267,70),Vector3(-222,426,-118),37,Vector3.BACK,BRASS)
		10:
			_band(195,163,36,shade,159)
			for s in [-1,1]:
				_rod(Vector3(74*s,132,90),Vector3(74*s,132,149),61,56,BRASS,10)
				_rod(Vector3(74*s,132,148),Vector3(74*s,132,159),48,41,mid,10)
			_jewel(Vector3(0,240,161),49,65)
		15,16:
			var start:=Vector3(0,342,-32)
			for j in 3:_leaf(start,Vector3((j-1)*65,552-j*22,-192-j*28),43,Vector3.BACK,mid)
			_rod(start,start+Vector3.UP*64,56,32,BRASS)

func _tool(k:int):
	match k:
		0,1,7:
			for j in 3:
				var p:=Vector3(92-j*84,183,-215 if k!=1 else -294)
				var tip:=p+Vector3(146-j*34,297+j*24,-49)
				_rod(p,tip,39,39,LINEN)
				_rod(p.lerp(tip,.45),p.lerp(tip,.55),44,44,mid)
				_rod(tip,tip+Vector3.UP*4,32,31,WOOD)
		2:
			var p:=Vector3(5,-218,170)
			_rod(p-Vector3.BACK*130,p+Vector3.BACK*191,26,21,WOOD)
			_leaf(p+Vector3.BACK*147,p+Vector3.BACK*426,109,Vector3.UP,IRON)
		3,11:
			for i in 6:
				var base:=Vector3(-58+sin(i*TAU/6.)*84,-194,261+cos(i*TAU/6.)*64)
				if k==3:
					_leaf(base,base+Vector3((i-3)*34,214+(i%3)*61,59),50,Vector3.BACK,mid.darkened(i*.05))
					_pearl(base+Vector3(0,206,0),31)
				else:
					_rod(base,base+Vector3.UP*(159+i*12),44,49,[mid,PALE,BRASS][i%3])
					_rod(base+Vector3.UP*(159+i*12),base+Vector3.UP*(182+i*12),51,52,WOOD)
		4:
			var p:=Vector3(-18,-234,154)
			_arc(p+Vector3(-91,-117,0),p+Vector3(0,114,0),p+Vector3(91,-117,0),12,12,IRON)
			_rod(p+Vector3.DOWN*96,p+Vector3.DOWN*162,53,137,BRASS)
			_rod(p+Vector3.DOWN*162,p+Vector3.DOWN*362,87,87,Color("ffe590"))
			_rod(p+Vector3.DOWN*362,p+Vector3.DOWN*415,113,62,BRASS)
			for j in 5:
				var post:=p+Vector3(sin(j*TAU/5.)*97,-162,cos(j*TAU/5.)*97)
				_rod(post,post+Vector3.DOWN*205,11,11,IRON,4)
		5,9:
			for j in 5:
				var base:=Vector3(-185+j*36,-167,-232 if k==5 else -283)
				var tip:=base+Vector3(283+j*21,726+j*18,-58)
				_rod(base,tip,16,14,WOOD,5)
				if k==9:_leaf(tip-Vector3.UP*114,tip+Vector3.UP*48,37,Vector3.BACK,mid)
				else:_jewel(tip,40,63)
		6:
			var p:=Vector3(-12,-221,157)
			var direction:=Vector3(.34,-.94,.04)
			_rod(p-direction*580,p+direction*498,25,26,WOOD)
			_rod(p+direction*475,p+direction*795,47,83,BRASS)
			_rod(p+direction*739,p+direction*772,88,92,mid)
		8:
			for s in [-1,1]:_arc(Vector3(s*177,405,54),Vector3(s*179,195,220),Vector3(0,159,213),10,10,BRASS)
			_jewel(Vector3(0,157,216),61,103)
		10:
			var p:=Vector3(31,-235,174)
			_rod(p-Vector3.UP*42,p+Vector3.UP*92,42,87,BRASS)
			_rod(p+Vector3.UP*98,p+Vector3.UP*179,73,109,mid)
			_rod(p+Vector3.UP*179,p+Vector3.UP*312,109,4,mid.lightened(.28))
