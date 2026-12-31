extends "res://bank34/sprigs.gd"

# One surface for a whole tuft, sharing the scatter material. Larger forms
# occupy the open belt beyond the path. Each lower tier keeps the leaders
# of the same plant. No billboard textures, transparent pass or colliders.
func _understory(id:int,q:int):
	match id:
		0: # late oat stems above the clover
			for i in q+1:_oat(i,false)
			_flower(1)
		1: # silver wormwood between the feather grasses
			for i in q+1:_wormwood(i)
			if q>=2:_plume(0)
		4: # wood fern over lime litter
			for i in q:_frond(i,3)
			for i in mini(q,2):_leaf(i+1,false)
		5: # moss, acorn cup and hazel shoots
			_pillow(0,"cushion")
			for i in q:_hazel(i)
			_nut(1)
		6: # the wet sedge is broken by a pair of club rushes
			for i in mini(q,2):_cattail(i,false)
			for i in q+1:_arc(i,false)
		8: # fallen branches on a bilberry mound
			_log(false)
			for i in q:_berry(i,false)
		9: # salt crust and jointed fleshy shoots
			for i in q:_glass(i)
			for i in mini(q,2):_brine(i)
		12: # dark ore debris and strawflower with dry pods
			_flake(0)
			_spire(2,"strawflower")
			for i in q:_dry_pod(i)
		14: # hollyhocks between elm seedlings
			_spire(0,"mallow")
			for i in q:_hazel(i+1)
		15: # white gills under decaying blackwood
			_log(true)
			for i in mini(q,2):_cap(i)
		16: # yew among purple slab chips
			for i in mini(q,2):_wood(i,"yew")
			for i in mini(q,2):_crust(i,Color("9c8198"))
		17: # wind-scoured ridge
			_wood(0,"windpine")
			for i in q:_thorn(i+1)
		19: # blackened timber and brittle seed husks
			_log(true)
			for i in q:_dry_pod(i)
			if q>1:_wood(1,"ashweed")
		20: # interlocking stone scales with patches of lichen
			for i in q:_crust(i,Color("a19881"))
			for i in mini(q,2):_pillow(i,"lichen")
		21: # loose wrack at the feet of dune rye
			for i in q:_arc(i,true)
			for i in mini(q,2):_reed(i+1,"rye")
		22: # heather with copper-stained chips
			for i in mini(q,2):_spire(i,"heather")
			for i in q:_crust(i,Color("76a58e"))
		24: # reeds over a low rosette
			for i in q+1:_disk(i,"lotus")
			for i in mini(q,2):_cattail(i,true)
		26: # split basalt over brown sea wrack
			for i in q:_crust(i,Color("504750"))
			for i in q:_reed(i,"kelp")
		27: # hooked seedheads above the ditch
			for i in q:_disk(i,"burdock")
			for i in q:_dry_pod(i)
		28: # flowers and lower mint leaves outside the planted beds
			for i in q+1:_mint(i)
			for i in mini(q,2):_flower(i)
		29: # stone spurs shelter a low mat of moss
			_flake(0)
			for i in q:_pillow(i+1,"cushion")
		31: # golden wild oat among the thyme
			_spire(0,"thyme")
			for i in q:_oat(i,true)
		32: # high arching fronds shading sorrel
			for i in q:_frond(i,3)
			for i in mini(q,2):_disk(i+2,"sorrel")
		33: # small bamboo clump rooted in moss
			_pillow(0,"cushion")
			for i in q:_reed(i,"bamboo")
		34: # thorn canes around sun-bleached driftwood
			_log(false)
			for i in mini(q,2):_wood(i,"blackthorn")
		35: # cypress shoots by the procession road
			for i in q:_spray(i,Color("518264"),.62,.085)
			_spire(2,"iris")
		_:
			push_error("Unknown ground cover: "+str(id))

# Each hanging ear is folded along its ridge and hangs from a separate
# joint on the arch. The straw rises above the lower mass of short grass.
func _oat(i:int,gold:bool):
	var a:=_d(i*STEP+.2)
	var t:=a.cross(UP)
	var p:=BED+a*(.04+.022*i)
	var knee:=p+a*.068+UP*(.45+.087*cos(i*4.3))
	var end:=knee+a*.24+UP*.116
	var straw:=Color("cba258") if gold else Color("a1ae62")
	_blade(p,knee,end,t*.014,t*.009,straw)
	for j in 3:
		var base:=knee.lerp(end,.32+.34*j)
		var side:=t*(.044 if j%2==0 else -.044)
		var tip:=base+a*.049+side-UP*(.108-.014*j)
		var hull:=base.lerp(tip,.44)+a*.022
		var grain:=Color("e8b44d") if gold else Color("d8c27d")
		_tri(base,hull,tip,grain,12)
		_tri(base,hull-t*.032,tip,grain.darkened(.16),12)

# A pale, forked wormwood or an upright cypress shoot.
func _spray(i:int,tint:Color,h:float,span:float):
	var a:=_d(STEP*i+1.14)
	var w:=a.cross(UP)
	var p:=BED+a*.067
	var tip:=p+UP*h*(1.-.084*i)+a*span*(.86+.45*i)
	var knee:=p.lerp(tip,.44)+a*.049
	_blade(p,knee,tip,w*.022,w*.027,tint)
	for j in 3:
		var node:=p.lerp(knee,.78) if j==0 else knee.lerp(tip,.34*j)
		var side:=w*(1. if j%2==0 else -1.)
		var ridge:=node+side*span*(1.1-.19*j)+UP*h*.19
		_tri(node-a*.04,node+UP*h*.25,ridge,tint.darkened(.23),12)
		_tri(node+UP*h*.25,ridge,ridge+UP*h*.139-a*.067,tint.lightened(.13),12)

func _cattail(i:int,gold:bool):
	var a:=_d(STEP*i+.64)
	var t:=a.cross(UP)
	var p:=BED+a*(.093+.073*i)
	var head:=p+UP*(.562-.103*i)+a*.098
	var stem:=head-UP*.07
	var tip:=head+UP*.156+a*.026
	_blade(p,p.lerp(stem,.52)-a*.021,head,t*.019,t*.007,Color("819642"))
	var dye:=Color("b47c3e") if gold else Color("784336")
	for off:Vector3 in [t*.029,a*.031]:
		_tri(stem-off,stem+off,tip+off*.72,dye.darkened(.14),12)
		_tri(stem-off,tip+off*.72,tip-off*.72,dye,12)
		_tri(tip-off*.72,tip+off*.72,tip+UP*.059,Color("cdb486"),12)

# Rigid split wood, flaked stone and nuts use the non-wind surfaces.
func _log(burnt:bool):
	var d:=_d(.307)
	var w:=d.cross(UP)
	var a:=BED-d*.51+UP*.022
	var b:=BED+d*.45+UP*.014
	var ridge:=a+UP*.148-w*.014
	var split:=b+UP*.103+w*.022
	var hue:=Color("483d3a") if burnt else Color("89603d")
	for side:float in [-1.,1.]:
		var l:=a+w*.089*side
		var r:=b+w*.067*side
		_tri(l,r,ridge,hue.darkened(.21*maxf(side,0.)),2)
		_tri(r,ridge,split,hue,2)
	_tri(a-w*.089,a+w*.089,ridge,hue.lightened(.27),2)
	_tri(b-w*.067,b+w*.067,split,hue.lightened(.12),2)
	var stub:=ridge.lerp(split,.38)
	var end:=stub+w*.176+UP*.114
	_tri(stub-d*.057,stub+d*.049,end,hue,2)
	_tri(stub-d*.057,stub-w*.046,end,hue.darkened(.22),2)
	_tri(stub+w*.006,stub+d*.051,end-d*.168+UP*.069,hue.darkened(.13),2)

func _crust(i:int,tone:Color):
	var a:=_d(STEP*i+.5)
	var t:=a.cross(UP)
	var p:=BED+a*.164
	var peak:=p+UP*(.112+.024*cos(i*3.))+a*.126
	var lip:=peak+t*.046-a*.148-UP*.026
	_tri(p-t*.163,p+t*.182,lip,tone.darkened(.21),1)
	_tri(p-t*.163,lip,peak,tone,1)
	_tri(p+t*.182,lip,peak,tone.lightened(.09),1)
	_tri(p+t*.182,p+a*.226,peak,tone.darkened(.24),1)
	_tri(p-t*.163,p+a*.226,peak,tone.darkened(.09),1)

func _nut(i:int):
	var a:=_d(STEP*i+.43)
	var center:=BED+a*.24+UP*.067
	for j in 4:
		var l:=center+_d(j*TAU*.25)*.067
		var r:=center+_d((j+1)*TAU*.25)*.067
		_tri(l,r,center-UP*.068,Color("94542b"),2)
		_tri(l,r,center+UP*.05,Color("bd9052"),2)

func _dry_pod(i:int):
	var a:=_d(i*STEP+1.1)
	var t:=a.cross(UP)
	var p:=BED+a*.124
	var head:=p+UP*(.38+.095*sin(i*4.))+a*.081
	_tri(p-t*.013,p+t*.013,head,Color("ae834b"),12)
	for j in 3:
		var d:=_d(TAU*j/3.)
		var base:=head+d*.068+UP*.066
		_tri(head,head+d*.064,base,Color("b07241"),12)
		_tri(head,base,head+UP*.11,Color("e5ba68"),12)

# Project enough of the leaf fans into the overhead camera that a flooded
# meadow, a dried salt pan and an orchard do not reduce to the same stalk.
# Each fork and joint is retained as the detail slider rises.
func _wormwood(i:int):
	var a:=_d(STEP*i+.72)
	var w:=a.cross(UP)
	var p:=BED+a*.026
	var end:=p+a*(.31+.052*sin(i*4.))+UP*(.44-.054*i)
	var bend:=p.lerp(end,.39)+UP*.099
	var tint:=Color("467352").lerp(Color("97b88a"),.22*i)
	_blade(p,bend,end,w*.027,w*.042,tint)
	for j in 3:
		var side:=w*(1. if j%2==0 else -1.)
		var from:=bend+side*.042 if j<2 else end
		var tip:=from+side*(.326-.046*j)+a*(.129 if j<2 else -.034)+UP*(.186-.037*j)
		# A rolled, silver margin above the dry ochre soil.
		var ridge:=from.lerp(tip,.54)+UP*.061
		var rim:=Color("adc49a").lerp(Color("dae2bc"),.5+.42*cos(2.5*i+j))
		_tri(from,ridge+a*.124-UP*.057,tip,tint,12)
		_tri(from,ridge-a*.107+UP*.016,tip,rim,12)

func _arc(i:int,sea:bool):
	var a:=_d(STEP*i+.46)
	var w:=a.cross(UP)
	var base:=BED+a*.049
	var rise:=.5+.5*sin(5.04*i)
	var mid:=base+a*.157+UP*(.18+.24*rise)
	var end:=base+a*(.431-.109*rise)+UP*(.096+.19*rise)
	if sea:
		mid.y*=.51
		end.y*=.42
	var tone:=Color("718b36").lerp(Color("39947b"),rise)
	if sea:tone=Color("996034").lerp(Color("a49132"),rise)
	var shoulder:=w*(.141 if sea else .057)
	_blade(base,mid,end,w*.044,shoulder,tone)
	if sea:
		# Two folded, wet ribbons splay in opposite directions from the
		# central frond, leaving the stone chips between them exposed.
		for j:float in [-1.,1.]:
			var stem:=mid+shoulder*j
			var side:=stem+w*.252*j+UP*(.096+.045*j)-a*.047
			var fold:=stem.lerp(side,.55)+UP*.067
			_tri(stem,fold-a*.13,side,tone.darkened(.23))
			_tri(stem,side,fold+a*.145,tone.lightened(.12))

func _brine(i:int):
	# Salt stars with undercut edges on the shore side of the clump.
	var a:=_d(STEP*i+2.4)
	var w:=a.cross(UP)
	var p:=BED+a*.251
	var crest:=p+UP*(.17-.05*i)+w*.063-a*.077
	var lip:=p+UP*.096+a*.098
	var left:=p-w*.238
	var right:=p+w*.167
	var back:=p-a*.27
	_tri(left,right,lip,Color("978372"),1)
	_tri(lip,crest,left,Color("c9bea0"),1)
	_tri(right,crest,lip,Color("e7d9b9"),1)
	_tri(crest,right,back,Color("a69885"),1)
	_tri(left,back,crest,Color("bcb49e"),1)

func _glass(i:int):
	var a:=_d(STEP*i+.31)
	var w:=a.cross(UP)
	var base:=BED+a*.032
	var joint:=base+UP*(.183+.04*cos(3.7*i))+a*.105
	var end:=joint+a*.146+UP*(.193-.047*i)
	_blade(base,joint,end,w*.041,w*.047,Color("5d9977"))
	for j:float in [-1.,1.]:
		var side:=joint+w*.17*j+a*.094+UP*(.046+.041*j)
		_tri(joint,side-a*.052,side+a*.038,Color("91ae54"),12)
		_tri(side-a*.052,side+a*.038,side+UP*.12+w*j*.046,Color("c66e43"),12)
	_tri(end-w*.039,end+w*.039,end+UP*.08+a*.05,Color("c35035"),12)

func _mint(i:int):
	var a:=_d(i*STEP+.76)
	var w:=a.cross(UP)
	var base:=BED+UP*.008
	var leaf:=base+a*.245+UP*(.217-.021*i)
	var tip:=leaf+a*.267-UP*(.098-.047*i)
	var tint:=Color("33846a").lerp(Color("80aa42"),.26*i)
	_tri(BED-w*.026,BED+w*.026,leaf,tint.lightened(.2))
	for sign34:float in [-1.,1.]:
		var edge:=leaf+w*.191*sign34-UP*.071+a*(.053*sign34)
		_tri(base,leaf,edge,tint.darkened(.27))
		_tri(edge,leaf,tip,tint.lightened(sign34*.115+.15))
