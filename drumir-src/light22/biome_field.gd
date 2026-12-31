extends Node3D

const Shapes=preload("res://light22/biome_forms.gd")
const Plant=preload("res://light22/biome_leaf.gdshader")
const Mineral=preload("res://light22/biome_stone.gdshader")
const Roads=preload("res://bank34/roads.gd")
const Relief=preload("res://wild/terrain/relief.gd")
const Atelier=preload("res://wild/places/atelier.gd")
const NetYards=preload("res://wander28/pier_hamlet.gd")
const Workshop=preload("res://wander28/log_site.gd")
const TILE:=6.
const BLADE:=0
const TUFT:=1
const LEAF:=2
const BLOOM:=3
const STONE:=4
const CHIPS:=5
# Shaded blades, sunlit tips, flower colours, mineral colour,
# vegetation density, exposed rock and moss. Indexed by the terrain biome.
const FLORA:=[
	[Color("698637"),Color("d2b663"),Color("ffdf7c"),Color("f59256"),Color("ad9b78"),.91,.073,.37],
	[Color("93803a"),Color("ddac58"),Color("ffc769"),Color("eb7955"),Color("ac8172"),.63,.135,.16],
	[Color("6e6e44"),Color("b9af76"),Color("efdabb"),Color("d78667"),Color("908985"),.42,.145,.14],
	[Color("598061"),Color("b1ae8b"),Color("a7bcff"),Color("fbe6cd"),Color("a19b91"),.55,.115,.33],
	[Color("416f36"),Color("a5be50"),Color("fff2bc"),Color("d09afe"),Color("9b9282"),1.,.061,.89],
	[Color("397741"),Color("9bbb56"),Color("ef8cce"),Color("f8e2e5"),Color("8c8e79"),1.,.064,.78],
	[Color("3b6958"),Color("84ae83"),Color("b18bf5"),Color("99dced"),Color("706782"),.76,.099,.52],
	[Color("ad8541"),Color("e9c789"),Color("ffe0a4"),Color("f48747"),Color("c69369"),.39,.126,.055],
	[Color("326951"),Color("9eb860"),Color("e69dbf"),Color("ffce89"),Color("878476"),1.,.076,.83],
	[Color("45816c"),Color("a6c671"),Color("fff8e1"),Color("edb6f1"),Color("aaa597"),.89,.081,.64],
	[Color("9b642a"),Color("f5c16a"),Color("ffcd67"),Color("ff7952"),Color("cd8057"),.65,.158,.03],
	[Color("697e87"),Color("aac4cd"),Color("edf3fe"),Color("a6c7ff"),Color("b9c2cf"),.26,.125,.04]]
var g
var w
var open_world:=false
var cursor:=Vector2(INF,INF)
var tiles:={}
var meshes:Array[MultiMesh]=[]
var flora:=ShaderMaterial.new()
var greens:=ShaderMaterial.new()
var climate_index:=-1
var stone:=ShaderMaterial.new()
var rng:=RandomNumberGenerator.new()
var planter:Mesh
var changed:={}
var gardens:=[]
var chunks_seen:={}
var medium:=false
var low_budget:=false
var tick:=0.

func start(game):
	g=game
	w=g.wild
	open_world=w.active
	medium=game.detail_quality()==1
	low_budget=medium or OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")
	flora.shader=Plant
	greens.shader=Plant
	greens.set_shader_parameter("leaves",true)
	stone.shader=Mineral
	stone.set_shader_parameter("cliff",preload("res://abbey/stone/mossy_rock_diff.webp"))
	stone.set_shader_parameter("relief",preload("res://abbey/stone/mossy_rock_nor_gl.webp"))
	stone.set_shader_parameter("lichen",preload("res://abbey/wild/aerial_grass_rock_diff.webp"))
	var models:=[Shapes.new().turf(false),Shapes.new().turf(true),Shapes.new().leaves(),Shapes.new().flowers(),Shapes.new().stones(true),Shapes.new().stones(false)]
	for i in models.size():
		var inst:=MultiMeshInstance3D.new()
		inst.name=["Grass","Stubble","Herbs","Flowers","Boulders","Scree"][i]
		inst.material_override=greens if i<BLOOM else (flora if i==BLOOM else stone)
		inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if i==STONE or (i in [LEAF,BLOOM] and not low_budget) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		inst.extra_cull_margin=.36
		add_child(inst)
		var batch:=MultiMesh.new()
		batch.transform_format=MultiMesh.TRANSFORM_3D
		batch.use_custom_data=true
		batch.mesh=models[i]
		inst.multimesh=batch
		meshes.append(batch)
	update_focus()

func release():
	hide()
	for obj in changed:
		if is_instance_valid(obj):obj.mesh=changed[obj]
	changed.clear()
	queue_free()

func _process(delta:float):
	if not is_instance_valid(g) or not is_instance_valid(g.hero):return
	if open_world!=w.active or not get_parent_node_3d().visible:
		release()
		return
	tick+=delta
	if tick<.033:return
	tick=0.
	update_focus()

func update_focus():
	var focus:Vector2=g.xz(g.hero.position)
	flora.set_shader_parameter("walker",focus)
	greens.set_shader_parameter("walker",focus)
	var zone:int=w.biome(w.region(focus)) if open_world else 0
	if climate_index!=zone:
		climate_index=zone
		for i in 2:
			var tone:Color=FLORA[zone][i]
			greens.set_shader_parameter("base_tone" if i==0 else "tip_tone",Vector3(tone.r,tone.g,tone.b))
	stone.set_shader_parameter("walker",focus)
	var dirty:=false
	if open_world and (w.last_cell!=get_meta("last_cell",Vector2i(-999,-999)) or chunks_seen.size()!=w.chunks.size()):
		set_meta("last_cell",w.last_cell)
		if not medium:_gardens()
		else:chunks_seen=w.chunks.duplicate()
		dirty=true
	if not dirty and cursor.distance_squared_to(focus)<4.:return
	cursor=focus
	_refresh()

# A raised herb garden is a single object in the original scenery.
# Swap only the shared mesh on that instance, never edit the source asset.
func _box()->Mesh:
	var plot:=Atelier.new()
	plot.box(0,.105,0,2.88,.26,2.89,plot.BEAM,plot.WOOD)
	for s in [-1.,1.]:
		plot.box(1.49*s,.18,0,.18,.39,3.04,plot.OAK,plot.WOOD)
		plot.box(0,.18,1.43*s,3.,.39,.18,plot.OAK,plot.WOOD)
		for t in [-1.,1.]:
			plot.box(1.49*s,.205,t*1.43,.23,.46,.23,plot.BEAM,plot.WOOD)
			plot.band(1.49*s,t*1.43,.432,.057,.024,plot.BRONZE,plot.METAL,6)
	for i in 4:
		plot.box((i-1.5)*.713,.245,0,.584,.08,2.66,Color("563628"),plot.STONE)
	return plot.finish()

func _gardens():
	gardens.clear()
	chunks_seen.clear()
	for obj in changed.keys():
		if not is_instance_valid(obj):changed.erase(obj)
	for k in w.chunks:
		var part:Node3D=w.chunks[k].root
		chunks_seen[k]=true
		if not part.has_meta("district"):continue
		var id:int=part.get_meta("district")
		var original=w.places._bank.get(str(w.places._style(id))+"/croft")
		if not original:continue
		for obj in part.get_children():
			if not obj is MeshInstance3D or (obj.mesh!=original and not changed.has(obj)):continue
			if not planter:planter=_box()
			changed[obj]=original
			obj.mesh=planter
			var frame:Transform3D=part.transform*obj.transform
			rng.seed=8917+id
			for i in 4:
				for j in 4:
					var base:=frame*Vector3((i-1.5)*.713,.276,(j-1.5)*.646)
					_place(gardens,LEAF,base,Color("7ca241"),.868)
					_place(gardens,BLOOM,base,Color("ffaf4b") if i%2 else Color("ed6387"),1.28)

# Store the expensive placement tests for a small sliding window of tiles.
# Each has its own independent random stream, so the plants survive a return
# from another scene and never affect encounters or random loot.
func _refresh():
	for k:Vector2i in tiles.keys():
		if (Vector2(k)*TILE+Vector2.ONE*(TILE*.5)).distance_squared_to(cursor)>26.*26.:tiles.erase(k)
	var center:=Vector2i((cursor/TILE).floor())
	var batches:=[[],[],[],[],[],[]]
	var start:=center-Vector2i(4,4)
	for j in 9:
		for i in 9:
			var key:=start+Vector2i(i,j)
			var origin:=Vector2(key)*TILE+Vector2.ONE*(TILE*.5)
			if origin.distance_squared_to(cursor)>(196. if medium else 529.):continue
			if not tiles.has(key):tiles[key]=_sow(key,origin)
			for item in tiles[key]:_collect(batches,item)
	for item in gardens:_collect(batches,item)
	for i in 6:
		var batch:=meshes[i]
		var count:int=batches[i].size()
		if batch.instance_count<count:batch.instance_count=count+12
		for j in count:
			var item:Array=batches[i][j]
			batch.set_instance_transform(j,item[1])
			batch.set_instance_custom_data(j,item[2])
		batch.visible_instance_count=count

func _collect(batches:Array,item:Array):
	var at:Vector3=item[1].origin
	var distance:=cursor.distance_squared_to(Vector2(at.x,at.z))
	if distance>(96. if medium else 342.25):return
	var kind:int=item[0]
	if medium and kind in [CHIPS,STONE,LEAF]:return
	if kind==BLADE and distance>10.6*10.6:kind=TUFT
	batches[kind].append(item)

func _place(out:Array,kind:int,at:Vector3,tint:Color,size:float):
	var stretch:=Vector3(rng.randf_range(.86,1.17),rng.randf_range(.78,1.18),1.)*size
	var pose:=Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled_local(stretch),at)
	out.append([kind,pose,tint])

func _sow(k:Vector2i,origin:Vector2)->Array:
	var out:=[]
	var id:int=w.region(origin) if open_world else 0
	var biome:int=w.biome(id) if open_world else 0
	var profile:Array=FLORA[biome]
	var home:Vector2=w.center(id) if open_world else Vector2.ZERO
	var blocks:=[]
	var bridges:=[]
	if open_world:
		blocks=w.blockers(origin,6.4)
		for obj in w.objs.values():
			if obj.pos.distance_squared_to(origin)<42.:blocks.append(Vector3(obj.pos.x,obj.pos.y,.75))
		# The bridge and its abutments use the terrain's native orientation.
		for chunk in w.chunks.values():
			var parent:Node3D=chunk.root
			var bridge:=parent.get_node_or_null("Bridge") as MultiMeshInstance3D
			if not bridge:continue
			for i in bridge.multimesh.instance_count:
				bridges.append((parent.transform*bridge.multimesh.get_instance_transform(i)).affine_inverse())
	else:
		if absf(origin.x)>14. or origin.y>24. or origin.y< -27.:return out
		for p:Vector2 in g.abbey.BRAZIERS:blocks.append(Vector3(p.x,p.y,.39))
	rng.seed=295881+k.x*753059+k.y*523703
	for i in (13 if medium else 24):
		var p:=origin+Vector2(rng.randf_range(-3.,3.),rng.randf_range(-3.,3.))
		var roll:=rng.randf()
		var stonebed:bool=roll<profile[6]
		var clearance:=.47 if stonebed else .235
		if not _clear(p,home,id,biome,clearance,blocks,bridges):continue
		var tone:=sin(.64*p.x+.813*p.y)*.28+sin(-1.47*p.x+.31*p.y)*.15+.49
		var pocket:=sin(p.x*.782+.42*sin(p.y*1.14))*cos(p.y*.653+p.x*.21)
		var crowd:=smoothstep(-.67,.69,pocket+.13*sin(.64*p.x+p.y))
		var amount:float=profile[5]*(.39+crowd*.82)
		var hill:float=w.scenery.slope(p).length() if open_world else .0
		if hill>1.15:continue
		var base:Vector3=g.floor_pos(p,-.017)
		var scale:=rng.randf_range(.75,1.17)
		if stonebed:
			var stone_col:Color=profile[4].darkened(rng.randf_range(.01,.251))
			stone_col.a=profile[7]
			var size:=scale*(1.22 if biome in [1,10] else .97)
			if rng.randf()<.57 and hill<.62:
				_place(out,STONE,base-Vector3.UP*.028,stone_col,size)
				# Consume the same random draws even if the bank has no room.
				if id==10:
					var bank:=_bank10(p,home,origin,size,blocks,bridges)
					if not bank.is_finite():out.pop_back()
					elif bank!=p:out.back()[1].origin=g.floor_pos(bank,-.045)
			else:_place(out,CHIPS,base,stone_col,size)
			continue
		if rng.randf()>amount or hill>.69:continue
		var green:Color=profile[0].lerp(profile[1],clampf(tone+rng.randf_range(-.12,.21),.0,1.))
		var length:=scale*(.76+.51*crowd)
		if not open_world:
			green=green.lerp(Color("c69044"),.27)
			length*=.86
		var has_blossom:=rng.randf()<(.221 if biome not in [2,10] else .124)
		if has_blossom:
			var accent:Color=profile[2] if tone>.53 else profile[3]
			_place(out,BLOOM,base,accent,scale)
		elif rng.randf()<.164:
			var leaf_col:=green.lerp(Color("467e65"),.53) if biome==10 else green.lightened(.07)
			_place(out,LEAF,base,leaf_col,length)
		var total:=rng.randi_range(2,4) if low_budget else rng.randi_range(3,6)
		var bend:=Vector2.from_angle(rng.randf()*TAU)
		for j in total:
			var q:=p+bend*rng.randf_range(-.61,.61)+bend.orthogonal()*rng.randf_range(-.38,.38)
			if not _clear(q,home,id,biome,.11,blocks,bridges):continue
			var kind:=TUFT if low_budget or j>2 else BLADE
			_place(out,kind,g.floor_pos(q),green.darkened(rng.randf_range(.0,.19)),length*rng.randf_range(.64,1.17))
	return out

# The painted road bends independently from the dry riverbed. Keep
# the two walking lines and the unmarked haul route clear of boulders.
func _bank10(p:Vector2,home:Vector2,origin:Vector2,size:float,blocks:Array,bridges:Array)->Vector2:
	if absf(p.y-home.y)>8.:return p
	var k:Vector2i=w.cell(p)
	var bits:int=w.scenery.roads.cells.get(k,0)
	var edges:Vector4=w.scenery.roads.edges(k)
	var hub:=Vector2(k)*48.==home
	var gap:=1.52+.84*size
	var wash:=home.y+Relief.channel(p.x-home.x)
	for offset:float in [0.,1.67,-1.67,2.92,-2.92]:
		var q:=p+Vector2(0.,offset)
		if absf(q.y-origin.y)>3. or absf(q.y-home.y)<gap or absf(q.y-wash)<gap:continue
		if Roads.distance(q-Vector2(k)*48.,bits,edges,hub)<gap:continue
		if offset==0.:return p
		if not _clear(q,home,10,10,.69*size,blocks,bridges):continue
		if w.scenery.slope(q).length()<.62:return q
	return Vector2.INF

func _clear(p:Vector2,home:Vector2,id:int,biome:int,r:float,blocks:Array,bridges:Array)->bool:
	if open_world:
		# This near-camera layer is generated separately from the scenery chunks.
		if (id==0 and Workshop.clip_grass(p)) or NetYards.clear_at(p):return false
		var rel:=p-home
		if rel.length_squared()<24.*24.:
			if rel.length()<6.5+r or minf(absf(rel.x),absf(rel.y))<2.22+r:return false
		if id==10:
			if absf(rel.y-Relief.channel(rel.x))<1.57+r:return false
		elif biome not in [1,2,3,7,10,11] and rel.length_squared()>19.*19.:
			var river:=9.2+sin(p.x*.074)*8.6+sin(p.x*.271)*1.2+sin(p.x*.015)*17.
			var channel:=absf(fposmod(p.y-river+42.,84.)-42.)
			if channel<2.34+sin(.185*p.x)*.58+r+(2.05 if biome==9 else .0):return false
		if not w.inside(p) or not w.data.land(p):return false
		for bridge:Transform3D in bridges:
			var local:=bridge*Vector3(p.x,0,p.y)
			if absf(local.x)<1.29+r and absf(local.z)<3.76+r:return false
	else:
		if absf(p.y)<6.36+r:return false
		if p.y>19.88-r or p.y< -23.73+r or absf(p.x)>(8.95 if p.y>0. else 10.91)-r:return false
		var trail:=absf(p.x+sin((p.y-6.)*.46)*1.14)
		if p.y>0.:
			trail=minf(trail,Vector2(maxf(p.x,0.),p.y-12.-sin((p.x+9.)*.34)*1.04).length()*.88)
		elif p.y< -15.:trail=minf(trail,Vector2(p.x-1.2,(p.y+19.)*.81).length()*.51)
		if trail<1.31+r:return false
	for ob:Vector3 in blocks:
		if p.distance_squared_to(Vector2(ob.x,ob.y))<(ob.z+r)*(ob.z+r):return false
	return true
