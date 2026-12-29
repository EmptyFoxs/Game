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
			for i in q+1:_spray(i,Color("9eac83"),.44,.16)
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
			for i in q+1:_rush(i)
		8: # fallen branches on a bilberry mound
			_log(false)
			for i in q:_berry(i,false)
		9: # salt crust and jointed fleshy shoots
			for i in q:_joint(i)
			for i in mini(q,2):_crust(i,Color("ded5b9"))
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
			for i in q:_reed(i,"kelp")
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
			for i in q+1:_disk(i,"mint")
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
