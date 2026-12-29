extends "res://districts/crests.gd"

# A civic door is seen almost edge-on from the field camera if it copies
# the old cellar's yaw. Face the approach, keeping its activation point,
# original three blocker discs and lamp. Interactions remain in Gates.
const Ward=preload("res://districts/wards.gd")
const HIGH:=2
var dressed:=false

func carve(area:int,q:int)->ArrayMesh:
	province=area
	var local:Array=Ward.LIST[area]
	_local(local[1],local[3],"door")
	var style:Array=Design.STYLES[area]
	school=style[0]
	aura=Color(style[3])
	dressed=q>=HIGH
	frame=Transform3D(Basis(Vector3.UP,.46).scaled(Vector3.ONE*.925),Vector3.ZERO)
	# Local proportions, not a colour swap. The crest above the arch is
	# the same local guild mark as on the plinth inside its own quarter.
	var timber:=school in ["pier","camp","grove","lodge","caravan","stave"]
	var high:=school in ["spire","bone","chapel","gaol","infernal","prism"]
	var spring:float=(1.86 if high else 1.57)+.022*(province%5)
	var rise:float=(1.13 if high else .68)+.018*(province%4)
	var width:=.736+.024*(province%3)
	var crown:=spring+rise+.26
	_doors(width,spring,rise)
	_voussoirs(width,spring,rise,timber)
	for s in S:
		_watch(s,spring,crown,timber)
	_roofline(crown)
	var size:=.373 if area in [11,13,23,29,33,34] else .449
	_crest(Vector3(0,crown+.154,.0),size)
	# Use the existing point light. Even the ember on a kiln and eyes
	# on a skull are reflective glass here, with no extra emissive pass.
	for i in _uv.size():
		if _uv[i].x==LIGHT:_uv[i]=Vector2(GLASS,0)
	return finish()

func _doors(w:float,h:float,r:float):
	var planks:=6 if dressed else 4
	var timber:=BEAM.lerp(roof,.43)
	box(0,h*.5-.03,-.2,2.*w+.08,h+.11,.24,DARK)
	for i in planks*2:
		var x:=w*((i+.5)/planks-1.)
		var top:=h+r*sqrt(maxf(0,1.-x*x/(w*w)))
		var depth:=.036+.089*absf(x/w)
		box(x,top*.5,-.071+depth,w/planks-.011,top,.11,vary(timber),WOOD)
	for s in S:
		for y in [.31,h-.26]:
			box(s*w*.52,y,.157,w*.86,.11,.083,BRONZE,METAL)
			if dressed:
				for j in 3:jewel(s*(.16+j*.222),y,.212,.032,BRASS)
		jewel(.153*s,.96,.13,.071,BRASS)
		if dressed:
			for j in 8:
				var a:=PI*.25*j
				var b:=PI*.25*(j+1)
				var p:=Vector3(.153*s,.867,.16)
				rod(p+Vector3(sin(a),cos(a),0)*.103,p+Vector3(sin(b),cos(b),0)*.103,.022,BRASS,METAL)
	box(0,.05,.223,w*2.,.092,.336,wall.darkened(.25))
	# Recessed fanlight and a set of curved ribs above the lintel.
	var pivot:=Vector3(0,h,.152)
	for j in 10:
		var a:=PI*j/10.
		var b:=PI*(j+1)/10.
		var p:=Vector3(cos(a)*w,sin(a)*r,0)
		var q:=Vector3(cos(b)*w,sin(b)*r,0)
		face([pivot,pivot+p,pivot+q],aura.lerp(roof,.32 if j%2 else .61),GLASS)
		if j%2:rod(pivot,pivot+p,.033,BRONZE,METAL,5)
	box(0,h,.171,w*2.+.15,.083,.09,BRASS,METAL)

func _voussoirs(w:float,h:float,r:float,timber:bool):
	var pieces:=15 if dressed else 9
	var body:=BEAM if timber else wall
	var slot:=WOOD if timber else STONE
	for j in pieces:
		var centre:=j==pieces/2
		var from:=PI*j/pieces+.004
		var to:=PI*(j+1)/pieces-.004
		var depth:=.414 if centre else .346
		var rim:=.339 if centre else .255
		var p:=Vector3(w*cos(from),h+r*sin(from),depth)
		var q:=Vector3(w*cos(to),h+r*sin(to),depth)
		var a:=Vector3((w+rim)*cos(from),h+(r+rim)*sin(from),depth)
		var b:=Vector3((w+rim)*cos(to),h+(r+rim)*sin(to),depth)
		var back:=Vector3.FORWARD*(depth+.343)
		var col:=vary(BRASS if centre else body)
		face([p,a,b,q],col,METAL if centre else slot)
		face([a,a+back,b+back,b],col.lightened(.06),slot)
		face([q,q+back,p+back,p],col.darkened(.36),slot)
		face([b+back,a+back,p+back,q+back],col.darkened(.19),slot)
		if dressed:rod(p,q,.028,BRASS,METAL,5)
	jewel(0,h+r+.127,.451,.116,aura,GLASS)

func _watch(side:float,h:float,crown:float,timber:bool):
	var x:=side*.982
	var top:=crown-.43 if timber else crown-.087
	if school in ["forum","bone","infernal"]:top+=side*.344
	var base:=BEAM if timber else wall
	var mat:=WOOD if timber else STONE
	var n:=8 if dressed else 6
	ring(x,0,-.102,.33,top,.26,vary(base),mat,n)
	for y in [.035,h-.08,top-.043]:band(x,0,y,.334,.115,BRONZE if timber else roof,METAL if timber else TILE,n)
	if dressed:
		for j in 4:
			var y:=.269+j*.29
			ring(x,0,y,.328,y+.267,.317,vary(base),mat,n)
		box(x,.901,.327,.278,.914,.067,cloth,CLOTH)
		trim(x,.96,.381,.173,.558,BRASS)
		rod(Vector3(x,1.51,.18),Vector3(x,1.51,.48),.059,BRONZE,METAL)
		band(x,.43,1.187,.092,.28,aura,GLASS,6)
		for y in [1.153,1.424]:band(x,.43,y,.11,.064,IRON,METAL,6)
	var y:=top+.078
	match school:
		"spire","chapel","bone","infernal","prism":
			var tint:=IVORY if school=="bone" else aura
			rod(Vector3(x,y,0),Vector3(x*1.33,y+.79,0),.244,tint,STONE if school=="bone" else GLASS,n,.012)
			rod(Vector3(x*.927,y,0),Vector3(x*.811,y+.49,.058),.123,roof,TILE,n,.012)
		"gaol","foundry","terrace":
			band(x,0,y,.348,.152,IRON,METAL,n)
			for j in 4:
				var p:=polar(x,y+.247,0,.256,j*PI*.5)
				box(p.x,p.y,p.z,.157,.241,.157,wall)
		"grove","garden","pagoda":
			for j in 3:
				ring(x,0,y+.143*j,.426-j*.077,y+.288+j*.162,.074,roof.lerp(cloth,.19*j),TILE,8)
			jewel(x,y+.594,0,.097,aura,GLASS)
		"pier","caravan","camp","lodge","stave":
			rod(Vector3(x,y,0),Vector3(x,y+.648,.0),.069,OAK,WOOD,6)
			flag(x,y+.58,.041,.563,.614,cloth)
		_:
			band(x,0,y,.343,.177,wall,STONE,n)
			ring(x,0,y+.18,.361,y+.547,.014,roof,TILE,n)

func _roofline(crown:float):
	# The bridge unites the towers above head height, leaving the light
	# in the fan visible. Banners and chains hang behind the stone rim.
	var span:=.997
	for s in S:
		var foot:=Vector3(span*s,crown-.637,-.144)
		var peak:=Vector3(0,crown-.036,-.144)
		rod(foot,peak,.171,wall,STONE,6)
		if dressed:rod(foot+Vector3.BACK*.414,peak+Vector3.BACK*.414,.052,BRASS,METAL,6)
	band(0.,0.,crown-.06,.4,.16,roof,TILE,8)
	band(0.,0.,crown+.097,.423,.069,BRASS,METAL,8)
