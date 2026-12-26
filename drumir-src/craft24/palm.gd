extends RefCounted

# Compound pinnate fronds grow from a bent, scarred trunk. Both the awnings
# and the plants are part of the same opaque batch as the original house.
static func grow(b,origin:Vector3,size:float,yaw:float,fine:bool):
	var old:Transform3D=b.start(origin,yaw,size)
	var crown:=Vector3(.841,4.488,.19)
	var last:=Vector3.DOWN*.19
	var count:=19 if fine else 12
	for i in count:
		var t:=(i+1.)/count
		var p:=Vector3(crown.x*t*t,t*crown.y,.19*t)
		var r:=.212-.091*t
		b.rod(last,p,r+.028,b.vary(b.BEAM),b.WOOD,10,r)
		b.band(p.x,p.z,p.y-.043,r+.021,.056,b.OAK,b.WOOD,10)
		last=p
	for j in (14 if fine else 10):
		var a:=j*2.39996
		var high:=j%2==0
		var d:=Vector3(sin(a),0,cos(a))
		var side:=d.cross(Vector3.UP)
		var tip:=crown+d*(2.22 if high else 2.53)+Vector3.UP*(.441 if high else -1.133)
		var color:Color=b.vary(Color("8ca14e") if high else Color("3d793f"))
		last=crown
		var n:=18 if fine else 12
		for i in n:
			var t:=(i+1.)/n
			var p:=crown.lerp(tip,t)+Vector3.UP*(3.57*t*(1.-t))
			var w:=sin(PI*t)*.417
			var fall:=Vector3.DOWN*(.269+.106*t)
			b.rod(last,p,.033,color,b.CLOTH,4,.024)
			for s:float in [-1.,1.]:
				var q:=last+side*w*s+fall+d*.42
				var k:=p+side*w*s+fall+d*.441
				b.face([last,p,k.lerp(q,.72),q],color if s>0 else color.darkened(.15),b.FOLIAGE)
			last=p
	for j in 5:
		var p:=crown+Vector3(sin(j*1.27)*.21,-.149,cos(j*1.27)*.21)
		b.ring(p.x,p.z,p.y,.09,p.y-.167,.137,b.BEAM,b.WOOD,9)
		b.ring(p.x,p.z,p.y-.167,.137,p.y-.338,0.,b.BEAM,b.WOOD,9)
	b.frame=old
