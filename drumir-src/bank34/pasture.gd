extends RefCounted

# Density tiers select nested prefixes of a single deterministic set. The
# same ground hit serves all profiles, including a switch in a loaded cell.
const Relief=preload("res://wild/terrain/relief.gd")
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
const Scree=preload("res://bank34/scree34.gd")
var maker:=Scree.new()
const CACHE_SIZE:=12
var recent:={}
var cover:=preload("res://bank34/cover34.gd").new()
var patches:=preload("res://bank34/patches34.gd").new()

# Index in 4 m bins. Keep radius squared as a float (not Vector3.z)
# so points exactly on a footprint keep the same strict comparison.
func _index(bins:Array,center:Vector2,r:float,r2:float):
	var a:=(center+Vector2.ONE*(24.-r-.001))*.25
	var b:=(center+Vector2.ONE*(24.+r+.001))*.25
	for y in range(maxi(floori(a.y),0),mini(floori(b.y)+1,12)):
		for x in range(maxi(floori(a.x),0),mini(floori(b.x)+1,12)):
			var slot:int=y*12+x
			if bins[slot]==null:bins[slot]=[]
			bins[slot].append(center)
			bins[slot].append(r2)

func detail(batch:MultiMeshInstance3D,q:int):
	batch.visible=q>0
	batch.material_override.set_shader_parameter("craft24",q)
	batch.material_override.set_shader_parameter("ultra_foliage",q>0)
	if not batch.visible:return
	var area:=int(batch.get_meta("area34",-1))
	var kind:=Sprig.motif(area,String(batch.name).trim_prefix("Road34_"))
	var local:=Scree.local_name(area,kind)
	var key:=local+str(q)
	if not meshes.has(key):meshes[key]=maker.make(kind,q) if kind==local else maker.create(local,q)
	batch.multimesh.mesh=meshes[key]
	batch.multimesh.visible_instance_count=ceili(batch.multimesh.instance_count*[0.,.34,.73,1.][q])
	batch.visibility_range_end=0. if batch.has_meta("cape34") else [0.,37.,48.,57.][q]
	# Godot measures distance to the centre of a whole 48 m batch.
	# The Wild Forest arch and Arkh approach frame the near corner
	# after the centre passes the usual medium-detail cutoff.
	if q==1 and (local=="bracken" or area==13) and not batch.has_meta("cape34"):
		batch.visibility_range_end=47.
	batch.extra_cull_margin=.43
	if batch.get_child_count():patches.refresh(batch,q)

func sow(s,parent:Node3D,seed_id:int,special:Array,blocks:Array,bridges:Array)->void:
	# Keep a small ring of recently streamed CPU layouts. The key uses
	# exact geometry, including quest sites and changing building footprints.
	var key:=[seed_id,s._relief_tile,s._world,s._area,s._zone,s._hub,s._coast,s.road_bits,s.road_edges,special,blocks,bridges]
	if not recent.has(seed_id) or recent[seed_id].key!=key:
		patches.reset()
		var groups:=_layout(s,seed_id,special,blocks,bridges)
		recent.erase(seed_id)
		if recent.size()>=CACHE_SIZE:recent.erase(recent.keys()[0])
		var fill:=patches.placements(s._area,s._relief_tile,s._world)
		# A coast may leave just an isolated supplemental root. The
		# supplemental batch normally hangs off a primary one. Keep its
		# location as the local species when there is no primary parent.
		if groups.is_empty() and not fill.is_empty():
			groups[Sprig.BANKS[s._area][0]]=fill
			fill=[]
		cover.prepare(s.road_bits,s.road_edges,s._hub)
		var draw:=cover.order(groups,fill,patches,s,special,blocks,bridges)
		draw=patches.advance(draw,fill,s,cover,special,blocks,bridges)
		recent[seed_id]={"key":key.duplicate(true),"layout":groups,"draw":draw,"fill":fill}
	_emit(s,parent,recent[seed_id].draw,recent[seed_id].fill)

func _layout(s,seed_id:int,special:Array,blocks:Array,bridges:Array)->Dictionary:
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_id*3853+3419
	var groups:={}
	var forms:Array=FORMS[s._zone]
	var dry:bool=s._area in [7,10,19,25,26,30] or s._zone==11
	var lush:bool=not dry and s._zone in [0,4,5,6,8,9]
	var tile:Relief.Tile=s._relief_tile
	var origin:Vector2=s._world
	var edge:Vector4=s.road_edges
	var bits:int=s.road_bits
	var town:bool=s._hub
	var bins:=[]
	bins.resize(144)
	for pt:Vector2 in special:_index(bins,pt,1.1,1.21)
	for rock:Vector3 in blocks:
		var r:=rock.z+.23
		_index(bins,Vector2(rock.x,rock.y),r,r*r)
	var workshop:=origin.distance_squared_to(Workshop.HOME)<42.*42.
	var pier:=origin.distance_squared_to(Vector2(-239.,8.))<51.*51.
	var coast:bool=s._coast
	var canyon:bool=s._area==10
	var rate:float=RATES[s._zone]
	var river_width:=3.85 if s._zone==9 else 1.88
	# The Cat Castle normally inherits the sand budget. Retain the seed
	# sequence for its desert outcrops and plant the discarded garden
	# positions separately. Shared batches keep the draw count constant.
	var garden:bool=s._area==28
	var legacy:bool=s._area in patches.FIRST
	var steppe:bool=s._area in [1,2]
	var forest:bool=s._area in [5,8]
	var quarry:bool=s._area in [12,13]
	var scorched:bool=s._area in [19,26]
	var space:=patches.space
	var fill:=[]
	var cuts:=[]
	for b in bridges:cuts.append(b.affine_inverse())
	# An independent offset in each 80 cm square keeps distant coverage
	# continuous. Pick in a dispersed order so a lower tier covers all sides.
	for i in 3600:
		var n:=(i*1571+seed_id)%3600
		var p:=Vector2(n%60+rng.randf_range(.04,.96),floori(n/60.)+rng.randf_range(.04,.96))*.8-Vector2(24,24)
		# Beyond both 8.5 m bands there can be no shoulder or scale
		# adjustment. Maximum bend is 2.68+.76+.81, shoulder ends at
		# 3.92 and the widest town centre clears at 5.8+3.92.
		var d:=99.
		if (town or bits!=0) and (absf(p.x)<(10. if garden else 8.5) or absf(p.y)<(10. if garden else 8.5)):
			d=Roads.distance(p,bits,edge,town)
		if d<1.34:continue
		var world:Vector2=origin+p
		var sweep:=sin(.53*world.x+.27*world.y)+cos(.36*world.y-.12*world.x)+.5*sin(world.x*.88-world.y*.66)
		var shoulder:=1.-smoothstep(1.72,3.92,d)
		var chance:=rng.randf()
		var skip:=chance>lerpf(rate*(.78+.21*sweep),.97 if lush else .61,shoulder)
		# The Cat Castle has already reclaimed part of the discarded seed
		# sequence for its mint. Include those roots in the exclusion mask.
		var mint:=garden and skip and d<=7.25 and chance<=.73+.124*sweep
		var slot:=floori(n/120.)*30+((n%60)>>1)
		if skip and not mint:
			if space[slot]!=0 or patches.beds[slot]!=null:continue
			if legacy:
				if d<1.65 or maxf(absf(p.x),absf(p.y))>23.7:continue
				if d>4. and chance>.71+.09*sweep:continue
			else:
				# Keep at least 28 cm from an adjacent occupied slot, even
				# across a streamed edge. Lower growth may reach the path.
				var centre:=Vector2(slot%30,floori(slot/30.))*1.6-Vector2(23.2,23.2)
				# Pull the candidate into its own 80 cm square. It stays in
				# the same bin. Retest all world-space exclusions after moving.
				p=p.lerp(centre,.376)
				if d<5.:d=Roads.distance(p,bits,edge,town)
				if d<1.65:continue
				world=origin+p
		# Reserve the planks before either layout is scored. Filtering a
		# finished buffer invalidates the prefix and the reference indices.
		if origin==Vector2(-480,240) and Pier.on_landing(p):continue
		if coast and (not s.is_land.call(world) or not s.is_land.call(world+Vector2(.23,.23))):continue
		if (workshop and Workshop.clip_grass(world)) or (pier and Pier.clear_at(world)):continue
		if canyon:
			var rel:Vector2=world-s.relief.geo.anchors[10]
			if absf(rel.y-s.relief.channel(rel.x))<1.73:continue
		if lush and (not town or p.length()>17.) and absf(p.y-s._river(p.x))<river_width:continue
		var clear:=true
		# Each bin contains exactly five complete sample squares per axis.
		var bin=bins[floori(n/300.)*12+floori((n%60)*.2)]
		if bin!=null:
			for j in range(0,bin.size(),2):
				if p.distance_squared_to(bin[j])<bin[j+1]:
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
		if skip and not mint:
			if coast and not s.is_land.call(world-Vector2(.35,.35)):continue
			patches.consider(slot,n,p,up,d,sweep)
			continue
		space[slot]=1
		if mint:
			var size:=.83+.22*sin(n*Sprig.STEP)
			var rot:=Basis(Quaternion(Vector3.UP,up))*Basis(Vector3.UP,n*Sprig.STEP)
			fill.append(Transform3D(rot.scaled_local(Vector3(size,size*.77,size)),Vector3(p.x,tile.sample(world),p.y)))
			continue
		var roll:=rng.randf()
		var kind:String=forms[0 if roll<.68 else 1 if roll<.92 else 2]
		if dry and kind in ["green","bloom","fern"]:kind="dry"
		if not groups.has(kind):groups[kind]=[]
		var scale:=minf((d-.92)/.46,rng.randf_range(.79,1.52))
		var height:=scale*rng.randf_range(.78,1.31)*lerpf(1.,.63,shoulder)
		# Low branches spread along the ground in bands, without raising
		# the canopy over the hero or consuming any more placement seeds.
		# Keep both the road border and the steep shoulders untouched.
		if (steppe or forest or quarry or (scorched and kind=="dry")) and d>2.55 and up.y>.935 and not (kind=="shard" and s._area==1):
			var spread:=smoothstep(2.55,5.65,d)*smoothstep(.935,.992,up.y)
			var drift:=smoothstep(-1.7,1.3,sweep)
			var extra:=.41+.36*drift if kind=="shard" else .62+.49*drift
			# Vary the crown, not the height. The mineral bed keeps a
			# smaller footprint so the surrounding shards stay distinct.
			if forest:extra=.33+.48*drift
			if quarry:extra=.23+.18*drift if kind=="shard" else .53+.31*drift
			# Broad ashweed forks and washed-up kelp between the ribs
			# and basalt. Keep the rocks themselves at their old scale.
			if scorched:extra=(.57 if s._area==19 else .32)+.4*drift
			# Fill thinner swaths with lower spreading leaves. Keep the
			# densest patches and the shared road clearance unchanged.
			if s._area==8 and kind=="fern":extra+=.28*(1.-drift)
			if s._area==13 and kind=="green":extra+=.24*(1.-drift)
			scale=lerpf(scale,minf(2.18,scale*(1.+extra)),spread)
		var basis:=Basis(Quaternion(Vector3.UP,up))*Basis(Vector3.UP,rng.randf_range(-PI,PI))
		var y:float=tile.sample(world)
		groups[kind].append(Transform3D(basis.scaled_local(Vector3(scale,height,scale)),Vector3(p.x,y,p.y)))
	if not fill.is_empty() and groups.has("dry"):
		groups.dry.append_array(fill)
	return groups

func _emit(s,parent:Node3D,groups:Dictionary,fill:Array):
	for kind in groups:
		var points:Array=groups[kind]
		var batch:=MultiMeshInstance3D.new()
		batch.name="Road34_"+kind
		batch.set_meta("area34",s._area)
		if groups.size()==1 and points.size()<4:batch.set_meta("cape34",true)
		batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		batch.material_override=s._style(false)
		var buffer:=MultiMesh.new()
		buffer.transform_format=MultiMesh.TRANSFORM_3D
		buffer.instance_count=points.size()
		for n in points.size():buffer.set_instance_transform(n,points[n])
		batch.multimesh=buffer
		if not fill.is_empty():
			patches.install(batch,fill,s._area)
			fill=[]
		detail(batch,s.quality)
		parent.add_child(batch)
