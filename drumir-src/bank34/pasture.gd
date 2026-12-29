extends RefCounted

# Density tiers select nested prefixes of a single deterministic set. The
# same ground hit serves all profiles, including a switch in a loaded cell.
const Sprig=preload("res://bank34/sprigs.gd")
const Roads=preload("res://bank34/roads.gd")
const Workshop=preload("res://wander28/log_site.gd")
const Pier=preload("res://wander28/pier_hamlet.gd")
const FORMS:=[
	["green","bloom","fern"],["dry","green","shard"],["shard","dry","green"],
	["shard","green","bloom"],["green","fern","bloom"],["fern","green","bloom"],
	["green","fern","dry"],["dry","shard","shard"],["fern","green","bloom"],
	["green","fern","shard"],["shard","dry","shard"],["shard","dry","shard"]]
const RATES:=[.87,.54,.41,.46,.92,.87,.78,.32,.94,.66,.31,.35]
var meshes:={}
var maker:=Sprig.new()

func detail(batch:MultiMeshInstance3D,q:int):
	batch.visible=q>0
	batch.material_override.set_shader_parameter("craft24",q)
	batch.material_override.set_shader_parameter("ultra_foliage",q>0)
	if not batch.visible:return
	var kind:=String(batch.name).trim_prefix("Road34_")
	var key:=kind+str(q)
	if not meshes.has(key):meshes[key]=maker.make(kind,q)
	batch.multimesh.mesh=meshes[key]
	batch.multimesh.visible_instance_count=ceili(batch.multimesh.instance_count*[0.,.34,.73,1.][q])
	batch.visibility_range_end=[0.,37.,48.,57.][q]
	batch.extra_cull_margin=.43

func sow(s,parent:Node3D,seed_id:int,special:Array,blocks:Array,bridges:Array)->void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_id*3853+3419
	var groups:={}
	var forms:Array=FORMS[s._zone]
	var dry:bool=s._area in [7,10,19,25,26,30] or s._zone==11
	var lush:bool=not dry and s._zone in [0,4,5,6,8,9]
	var tile=s._relief_tile
	var origin:Vector2=s._world
	var edge:Vector4=s.road_edges
	var bits:int=s.road_bits
	var town:bool=s._hub
	var cuts:=[]
	for b in bridges:cuts.append(b.affine_inverse())
	# An independent offset in each 80 cm square keeps distant coverage
	# continuous. Pick in a dispersed order so a lower tier covers all sides.
	for i in 3600:
		var n:=(i*1571+seed_id)%3600
		var p:=Vector2(n%60+rng.randf_range(.04,.96),floori(n/60.)+rng.randf_range(.04,.96))*.8-Vector2(24,24)
		var d:=Roads.distance(p,bits,edge,town)
		if d<1.34:continue
		var world:Vector2=origin+p
		var sweep:=sin(.53*world.x+.27*world.y)+cos(.36*world.y-.12*world.x)+.5*sin(world.x*.88-world.y*.66)
		var shoulder:=1.-smoothstep(1.72,3.92,d)
		if rng.randf()>lerpf(RATES[s._zone]*(.78+.21*sweep),.97 if lush else .61,shoulder):continue
		if s._coast and (not s.is_land.call(world) or not s.is_land.call(world+Vector2(.23,.23))):continue
		if Workshop.clip_grass(world) or Pier.clear_at(world):continue
		if s._area==10:
			var rel:Vector2=world-s.relief.geo.anchors[10]
			if absf(rel.y-s.relief.channel(rel.x))<1.73:continue
		if lush and (not town or p.length()>17.) and absf(p.y-s._river(p.x))<(3.85 if s._zone==9 else 1.88):continue
		var clear:=true
		for point:Vector2 in special:
			if point.distance_squared_to(p)<1.21:
				clear=false
				break
		if not clear:continue
		for rock:Vector3 in blocks:
			var r:=rock.z+.23
			if p.distance_squared_to(Vector2(rock.x,rock.y))<r*r:
				clear=false
				break
		if not clear:continue
		for inv:Transform3D in cuts:
			var local:=inv*Vector3(p.x,0.,p.y)
			if absf(local.x)<1.37 and absf(local.z)<3.77:
				clear=false
				break
		if not clear:continue
		var up:Vector3=tile.normal((roundi(p.y*.5)+13)*27+roundi(p.x*.5)+13)
		if up.y<.81:continue
		var roll:=rng.randf()
		var kind:String=forms[0 if roll<.68 else 1 if roll<.92 else 2]
		if dry and kind in ["green","bloom","fern"]:kind="dry"
		if not groups.has(kind):groups[kind]=[]
		var scale:=minf((d-.92)/.46,rng.randf_range(.79,1.52))
		var height:=scale*rng.randf_range(.78,1.31)*lerpf(1.,.63,shoulder)
		var basis:=Basis(Quaternion(Vector3.UP,up))*Basis(Vector3.UP,rng.randf_range(-PI,PI))
		var y:float=tile.sample(world)
		groups[kind].append(Transform3D(basis.scaled_local(Vector3(scale,height,scale)),Vector3(p.x,y,p.y)))
	for kind in groups:
		var points:Array=groups[kind]
		var batch:=MultiMeshInstance3D.new()
		batch.name="Road34_"+kind
		batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		batch.material_override=s._style(false)
		var buffer:=MultiMesh.new()
		buffer.transform_format=MultiMesh.TRANSFORM_3D
		buffer.instance_count=points.size()
		for n in points.size():buffer.set_instance_transform(n,points[n])
		batch.multimesh=buffer
		detail(batch,s.quality)
		parent.add_child(batch)
