extends RefCounted
const Forms=preload("res://wild/scenery/forms.gd")
const Geo=preload("res://wild/geo.gd")
# In Geo order. Each district leaves traces in the surrounding wilderness.
const PROPS=[
	["sheaves","hive"],["basket","stake"],["fang","ribs"],["portico","fallen"],
	["sprout","fern"],["shield","vine"],["stake","thorn"],
	["saguaro","ribs","ochre","prickly","saguaro","ochre","saguaro"],
	["fern","nest"],["salt","buoy"],["trail","hoodoo","shale","hoodoo","shale","hoodoo","shale","shale"],
	["bell","ice"],["winch","ore"],["stalagmite","fungus"],["golem","anchor"],
	["witch","willow","fir","willow","thorn","fir","witch","willow","seal"],["spire","agate"],["nest","fang"],["altar","cypress"],
	["ribs","chains"],["hourglass","copper"],["anchor","buoy"],["crane","copper"],
	["lens","crystal"],["lotus","sprout"],["ice","beacon"],["beacon","chains"],
	["chains","shield"],["cat","shield"],["snag","agate"],["horns","seal"],
	["ballista","bolts"],["vine","lotus"],["jade","cypress"],["seal","spire"],["effigy","portico"]
]
static func populate(s,seed_id:int):
	var area:int=s._area
	if area<0 or area>=PROPS.size():return
	var kinds:Array=PROPS[area]
	var desert:=area==7 or area==10
	var count:=5
	if desert:count=20 if area==7 else 15
	if area==15:count=34
	if s._hub:count=ceili(count*.56)
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_id*11261+383
	var made:=0
	var center:=Vector2(Geo.CELLS[area])*48.
	for attempt in count*15:
		if made>=count:break
		var spread:=10. if attempt<6 and not s._hub else 22.
		var p:=Vector2(rng.randf_range(-spread,spread),rng.randf_range(-spread,spread))
		var key:String=kinds[made%kinds.size()]
		var rel:Vector2=s._world+p-center
		if key=="trail" and attempt<44 and absf(s._world.y-center.y)<20.:
			# Route markers face the footpath from either side of the wash.
			p.y=s.relief.channel(rel.x)+(5.54 if made%3==0 else -5.54)
			rel=s._world+p-center
		var size:=rng.randf_range(.74,1.15)
		if key=="hoodoo":size*=2.08
		if key=="ochre":size*=1.46
		if key in ["ribs","shale"]:size*=1.23
		var tree:=key in ["witch","willow","fir"]
		var r:=size*(.46 if tree or key in ["saguaro","trail","bell","stake","bolts","spire"] else .84)
		if minf(absf(rel.x),absf(rel.y))<2.65+r:continue
		if area==10 and absf(rel.y-s.relief.channel(rel.x))<r+4.:continue
		if not desert and s._zone not in [1,2,3,10,11] and absf(p.y-s._river(p.x))<r+2.71:continue
		if not s._open(p,r):continue
		var mesh_key:="Field_"+key
		if not s._meshes.has(mesh_key):s._meshes[mesh_key]=Forms.new().make(key)
		s._register(p,r)
		var height:=size*rng.randf_range(.78,1.19)
		if key=="hoodoo":height*=.85
		var yaw:=rng.randf_range(-.45,.62) if not tree or key=="witch" else rng.randf_range(-PI,PI)
		if key=="saguaro":
			# Turn alternate arms towards the afternoon sun.
			yaw+=PI if made%2 else .0
			height*=.84 if made%3==1 else 1.09
		s._piece(mesh_key,p,yaw,size,height)
		made+=1

	if area in [7,10,15]:groundcover(s,rng,area,center)

static func groundcover(s,rng:RandomNumberGenerator,area:int,center:Vector2):
	var key:String={7:"yucca",10:"scree",15:"briar"}[area]
	var mesh_key:="Field_"+key
	if not s._meshes.has(mesh_key):s._meshes[mesh_key]=Forms.new().make(key)
	# Separate from colliders and sorted last. Quality only changes the
	# number of tufts, never the placement of a trunk, rock or encounter.
	var count:int=[27,47,62,69][s.quality]
	if area==15:count=ceili(count*.67)
	for i in count:
		var p:=Vector2(rng.randf_range(-22.,22.),rng.randf_range(-22.,22.))
		var rel:Vector2=s._world+p-center
		if not s._on_land(p) or s._hub and p.length()<16.:continue
		if minf(absf(rel.x),absf(rel.y))<3.21:continue
		if area==10 and absf(rel.y-s.relief.channel(rel.x))<4.4:continue
		if area==15 and absf(p.y-s._river(p.x))<3.1:continue
		var available:=true
		for spot:Vector2 in s._specials:
			if p.distance_squared_to(spot)<3.61:
				available=false
				break
		if not available:continue
		var scale:=rng.randf_range(.38,1.09)
		s._piece(mesh_key,p,rng.randf_range(-PI,PI),scale,scale)
