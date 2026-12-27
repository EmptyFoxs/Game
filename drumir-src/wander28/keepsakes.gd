extends "res://sculpt24/atelier.gd"

## One skinned surface per visitor. Dimensions use the folk rig's millimetres.
## All three types of strap and the line on the map share the same blue dye.
const BLUE:=Color("39b9c9")
const TWINE:=Color("d8ad71")
const NAMES:=[&"LeftHandSpoon",&"FerryLine",&"OldChart",&"TravellersFlask",&"LinenAndBrooch"]
static var patterns:={}
static var finish28:StandardMaterial3D

func dress(actor,id:int):
	var worn:MeshInstance3D=actor._attire24
	if not patterns.has(id):
		skin=worn.skin
		match id:
			0:_spoon()
			1:_line()
			2:_chart()
			3:_flask()
			4:_linen()
		patterns[id]=final_mesh()
	if not finish28:
		finish28=StandardMaterial3D.new()
		finish28.vertex_color_use_as_albedo=true
		finish28.cull_mode=BaseMaterial3D.CULL_DISABLED
		finish28.roughness=.74
	var gear:=MeshInstance3D.new()
	gear.name=NAMES[id]
	gear.skin=worn.skin
	gear.skeleton=worn.skeleton
	gear.transform=worn.transform
	gear.mesh=patterns[id]
	gear.material_override=finish28
	gear.visibility_range_end=32.
	worn.get_parent().add_child(gear)

func _spoon():
	_use("handL")
	var grip:=Vector3(22,-232,164)
	var stem:=Vector3(-.26,-.37,.89).normalized()
	var bowl:=grip+stem*223.
	tube(grip-stem*90.,grip,bowl,11.,17.,TWINE,SUEDE)
	strap(grip+stem*64.,grip+stem*96.,16.,BLUE,WEAVE)
	oval(bowl,Vector3(53,21,76),TWINE,SUEDE)
	oval(bowl-Y*12.,Vector3(44,14,66),Color("8a5329"),SUEDE)
	_use("head")
	lathe(Vector3.ZERO,[Vector4(175,153,177,-6),Vector4(195,160,181,-9),
		Vector4(214,157,175,-9)],BLUE,WEAVE,18)
	oval(Vector3(-140,177,-35),Vector3(38,32,31),BLUE,WEAVE)
	for s:float in S:
		tube(Vector3(-146,186,-35),Vector3(-205,115,-64),Vector3(-151,21,-88+s*42),24.,8.,BLUE,WEAVE)

func _line():
	_use("handR")
	var grip:=Vector3(-22,-232,155)
	# Doubled line, held at its top bight. The blue whipping marks the loose end.
	for j in 3:
		var centre:=grip+Vector3(-32,-51+j*21,-159)
		for s:float in S:
			var end:=centre-Z*172.-Y*93.
			var arc:=centre+X*(139+j*10)*s-Y*49.
			tube(centre+Z*172.,arc+Z*156.,arc,12.,12.,TWINE,SUEDE)
			tube(arc,arc-Z*174.,end,12.,12.,TWINE,SUEDE)
	tube(grip-X*89.-Y*44.,grip-X*245.-Z*222.-Y*74.,grip-X*81.-Z*400.-Y*103.,11.,11.,TWINE,SUEDE)
	strap(grip-X*81.-Z*400.-Y*103.,grip-X*53.-Z*429.-Y*108.,13.,BLUE,WEAVE)
	strap(grip-X*177.-Z*159.-Y*44.,grip-X*177.-Z*159.-Y*112.,29.,BLUE,WEAVE)
	_use("head")
	lathe(Vector3.ZERO,[Vector4(163,169,189,-9),Vector4(210,174,184,-12),
		Vector4(236,170,182,-10),Vector4(308,133,143,-27),
		Vector4(335,75,92,-33),Vector4(346,2,2,-44)],Color("284c62"),WEAVE,18)
	lathe(Vector3.ZERO,[Vector4(182,173,191,-9),Vector4(195,175,190,-9)],TWINE,WEAVE,18)
	for s:float in S:
		tube(Vector3(117*s,155,66),Vector3(128*s,54,102),Vector3(54*s,3,155),17.,8.,Color("b1a594"),HAIR)

# Fold the chart and its ink together. The guide shows a dashed crossing
# drawn across the river on the old chart rather than a passable bridge.
func _paper(x:float,y:float,ink:=0.)->Vector3:
	var z:=absf(fposmod(x,176.)-88.)*.21+ink
	return Vector3(x-250.,-302.+.46*y-.89*z,162.+.89*y+.46*z)

func _chart():
	_use("handL")
	for i in 4:
		var x:=i*88.
		var base:=pos.size()
		var tint:=Color("f6ddab") if i%2==0 else Color("dcc396")
		for uv in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
			var p:=_paper(x+uv.x*88.,(uv.y-.5)*272.)
			_v(p,Vector3(.2 if i%2==0 else -.2,-.89,.46),tint,WEAVE,uv)
		for k in [0,1,2,2,3,0]:index.append(base+k)
	var bank:=[Vector2(145,134),Vector2(187,89),Vector2(171,43),
		Vector2(183,-14),Vector2(152,-65),Vector2(163,-132)]
	for i in bank.size()-1:
		var a:Vector2=bank[i]
		var b:Vector2=bank[i+1]
		strap(_paper(a.x,a.y,9.),_paper(b.x,b.y,9.),12.,Color("207994"),WEAVE)
	for x in [45,79,113,147,181,215,249,283]:
		var y:float=22.-x*.14
		strap(_paper(x,y,10.),_paper(x+19.,y-4.,10.),6.,Color("ab3028"),WEAVE)
	oval(_paper(52,12,10.),Vector3.ONE*15.,INK,WEAVE)
	oval(_paper(305,-26,10.),Vector3.ONE*15.,INK,WEAVE)
	_use("head")
	for s:float in S:
		tube(Vector3(103*s,154,-84),Vector3(150*s,14,-99),Vector3(92*s,-178,-145),37.,18.,Color("a85729"),HAIR,9)
		oval(Vector3(99*s,-136,-135),Vector3(26,21,26),BRASS,METAL24)

func _flask():
	_use("body")
	var pack:=Vector3(0,421,-292)
	strap(pack-X*383.,pack+X*383.,123.,Color("ac4734"),WEAVE)
	for s:float in S:
		var cap:=pack+X*365.*s
		oval(cap,Vector3(42,123,123),Color("752d25"),WEAVE)
		oval(cap+X*21.*s,Vector3(34,90,90),TWINE,WEAVE)
		strap(cap-X*87.*s,cap-X*141.*s,137.,BELT,SUEDE)
		tube(cap-X*115.*s,Vector3(209*s,619,-61),Vector3(139*s,467,146),24.,19.,BELT,SUEDE)
	_use("handR")
	var grip:=Vector3(-22,-232,146)
	var flask:=grip-Vector3(71,61,163)
	oval(flask,Vector3(101,63,119),Color("955134"),SUEDE)
	oval(flask-Y*31.,Vector3(82,41,95),Color("d4984f"),SUEDE)
	strap(flask+Z*91.,grip,35.,BELT,SUEDE)
	strap(grip,grip+Z*56.,29.,BRASS,METAL24)
	_use("head")
	for s:float in S:
		var silver:=Color("e2d4bd")
		tube(Vector3(4*s,72,131),Vector3(58*s,82,152),Vector3(70*s,28,133),11.,7.,silver,HAIR)
		for j in 3:
			tube(Vector3((28+j*17)*s,28,138-6*j),Vector3(27*s,4,176),Vector3(17*s,-102+16*j,137),15.,3.,silver.darkened(.07*j),HAIR)

func _linen():
	_use("head")
	var scarf:=Color("983e38")
	# Keep the broad folded edge above the eyebrows, including on the
	# original low-detail head. Only the side panels reach the cheeks.
	lathe(Vector3.ZERO,[Vector4(185,142,163,-15),Vector4(217,155,177,-20),
		Vector4(261,136,155,-29),Vector4(312,88,96,-45),Vector4(331,5,4,-43)],scarf,WEAVE,24)
	lathe(Vector3.ZERO,[Vector4(187,146,168,-15),Vector4(201,154,176,-19)],TWINE,WEAVE,24)
	for s:float in S:
		var low:=Vector3(134*s,-79,-91)
		tube(Vector3(126*s,202,-14),Vector3(149*s,66,-50),low,42.,33.,scarf,WEAVE,11)
		tube(Vector3(109*s,196,48),Vector3(125*s,123,53),Vector3(107*s,66,50),15.,4.,Color("b8a494"),HAIR,9)
		oval(low,Vector3(29,24,26),BRASS,METAL24)
	_use("handL")
	var grip:=Vector3(22,-232,164)
	for j in 5:
		var p:=grip+X*(j-2.)*32.
		tube(p+Y*43.,p-Z*15.-Y*86.,p+Z*32.-Y*197.,23.,31.,BLUE if j==1 else Color("f1d3a3"),WEAVE,6,.35)
