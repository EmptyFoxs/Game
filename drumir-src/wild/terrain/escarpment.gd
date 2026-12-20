extends "res://wild/places/atelier.gd"

# Eroded sandstone buttresses, tied to the local tangent of the high rim.
# The longer edges project into the wash but leave a continuous central
# walking lane. Meshes are shared across cells and never add physics bodies.
const SANDSTONE=13
const LOOPS=[-2.97,-1.4,-1.17,-.55,-.46,-.03,.11,.624,.83,1.48,1.59,1.71]
const RECESS=[1.,1.,.931,.777,.764,.831,.739,.669,.825,.779,.832,.748]
const STRATA=["863a27","b04b2d","eb8d4f","aa4527","673429","cc622a","ec9858","9f4728","773a25","c85b2c","ef8646","ffd289"]

static func place(s,seed_id:int):
	var offset:Vector2=s._world-s.relief.geo.anchors[10]
	if absf(offset.y)>24. or s._hub:return
	var rand:=RandomNumberGenerator.new()
	rand.seed=803+seed_id*157
	for j in 8:
		var x:float=(j-3.5)*5.66+rand.randf_range(-.55,.65)
		var u:=x+offset.x
		var r:=rand.randf_range(1.68,2.19)
		var p:=Vector2(x,s.relief.channel(u)-offset.y-3.161-r)
		if not s._open(p,r):continue
		var bank:float=s.elevation(s._world+p)
		if bank<1.98:continue
		var slope:float=(s.relief.channel(u+1.)-s.relief.channel(u-1.))*.5
		var along:=Vector2(1.,slope).normalized()
		var variant:=j%3
		var key:="Sandstone"+str(variant)
		if not s._meshes.has(key):
			s._meshes[key]=preload("res://wild/terrain/escarpment.gd").new()._scarp(variant)
		s._register(p,r,along*r*.51)
		s._piece(key,p,-along.angle(),r*.49,rand.randf_range(.869,1.22))

func _scarp(variant:int)->ArrayMesh:
	rng.seed=7751+variant*37
	# The same irregular basal polygon carries through the entire sequence.
	# Folds align across layers, then the soft bands erode more quickly.
	var outline:=PackedVector2Array()
	var relief:=PackedFloat32Array()
	var previous:=PackedVector3Array()
	for i in 14:
		var a:=TAU*i/14.
		var warp:=rng.randf_range(.86,1.16)
		outline.append(Vector2(2.07*sin(a),1.281*cos(a))*warp)
		relief.append(rng.randf_range(-.152,.146)+.09*cos(a))
	for j in LOOPS.size():
		var stripe:=Color(STRATA[j])
		var ring_row:=PackedVector3Array()
		for i in 14:
			var at:Vector2=outline[i]*(RECESS[j]+rng.randf_range(-.036,.04))
			var y:float=LOOPS[j]+relief[i]+.083*at.x
			ring_row.append(Vector3(at.x-.082*y,y,at.y-.173*y))
		if j>0:
			for i in 14:
				var k:=(i+1)%14
				var c:=vary(stripe,.78,1.09)
				face([previous[i],previous[k],ring_row[k],ring_row[i]],c,SANDSTONE)
				if j==LOOPS.size()-1:face([ring_row[i],ring_row[k],Vector3(0,1.814,0)],vary(stripe),SANDSTONE)
		previous=ring_row
	for j in 7:
		var p:=Vector3(-1.83+j*.62,-1.61+.32*sin(j*.71),1.08+.16*sin(j))
		jewel(p.x,p.y,p.z,rng.randf_range(.27,.54),vary(Color("e17e49")),SANDSTONE)
	return finish()
