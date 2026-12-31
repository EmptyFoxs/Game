extends RefCounted
## Shared meshes for wild/terrain/scatter.gdshader. Axes are in metres.
## Higher tiers retain the original stems. No world RNG or per-frame work.
const UP:=Vector3.UP
const BED:=Vector3(0.,-.02,0.)
const STEP:=2.39996323
var _s:SurfaceTool

# Swap one existing batch, keeping wind, anchors, draw count and profile order.
const BANKS:={0:["bloom","clover"],1:["dry","feather"],4:["bloom","linden"],
	7:["shard","sand"],10:["dry","yucca"],15:["dry","caps"],
	2:["dry","juniper"],3:["bloom","poppy"],5:["fern","hazel"],
	6:["dry","sedge"],8:["bloom","bilberry"],9:["green","glasswort"],
	11:["dry","dwarf_pine"],12:["dry","strawflower"],13:["green","saxifrage"],
	14:["bloom","mallow"],16:["green","yew"],17:["fern","windpine"],
	18:["bloom","lily"],19:["dry","ashweed"],20:["shard","lichen"],
	27:["dry","burdock"],28:["dry","mint"],29:["fern","cushion"],
	21:["green","rye"],22:["green","heather"],23:["bloom","glassgrass"],
	24:["bloom","lotus"],25:["dry","reindeer"],26:["dry","kelp"],
	30:["dry","emberroot"],31:["bloom","thyme"],32:["green","sorrel"],
	33:["fern","bamboo"],34:["dry","blackthorn"],35:["bloom","iris"]}

static func motif(area:int,kind:String)->String:
	if BANKS.has(area) and BANKS[area][0]==kind:return BANKS[area][1]
	return kind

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
		"clover":
			for i in tier+2:_leaf(i,true)
			_flower(1)
		"linden":
			for i in [4,7,10][tier]:_leaf(i,false)
			for i in tier+1:_grass(i,true)
		"feather":
			for i in [3,5,7][tier]:_plume(i)
		"yucca":
			for i in [7,12,17][tier]:_spear(i)
		"caps":
			for i in tier+1:_cap(i)
			for i in tier+2:_grass(i,true)
		"sand":
			for i in [2,3,5][tier]:_flake(i,true)
			for i in [3,4,6][tier]:_spear(i,.48)
		"juniper":
			for i in [3,4,5][tier]:_juniper(i)
		"bilberry":
			for i in [3,4,5][tier]:_woodland(i,true)
		"poppy":
			for i in tier+1:_poppy(i)
			for i in tier+2:_grass(i,true)
		"hazel":
			for i in [3,5,7][tier]:_woodland(i,false)
		"sedge":
			for i in [7,11,15][tier]:_rush(i)
		"glasswort":
			for i in [3,5,7][tier]:_joint(i)
		"dwarf_pine","yew","windpine","ashweed","emberroot","blackthorn":
			for i in 2+tier:_wood(i,key)
		"strawflower","mallow","lily","heather","thyme","iris":
			for i in tier+1:_spire(i,key)
			for i in tier+2:_grass(i,key!="strawflower")
		"saxifrage":
			for i in [5,8,10][tier]:_saxifrage(i)
			_spire(0,key)
		"burdock","mint","lotus","sorrel":
			for i in [5,8,10][tier]:_disk(i,key)
			if key=="lotus":_spire(0,key)
		"lichen","cushion","reindeer":
			for i in 2+tier:_pillow(i,key)
		"rye","glassgrass","kelp","bamboo":
			for i in 3+tier:_reed(i,key)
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

func _flake(i:int,sand:=false):
	# Split top and two uneven lips over a buried four-point footprint.
	var d:=_d(STEP*i+.33)
	var w:=d.cross(UP)
	var p:=BED+d*(.048 if i==0 else (.306+.024*cos(i*5.)))
	var r:=.196 if i==0 else (.083+.032*sin(i*2.1))
	var stone:=13 if sand else 1
	if sand:r*=.84
	var cap:=p+UP*r*(.59 if sand else .95)
	var left:=p-w*r*.61
	var right:=p+w*r*.86
	var front:=p+d*r
	var back:=p-d*r
	var a:=cap-d*r*.53+w*r*.18
	var b:=cap+d*r*.59-UP*r*.34
	var c:=cap-w*r*.36-UP*r*.15
	var tint:=Color("938579").lerp(Color("cdb08a"),.47+.4*sin(i*3.4))
	if sand:tint=Color("b57443").lerp(Color("efc371"),.57+.31*cos(i*2.))
	_tri(back,right,a,tint.darkened(.29),stone)
	_tri(a,right,b,tint.darkened(.12),stone)
	_tri(b,right,front,tint.darkened(.21),stone)
	_tri(front,left,b,tint.darkened(.26),stone)
	_tri(left,c,b,tint.darkened(.11),stone)
	_tri(c,left,back,tint.darkened(.32),stone)
	_tri(back,a,c,tint.darkened(.09),stone)
	_tri(a,b,c,tint.lightened(.12),stone)

# Fold each leaflet around the midrib. Lime leaves lie in a low layer
# with a long tip, clover puts three notched blades on a raised petiole.
func _leaf(i:int,clover:bool):
	var d:=_d(STEP*i)
	var w:=d.cross(UP)
	var origin:=BED+d*(.083+.041*i if clover else .103+.025*i)
	var tip:=origin+UP*(.169+.05*cos(5.*i) if clover else .053+.013*sin(i))+d*.063
	var hue:=Color("87c668") if clover else Color("996137").lerp(Color("d8bc57"),.48+.42*sin(i*4.))
	_tri(origin-w*.012,origin+w*.012,tip,hue.darkened(.26),10 if clover else 12)
	var count:=3 if clover else 1
	for j in count:
		var axis:=_d(i*STEP+j*TAU/3.)
		var side:=axis.cross(UP)
		var outer:=tip+axis*(.071 if clover else .174)+UP*(.027 if clover else .002)
		var ridge:=tip.lerp(outer,.53)+UP*.009
		for k:float in [-1.,1.]:
			var rim:=tip+axis*(.066 if clover else .064)+side*k*(.049 if clover else .066)+UP*(.045 if clover else .012)
			var color:=hue.darkened(.064+.056*k)
			_tri(tip,rim,ridge,color,10 if clover else 12)
			_tri(outer,ridge,rim,color.lightened(.12),10 if clover else 12)

# A pale folded awn above an olive sheath. Keep the lower and upper
# seams attached to their stem when the player bends it in a gust.
func _plume(i:int):
	var axis:=_d(STEP*i+.43)
	var side:=axis.cross(UP)
	var p:=BED+axis*(.039+.017*i)
	var neck:=p+axis*.094+UP*(.318+.083*sin(i*4.))
	var crown:=neck+axis*.139+UP*.087
	var width:=side*.046
	var joint:=side*.013
	var straw:=Color("917b3b").lerp(Color("c7ac61"),.5+.43*sin(3.6*i))
	_blade(p,neck,crown,width,joint,straw)
	for signum:float in [-1.,1.]:
		var crest:=neck.lerp(crown,.55)+UP*(.034+.013*signum)+side*signum*.042
		var tail:=crown+axis*.087+side*.036*signum-UP*(.018+.017*cos(i*4.1))
		_tri(neck+joint*signum,crown,crest,Color("dca55a") if signum<0. else Color("edd19a"),12)
		_tri(crest,crown,tail,Color("fff0cb") if signum<0. else Color("fdd995"),12)
	# The lower leaf lies across the earth, separate from the upright ear.
	var flag:=p+axis*(.331-.005*i-.017*cos(i*3.7))+side*.075+UP*(.13+.051*sin(i*3.1))
	_tri(p-width,p+width,flag,Color("8c9d4c"),12)

func _spear(i:int,scale:=1.):
	var axis:=_d(STEP*i)
	var edge:=axis.cross(UP)*scale
	var t:=.5+.5*sin(i*4.7+.91)
	var p:=BED+axis*.038*scale
	var length:=.14+.25*t
	var elbow:=p+(axis*length*.51+UP*(.25-.104*t))*scale
	var point:=p+(axis*length+UP*(.52-.34*t))*scale
	var hue:=Color("538461").lerp(Color("bec477"),t)
	_blade(p,elbow,point,edge*.028,edge*.046,hue)
	if i%2==0:
		_tri(point-edge*.011,point+edge*.011,point+(point-elbow)*.29,Color("d99844"),12)

func _cap(i:int):
	var axis:=_d(STEP*i)
	var side:=axis.cross(UP)
	var p:=BED+axis*(.061+.085*i)
	var crown:=p+UP*(.193-.033*i)+axis*.032
	var r:=.129-.019*i
	var stem:=Color("a4ae85")
	_tri(p-side*.025,p+side*.025,crown,stem,12)
	_tri(p-axis*.022,p+axis*.022,crown,stem,12)
	var tint:=Color("498b8d").lerp(Color("9ed2a8"),.28*i)
	for j in 6:
		var a:=crown+_d(TAU*j/6.)*r-UP*(.041+.009*cos(j*3.))
		var b:=crown+_d(TAU*(j+1)/6.)*r-UP*(.041+.009*cos(((j+1)%6)*3.))
		_tri(crown,a,b,tint.lightened(.08*(j%3)),12)
		_tri(a,b,crown-UP*.073,Color("b7d1a9"),12)

# The Bone Keep's glaucous juniper has an open fork, two sunlit tips
# and a blue cone on the near joint. Same twelve faces per leader.
func _juniper(i:int):
	var axis:=_d(STEP*i+.17)
	var w:=axis.cross(UP)
	var base:=BED+axis*.043
	var elbow:=base+axis*.116+UP*(.153+.041*cos(i*2.8))
	var head:=elbow+axis*.122+UP*.185
	var span:=w*.046
	_blade(base,elbow,head,w*.026,span,Color("497967"))
	for signum:float in [-1.,1.]:
		var stem:=elbow+span*signum
		var outer:=elbow+axis*.203+w*signum*.153+UP*(.104+.041*signum)
		var pivot:=stem.lerp(outer,.61)+UP*.038
		var heel:=pivot-axis*.118+w*signum*.072-UP*.064
		var tint:=Color("679d89").lerp(Color("a5ceac"),.45+.34*signum)
		_tri(stem,outer,heel,tint.darkened(.18))
		_tri(stem,outer,pivot+axis*.081-w*signum*.058,tint)
		_tri(stem,head,heel,Color("a7cfae"),12)
	var a:=elbow+span
	var b:=a+axis*.064
	var c:=a+axis*.037+w*.058
	var peak:=a+axis*.025+w*.019+UP*.073
	_tri(a,b,peak,Color("424372"),12)
	_tri(b,c,peak,Color("999bcd"),12)
	_tri(c,a,peak,Color("59588f"),12)

func _berry(i:int,needle:bool):
	var axis:=_d(STEP*i+.17)
	var w:=axis.cross(UP)
	var base:=BED+axis*.043
	var elbow:=base+axis*.116+UP*(.153+.041*cos(i*2.8))
	var head:=elbow+axis*.122+UP*(.185 if needle else .062)
	_blade(base,elbow,head,w*.019,w*.036,Color("659575") if needle else Color("70a75c"))
	for signum:float in [-1.,1.]:
		var length:=.188 if needle else .104
		var outer:=elbow+axis*length+w*signum*.115+UP*(.104 if needle else .013)
		var pivot:=elbow.lerp(outer,.69)+UP*.046
		var hue:=Color("88b69a") if needle else Color("95ae47")
		_tri(elbow,outer,pivot-axis*.053,hue.darkened(.23))
		_tri(elbow,outer,pivot+axis*.041,hue)
		if needle:_tri(elbow,head+w*signum*.075,elbow+w*signum*.061,Color("718972"))
	var r:=.024 if needle else .037
	var a:=elbow+UP*.016
	_tri(a-axis*r-w*r,a+axis*r-w*r,a+UP*r*2.,Color("494a8e"),12)
	_tri(a+axis*r-w*r,a+w*r,a+UP*r*2.,Color("8688bf"),12)
	_tri(a+w*r,a-axis*r-w*r,a+UP*r*2.,Color("4c4278"),12)

func _poppy(i:int):
	var axis:=_d(STEP*i+.33)
	var w:=axis.cross(UP)
	var base:=BED+axis*(.052+.056*i)
	var head:=base+UP*(.347+.073*sin(4.6*i))+axis*.089
	_tri(base-w*.013,base+w*.013,head,Color("7c9f45"))
	for petal in 5:
		var direction:=_d(i+TAU*petal/5.)
		var edge:=head+direction*.079+UP*(.024+.012*cos(3.*petal))
		var arc:=direction.cross(UP)*.056
		var c:=Color("e13422").lerp(Color("ff7348"),.41+.27*cos(petal*2.+i))
		var cup:=head+direction*.044+UP*.024
		_tri(head,edge-arc,cup,c.darkened(.15),12)
		_tri(head,cup,edge+arc,c,12)
		_tri(cup,edge-arc,edge+arc,c.lightened(.07),12)
	var stamen:=head+UP*.026
	_tri(stamen-axis*.028-w*.019,stamen+axis*.028-w*.019,stamen+w*.029,Color("421715"),12)

# The two ground canopies use the same rooted joint. Hazel has one broad,
# slightly drooping leaf with a pale spine. Bilberry carries an alternating
# pair and a fruit on the fork. Each fork has a fixed wind weight.
func _woodland(i:int,berry:bool):
	var d:=_d(STEP*i+(.17 if berry else .0))
	var side:=d.cross(UP)
	var pulse:=.5+.5*sin(4.3*i+.53)
	var root:=BED+d*.043
	var joint:=root+d*(.091+.058*pulse)+UP*((.142 if berry else .193)+.094*pulse)
	var ink:=Color("376648").lerp(Color("76974b"),pulse)
	if berry:
		var bend:=root.lerp(joint,.6)+UP*.044
		_blade(root,bend,joint,side*.019,side*.036,ink)
		# The berry sits just above the middle vein of the leaf pair.
		var peak:=joint+UP*.073
		var left:=joint-side*.042+UP*.026
		var right:=joint+side*.042+UP*.026
		_tri(joint,left,peak,Color("453e73"),12)
		_tri(joint,peak,right,Color("8885c3"),12)
		_tri(left,right,peak,Color("5a5394"),12)
		for signum:float in [-1.,1.]:
			var a:=d*.72+side*signum*.69
			var end:=joint+a*(.254-.028*pulse)+UP*(.035+.034*signum)
			var rib:=joint.lerp(end,.58)+UP*.073
			var wing:=a.cross(UP)*.103
			_tri(joint,rib-wing,end,ink.darkened(.1))
			_tri(joint,end,rib+wing,ink.lightened(.18))
	else:
		_tri(root-side*.018,root+side*.018,joint,Color("764932"))
		var end:=joint+d*(.245+.018*pulse)+UP*(.026+.093*cos(3.76*i))
		var rib:=joint.lerp(end,.56)+UP*.081
		for signum:float in [-1.,1.]:
			var margin:=side*signum
			var heel:=joint+margin*.104-d*.064+UP*.046
			var wing:=rib+margin*(.147+.014*signum)-UP*(.056+.023*signum)
			var tint:=ink.lightened(.105+.085*signum)
			_tri(joint,heel,rib,tint.darkened(.2))
			_tri(heel,wing,rib,tint)
			_tri(wing,rib,end,tint.lightened(.14))
		_tri(joint,rib+d*.022,end,Color("c6cc70"),12)

func _hazel(i:int):
	var axis:=_d(STEP*i)
	var w:=axis.cross(UP)
	var p:=BED+axis*.046
	var base:=p+axis*.139+UP*(.207+.089*cos(2.23*i))
	var tip:=base+axis*.174+UP*.069
	_tri(p-w*.014,p+w*.014,base,Color("8b5b2f"),12)
	_tri(base-w*.009,base+w*.009,tip,Color("bfba59"))
	for side:float in [-1.,1.]:
		var leaf:=base+axis*.096+UP*.048+w*side*.086
		var ridge:=base.lerp(tip,.58)+UP*.023
		_tri(base,leaf,ridge,Color("709943"))
		_tri(ridge,leaf,tip,Color("abc449"))
		_tri(base,leaf,base+w*side*.066+UP*.021,Color("85a242"))

func _rush(i:int):
	var axis:=_d(STEP*i)
	var base:=BED+axis*.091
	var w:=axis.cross(UP)
	var t:=.5+.5*cos(4.7*i)
	var knee:=base+UP*(.16+.12*t)+axis*.067
	var tip:=knee+UP*(.033+.166*t)+axis*(.231-.182*t)
	_blade(base,knee,tip,w*.017,w*.028,Color("9eaa4e").lerp(Color("46805e"),t))
	if i%3==0:
		var end:=tip+UP*.088+axis*.028
		_tri(tip-w*.028,tip+w*.028,end,Color("af7d51"),12)
		_tri(tip-axis*.021,tip+axis*.021,end,Color("d8ae7f"),12)

func _joint(i:int):
	var axis:=_d(STEP*i)
	var base:=BED+axis*.107
	var w:=axis.cross(UP)
	var fork:=base+UP*(.129+.036*cos(i*2.77))+axis*.021
	var crown:=fork+axis*.046+UP*.121
	_blade(base,fork,crown,w*.019,w*.032,Color("719d60"))
	for side:float in [-1.,1.]:
		var lobe:=fork+axis*.055+w*side*.068+UP*(.072+.016*side)
		_tri(fork,lobe-axis*.021,lobe+axis*.023,Color("9da546"),12)
		_tri(lobe-axis*.021,lobe+axis*.023,lobe+UP*.054,Color("d17054"),12)
	_tri(crown-w*.026,crown+w*.026,crown+UP*.046,Color("c96657"),12)

# Mountain thickets grow low in the snow. The ridge has one-sided, wind-swept
# branches. The position of each older fork survives a detail switch.
func _wood(i:int,k:String):
	var d:=_d(STEP*i+.37)
	var t:=d.cross(UP)
	var p:=BED+d*.057
	var burnt:=k in ["ashweed","emberroot"]
	var low:=k in ["emberroot","dwarf_pine"]
	var wood:=Color("483430") if burnt else Color("7e5538")
	var h:=.145 if low else .317+.052*cos(i*3.)
	var wind:=Vector3(.17,0.,-.066) if k=="windpine" else Vector3.ZERO
	var knee:=p+d*.101+UP*h*.67
	var crown:=knee+d*(.24 if low else .09)+wind+UP*h*.49
	if k=="blackthorn":crown+=t*.149
	_blade(p,knee,crown,t*(.048 if low else .023),t*.024,wood)
	for j in 3:
		var f:float=.25+j*.24
		var stem:=knee.lerp(crown,f)
		var side:=t*(1. if j%2==0 else -1.)
		var end:=stem+side*(.138-.024*j)+wind*.69+UP*(.037 if low else .074)
		_tri(stem-d*.03,stem+d*.03,end,wood.lightened(.12))
		if burnt or k=="blackthorn":
			_tri(end-side*.053,end,end+UP*.063-d*.021,Color("473537") if burnt else Color("b69254"))
			if k=="blackthorn":_tri(stem,stem+UP*.097,stem+side*.034,Color("daba87"))
		else:
			var tone:=Color("669585") if k=="dwarf_pine" else Color("448064") if k=="windpine" else Color("658340")
			var spine:=end+UP*.048
			_tri(stem-d*.08,stem+d*.05,spine,tone.darkened(.25))
			_tri(stem+UP*.046-d*.06,stem+d*.086,spine+d*.047,tone)
			if k=="dwarf_pine":_tri(stem+UP*.062-d*.06,stem+d*.044+UP*.045,spine+UP*.014,Color("becdd3"))
	if k=="yew":
		_tri(crown-t*.035,crown+t*.035,crown+UP*.059,Color("bb4033"))

const PETAL:={"strawflower":"dea551","mallow":"d65d75","lily":"f3f1ca","heather":"ab73ac","thyme":"c485c6","iris":"7766cf","saxifrage":"f5ecd3","lotus":"eca3a6"}
const LENGTH:={"strawflower":.32,"mallow":.495,"lily":.28,"heather":.36,"thyme":.175,"iris":.409,"saxifrage":.16,"lotus":.19}
func _spire(i:int,k:String):
	var d:=_d(STEP*i+1.1)
	var t:=d.cross(UP)
	var root:=BED+d*.094
	var height:float=LENGTH[k]*(.9+.1*cos(i*2.))
	var stem:=root+UP*height*.57+d*.051
	var tip:=root+UP*height+d*(.173 if k=="lily" else .073)
	var tint:=Color(PETAL[k])
	var leaf:=Color("af914f") if k=="strawflower" else Color("658e44")
	_blade(root,stem,tip,t*.014,t*.01,leaf)
	for signum:float in [-1.,1.]:
		var side:=signum*t
		var joint:=stem+side*.01 if k=="saxifrage" else stem
		_tri(joint,stem+side*.091+d*.05,stem+side*.14+UP*height*.36,leaf.lightened(.23))
	if k in ["lily","heather","mallow"]:
		for j in 4:
			var a:=stem.lerp(tip,.23+j*.25)
			var v:=t*(1. if j%2==0 else -1.)
			var b:=a+v*.071+UP*(-.065 if k=="lily" else .034)
			_tri(a,b-d*.042,b+d*.039,tint)
			_tri(a,b-v*.033,b+v*.039,tint.darkened(.16))
	else:
		for j in 5:
			var a:=_d(j*TAU/5.)
			var w:=a.cross(UP)
			var out:=tip+a*(.106 if k=="lotus" else .07)+UP*(.135 if k=="iris" and j%2==0 else .047)
			_tri(tip,out-w*.05,out+w*.05,tint.darkened(j*.043))
		var base:=tip if k=="saxifrage" else tip-d*.045
		_tri(base,tip+d*.056,tip+UP*.074,Color("e4b052"))

# Arha. Pale spoon-shaped leaves hug the ground around the flower.
# Each fan has the same five triangles as a disk but no detached vein.
func _saxifrage(i:int):
	var d:=_d(STEP*i+.38)
	var w:=d.cross(UP)
	var t:=.5+.5*cos(i*3.62)
	var tint:=Color("40756a").lerp(Color("a6b963"),t)
	var bend:=BED+d*(.248+.053*t)+UP*(.125-.041*t)
	var end:=BED+d*(.337+.082*t)+UP*(.146-.072*t)
	var stem:=BED+d*.145+UP*.078
	var left:=bend-w*.106
	var right:=bend+w*.089-UP*.019
	var a:=end-w*.046
	var b:=end+w*.041+UP*.021
	_tri(BED,stem-w*.057,left,tint.darkened(.24))
	_tri(BED,left,a,tint.darkened(.1))
	_tri(BED,a,b,tint.lightened(.17))
	_tri(BED,b,right,tint)
	_tri(BED,right,stem+w*.056,tint.darkened(.16))

func _disk(i:int,k:String):
	var a:=_d(STEP*i)
	var w:=a.cross(UP)
	var p:=BED+UP*.013
	var scale:=.86+.1*cos(i*3.62)
	var b:=p+a*.145*scale+UP*(.25 if k=="burdock" else .163 if k=="mint" else .092)
	var half:=.115 if k in ["lotus","burdock"] else .062
	var tint:=Color("519356") if k=="mint" else Color("7eaa55") if k=="sorrel" else Color("457c5a") if k=="lotus" else Color("819849")
	var tip:=b+a*.133*scale+UP*(.064 if k=="saxifrage" else -.011)
	var notch:=.051 if k in ["lotus","sorrel","burdock"] else .011
	for j:float in [-1.,1.]:
		var edge:=b+w*half*j
		var hull:=tip+w*half*j*.48+UP*notch
		_tri(p,edge,b+UP*.021,tint.darkened(.19))
		_tri(b+UP*.021,edge,hull,tint)
	# One bright vein along each pair of folded leaves.
	_tri(b-w*.013,b+UP*.024,tip,tint.lightened(.26))

func _pillow(i:int,k:String):
	var d:=_d(STEP*i+.53)
	var w:=d.cross(UP)
	var p:=BED+d*(0. if i==0 else .239)
	var green:=Color("87a642") if k=="cushion" else Color("a0ad7d") if k=="reindeer" else Color("bdae65")
	var top:=p+UP*(.188 if k=="cushion" else .104)
	for j in 5:
		var a:=p+_d(j*TAU/5.)*.179
		var b:=p+_d((j+1)*TAU/5.)*.179
		var vein:=top.lerp(a,.42)+UP*.028
		_tri(a,b,top,green.darkened(.066*j))
		if k=="reindeer":
			_tri(vein-w*.036,vein+w*.036,vein+UP*.089+d*.038,Color("e2e3bd"))
			_tri(vein,vein+UP*.087-w*.052,vein+UP*.047,green)
		else:
			_tri(a,b,vein,green.lightened(.045*j))

func _reed(i:int,k:String):
	var d:=_d(STEP*i+.83)
	var w:=d.cross(UP)
	var reed:=k=="bamboo"
	var broad:=k=="kelp"
	var root:=BED+d*.088
	var h:=(.549 if reed else .19 if broad else .368)+.05*sin(i*4.23)
	var middle:=root+UP*h*.57+d*.072
	var end:=root+UP*h+d*(.1 if reed else .298 if broad else .185)
	var ink:=Color("8ea543") if reed else Color("91623e") if broad else Color("c1ad6e") if k=="rye" else Color("b89b5e")
	_blade(root,middle,end,w*(.071 if broad else .023),w*(.102 if broad else .021),ink)
	for j:float in [-1.,1.]:
		var a:=middle.lerp(end,.36+j*.24)
		var b:=a+w*j*(.165 if reed else .103)+UP*(.073 if not broad else -.037)
		_tri(a-d*.03,a+d*.023,b,ink.darkened(.22))
		_tri(a,a+UP*.065,b+w*.034,ink.lightened(.16))
	if reed:
		_tri(middle-d*.044,middle+d*.044,middle+UP*.036,Color("ced696"))
	elif not broad:
		for j in 4:
			var at:=middle.lerp(end,.54+j*.13)
			var spike:=at+UP*.063+w*(.059 if j%2==0 else -.059)
			_tri(at-d*.019,at+d*.022,spike,Color("e2c882") if k=="rye" else Color("e2d6b3"))
