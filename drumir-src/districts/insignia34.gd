extends "res://districts/provenance34.gd"

const Wards=preload("res://districts/wards.gd")
const U:=Vector3.UP
const E:=Vector3.RIGHT
const N:=Vector3.BACK
const COPPER:=Color("b86e44")
const INK:=Color("463344")
const LINEN:=Color("e9ca99")
var accent:Color
var wood:Color
var stone:Color
var enamel:Color
var region:int
var theme:String

func build(layer:Node3D)->ArrayMesh:
	region=layer.region
	theme=layer.theme
	rng.seed=41702+region*71
	stone=Color(layer.palette[0])
	accent=Color(layer.palette[1])
	wood=Color(layer.palette[2]).lerp(BEAM,.48)
	enamel=Color(layer.palette[3])
	if layer.room=="city":
		for key in layer.doors:
			frame=layer.doors[key]
			frame.origin+=frame.basis*Vector3(-.84 if key=="forge" else 0.,.025,Wards.SIZE[key].y*.5)
			_sill(key)
	else:
		match layer.room:
			"forge":_quench()
			"temple":_choir()
			"castle":_archives()
			"market":_market()
			"house":_loom()
			"cellar":_cellar()
		_floor(layer.room)
		_inset(region,layer.room,theme,accent,enamel,stone)
	return finish()

func _sill(key:String):
	# A dark bottom to each print with a small rim of displaced matter.
	# Shape the impressions as open shoes rather than a trail of dots.
	if key=="stable":
		for i in 6:
			var old:=start(Vector3(-.3 if i%2 else .32,.0,.32+i*.34),rng.randf_range(-.41,.43))
			for j in 7:
				var a:=polar(0,0,0,.158,-2.14+.62*j)
				var b:=polar(0,0,0,.158,-2.14+.62*(j+1))
				rod(a,b,.039,SOOT,STONE,3)
				rod(a*1.26,b*1.26,.017,LINEN,STONE,3)
			frame=old
	elif key in ["forge","market","house","inn","cellar"]:
		for j in 17:
			var x:float=S[j%2]*rng.randf_range(.37,1.31)
			var z:=rng.randf_range(.19,1.26)
			var chip:=rng.randf_range(.047,.169)
			var col:=vary(OAK)
			if key=="forge":col=IRON if j%4 else COPPER
			if key=="inn":col=Color("d29e3d") if j%3 else ROSE
			if key=="cellar":col=stone.darkened(.34)
			face([Vector3(x,0,z),Vector3(x+chip,.012,z+.045),Vector3(x+chip*.94,.043,z-chip)],col,METAL if key=="forge" else WOOD)
	for s in S:
		var pos:=Vector3(s*.91,0.,.145)
		if theme in ["ice","bones","ash","mine","crystal","clay","fort"]:
			for j in 4:
				var c:=stone if j%2 else enamel
				var q:Vector3=pos+E*s*j*.127
				ring(q.x,q.z,0.,.091,.058+rng.randf()*.178,.028,vary(c),STONE,5)
		else:
			for j in 5:
				var d:=Vector3(cos(j*2.4),0,sin(j*2.4))
				var width:=d.cross(U)*.083
				var tip:=pos+d*rng.randf_range(.16,.33)+U*rng.randf_range(.14,.39)
				var p:=pos.lerp(tip,.53)+U*.095
				var color:=PINE.lerp(Color("96a83b"),rng.randf())
				face([pos,p+width,tip],color,CLOTH)
				face([pos,tip,p-width],color.lightened(.15),CLOTH)

func _floor(room:String):
	# Finger-wide brass and ceramic strips survive on either side of the
	# player's route. The step to the exit already has three brass arrows.
	for s in S:
		var x:float=s*(1.35 if room in ["temple","castle"] else 1.74)
		for j in 12:
			var z:float=-1.61+j*.469
			var col:=stone.darkened(.47) if room in ["cellar","forge"] else wood
			var old:=start(Vector3(x,.012,z),s*.211 if j%2 else -s*.211)
			box(0,0,0,.168,.022,.421,vary(col),WOOD if room in ["market","house"] else STONE)
			if (j+region)%3==0:box(.012,.014,0,.103,.011,.297,accent if j%2 else COPPER,METAL)
			frame=old

func _quench():
	# Steam trough on the right, a blank curling into a horseshoe on the
	# opposite rim. Loose scales have the same black and orange as the sill.
	for j in 3:
		var old:=start(Vector3(4.19,.85,.36+j*.54),.28*j)
		var r:=.193-j*.021
		for k in 9:
			rod(polar(0,0,0,r,k*.54-2.43),polar(0,0,0,r,(k+1)*.54-2.43),.036,IRON.lerp(COPPER,j*.42),METAL,6)
		frame=old
	for j in 37:
		var p:=polar(0,.029,-2.55,rng.randf_range(.61,1.28),rng.randf()*TAU)
		var q:=p+Vector3(.04,.018,.085)
		rod(p,q,rng.randf_range(.013,.035),SOOT if j%4 else COPPER,METAL,4,.002)
	# Clouded rings in the cooling bath.
	for j in 3:
		ring(4.76,1.42,.719,.119+j*.104,.721,.14+j*.104,Color("83bfb8"),WATER,12)

func _choir():
	# Graduated pipe ranks alongside the altar. Mouths open towards the aisle.
	for s in S:
		var old:=start(Vector3(5.58*s,0,-4.23),-.62*s)
		for j in 7:
			var top:=2.08+.39*cos(.48*j+region*.26)+.137*j
			var a:=1.28*(j-3.)/3.
			var p:=polar(0,.56,0,.542,a)
			var q:=Vector3(p.x,top,p.z)
			rod(p,q,.092,BRASS if j%2 else COPPER,METAL,8)
			band(q.x,q.z,top,.109,.043,enamel,METAL,8)
			band(q.x,q.z,top+.044,.077,.008,SOOT,STONE,8)
			band(p.x,p.z,.936,.103,.114,wood,WOOD,8)
		frame=old
	for s in S:
		for j in 4:
			var x:float=s*(.82+.135*j)
			rod(Vector3(x,.057,-2.21),Vector3(x,.057,-1.92),.033,accent,CLOTH)

func _archives():
	# A brass orrery with a sloping equator over the two rear pedestals.
	for s in S:
		var centre:=Vector3(3.22*s,2.12,-3.67)
		rod(centre-U*1.94,centre,.05,wood,WOOD,7)
		jewel(centre.x,centre.y,centre.z,.188,enamel,GLASS)
		for j in 3:
			var axis:=Basis(E,.5+.48*j)*Basis(N,.32*s)*Basis(U,region*.14)
			var a:=centre+axis.z*(.356+.073*j)
			for i in 16:
				var b:=centre+axis*polar(0,0,0,.356+.073*j,TAU*(i+1)/16.)
				rod(a,b,.022,BRASS if j%2 else COPPER,METAL)
				if i==(j*5+region)%16:jewel(b.x,b.y,b.z,.074,accent,GLASS)
				a=b

func _market():
	# Bales wrapped in a two-colour braid at the right of the entrance.
	# Long bent weaving needles pick out the merchant's local colour.
	for j in 4:
		var old:=start(Vector3(-5.18+.487*j,0.,5.18),.15*j)
		for s in S:
			var start_p:=Vector3(-.14*s,.957,-.42)
			var tip:=Vector3(.12*s,2.03+.083*j,.3)
			rod(start_p,tip,.028,wood,WOOD,6)
			jewel(tip.x,tip.y,tip.z,.075,enamel,METAL)
		frame=old
	# Coming from the street, footprints give way to peel and straw.
	for j in 20:
		var p:=polar(-5.26,.03,2.,rng.randf_range(1.21,1.96),.65+rng.randf()*1.8)
		rod(p,p+Vector3(rng.randf_range(-.19,.136),.015,.143),.017,vary(LINEN),CLOTH,3)

func _loom():
	# Tabletop loom with an open shed and an unfinished shuttle run.
	var old:=start(Vector3(4.35,.875,1.89),.0)
	for s in S:
		box(s*.708,.53,0.,.086,1.27,.138,wood,WOOD)
		box(s*.708,.04,0.,.15,.126,.86,wood,WOOD)
		rod(Vector3(-.799,.669+s*.407,0),Vector3(.799,.669+s*.407,0),.072,OAK,WOOD,8)
	for i in 17:
		var x:=.067*(i-8)
		rod(Vector3(x,.286,0),Vector3(x,1.085,0),.01,LINEN,CLOTH,4)
		var h:=.348+.072*cos(i*.657+region)
		box(x,.272+h*.5,.026,.066,h,.025,accent if i%6 else LINEN,CLOTH)
		box(x,.116+h,.044,.066,.053,.011,enamel,CLOTH)
		rod(Vector3(x,.257,0),Vector3(x,.067,.14),.016,accent,CLOTH)
	rod(Vector3(-.58,.762,.082),Vector3(.578,.856,.06),.038,BRASS,METAL,6,.016)
	frame=old

func _cellar():
	# The receiving chute narrows to a pulley over the tall stock piles.
	var v:=Vector3(-5.89,2.748,-1.74)
	for s in S:
		var p:Vector3=v+Vector3(.629*s,0.,0.)
		rod(p,p-U*2.72,.092,wood,WOOD,5)
		rod(p,p+U*.34+E*.48*s,.084,OAK)
		rod(p,p+N*.63-U*.65,.058,wood)
	rod(v-E*1.041,v+E*1.041,.135,wood,WOOD,7)
	rod(v-N*.118,v+N*.118,.394,BRONZE,METAL,12)
	rod(v+N*.119,v+N*.189,.157,IRON,METAL,8)
	for j in 8:
		var p:=v+Vector3(sin(j*PI*.25),0.,0.)*.331+U*.331*cos(j*PI*.25)
		rod(v+N*.115,p+N*.115,.021,BRASS,METAL)
	for j in 2:
		var p:=v+E*(.358-.715*j)
		rod(p,p-U*(1.+j*.64),.031,LINEN,CLOTH,6)
		jewel(p.x,p.y-1.-j*.64,p.z,.107,BRONZE)
