extends "range34.gd"

# Campaign up to the north camp, then three separate open-world starts.
# Do not step the simulation between the three shots in a comparison.
const SEEDS:=[0,19,26]
const Valley=preload("res://abbey/wild/valley.gd")
var bridge_metres:=0.
var field_metres:=0.
var triplets:=0
var frames:=[0,0,0,0]

func grade(q:int):
	g.quality=q
	g.display16.shadow_mode=1
	g.tune_rendering()
	verify(g.detail_quality()==q and g.sun.shadow_enabled,"constant shadows")

func shoulders(simple,detail):
	verify(simple.runners==detail.runners,"same runners across all profiles")
	var counts:=PackedInt32Array([0,0,0,0])
	var previous:=[6.99,6.99]
	var pockets:=[0,0]
	var openings:=[0,0]
	var dense:=[0,0]
	var near_lane:=[0,0]
	var gap:=0.
	for p:Vector2 in simple.runners:
		var dx:=p.x-Trail.center_x(p.y)
		var edge:=int(dx>0.)
		var side:=1 if dx>0. else -1
		var expected:float=1.31+.51*(1.-simple.shoulder_mass(p.y,side))+sin(p.y*2.17+side*1.71)*.19
		if p.y< -13.:
			verify(absf(dx)>=expected-.001 and absf(dx)<=expected+.621,"staggered camp shoulders")
			if absf(dx)>2.:pockets[edge]+=1
			if absf(dx)<1.45:near_lane[edge]+=1
		elif p.y<0.:
			var setback:=absf(dx)-expected
			verify(setback>=-.001 and setback<=.551,"north bend remains close to road")
			if setback>.37:openings[edge]+=1
			if setback<.06:dense[edge]+=1
		else:verify(is_equal_approx(absf(dx),expected),"original approach and bridge")
		verify(Trail.distance_m(p)>=1.079,"outside every walking lane")
		verify(p.distance_squared_to(Vector2(simple.PIT.x,simple.PIT.z))>=simple.PIT_GAP_SQ,"clear of campfire")
		counts[edge+2*int(p.y<0.)]+=1
		if p.y<0.:
			gap=maxf(gap,-p.y-previous[edge])
			previous[edge]=-p.y
	for count in counts:verify(count>25,"two planted edges per bank")
	for stop:float in previous:gap=maxf(gap,23.09-stop)
	verify(gap<.28,"no bare strip on the northern approach")
	verify(openings.min()>=4 and dense.min()>=4,"interrupted rows on both sides of the bridge exit")
	print("WOODLINE34 north bend openings ",openings," near ",dense)
	print("WOODLINE34 wide pockets ",pockets," near ",near_lane)
	verify(pockets.min()>=3 and near_lane.min()>=3,"broken edge on both sides of camp")
	print("WOODLINE34 runners ",counts," maximum north interval ",gap)

# Sample the walkable terraces at 19 x 20 cm intervals. A thick tuft
# can hide a sparse mesh from one view; test distance to actual roots
# as well as total upward-facing blade area, including overlapping tips.
func bed_cover(simple):
	var vertices:=0
	for name in ["June","October","Wayside"]:
		var batch=simple.get_node(name)
		vertices+=batch.mesh.surface_get_array_len(0)
		if name=="Wayside":continue
		var bank:=1 if name=="June" else -1
		var values:Array=batch.mesh.surface_get_arrays(0)
		var points:PackedVector3Array=values[Mesh.ARRAY_VERTEX]
		var freedom:PackedVector2Array=values[Mesh.ARRAY_TEX_UV]
		var faces:PackedInt32Array=values[Mesh.ARRAY_INDEX]
		var area:=0.
		var lane:=2.
		for i in range(0,faces.size(),3):
			var base:=points[faces[i]]
			var normal:=(points[faces[i+1]]-base).cross(points[faces[i+2]]-base)
			area+=.5*absf(normal.y)
		for j in points.size():
			var v:=points[j]
			if v.y<=.01:continue
			# Worst horizontal movement in abbey/grove/grove.gdshader.
			lane=minf(lane,Trail.distance_m(Vector2(v.x,v.z))-.06*freedom[j].y)
		verify(lane>.86 and area>(60. if bank>0 else 96.),"leaf projection and usable trail "+name)
		# Paint each root's local disc once instead of scanning the
		# entire mesh for every probe on the ground.
		var rows:=65 if bank>0 else 85
		var mask:=PackedByteArray()
		mask.resize(91*rows)
		for p:Vector2 in simple.feet:
			if p.y*bank<0.:continue
			var col:=roundi(p.x/.19)+45
			var row:=roundi((p.y*bank-6.83)/.2)
			for z in range(maxi(0,row-2),mini(rows,row+3)):
				for x in range(maxi(0,col-2),mini(91,col+3)):
					var probe:=Vector2((x-45)*.19,(6.83+z*.2)*bank)
					if probe.distance_squared_to(p)<=.37*.37:mask[z*91+x]=1
		var open:=0
		var probes:=0
		for z in rows:
			for x in 91:
				var p:=Vector2((x-45)*.19,(6.83+z*.2)*bank)
				if Trail.distance_m(p)<1.26 or p.distance_squared_to(Vector2(simple.PIT.x,simple.PIT.z))<1.45:continue
				probes+=1
				if not mask[z*91+x]:open+=1
		verify(probes>4700 and open*200<probes,"sparse patch outside crossing "+name)
		print("WOODLINE34 ",name," gaps at 37 cm ",open," / ",probes," raised surface ",area," m2 lane half width ",lane)
	verify(vertices<=38912,"same mobile vertex budget")
	print("WOODLINE34 medium vertices ",vertices)

func camp_cover(simple):
	var groups:=[0,0,0,0]
	var hearth:=Vector2(simple.PIT.x,simple.PIT.z)
	for p:Vector2 in simple.camp_roots:
		groups[int(p.x>Trail.center_x(p.y))+2*int(p.y<hearth.y)]+=1
		# Allow the full .78 m blade length and maximum shader deflection.
		verify(Trail.distance_m(p)>.86+.84 and p.distance_to(hearth)>.83+.84,"dock outside lane and coals")
		for fire in g.abbey.BRAZIERS:
			verify(p.distance_to(fire)>.52+.84,"dock clear of torch")
	for count in groups:verify(count>=3,"docks on both sides before and beyond the fire")

func sorrel_cover(simple):
	var edges_seen:=[0,0,0,0]
	var outlying:=0
	for base:Vector3 in simple.sorrel_roots:
		var p:=Vector2(base.x,base.z)
		verify(is_equal_approx(base.y,Valley.height_at(p)-.018),"sorrel follows ground")
		# Full leaf and wind envelope even for plants facing the trail.
		verify(absf(p.y)>7.55 and Trail.distance_m(p)>1.90,"keep bridge and lanes clear "+str(p))
		for fire in g.abbey.BRAZIERS:
			verify(p.distance_to(fire)>1.56,"sorrel clear of torches")
		if p.y>12.:
			if absf(p.x)>8.92 or p.y>19.84:outlying+=1
		else:
			edges_seen[int(p.x>Trail.center_x(p.y))+2*int(p.y<0.)]+=1
	verify(edges_seen.min()>=3 and outlying>=6,"four shoulders and exposed rock")

# Inspect the actual shared mesh. The vein stands above the staggered
# lobes, and the breeze should bend the tips more than the rooted base.
func dock_shape(simple):
	var values:Array=simple.get_node("Wayside").mesh.surface_get_arrays(0)
	var points:PackedVector3Array=values[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array=values[Mesh.ARRAY_NORMAL]
	var wind:PackedVector2Array=values[Mesh.ARRAY_TEX_UV]
	var roots:PackedVector3Array=simple.sorrel_roots.duplicate()
	for p:Vector2 in simple.camp_roots:roots.append(Vector3(p.x,-.012,p.y))
	var hearth:=Vector2(simple.PIT.x,simple.PIT.z)
	var clear:=INF
	var leaves:=0
	for base:Vector3 in roots:
		var root:=points.find(base)
		if root<0 or root+30>=points.size():
			verify(false,"missing rosette "+str(base))
			continue
		verify(is_zero_approx(wind[root].y),"root planted in wind")
		for i in 5:
			var k:=root+1+i*6
			var lower:=points[k].lerp(points[k+1],.5)
			var upper:=points[k+2].lerp(points[k+3],.5)
			var tip:=points[k+5]
			verify(tip.y>Valley.height_at(Vector2(tip.x,tip.z)),"tip above slope")
			var raised:=(points[k+4]-lower.lerp(upper,.44)).dot(normals[k+4])
			verify(raised>.02 and points[k].distance_to(points[k+1])>points[k+2].distance_to(points[k+3]),"raised vein and taper")
			verify(wind[k].y<wind[k+4].y and wind[k+4].y<wind[k+2].y and wind[k+2].y<wind[k+5].y,"progressive wind")
			for j in 6:
				var p:=Vector2(points[k+j].x,points[k+j].z)
				var gust:=.06*wind[k+j].y
				clear=minf(clear,Trail.distance_m(p)-gust)
				verify(p.distance_to(hearth)>.83+gust and base.distance_to(points[k+j])<=.96,"leaf span and hearth")
			leaves+=1
	verify(leaves==195 and clear>.86,"both banks and camp clear")
	print("WOODLINE34 curved leaves ",leaves," clear lane half width ",clear)

func fern_cover(simple):
	var groups:=[0,0]
	var terrain:={}
	for hill in ["Meadow","HuntingGrounds"]:
		var mesh=g.abbey.get_node("GnollHill/"+hill).mesh
		for v:Vector3 in mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			terrain[Vector2(v.x,v.z)]=v.y
	for base:Vector3 in simple.fern_roots:
		var p:=Vector2(base.x,base.z)
		verify(terrain.has(p) and is_equal_approx(base.y,terrain[p]-.02),"fern rooted on mesh vertex")
		verify(not g.in_bounds(p) and Trail.distance_m(p)>2.4,"fern outside path including maximum wind")
		groups[int(p.y<0.)]+=1
	verify(groups.min()>=6,"broken fronds on both outer slopes")

func ledges(simple,vertices:PackedVector3Array,sway:PackedVector2Array):
	var fans:=[0,0]
	var nearest:=INF
	for section:Vector2i in simple.ledge_ranges:
		var first:=section.x
		var rim:=PackedVector3Array()
		var high:=0.
		var low:=INF
		var side:=int(vertices[first].x>Trail.DEN.x)
		# Eight cross-sections, each with a buried foot, a shoulder,
		# a mossy crown and a return running back into the old rock.
		for i in range(first,first+32,4):
			var foot:=vertices[i]
			var top:=vertices[i+2]
			rim.append(top)
			verify(foot.y<Valley.height_at(Vector2(foot.x,foot.z)) and foot.z>top.z,"buried toe of slope")
			verify(vertices[i+3].z<top.z-.9 and sway[i+2]==simple.STONE,"fixed stone cap")
			if top.y>0.:
				high=maxf(high,top.y)
				low=minf(low,top.y)
		verify(rim[-1].x-rim[0].x>4. and high>1.6 and low<.7,"broken slope across the cliff base")
		var tips:=0
		var folds:=0
		var fire_gap:=INF
		for i in range(first,section.y):
			var v:=vertices[i]
			var p:=Vector2(v.x,v.z)
			var gust:=.06*sway[i].y
			nearest=minf(nearest,Trail.distance_m(p)-gust)
			verify(p.y+gust< -23.4,"slope and moving tips outside combat")
			for fire in g.abbey.BRAZIERS:
				fire_gap=minf(fire_gap,p.distance_to(fire)-gust)
			if i<first+32:continue
			if is_zero_approx(sway[i].y):
				verify(v in rim and v.y>.4,"wind-bent leaves rooted on the lip")
				fans[side]+=1
			elif sway[i].y>.6:
				verify(sway[i-1].y>0. and sway[i-1].y<sway[i].y,"soft tips on ledge")
				if sway[i-3].y==sway[i-1].y:
					var middle:=vertices[i-3].lerp(vertices[i-2],.5)
					verify(vertices[i-1].z>middle.z+.08 and v.y<middle.y,"raised rib on drooping leaves")
					folds+=1
				tips+=1
		verify(fire_gap>.8,"rock garden clear of braziers")
		verify(tips>=10 and folds>=2,"foliage on each shelf")
	verify(fans.min()>=4 and nearest>3.,"planted shelves on both sides of the gate")
	print("WOODLINE34 cliff fans ",fans," lane clearance ",nearest)

func stockade(simple):
	var data:Array=simple.get_node("Wayside").mesh.surface_get_arrays(0)
	var vertices:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var sway:PackedVector2Array=data[Mesh.ARRAY_TEX_UV]
	ledges(simple,vertices,sway)
	var per_side:=[0,0]
	var tall:=[0,0]
	var fans:=[0,0]
	var gap:=INF
	for root:Vector3 in simple.outer_roots:
		if root.z<= -24.1:continue
		var first:=vertices.find(root)
		if first<0 or first+9>=vertices.size():
			verify(false,"missing fan at the rock face")
			continue
		fans[int(root.x>Trail.DEN.x)]+=1
		for tip in [first+4,first+9]:
			var p:=Vector2(vertices[tip].x,vertices[tip].z)
			verify(vertices[tip].z>root.z and vertices[tip].y>root.y and sway[tip].y>.5,"unburied wind-bent fan")
			for fire in g.abbey.BRAZIERS:
				verify(p.distance_to(fire)>.86,"fan clear of flame")
	for first:int in simple.vine_starts:
		var foot:=vertices[first].lerp(vertices[first+1],.5)
		var spot:=Vector2(foot.x,foot.z)
		per_side[int(foot.x>Trail.DEN.x)]+=1
		if vertices[first+26].y>3.:tall[int(foot.x>Trail.DEN.x)]+=1
		verify(is_equal_approx(foot.y,Valley.height_at(spot)-.025),"planted vine")
		verify(vertices[first+26].y>1.3 and is_zero_approx(sway[first].y),"fixed base and climbing stem")
		# Two root vertices, then four tiers of two edges and paired leaves.
		for j in range(first,first+34):
			var p:=Vector2(vertices[j].x,vertices[j].z)
			var margin:=.06*sway[j].y
			gap=minf(gap,Trail.distance_m(p)-margin)
			verify(p.y+margin< -23.4,"stockade growth stays behind the combat limit")
			for fire in g.abbey.BRAZIERS:
				verify(p.distance_to(fire)>.8+margin,"vine clear of flame")
		for j in range(first+2,first+34,8):
			for tip:int in [j+4,j+7]:
				verify(sway[tip].y>.6 and sway[tip].y>sway[tip-1].y and sway[tip-1].y>sway[j].y,"flexible leaf tip")
	verify(per_side.min()>=3 and gap>3.,"clear gate and both stockade edges")
	verify(tall.min()>=1 and fans.min()>=3,"climbers and low cover at both rocks")
	print("WOODLINE34 stockade ",per_side," fans ",fans," tall ",tall," clear ",gap)

func cascades(detail):
	const Trim=preload("res://craft24/trim.gd")
	var rocks:PackedVector3Array=detail.get_node("Rift").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var mesh=detail.get_node("Bracken").mesh
	var data:Array=mesh.surface_get_arrays(0)
	var points:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var wind:PackedVector2Array=data[Mesh.ARRAY_TEX_UV]
	var i:int=detail.sedge_start
	var banks:=[0,0]
	for leaf_base:Vector3 in detail.sedge_roots:
		banks[int(leaf_base.x>0.)]+=1
		verify(points[i]==leaf_base and leaf_base in rocks and is_zero_approx(wind[i].y),"sedge attached to stone")
		i+=1
		for j in 9:
			var arch:=points[i].lerp(points[i+1],.5)
			verify(points[i+2].y>arch.y+.03 and points[i+3].y<arch.y,"raised midrib and drooping tip")
			verify(wind[i].y>0. and wind[i].y<wind[i+3].y,"wind bends the sedge tip")
			i+=4
	verify(banks.min()>=2 and i==detail.cascade_start,"tufts beside wheel and far bank")
	print("WOODLINE34 sedge ",banks)

	var clumps:=[0,0]
	var fire_gap:=INF
	var deck_gap:=INF
	var mill_gap:=INF
	verify(mesh.get_surface_count()==1 and mesh.surface_get_array_index_len(0)<=12810*3 and points.size()<=11701,"no increase to the old bank batch")
	for lip:Vector3 in detail.lip_roots:
		verify(lip in rocks and lip.y>0.,"root on actual rock above water")
		clumps[int(lip.x>0.)]+=1
		for stem in 2:
			verify(points[i]==lip and is_zero_approx(wind[i].y),"creeper rooted in rock")
			i+=2
			for j in 6:
				verify(points[i]==points[i+2] and wind[i].y==wind[i+2].y and wind[i+6].y>wind[i].y,"joined leaf in a gust")
				i+=7
			verify(points[i-7].y<lip.y-.51,"leaf hangs below cap")
	verify(clumps.min()>=4 and i==points.size(),"both sides of the crossing")
	for k in range(detail.sedge_start,points.size()):
		var p:=Vector2(points[k].x,points[k].z)
		var gust:=.06*wind[k].y
		for fire in g.abbey.BRAZIERS:fire_gap=minf(fire_gap,p.distance_to(fire)-gust)
		deck_gap=minf(deck_gap,absf(p.x)-gust-3.83)
		# Between the wheel rims, even the tips stay behind both paddles.
		if absf(p.x-Trim.AXLE.x)<Trim.RADIUS+.25:
			mill_gap=minf(mill_gap,Trim.AXLE.z-p.y-.42-gust)
	verify(fire_gap>.72 and deck_gap>.8 and mill_gap>.1,"clear braziers, deck, wheel")
	print("WOODLINE34 lip clumps ",clumps," fire ",fire_gap," deck ",deck_gap," mill ",mill_gap," triangles ",mesh.surface_get_array_index_len(0)/3)

func brakes(simple,detail):
	var common:=PackedVector3Array()
	for layer in [simple,detail]:
		var name:="October" if layer==simple else "MeadowNorth"
		var data:Array=layer.get_node(name).mesh.surface_get_arrays(0)
		var xyz:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
		var wind:PackedVector2Array=data[Mesh.ARRAY_TEX_UV]
		var at:int=layer.brakes_start
		var start:=at
		var groups:=[0,0,0,0]
		var path:=INF
		var fire:=INF
		for p:Vector2 in simple.BRAKES:
			var pos:=Vector3(Trail.center_x(p.y)+p.x,-.016,p.y)
			groups[int(p.x>0.)+2*int(p.y< -14.)]+=1
			for frond in 3:
				verify(xyz[at]==pos and is_zero_approx(wind[at].y),"anchored field fern")
				var base:=at
				at+=1
				for j in 4:
					verify(wind[at].y>wind[at-1].y and wind[at]==wind[at+1] and wind[at]==wind[at+2],"rib and leaflets in the gust")
					for v in range(at,at+3):
						var pt:=Vector2(xyz[v].x,xyz[v].z)
						var gust:=.06*wind[v].y
						path=minf(path,Trail.distance_m(pt)-gust)
						fire=minf(fire,pt.distance_to(Vector2(simple.PIT.x,simple.PIT.z))-gust)
						verify(absf(pt.y)-gust>6.45,"fern tips outside bridge")
					at+=3
				verify(xyz[at-3].y<xyz[at-6].y and xyz[at-3].distance_to(xyz[base])>.44,"arched frond")
		verify(path>1.1 and fire>.84 and groups.min()>=2,"both sides to camp, clear hearth and lane")
		if layer==simple:common=xyz.slice(start,at)
		else:verify(common==xyz.slice(start,at),"same contours on both detail levels")
		print("WOODLINE34 ",name," fronds ",groups," lane ",path," pit ",fire)

func edges():
	var detail=g.abbey.get_node("Riverbank34")
	var simple=g.abbey.get_node("Brink34")
	grade(3)
	grade(1)
	verify(simple.outer_roots.size()==19,"19 clusters along the north fence and slope")
	for p:Vector3 in simple.outer_roots:
		var foot:=Vector2(p.x,p.z)
		verify(not g.in_bounds(foot) and Trail.distance_m(foot)>2.15,"do not block the north gate")
		verify(is_equal_approx(p.y,Valley.height_at(foot)-.025),"roots sit on the sloping ground")
	cascades(detail)
	brakes(simple,detail)
	shoulders(simple,detail)
	camp_cover(simple)
	stockade(simple)
	sorrel_cover(simple)
	fern_cover(simple)
	dock_shape(simple)
	bed_cover(simple)
	verify(simple.woodline==detail.woodline and simple.woodline.size()==46,"same fringe across all profiles")
	var n:=0
	for p in simple.woodline:
		verify(Trail.distance_m(p)>1.85 and not g.in_bounds(p),"keep routes clear "+str(p))
		for fire in g.abbey.BRAZIERS:verify(p.distance_to(fire)>.52,"no torch overlap "+str(p))
	for tier in [1,2,3]:
		grade(tier)
		for hill in ["Meadow","HuntingGrounds"]:
			var surface:ShaderMaterial=g.abbey.get_node("GnollHill/"+hill).material_override
			verify(surface.get_shader_parameter("craft24")==tier,"soil profile "+hill)
		var layer=simple if tier==1 else detail
		var roots:PackedVector2Array=simple.feet if tier==1 else detail.verge_points
		var mesh_names:=["June","October","Wayside"] if tier==1 else ["MeadowSouth","MeadowNorth"]
		if tier==3:mesh_names.append_array(["UltraSouth","UltraNorth"])
		var triangles:=0
		for id in mesh_names:
			var batch=layer.get_node(id)
			verify(not batch.cast_shadow and batch.is_visible_in_tree(),"active non-shadowing fringe")
			triangles+=int(batch.mesh.surface_get_array_index_len(0)/3)
			if id=="Wayside":continue
			var clear:=true
			for v:Vector3 in batch.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				if v.y<.025 or v.y>1.:continue
				if Vector2(v.x,v.z).distance_squared_to(Vector2(simple.PIT.x,simple.PIT.z))<.55:
					clear=false
					break
			verify(clear,"leaves through coals "+id)
		if tier>1:
			var shared:int=simple.get_node("Wayside").mesh.surface_get_array_index_len(0)/3
			verify(shared<=4915 and triangles+shared<=89349,"combined budget includes shared wayside")
			print("WOODLINE34 tier ",tier," including shared wayside ",triangles+shared," shared ",shared)
		verify(triangles<=(21912 if tier==1 else 84434),"phone budget")
		for p in roots:
			if p.distance_squared_to(Vector2(simple.PIT.x,simple.PIT.z))<simple.PIT_GAP_SQ:
				verify(false,"growth through hearth")
				break
		# New windows span the outermost 60 cm of turf, out to
		# 11.13 m from centre. Keep gate areas in the measurement.
		var blank:=0
		var least:=999
		var arms:PackedVector2Array=roots+layer.woodline
		for bank in [1,-1]:
			var rim:=9.12 if bank>0 else 11.13
			for sign_x in [-1,1]:
				for i in (7 if bank>0 else 9):
					var count:=0
					var extra:=0
					for p in arms:
						if p.y*bank<6.5+2.*i or p.y*bank>=8.5+2.*i:continue
						if rim-p.x*sign_x>=.6:continue
						count+=1
						if p in layer.woodline:extra+=1
					if count==extra:blank+=1
					n+=1
					least=mini(least,count)
					verify(count>0,"bare outer verge "+str([tier,sign_x,bank,i]))
		print("WOODLINE34 tier ",tier," colonies ",layer.woodline.size()," base gaps ",blank," final minimum ",least," triangles ",triangles)
	verify(n==96,"both banks and edges in each tier")
	grade(0)
	verify(not detail.is_visible_in_tree() and not simple.get_node("Wayside").is_visible_in_tree() and not simple.get_node("June").is_visible_in_tree(),"retro")
	grade(1)

func in_shot(foot:Vector3)->bool:
	if not g.camera.is_position_in_frustum(foot):return false
	var uv:Vector2=g.camera.unproject_position(foot)/g.hud.size
	return Rect2(.03,.04,.94,.92).has_point(uv)

# DEV76, unique 2 cm cells at unit scale before the shader bends leaves.
# Measure the actual live mesh once per tier. Its footprint is a geometry
# regression check, independent of the photographs and of device timing.
const SCORCHED_CELLS:={19:[526,855,1045],26:[335,667,947]}
const SCORCHED_FACES:={19:[16,32,39],26:[12,24,36]}

func check_dry_mesh(mesh:ArrayMesh,province:int,tier:int):
	var arrays:=mesh.surface_get_arrays(0)
	var points:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var tags:PackedVector2Array=arrays[Mesh.ARRAY_TEX_UV2]
	var wind:PackedVector2Array=arrays[Mesh.ARRAY_TEX_UV]
	var indices:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
	var cells:=canopy_cells(mesh)
	verify(cells>SCORCHED_CELLS[province][tier-1]*1.2,"broader seed fans and wrack")
	verify(mesh.get_surface_count()==1 and indices.size()<=3*SCORCHED_FACES[province][tier-1],"no added triangles or batches")
	verify(tags.size()==points.size(),"piece markers")
	if tags.size()!=points.size():return
	var joints:={}
	var solid:=false
	var intact:=true
	for i in indices.size():
		var k:=indices[i]
		var tag:=tags[k]
		if tag!=tags[indices[i-i%3]]:intact=false
		if Vector2(points[k].x,points[k].z).length()>=.57:intact=false
		if tag.y==0.:
			if wind[k].x<10. or not is_equal_approx(wind[k].y,maxf(0.,points[k].y)):intact=false
			if points[k].y<0.:joints[tag.x]=true
		else:
			if wind[k].y!=0.:intact=false
			if tag.y==(2. if province==19 else 1.):solid=true
	verify(solid and intact and joints.size()==tier,"rooted wind groups separate from charred wood and basalt")
	print("WOODLINE34 dry region ",province," tier ",tier," canopy cells ",cells," triangles ",indices.size()/3)

func count_scene(tier:int,province:int)->Vector3i:
	var tally:=Vector3i.ZERO
	if province<0:
		var detail=g.abbey.get_node("Riverbank34")
		var simple=g.abbey.get_node("Brink34")
		var roots:PackedVector2Array=simple.feet if tier==1 else detail.verge_points
		for p in roots:
			if in_shot(Vector3(p.x,0.,p.y)):tally.x+=1
		for p in simple.woodline:
			if in_shot(Vector3(p.x,0.,p.y)):tally.y+=1
		for p in simple.runners:
			if in_shot(Vector3(p.x,.16,p.y)):tally.z+=1
		verify(tally.z>0,"shoulder in campaign view")
		return tally
	var measured:=false
	var outlying:=0
	var clearance:=INF
	for k in w.chunks:
		var key:int=w.SEED+(k.x+27)*901+(k.y+27)*82117
		if not w.scenery.pasture.recent.has(key):continue
		var data:Dictionary=w.scenery.pasture.recent[key]
		if data.key[3]!=province:continue
		var rows:Array=w.chunks[k].root.find_children("Road34_*","MultiMeshInstance3D",true,false)
		rows.append_array(w.chunks[k].root.find_children("Outwash34","MultiMeshInstance3D",true,false))
		for row in rows:
			var extra:bool=row.name=="Outwash34"
			var local_cover:bool=province in SCORCHED_CELLS and (extra or row.name=="Road34_dry")
			if local_cover and extra and not measured:
				check_dry_mesh(row.multimesh.mesh,province,tier)
				measured=true
			var group:Array=data.fill if extra else data.draw[String(row.name).trim_prefix("Road34_")]
			var limit:int=row.multimesh.visible_instance_count
			for i in limit:
				var foot:Vector3=row.global_transform*group[i].origin
				var distance:float=foot.distance_to(g.hero.position)
				if distance>13. or not in_shot(foot):continue
				if local_cover:
					var width:float=group[i].basis.x.length()
					var p:=Vector2(group[i].origin.x,group[i].origin.z)
					var road:=Road.distance(p,data.key[7],data.key[8],data.key[5])
					clearance=minf(clearance,road-width*(.57 if extra else .46))
					if distance>6. and width>1.54:outlying+=1
				tally.x+=1
				if extra:tally.y+=1
				if distance>6.:tally.z+=1
	if province in SCORCHED_CELLS:
		verify(measured and clearance>=.919,"free road in dry field "+str([province,tier,clearance]))
		verify(outlying>0,"wide plants beyond six metres "+str([province,tier]))
		print("WOODLINE34 dry region ",province," tier ",tier," wide beyond 6 m ",outlying," lane ",clearance)
	return tally

func compare(tag:String,province:int,clean:bool):
	g.update_camera(2.)
	var pose:Transform3D=g.camera.global_transform
	var foot:Vector2=w.pos()
	var lenses:=[]
	var last:=Vector3i.ZERO
	g.hud.visible=not clean
	for tier in [1,2,3]:
		grade(tier)
		if tag in ["trail-0","trail-7"]:
			var fronds:=0
			for base:Vector3 in g.abbey.get_node("Brink34").fern_roots:
				if (base.z<0.)==(tag=="trail-7") and in_shot(base+Vector3.UP*.48):fronds+=1
			print("WOODLINE34 fern clumps in frustum ",tag," ",fronds)
			verify(fronds>=4,"fern slope in shot "+tag)
		if tag=="trail-0":
			var rock_count:=0
			for base:Vector3 in g.abbey.get_node("Brink34").sorrel_roots:
				if base.z>12. and in_shot(base+Vector3.UP*.25):rock_count+=1
			print("WOODLINE34 outlying sorrel roots in frustum ",rock_count)
			verify(rock_count>=3,"rock margin in frame")
		if tag in ["trail-1","trail-5"]:
			var sides:=[0,0]
			for base:Vector3 in g.abbey.get_node("Brink34").sorrel_roots:
				if (base.z<0.)!=(tag=="trail-5") or base.z>12.:continue
				if in_shot(base+Vector3.UP*.25):sides[int(base.x>Trail.center_x(base.z))]+=1
			verify(sides.min()>=2,"bridge shoulder coverage "+tag)
		if tag=="trail-7":
			var visible_sides:=[0,0]
			for p:Vector2 in g.abbey.get_node("Brink34").camp_roots:
				if in_shot(Vector3(p.x,.21,p.y)):visible_sides[int(p.x>Trail.center_x(p.y))]+=1
			verify(visible_sides.min()>=2,"camp vegetation in frame on both shoulders")
			print("WOODLINE34 camp roots in frustum ",visible_sides)
		var seen:=count_scene(tier,province)
		lenses.append(seen)
		frames[tier]+=seen.y
		verify(seen.x>=last.x and seen.y>=last.y,"same lens and nested cover "+tag)
		verify(seen.x>0 and seen.y>0,"growth in camera "+tag)
		if province>=0:verify(seen.z>0,"distant field "+tag)
		last=seen
		await photo("woodline-"+tag+"-"+str(tier))
		verify(w.pos()==foot and g.camera.global_transform==pose,"fixed actor and view "+tag)
	g.hud.show()
	print("WOODLINE34 ",tag," here ",foot," HUD ",not clean," frustum (base, colonies, runners) or (all, extra, beyond 6m) ",lenses)
	triplets+=1
	grade(1)

func bank_walk():
	await enter_trail(0)
	await press("meet")
	tick(390)
	await press("accept")
	fight(0)
	verify(g.page=="perks","crossing ready")
	if g.page!="perks":return
	await press("gift0")
	edges()
	for j in posmod(4-g.zoom_mode,g.ZOOM.size()):g.command("zoom")
	for i in Trail.WALK.size():
		var target:Vector2=Trail.WALK[i]
		for j in 235:
			var from:Vector2=w.pos()
			if from.distance_to(target)<.4 or g.hp<=0 or g.page!="":break
			if j%4==0:
				g.update_camera(DT*4.)
				drive(from.direction_to(target))
				if g.hp<g.max_hp*.61 and g.cooldown[4]<=0.:skill(4)
			g.step(DT)
			var step_len:float=from.distance_to(w.pos())
			bridge_metres+=step_len
			verify(step_len<.52 and not w.active and g.in_bounds(w.pos(),.345),"campaign motion")
		drive(Vector2.ZERO)
		verify(g.page=="" and g.hp>0 and w.pos().distance_to(target)<.45,"reach "+str(target))
		if i in [0,1,5,7]:await compare("trail-%d"%i,-1,i in [0,7])
		if not failures.is_empty():return
	for q in [1,2,3]:verify(frames[q]>0,"outer edge in campaign camera")
	await press("pause")
	await press("home")
	await press("world_open")
	verify(w.active,"continent")

func field_walk(id:int):
	var target:Vector2=LOOK[id]
	w.enter(target)
	await process_frame
	var here:Vector2=w.pos()
	for j in posmod(4-g.zoom_mode,g.ZOOM.size()):g.command("zoom")
	g.update_camera(2.)
	var axis:=Vector2.ZERO
	for d:Vector2i in DIR:
		var dest:=here+Vector2(d)*2.7
		if w.clear(here,dest,.41) and w.data.land(dest):
			axis=Vector2(d)
			break
	verify(not axis.is_zero_approx() and here.distance_to(target)<3.,"field start "+str(id))
	for frame in 20:
		if frame%4==0:drive(axis)
		var before:Vector2=w.pos()
		g.step(DT)
		verify(before.distance_to(w.pos())<.47 and g.page=="","phone input")
	drive(Vector2.ZERO)
	var metres:=here.distance_to(w.pos())
	verify(metres>.44 and w.data.land(w.pos()) and g.hud.touch,"walk on land")
	field_metres+=metres
	await compare("area-%02d"%id,id,id==19)

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://woodline34_%d.cfg"%Time.get_ticks_usec()
	await start()
	for key in ["class0","next","next","enter"]:await press(key)
	g.muted=true
	g.display16.adaptive=false
	await bank_walk()
	if failures.is_empty():
		for id in SEEDS:await field_walk(id)
	verify(triplets==7 and bridge_metres>35.,"four crossing and three field views")
	if not OS.get_environment("TALES34_SHOTS").is_empty() and DisplayServer.get_name()!="headless":
		verify(pictures==21,"complete profile sets")
	print("WOODLINE34 ",bridge_metres," m in campaign, ",field_metres," m after three field starts")
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("WOODLINE34 ",checks," checks ",pictures," shots ",failures," failures")
	quit(int(not failures.is_empty()))
