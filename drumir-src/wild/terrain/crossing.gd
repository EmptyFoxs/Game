extends "res://wild/places/atelier.gd"

# A freight cable over the dry wash, on the two mine roads flanking
# Red Ledges. Only the trestles have ground contact. The hanging basket
# is above a rider's head and does not create a second navigation layer.
const LOG=2
const STEEL=6
const CANVAS=7

static func build(s):
	var delta:Vector2=s._world-s.relief.geo.anchors[10]
	if absf(delta.x)!=48. or delta.y!=0.:return
	for offset in [0.,-3.,3.,-6.,6.,-10.,10.]:
		var a:=Vector2(offset-3.,0.)
		var b:=Vector2(offset+3.,0.)
		a.y=s.relief.channel(delta.x+a.x)-10.76
		b.y=s.relief.channel(delta.x+b.x)+10.76
		if not s._open(a,.86) or not s._open(b,.86):continue
		var form:=preload("res://wild/terrain/crossing.gd").new()
		var origin_a:=Vector3(a.x,s.elevation(s._world+a),a.y)
		var origin_b:=Vector3(b.x,s.elevation(s._world+b),b.y)
		s._register(a,.86)
		s._register(b,.86)
		# A small number of deterministic variants, keyed by both piers.
		var key:="HaulEast" if delta.x>0. else "HaulWest"
		key+="_"+str(int(offset)+10)
		if not s._meshes.has(key):s._meshes[key]=form._span(origin_a,origin_b)
		s._instances[key]=[Transform3D.IDENTITY]
		return

func _span(a:Vector3,b:Vector3)->ArrayMesh:
	var top:=maxf(maxf(a.y,b.y)+2.21,7.22)
	var from:=Vector3(a.x,top,a.z)
	var to:=Vector3(b.x,top-.41,b.z)
	_trestle(a,from)
	_trestle(b,to)
	for s:float in S:
		var point:=from+Vector3.RIGHT*(s*.39)
		for i in range(1,31):
			var next:=_cable(from,to,i/30.)+Vector3.RIGHT*(s*.39)
			rod(point,next,.047,BEAM,LOG,5)
			if i%4==1:
				var p:=next+Vector3.UP*.08
				rod(p,p-Vector3.UP*.17,.069,BRONZE,STEEL)
				face([next-Vector3.FORWARD*.28,next+Vector3.FORWARD*.28,next-Vector3.UP*.61],IVORY if i%8==1 else ROSE,CANVAS)
			point=next
	_bucket(_cable(from,to,.51))
	return finish()

func _cable(a:Vector3,b:Vector3,t:float)->Vector3:
	return a.lerp(b,t)-Vector3.UP*(5.26*t*(1.-t))

func _trestle(base:Vector3,tip:Vector3):
	for s:float in S:
		var low:=base+Vector3(.57*s,-.879,0.)
		var high:=tip+Vector3(.37*s,.23,0.)
		rod(low,high,.143,BEAM,LOG,6,.101)
		var brace:=base+Vector3(-.59*s,-.72,.439)
		rod(brace,high-Vector3.UP*.42,.084,OAK,LOG)
		rod(low+Vector3.FORWARD*.616,high-Vector3.UP*.641,.073,OAK,LOG)
		for j in 3:
			var here:=low.lerp(high,(j+1.)*.269)
			rod(here,here+Vector3.UP*.116,.167,BRASS,STEEL,7)
		rod(high-Vector3.UP*.331,high+Vector3.UP*.17,.134,IRON,STEEL,6)
	box(tip.x,tip.y-.097,tip.z,1.572,.153,.53,OAK,LOG)
	box(tip.x,tip.y-.477,tip.z,1.32,.134,.37,OAK,LOG)
	for j in 6:
		var p:=base.lerp(tip,.299+j*.092)
		box(p.x,p.y,p.z+.163,.94,.072,.097,OAK,LOG)

func _bucket(at:Vector3):
	start(at)
	for s:float in S:
		rod(Vector3(s*.39,.146,.51),Vector3(s*.39,.146,-.51),.052,IRON,STEEL)
		for k:float in S:
			var p:=Vector3(s*.39,.127,k*.39)
			rod(p,Vector3(.531*s,-1.222,k*.61),.044,BRONZE,STEEL)
			jewel(p.x,p.y,p.z,.157,BRASS,STEEL)
	box(0,-1.431,0,1.11,.144,1.37,BEAM,LOG)
	for j in 3:
		for s:float in S:
			box(s*.521,-1.28+j*.174,0,.091,.157,1.284,OAK if j%2 else BEAM,LOG)
			box(0,-1.28+j*.174,s*.63,.99,.157,.076,OAK if j%2 else BEAM,LOG)
	for j in 10:
		var p:=polar(0,-.861,0,.39,TAU*j/10.)
		jewel(p.x,p.y,p.z,.197,BRASS if j%2 else Color("fdac42"),STEEL)
	jewel(0,-.871,0,.314,Color("fdda82"),STEEL)
