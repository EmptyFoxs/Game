extends "res://bank34/sprigs.gd"

# Secondary silhouettes for the previously common shale and grass batches.
# Keep their transforms, culling and material. UV2 labels the pieces of a
# colony so the shader can vary its composition without adding draw calls.
const ROCKS:={
	1:"flint",2:"ivory",3:"terracotta",9:"salt",10:"sandstone",11:"silver",
	12:"ore",13:"chalk",16:"amethyst",19:"ash",21:"shell",22:"copper",
	23:"glass",25:"blue_ice",26:"basalt",27:"iron",28:"caliche",30:"slag",35:"marble"}
const TURF:={
	0:"orchard",4:"woodruff",6:"fen",14:"garden",15:"ink",24:"rushes",
	31:"ripening",33:"jade",34:"moor"}
const SLATE:={
	"flint":"b59e8f","terracotta":"d17c55","sandstone":"dc8c57","silver":"a6c3d5",
	"ore":"b78753","chalk":"c5c0bb","amethyst":"9583b8","copper":"68a193",
	"glass":"84b8cb","blue_ice":"699ec3","iron":"857262","marble":"d9cfad",
	"caliche":"b89b79","salt":"cfccc0","shell":"c3b59c","ivory":"968174",
	"ash":"7a6863","basalt":"71616d","slag":"8e5954"}
const HERBS:={
	"orchard":["608445","aaad5b","e5ad4c"],
	"woodruff":["538848","8db464","dce4b1"],
	"fen":["4b755c","869872","be88b3"],
	"garden":["698346","b2af53","d67567"],
	"ink":["677184","5d919e","96c8d7"],
	"rushes":["59985c","9ba946","ead1cf"],
	"ripening":["858042","c4b458","f0bf65"],
	"jade":["377f54","77ab5f","aad887"],
	"moor":["776742","948753","b783a7"]}
static func local_name(id:int,source:String)->String:
	if source=="fern" and id==8:return "bracken"
	if source=="shard":return ROCKS.get(id,source)
	if source=="green":return TURF.get(id,source)
	return source

func _layer(n:int,form:=0):
	# Form 0 sways. Form 1 sits on the ground. Form 2 is buried in
	# patches, so pale ribs are not equally exposed in every cluster.
	_s.set_uv2(Vector2(8+n,form))

func create(label:String,q:int)->ArrayMesh:
	_s=SurfaceTool.new()
	_s.begin(Mesh.PRIMITIVE_TRIANGLES)
	_layer(0)
	if label=="bracken":
		for i in q+2:_bracken(i,q+1)
	elif HERBS.has(label):
		_turf(label,q)
	elif label in ["ash","ivory"]:
		_ossuary(q,label=="ash")
	elif label in ["basalt","slag"]:
		_lava(q,label=="basalt")
	elif label in ["shell","salt"]:
		_strand(q,label=="shell")
	else:
		_talus(q,label)
	_s.index()
	return _s.commit()

# Wild Forest. The four faces of the old stem form a pleated midrib.
# Lobes share its actual edge vertices, even when the wind lifts the tip.
func _bracken(i:int,pairs:int):
	_layer(i%4)
	var d:=_d(STEP*i+.29)
	var wing:=d.cross(UP)
	var p:=BED+d*.018
	var t:=.5+.5*cos(i*3.73)
	var knee:=p+d*.18+UP*(.198+.089*t)
	var ridge:=knee+UP*.059
	var tip:=p+d*(.416-.061*t)+UP*(.137+.102*t)
	var tone:=Color("306444").lerp(Color("80a84e"),t)
	for side:float in [-1.,1.]:
		var w:=wing*side
		var edge:=knee+w*.076+UP*.016*side
		var hue:=tone.darkened(.08-.08*side)
		_tri(p,edge,ridge,hue.darkened(.14))
		_tri(ridge,edge,tip,hue.lightened(.13))
		_tri(p,edge,p+d*.145+w*.228+UP*(.165+.032*side),hue)
		_tri(edge,tip,p+d*.321+w*.186+UP*(.149+.069*t),hue.lightened(.07))
		if pairs>=3:_tri(p,edge,p+d*.061+w*.185+UP*.092,hue.darkened(.21))
		if pairs>=4:_tri(edge,tip,p+d*.375+w*.122+UP*(.114+.044*t),hue)

# Buried rib tips and a fractured cortex. Each arc is a continuous
# three-sided tube, wider at the root, capped at the exposed end.
func _rib(p:Vector3,axis:Vector3,h:float,r:float,bone:Color):
	var t:=axis.cross(UP)
	var knee:=p+axis*h*.16+UP*h*.65
	var end:=p+axis*h*.76+UP*h
	var lower:=[p-axis*r,p+axis*r*.67+t*r,p+axis*r*.67-t*r]
	var v:=(axis-UP*.63).normalized()*r*.83
	var mid:=[knee-v,knee+v*.71+t*r*.76,knee+v*.71-t*r*.76]
	v=(axis*.51-UP)*r*.49
	var top:=[end-v,end+v*.67+t*r*.62,end+v*.67-t*r*.62]
	for j in 3:
		var k:=(j+1)%3
		var tone:=bone.darkened([.07,.24,.16][j])
		_tri(lower[j],lower[k],mid[k],tone.darkened(.16),12)
		_tri(lower[j],mid[k],mid[j],tone,12)
		_tri(mid[j],mid[k],top[j],tone,12)
		_tri(mid[k],top[k],top[j],tone.lightened(.08),12)
	_tri(top[0],top[2],top[1],bone.darkened(.4),12)

func _ossuary(q:int,ash:bool):
	var d:=_d(.31 if ash else 2.12)
	var w:=d.cross(UP)
	var tone:=Color("bcaf9b") if ash else Color("d5b787")
	_layer(0,2)
	_rib(BED-d*.18-w*.085,d,.29 if ash else .386,.051,tone)
	_layer(1)
	if ash:
		_scale(BED+w*.16,.19,.12,.083,.95,Color("706568"))
	else:
		# The old slab took eight faces. Spend them on four folded
		# silver-green leaves under the ribs, even at medium quality.
		for j in 4:
			_layer(1+j%3)
			var ray:=_d(.46+STEP*j)
			var edge:=ray.cross(UP)
			var root:=BED+ray*.042
			var tip:=root+ray*(.37+.035*sin(4.7*j))+UP*(.101+.038*cos(j*2.3))
			var ridge:=root.lerp(tip,.52)+UP*.092
			var hue:=Color("567953").lerp(Color("9bac6f"),.21*j)
			_tri(root,ridge+edge*.118,tip,hue)
			_tri(root,ridge-edge*.091-UP*.046,tip,hue.darkened(.22))
	if q>1:
		_layer(2,2)
		_rib(BED-d*.145+w*.052,d,.216 if ash else .26,.041,tone.darkened(.11))
	if q==3:
		_layer(3,2)
		_rib(BED-d*.117+w*.186,d,.165,.036,tone.darkened(.2))
		_layer(1)
		_scale(BED-d*.29-w*.09,.13,.095,.119,2.1,Color("534746"))
	# Narrow black stems and pale lichen cling to the fractured root.
	_layer(2)
	for j in 2*q:
		var a:=_d(1.7+j*STEP)
		var p:=BED+a*.076+d*.089
		var h:=.179+.081*cos(j*1.51)
		var edge:=w*.022 if ash else a.cross(UP)*.062
		_tri(p-edge,p+edge,p+a*(.217 if ash else .271)+UP*h,Color("688879") if ash else Color("9fbc76"))

# A worn shard with one fractured lip and seven differently lit faces.
func _scale(p:Vector3,length_m:float,r:float,h:float,angle:float,tone:Color,slot:=1):
	var a:=_d(angle)
	var t:=a.cross(UP)
	var corner:=[p-a*length_m-t*r*.53,p+t*r,p+a*length_m+t*r*.22,p-t*r*.96]
	var ridge:=p-a*length_m*.34+UP*h
	var edge:=p+a*length_m*.64+UP*h*.67
	var lip:=ridge-t*r*.39-UP*h*.31
	for j in 4:
		_tri(corner[j],corner[(j+1)%4],[ridge,edge,edge,lip][j],tone.darkened(.17+.10*sin(j*2.)),slot)
	_tri(corner[1],ridge,edge,tone,slot)
	_tri(corner[3],edge,lip,tone.darkened(.18),slot)
	_tri(corner[0],ridge,lip,tone.darkened(.13),slot)
	_tri(edge,lip,ridge,tone.lightened(.12),slot)

# Columnar fracture with a sloping cap and a chipped, sunlit seam.
func _spirelet(p:Vector3,h:float,r:float,lean:Vector3,tone:Color,slot:int):
	var peak:=p+UP*h+lean
	var cap:=peak+UP*r*.13
	for j in 5:
		var a:=_d(TAU*j*.2)
		var b:=_d(TAU*(j+1)*.2)
		var low:=p+a*r
		var high:=peak+a*r*.72+UP*a.x*r*.37
		var other:=peak+b*r*.72+UP*b.x*r*.37
		var c:=tone.darkened(.11+.12*a.z)
		_tri(low,p+b*r,other,c.darkened(.22),slot)
		_tri(low,high,other,c,slot)
		_tri(high,other,cap,tone.lightened(.11+.05*a.z),slot)

func _lava(q:int,coast:bool):
	var col:=Color("77677a") if coast else Color("93504b")
	_spirelet(BED,.286 if coast else .24,.143,Vector3(-.036,0.,.041),col,1)
	_layer(1)
	_scale(BED+Vector3(.19,0.,.13),.183,.108,.11,1.09,col.darkened(.16))
	if q>1:
		_layer(2)
		_spirelet(BED+Vector3(-.208,0.,.071),.169,.109,Vector3(-.043,0.,.021),col.darkened(.08),1)
	if q==3:
		_layer(3)
		_scale(BED+Vector3(-.117,0.,-.21),.156,.126,.092,3.14,col)
		_layer(1)
		for i in 4:
			var a:=_d(.33+STEP*i)
			var root:=BED+a*.148
			var end:=root+a*(.154 if coast else .081)+UP*(.23+.089*sin(i*2.1))
			var t:=a.cross(UP)
			if coast:
				_blade(root,end-UP*.031-a*.096,end+UP*.048+a*.042,t*.018,t*.062,Color("9c7b46"))
			else:
				_tri(root-t*.045,root+t*.046,end,Color("754239"),12)
				_tri(root,root+a*.047,end,Color("b95b32"),12)
				_tri(end-t*.019,end+t*.021,end+UP*.064,Color("c78e4c"),12)

func _strand(q:int,shell:bool):
	var tone:=Color("dbba93") if shell else Color("b4cdce")
	var n:=q+1
	for i in n:
		_layer(i,1)
		var a:=_d(STEP*i+.44)
		var center:=BED+a*(.11+.032*i)
		var fan:=center+UP*((.089 if shell else .13)+.043*sin(i*4.13))
		for j in 6:
			var b:=_d(STEP*i+.34*j-.53)
			var c:=_d(STEP*i+.34*(j+1)-.53)
			var edge:=center+b*(.202 if shell else .128)+UP*.054
			var outer:=center+c*(.202 if shell else .128)+UP*.054
			var vane:=tone.darkened(.09+.09*(j%2))
			_tri(fan,edge,outer,vane,12)
			_tri(edge,outer,center,vane.darkened(.27),1)
	if q==3:
		_layer(2)
		_scale(BED,.203,.123,.123,2.1,tone,1)

func _talus(q:int,label:String):
	var tone:=Color(SLATE[label])
	var family:=float(ROCKS.find_key(label))
	var seam:=family*.713
	var quartz:=label in ["amethyst","glass","silver","blue_ice","chalk"]
	if quartz:
		_spirelet(BED,.252+.094*sin(seam),.114,_d(seam)*.091,tone,6 if label in ["blue_ice","glass"] else 1)
	else:
		_scale(BED,.244,.132,.135+.052*sin(seam),seam,tone,13 if label=="sandstone" else 1)
		_scale(BED+_d(seam+2.17)*.202,.152,.13,.121,seam+.17,tone.darkened(.18))
	for j in [1,3,5][q-1]:
		# The first outlying chip becomes a four-leaf rooted colony. Keep
		# the tall mineral and every subsequent chip, with eight faces per
		# replacement and unchanged material and draw count on every tier.
		if j==0 and label in ["ore","chalk"]:
			_rock_garden(seam,label=="chalk")
			continue
		_layer(1+j%3)
		var a:=_d(seam+STEP*j)
		var p:=BED+a*(.203+.078*cos(j*3.75))
		var h:=.092+.047*sin(j*1.38+seam)
		var c:=tone.darkened(.18+.11*cos(j*4.))
		var fleck:bool=j==0 or j==3
		if fleck and label in ["ore","copper","iron"]:c=tone.lightened(.12)
		_scale(p,.128+.047*sin(j+seam),.106,h,seam+.39*j,c,6 if fleck and label in ["ore","copper","iron"] else 1)

func _rock_garden(seam:float,chalk:bool):
	# In Arha the low leaves radiate from a common root beneath the chalk.
	# In Eldorado dry blades fan away from the exposed face of the ore.
	var base:=BED+_d(seam+1.53)*(.066 if chalk else .101)
	for j in 4:
		_layer(1+j%3)
		var d:=_d(seam+(.38+STEP*j if chalk else -.12+.72*j))
		var t:=.5+.5*cos(seam+4.33*j)
		var wing:=d.cross(UP)*(.151+.032*t if chalk else .069)
		var reach:=(.381 if chalk else .348)-.044*t
		var end:=base+d*reach+UP*(.142+.066*t if chalk else .294-.124*t)
		var middle:=base.lerp(end,.57)+UP*(.072 if chalk else .134)
		var tint:=Color("416748").lerp(Color("adc989"),t) if chalk else Color("97713f").lerp(Color("dbb761"),t)
		_tri(base,middle-wing,end,tint)
		_tri(base,middle+wing-UP*.063,end,tint.darkened(.21))

# Broad, folding outer leaves. Seed heads rise over a sloping low centre.
# The three stem groups do not rise together, breaking up repeated rows.
func _turf(label:String,q:int):
	var dyes:Array=HERBS[label]
	var low:=Color(dyes[0])
	var light:=Color(dyes[1])
	var ear:=Color(dyes[2])
	var moist:=label in ["fen","rushes","jade"]
	var tall:=moist or label=="ripening"
	var phase:=float(TURF.find_key(label))*1.914
	for i in [6,11,15][q-1]:
		_layer(i%4)
		var u:=.5+.5*sin(i*2.17+phase)
		var a:=_d(i*STEP+phase+.19*u)
		var w:=a.cross(UP)
		var home:=BED+a*(.038+.096*u)
		var reach:=.348-.14*u if tall else .349-.063*u
		var h:=(.34+.143*sin(i*2.1+phase)) if tall else (.228+.115*sin(i*1.49+phase))
		var bend:=home+UP*h*.88+a*reach*.46
		var tip:=home+UP*h*(1.21-.65*u)+a*reach
		var width:=.029+.021*u if moist else .043+.026*u
		_blade(home,bend,tip,w*.023,(w+a*.17)*width,light.lerp(low,u))
	_layer(2)
	for j in (2 if q==3 else 1):
		var a:=_d(phase+j*STEP)
		var t:=a.cross(UP)
		var p:=BED+a*.112
		var head:=p+a*.105+UP*(.419 if tall else .277)
		var tip:=head+a*.082+UP*.068
		_tri(p-t*.011,p+t*.011,head,low)
		for signum:float in [-1.,1.]:
			var side:=t*signum
			var node:=head.lerp(tip,.54)+side*.043
			var husk:=node+side*.018-UP*(.079 if tall else .036)
			_tri(head,node,husk,ear.darkened(.12),12)
			_tri(node,tip,husk,ear,12)
