extends RefCounted
## Shared meshes for wild/terrain/scatter.gdshader. Axes are in metres.
## Higher tiers retain the original stems. No world RNG or per-frame work.
const UP:=Vector3.UP
const BED:=Vector3(0.,-.02,0.)
const STEP:=2.39996323
var _s:SurfaceTool

func make(key:String,detail:int)->ArrayMesh:
	var tier:=clampi(detail,1,3)-1
	_s=SurfaceTool.new()
	_s.begin(Mesh.PRIMITIVE_TRIANGLES)
	match key:
		"green","bloom":
			var flowering:=key=="bloom"
			var count:int=[5,8,10][tier] if flowering else [6,12,18][tier]
			for i in count:_grass(i,flowering)
			if flowering:
				for i in [1,2,4][tier]:_flower(i)
			else:
				for i in [1,1,2][tier]:_ear(i)
		"fern":
			for i in [3,4,5][tier]:_frond(i,tier+2)
		"dry":
			for i in [3,5,8][tier]:_thorn(i)
		"shard":
			for i in [3,5,8][tier]:_flake(i)
		_:
			push_error("Unknown roadside plant: "+key)
			return null
	_s.index()
	return _s.commit()

func _d(a:float)->Vector3:
	return Vector3(cos(a),0.,sin(a))

func _point(p:Vector3,n:Vector3,c:Color,kind:int):
	_s.set_normal(n)
	_s.set_color(c)
	# Height keeps both sides of every joint together under a gust.
	_s.set_uv(Vector2(kind,maxf(0.,p.y) if kind>=10 else 0.))
	_s.add_vertex(p)

func _tri(a:Vector3,b:Vector3,c:Vector3,color:Color,kind:int=10):
	var n:=(c-a).cross(b-a).normalized()
	if n.y<0.:n=-n
	_point(a,n,color,kind)
	_point(b,n,color,kind)
	_point(c,n,color,kind)

# A tapered strip with a twisted knee and a thin, sunlit distal end.
func _blade(p:Vector3,bend:Vector3,tip:Vector3,w:Vector3,t:Vector3,col:Color):
	var a:=(UP+(bend-p).normalized()*.38).normalized()
	var b:=(UP+(tip-bend).normalized()*.57).normalized()
	var root:=col.darkened(.32)
	_point(p-w,a,root,10)
	_point(p+w,a,root,10)
	_point(bend+t,b,col,10)
	_point(p-w,a,root,10)
	_point(bend+t,b,col,10)
	_point(bend-t,a,col.darkened(.08),10)
	_point(bend-t,a,col.darkened(.08),10)
	_point(bend+t,b,col,10)
	_point(tip,b,col.lightened(.16),10)

func _grass(i:int,bloom:bool):
	var v:=.5+.5*cos(i*3.7)
	var d:=_d(STEP*i+.17*sin(i*4.1))
	var w:=d.cross(UP)
	var p:=BED+d*(.042+.131*v)
	var run:=.125+.138*v
	var h:=(.24+.053*sin(5.1*i)-.054*v)*(.73 if bloom else 1.)
	var bend:=p+d*run*.31+UP*h
	var end:=p+d*run+UP*h*(1.24-.53*v)+w*.041
	var col:=Color("79ab4b").lerp(Color("b2bf55"),.5+.45*sin(i*3.2+.63))
	var width:=.018+.016*v+(.016 if bloom else 0.)
	_blade(p,bend,end,w*width*.87,(w+d*.27)*width,col)

func _ear(i:int):
	var d:=_d(STEP*i+1.37)
	var p:=BED+d*(.091+i*.032)
	var w:=d.cross(UP)*.011
	var top:=p+UP*(.32+i*.052)+d*.096
	var tip:=top+d*.068+UP*.066
	var husk:=top.lerp(tip,.43)+UP*.021
	_tri(p-w,p+w,top,Color("adba53"))
	for signum:float in [-1.,1.]:
		var edge:=husk+w*signum*2.3-UP*.015
		_tri(top,edge,husk,Color("ba9148"),12)
		_tri(tip,husk,edge,Color("e3c076"),12)

func _flower(i:int):
	var d:=_d(i*STEP+.74)
	var p:=BED+d*(.044+.052*i)
	var top:=p+UP*(.327+.056*cos(i*4.6))+d*.059
	var w:=d.cross(UP)*.011
	var stem:=Color("8da442")
	_tri(p-w,p+w,top+w*.48,stem)
	_tri(p-w,top+w*.48,top-w*.48,stem)
	var dye:=12 if i%3==1 else 11
	var petal:=Color("f9e8c6") if dye==12 else Color("ffcec5")
	for k in 6:
		var axis:=_d(i+TAU*k/6.)
		var span:=axis.cross(UP)*.036
		var rim:=top+axis*(.057+.005*sin(k*2.))+UP*(.031+.009*cos(k*3.+i))
		_tri(top,rim+span,rim-span,petal.darkened(.054*(k%3)),dye)
	var disk:=top+UP*.013
	_tri(disk+d*.021,disk-d*.017+w*2.,disk-d*.017-w*2.,Color("ffc43d"),12)

func _frond(i:int,pairs:int):
	var d:=_d(STEP*i)
	var w:=d.cross(UP)
	var reach:=.375+.04*cos(i*2.68)
	var p:=BED+d*.023
	var elbow:=p+d*reach*.39+UP*(.25+.048*sin(i*3.84))
	var end:=p+d*reach+UP*(.159+.074*sin(i*4.23))
	var stem:=Color("668934")
	var e:=w*.012
	_tri(p-e,p+e,elbow+e,stem)
	_tri(p-e,elbow+e,elbow-e,stem)
	_tri(elbow-e,elbow+e,end+e*.23,stem)
	_tri(elbow-e,end+e*.23,end-e*.23,stem)
	# Alternate paired pinnae along both straight portions of the spine.
	for j in pairs:
		for signum:float in [-1.,1.]:
			var t:=.26+(j+.24+.091*signum)*.61/pairs
			var v:=(elbow-p if t<.5 else end-elbow).normalized()
			var base:=p.lerp(elbow,t*2.) if t<.5 else elbow.lerp(end,t*2.-1.)
			var tip:=base+w*signum*(.153-.081*t)+d*.072+UP*(.076-.108*t)
			var shade:=Color("488747").lerp(Color("a4c253"),t*.84+.09*signum)
			_tri(base-v*.042,base+v*.044,tip,shade)

func _thorn(i:int):
	var d:=_d(i*STEP+.5)
	var p:=BED+d*.068
	var width:=d.cross(UP)*.014
	var elbow:=p+d*.091+UP*(.174+.049*sin(i*4.))
	var tip:=elbow+d*.184+UP*(.065+.049*cos(i*4.7))
	var twig:=Color("996d42")
	_tri(p-width,p+width,elbow+width*.61,twig)
	_tri(p-width,elbow+width*.61,elbow-width*.61,twig)
	_tri(elbow-width*.61,elbow+width*.61,tip,twig)
	for signum:float in [-1.,1.]:
		var base:=elbow.lerp(tip,.34+.22*signum)
		var point:=base+d*.054+UP*.061+width*signum*6.
		_tri(base-d*.025,base+d*.025,point,Color("c79c59"))
		_tri(point-width*.93,point+width*.93,point+UP*.048+d*.027,Color("d4a561"))
	_tri(tip-width*1.46,tip+width*1.46,tip+d*.072+UP*.027,Color("d6b968"))

func _flake(i:int):
	# Split top and two uneven lips over a buried four-point footprint.
	var d:=_d(STEP*i+.33)
	var w:=d.cross(UP)
	var p:=BED+d*(.048 if i==0 else (.306+.024*cos(i*5.)))
	var r:=.196 if i==0 else (.083+.032*sin(i*2.1))
	var cap:=p+UP*r*.95
	var left:=p-w*r*.61
	var right:=p+w*r*.86
	var front:=p+d*r
	var back:=p-d*r
	var a:=cap-d*r*.53+w*r*.18
	var b:=cap+d*r*.59-UP*r*.34
	var c:=cap-w*r*.36-UP*r*.15
	var tint:=Color("938579").lerp(Color("cdb08a"),.47+.4*sin(i*3.4))
	_tri(back,right,a,tint.darkened(.29),1)
	_tri(a,right,b,tint.darkened(.12),1)
	_tri(b,right,front,tint.darkened(.21),1)
	_tri(front,left,b,tint.darkened(.26),1)
	_tri(left,c,b,tint.darkened(.11),1)
	_tri(c,left,back,tint.darkened(.32),1)
	_tri(back,a,c,tint.darkened(.09),1)
	_tri(a,b,c,tint.lightened(.12),1)
