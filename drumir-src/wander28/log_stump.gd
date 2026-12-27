extends "res://wild/places/atelier.gd"
# Two trees felled after the fire in Copper Hollow. Keep their old roots,
# ground shadows and contact discs. All cuts share one mesh and material.
const PAINT:=7
const CHAR:=Color("443335")
const N:=16

static func fell(s,home:Vector2):
	if not s._instances.has("Birch"):return
	var birches:Array=s._instances["Birch"]
	var roots:=[]
	for i in range(birches.size()-1,-1,-1):
		var p:Vector3=birches[i].origin
		var offset:Vector2=s._world+Vector2(p.x,p.z)-home
		# Only the two trunks flanking the south approach. Do not retry the
		# scatter or affect trees along the opposite side of the road.
		if offset.distance_squared_to(Vector2(-3.30,4.75))>.04 and offset.distance_squared_to(Vector2(1.73,10.69))>.04:continue
		roots.append(birches.pop_at(i))
	if roots.is_empty():return
	if birches.is_empty():s._instances.erase("Birch")
	if not s._meshes.has("ScorchedBirch"):s._meshes["ScorchedBirch"]=new().stump()
	s._instances["ScorchedBirch"]=roots

func _edge(i:int,layer:int)->Vector3:
	var a:=TAU*(i%N)/N
	var flare:=.448+.042*cos(5.*a)
	var bark:=.325+.014*sin(3.*a)+.009*cos(7.*a)
	var cut:=.494+.028*sin(a)+.012*cos(2.*a)
	match layer:
		0:return polar(0.,-.16,0.,flare,a)
		1:return polar(0.,.102+.046*cos(5.*a),0.,.34+(flare-.408)*.92,a)
		2:return polar(0.,cut-.069+.028*cos(5.*a),0.,bark+.006,a)
		3:return polar(0.,cut+.012*sin(7.*a),0.,bark,a)
		4:return polar(0.,cut,0.,bark-.029,a)
	# Offset the heartwood and compress growth rings along the scar.
	var f:float=[.81,.72,.55,.47,.28,.2][layer-5]
	return polar(.042*(1.-f),lerpf(.491,cut,f),-.024*(1.-f),(bark-.029)*f,a)

func stump()->ArrayMesh:
	var paper:=Color("e4d6b8")
	var sap:=Color("f9d893")
	var shades:=[BEAM,paper,CHAR,Color("7a492d"),sap,OAK,sap,BRONZE,sap,OAK]
	for i in N:
		var a:=_edge(i,0)
		var b:=_edge(i+1,0)
		for j in shades.size():
			var c:=_edge(i,j+1)
			var d:=_edge(i+1,j+1)
			var tint:Color=shades[j]
			if j==1:
				# Short, broken lenticels in the birch bark.
				tint=paper.lerp(CHAR,.06+.18*(i%3))
				var t:=.32+.16*(i%4)
				var low:=a.lerp(c,t)
				var high:=b.lerp(d,t-.09)
				var shift:=(low+high)*Vector3(.012,0.,.012)
				var tip:=low.lerp(high,.86 if i%3 else .52)
				face([low+shift,tip+shift,low+shift+Vector3.UP*.036],CHAR,PAINT)
			if j>=4 and i==6:tint=tint.lerp(BEAM,.54)
			face([a,b,d,c],tint,PAINT)
			a=c
			b=d
		face([a,b,Vector3(.042,.491,-.024)],BRASS,PAINT)
	# Rigid paint channel in wild/terrain/scatter.gdshader.
	for i in _uv.size():_uv[i].y=1.
	return finish()
