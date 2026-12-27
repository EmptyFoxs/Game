extends "res://craft24/field.gd"

# These replace the close LOD of two existing MultiMesh batches. All shapes
# have a lighter index set taken from 0.27, and keep the original transforms.
const PATCHES := ["Meadow","Brush"]
const TAWNY := Color("bd9755")
const HEATHER := Color("9bb262")
const SAGE := Color("397866")

func make(key:String,old:Mesh,quality:int)->ArrayMesh:
	if key not in PATCHES:return super(key,old,quality)
	rich=quality==3
	rng.seed=3612+key.hash()
	if key=="Meadow":_rye()
	else:_fern()
	return with_lod(old,.069 if rich else .049)

# Use the actual height of every vertex as its bending weight. All connected
# parts, including the ears, share exactly the same world-space deformation.
func _point(p:Vector3,n:Vector3,c:Color,kind:=10):
	vertex(p,n,c,Vector2(kind,maxf(0.,p.y)))

func _blade(at:Vector3,d:Vector3,h:float,span:float,c:Color):
	var side:=U.cross(d)
	var w:=rng.randf_range(.017,.041)
	var count:=3 if rich else 2
	var v:=_vert.size()
	for i in count:
		var t:=float(i)/count
		var p:=at+U*h*(1.27*t-.27*t*t)+d*span*t*t
		var half_width:=w*(1.-t*.76)
		var rib:=(side+d*.31*t).normalized()
		var tint:=c.darkened(.56*(1.-t))
		for s:float in S:
			_point(p+rib*s*half_width,U+d*(.96-t*.63)+side*s*.42,tint)
		if i:
			var a:=v+2*i
			_idx.append_array(PackedInt32Array([a-2,a-1,a,a,a-1,a+1]))
	var k:=_vert.size()
	_point(at+U*h+d*span,U+d*.39,c.lightened(.084))
	_idx.append_array(PackedInt32Array([k-2,k-1,k]))

func _rye():
	for i in (58 if rich else 50):
		var a:=i*2.39996+rng.randf_range(-.3,.3)
		var p:=Vector3(cos(a),0,sin(a))*sqrt(rng.randf())*1.04-U*.037
		var d:=X.rotated(U,rng.randf_range(0,TAU))
		var h:=rng.randf_range(.193,.47)
		_blade(p,d,h,rng.randf_range(.11,.3),SAGE.lerp(HEATHER,rng.randf()))
		if i%10:continue
		var stem_end:=p+U*(h+.17)+d*.088
		var width:=d.cross(U)*.016
		var k:=_vert.size()
		_point(p-width,U,HEATHER.darkened(.43))
		_point(p+width,U,HEATHER.darkened(.43))
		_point(stem_end+U*.135,U,HEATHER)
		_idx.append_array(PackedInt32Array([k,k+1,k+2]))
		var n:=6 if rich else 4
		for j in n:
			var joint:=stem_end+U*(j*.019-.025)
			var out:=d.rotated(U,j*2.74)
			var grain:=joint+out*.056+U*.072
			var edge:=joint+U*.055-out*.006
			k=_vert.size()
			_point(joint,U,TAWNY,12)
			_point(edge,U+out*.57,Color("d9b670"),12)
			_point(grain,U+out*.36,Color("eac985"),12)
			_idx.append_array(PackedInt32Array([k,k+1,k+2]))

func _fern():
	for i in (9 if rich else 7):
		var a:=i*2.39996
		var d:=X.rotated(U,a)
		var side:=U.cross(d)
		var base:=d*rng.randf_range(.08,.26)-U*.046
		var length:=rng.randf_range(.39,.75)
		var height:=rng.randf_range(.22,.62)
		var tint:=SAGE.lerp(HEATHER,rng.randf_range(.11,.86))
		var n:=8 if rich else 6
		var prev:=_vert.size()
		for j in n+1:
			var t:=j/float(n)
			var p:=base+U*(height*t+.162*sin(PI*t))+d*length*(.26*t+.74*t*t)
			var k:=_vert.size()
			var w:=side*(.016-.008*t)
			for s:float in S:_point(p+w*s,U,tint)
			if j==0:continue
			_idx.append_array(PackedInt32Array([prev,prev+1,k,k,prev+1,k+1]))
			if j<n:
				for s:float in S:
					var leaf:=_vert.size()
					var reach:=.035+.147*sin(t*PI)
					var tip:=p+side*(s*reach)+d*(.133-.031*t)+U*(.107-.129*t)
					var mid:=p.lerp(tip,.51)+U*.034
					var vein:=d*.041
					_point(p,U,tint.darkened(.31))
					_point(mid-vein,U-d*.45,tint.darkened(.06))
					_point(mid+vein,U+d*.39,tint)
					_point(tip,U+side*(s*.46),tint.lightened(.11))
					_idx.append_array(PackedInt32Array([leaf,leaf+1,leaf+2,leaf+2,leaf+1,leaf+3]))
			prev=k

# Retain the trunk centreline and collision root. Only the near index set
# carries catkins on birch, hanging moss on willow, and bracket fungi on snags.
func _trunk(t:float)->Vector3:
	var h:=floori(t)+1
	var a:=Vector3(sin(h*1.708)*.23,(h-1)*.995,sin(h*1.134)*.23)
	var b:=Vector3(sin((h+1)*1.708)*.23,h*.995,sin((h+1)*1.134)*.23)
	return a.lerp(b,t-floorf(t))

func canopy(key:String):
	super(key)
	if key not in ["Birch","Field_willow","Gnarled"]:return
	var n:=7 if rich else 4
	for j in n:
		var t:=.32+j*.61
		var a:=j*2.39996
		var d:=Vector3(cos(a),0,sin(a))
		var across:=U.cross(d)
		if key=="Gnarled":
			var shelf:=_trunk(t)+d*(.375-.042*t)
			stone(shelf,Vector3(.228,.047,.211),Color("b98255"),2,7)
			stone(shelf+U*.037,Vector3(.207,.048,.193),Color("734a38"),2,7)
			continue
		var pale:=key=="Birch"
		var bark:=Color("aa9b84") if pale else MARSH
		var branch:=_trunk(minf(t+1.57,5.75))
		var wrist:=branch+d*.779+U*.269
		var end:=branch+d*1.33+U*.193+across*.189
		stem([branch,wrist,end],[.078,.049,.008],bark,2 if pale else 7,5)
		for f in (4 if rich else 2):
			var node:=wrist.lerp(end,(f+.4)/4.)
			var drop:=.23 if pale else .91
			var tip:=node-U*drop*rng.randf_range(.73,1.34)+across*.116
			spray(node,tip,across*(.087 if pale else .157),HEATHER if pale else Color("448975"))
			if pale:
				stem([node,node-U*.157,node-U*.297],[.008,.035,.012],TAWNY,2,4)
