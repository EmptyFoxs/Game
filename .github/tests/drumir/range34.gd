extends "world34.gd"
# All open-world road edges, in both directions. Survey actual streamed
# content. Each strip has two shoulders and two bands beyond them. Topology
# and photographs are separate checks, these are not 36 walking playthroughs.
const Road=preload("res://bank34/roads.gd")
const Beds=preload("res://bank34/patches34.gd")
const Pasture=preload("res://bank34/pasture.gd")
const DIR:=[Vector2i.RIGHT,Vector2i.LEFT,Vector2i.DOWN,Vector2i.UP]
const ACROSS:=[2.48,5.55,9.75,14.5]
var districts:={}
var strips:={}
var reasons:={}
var terrain_cells:=0
var exposed:=0
var fresh_gaps:=0
var restored:=0
var far_restored:=0
var marks:=0
var worst:=0
var pictures:=0
var windows:=0
var gaps:=0
var pairs:=0
var maxima:=[0,0,0,0]
var tier_counts:=[0,0,0,0]
var added:=0
var new_in_hubs:=0

# DEV41, one patch in metres, three visible profiles. Count each 2 cm
# square once even where many blades overlap. This is a geometry check,
# not a screenshot or a measurement of a rendered world or device.
const BED_SAMPLES:={
	2:[264,412,562],3:[339,475,599],5:[344,447,581],6:[149,227,289],
	8:[464,572,712],9:[275,488,513],11:[229,366,465],12:[309,436,572],
	13:[625,872,1050],14:[160,290,430],16:[167,334,334],17:[168,191,215]}

# DEV42 remaining districts. Keep the two baselines independent.
const OUTER_SAMPLES:={
	0:[193,283,369],1:[433,635,724],4:[225,436,617],7:[75,112,137],
	10:[189,254,315],15:[505,599,599],18:[329,343,348],19:[420,531,622],
	20:[372,671,744],21:[213,402,559],22:[182,368,471],23:[471,568,663],
	24:[403,605,752],25:[373,663,675],26:[191,395,594],27:[236,466,677],
	28:[249,370,486],29:[450,733,941],30:[205,341,409],31:[140,232,324],
	32:[234,452,633],33:[301,412,490],34:[452,524,524],35:[143,248,331]}

func canopy_cells(mesh:Mesh)->int:
	var seen:={}
	var pts:=mesh.get_faces()
	for i in range(0,pts.size(),3):
		var a:=Vector2(pts[i].x,pts[i].z)*50.
		var b:=Vector2(pts[i+1].x,pts[i+1].z)*50.
		var c:=Vector2(pts[i+2].x,pts[i+2].z)*50.
		if absf((b-a).cross(c-a))<.00001:continue
		var lo:=a.min(b).min(c).floor()
		var hi:=a.max(b).max(c).ceil()
		for y in range(int(lo.y),int(hi.y)):
			for x in range(int(lo.x),int(hi.x)):
				if Geometry2D.point_is_inside_triangle(Vector2(x+.5,y+.5),a,b,c):seen[Vector2i(x,y)]=true
	return seen.size()

# Test the new leaf families in isolation. A disconnected wing or frost
# sheet may still pass projected-area checks. Follow shared positions
# through material seams and require the same wind coordinate on each.
func connected_leaf(beds,id:int):
	beds._s=SurfaceTool.new()
	beds._s.begin(Mesh.PRIMITIVE_TRIANGLES)
	match id:
		2,11,16,17:beds._needle(0,id)
		3,13:beds._fan(0,id)
		5,8,14:beds._sprout(0,id)
		6:beds._sedge_arch(0)
		9:beds._salt_fork(0)
		12:beds._husk(0,id)
		0,23,31:beds._spike(0,id)
		1:beds._wormwood(0)
		4,32:beds._fringe(0,id)
		7:beds._pear(3)
		10:beds._yucca(0)
		15:beds._shelf(0)
		18,24,27:beds._fan(0,id)
		19,30,34:beds._root(0,id)
		20,25,29:beds._rosette(0,id)
		21,26:beds._arc(0,true)
		22:beds._heather(0)
		28:beds._mint(0)
		33:beds._cane(0)
		35:beds._cypress(0)
	var mesh:ArrayMesh=beds._s.commit()
	var data:=mesh.surface_get_arrays(0)
	var pts:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var uv:PackedVector2Array=data[Mesh.ARRAY_TEX_UV]
	var linked:={}
	for j in pts.size():
		if id in [19,30]:
			verify(uv[j]==Vector2(2.,0.),"burnt limbs stay rigid "+str(id))
		else:
			verify(uv[j].x>=10. and uv[j].x<=12. and absf(uv[j].y-maxf(pts[j].y,0.))<.001,"joint wind "+str(id))
		if pts[j].y<0.:linked[pts[j]]=true
	var old_size:=-1
	while old_size!=linked.size():
		old_size=linked.size()
		for j in range(0,pts.size(),3):
			if linked.has(pts[j]) or linked.has(pts[j+1]) or linked.has(pts[j+2]):
				for k in 3:linked[pts[j+k]]=true
	verify(linked.has_all(Array(pts)),"all foliage connected to a rooted stem "+str(id))

func shape_budget():
	var maker:=Beds.new()
	var signatures:=[]
	var samples:=Vector3i.ZERO
	var faces:=Vector3i.ZERO
	var vertices:=Vector3i.ZERO
	var outer:=Vector3i.ZERO
	var outer_faces:=Vector3i.ZERO
	var outer_vertices:=Vector3i.ZERO
	for id in 36:
		verify(BED_SAMPLES.has(id)!=OUTER_SAMPLES.has(id),"one canopy baseline "+str(id))
		connected_leaf(maker,id)
		var last:=0
		for q in [1,2,3]:
			var mesh:=maker._bed(id,q)
			var data:=mesh.surface_get_arrays(0)
			var count:int=mesh.surface_get_array_index_len(0)/3
			verify(mesh.get_surface_count()==1 and count>=last and count*Beds.CAP[id]<=7500,"budget "+str([id,q,count]))
			last=count
			if BED_SAMPLES.has(id):
				var cells:=canopy_cells(mesh)
				verify(cells>BED_SAMPLES[id][q-1],"expanded canopy "+str([id,q,cells]))
				samples[q-1]+=cells
				faces[q-1]+=count
				vertices[q-1]+=mesh.surface_get_array_len(0)
			else:
				var cells:=canopy_cells(mesh)
				verify(cells>OUTER_SAMPLES[id][q-1],"expanded outer canopy "+str([id,q,cells]))
				outer[q-1]+=cells
				outer_faces[q-1]+=count
				outer_vertices[q-1]+=mesh.surface_get_array_len(0)
			var box:=mesh.get_aabb()
			verify(box.position.y<0. and box.end.y<.85 and maxf(box.size.x,box.size.z)<1.24,"mesh bounds "+str([id,q,box]))
			for n:Vector3 in data[Mesh.ARRAY_NORMAL]:
				if not n.is_finite() or absf(n.length()-1.)>.01:verify(false,"invalid normal "+str(id))
			if q==3:
				var signature:=hash(data[Mesh.ARRAY_VERTEX])
				verify(not signatures.has(signature),"distinct silhouette "+str(id))
				signatures.append(signature)
	verify(signatures.size()==36,"all regional variants")
	for j in 3:
		verify(faces[j]<=[246,367,449][j] and vertices[j]<=[698,1037,1271][j],"W2/W3 mobile geometry")
		verify(outer_faces[j]<=[478,789,970][j] and outer_vertices[j]<=[1346,2215,2714][j],"outer mobile geometry")
	print("RANGE34 24 canopy samples ",outer," 2cm cells, faces ",outer_faces," vertices ",outer_vertices)
	print("RANGE34 12 canopy samples ",samples," 2cm cells, faces ",faces," vertices ",vertices)

func inspect(k:Vector2i,entry:Dictionary):
	var data:Array=entry.key
	var id:int=data[3]
	var fresh:=not id in Beds.FIRST
	var rows:Array=w.chunks[k].root.find_children("Outwash34","MultiMeshInstance3D",true,false)
	if data[5]:
		verify(rows.size()==1,"district growth "+str(id))
		districts[id]=entry.fill.size()
	if entry.fill.is_empty():
		verify(rows.is_empty(),"no empty renderer")
		return
	verify(rows.size()==1,"single ground batch")
	if rows.size()!=1:return
	var row=rows[0]
	var count:int=entry.fill.size()
	marks+=count
	if fresh:
		added+=count
		if data[5]:new_in_hubs+=count
	verify(count<=Beds.CAP[id] and row.multimesh.instance_count==count and not row.cast_shadow,"mobile instances")
	verify(row.material_override==row.get_parent().material_override,"shared weather and wind")
	for q in [1,0,3,2,3]:
		w.scenery.quality=q
		w.scenery.update_detail({k:w.chunks[k]})
		verify(row.is_visible_in_tree()==(q>0),"quality toggle "+str(q))
		if q==0:continue
		var drawn:int=row.multimesh.visible_instance_count
		var cost:int=drawn*row.multimesh.mesh.surface_get_array_index_len(0)/3
		verify(drawn==ceili(count*[0.,.5,.82,1.][q]) and cost<=7500,"visible prefix and triangles")
		verify(row.visibility_range_end==(0. if fresh else row.get_parent().visibility_range_end),"range through streamed corners")
		maxima[q]=maxi(maxima[q],cost)
		tier_counts[q]=maxi(tier_counts[q],drawn)
	var cells:={}
	for items in entry.layout.values():
		for frame:Transform3D in items:
			var bin:=Vector2i(floori((frame.origin.x+24.)/1.6),floori((frame.origin.z+24.)/1.6))
			cells[bin]=true
	for item:Transform3D in entry.fill:
		var p:=Vector2(item.origin.x,item.origin.z)
		var at:Vector2=p+data[2]
		var slot:=Vector2i(floori((p.x+24.)/1.6),floori((p.y+24.)/1.6))
		verify(not cells.has(slot),"vacant bed "+str(at))
		cells[slot]=true
		verify(w.data.land(at) and absf(w.scenery.elevation(at)-item.origin.y)<.001,"on ground "+str(at))
		verify(Road.distance(p,data[7],data[8],data[5])>1.649,"tread "+str(at))
		if fresh:
			var centre:=Vector2(slot)*1.6-Vector2(23.2,23.2)
			verify(maxf(absf(p.x-centre.x),absf(p.y-centre.y))<=.521,"spacing")
		for place:Vector2 in data[9]:
			if p.distance_squared_to(place)<1.209:verify(false,"occupied site "+str(at))
		for b:Vector3 in data[10]:
			if p.distance_to(Vector2(b.x,b.y))<b.z+.229:verify(false,"solid "+str(at))
		for bridge:Transform3D in data[11]:
			var deck:=bridge.affine_inverse()*Vector3(p.x,0.,p.y)
			if absf(deck.x)<1.37 and absf(deck.z)<3.77:verify(false,"bridge "+str(at))

# Explain gaps by actual geometry at their centre. Nearby blockers alone
# are not a reason to mark an otherwise dry window as filled.
func cause(p:Vector2,entry:Dictionary)->String:
	if entry.is_empty():return "sea"
	var data:Array=entry.key
	var at:Vector2=p+data[2]
	if not w.data.land(at):return "sea"
	if Road.distance(p,data[7],data[8],data[5])<1.65:return "junction"
	if data[4] in [0,4,5,6,8,9] and (not data[5] or p.length()>17.):
		if absf(p.y-w.scenery._river(p.x))<(3.85 if data[4]==9 else 1.88):return "stream"
	if data[3]==10:
		var rel:Vector2=at-w.data.center(10)
		if absf(rel.y-w.scenery.relief.channel(rel.x))<1.73:return "channel"
	if Pasture.Workshop.clip_grass(at) or Pasture.Pier.clear_at(at):return "yard"
	for pt:Vector2 in data[9]:
		if p.distance_squared_to(pt)<1.21:return "site"
	for b:Vector3 in data[10]:
		if p.distance_to(Vector2(b.x,b.y))<b.z+.23:return "solid"
	for bridge:Transform3D in data[11]:
		var deck:=bridge.affine_inverse()*Vector3(p.x,0.,p.y)
		if absf(deck.x)<1.37 and absf(deck.z)<3.77:return "deck"
	if data[1].normal((roundi(p.y*.5)+13)*27+roundi(p.x*.5)+13).y<.81:return "slope"
	return "open"

func survey(k:Vector2i,d:int,entry:Dictionary):
	var axis:=Vector2(DIR[d])
	var side:=Vector2.DOWN if d<2 else Vector2.RIGHT
	var edge:float=w.scenery.roads.edges(k)[d]
	var hub:bool=k in w.data.CELLS
	var start:=[]
	var before:=PackedByteArray()
	var after:=PackedByteArray()
	before.resize(48)
	after.resize(48)
	for i in 6:
		var u:=13.+2.*i
		start.append(axis*u+side*Road.bend(u,edge,hub))
	if not entry.is_empty():
		for group in entry.layout.values()+[entry.fill]:
			var is_new:bool=is_same(group,entry.fill) and not entry.key[3] in Beds.FIRST
			for frame:Transform3D in group:
				var at:=Vector2(frame.origin.x,frame.origin.z)
				var along:=at.dot(axis)
				if along<12.:continue
				var i:=floori((along-12.)*.5)
				var across:=at.dot(side)-side.dot(start[i])
				var dist:=absf(across)
				if dist>=17.:continue
				var band:=0 if dist<3.6 else 1 if dist<7.5 else 2 if dist<12. else 3
				var n:=(8*i)+band+(4 if across<0 else 0)
				after[n]=1
				if not is_new:before[n]=1
	var misses:={}
	for n in 48:
		windows+=1
		if before[n]:continue
		var band:=n%4
		var p:Vector2=start[n>>3]+side*ACROSS[band]*(-1. if n%8>=4 else 1.)
		var why:=cause(p,entry)
		if why=="open":
			exposed+=1
			if after[n]:
				restored+=1
				if band>=2:far_restored+=1
		if after[n]:continue
		reasons[why]=int(reasons.get(why,0))+1
		if why!="open":continue
		gaps+=1
		if entry.key[3] not in Beds.FIRST:fresh_gaps+=1
		print("RANGE34 open ",entry.key[3]," at ",p+entry.key[2]," band ",band)
		misses[n]=p+Vector2(k)*48.
		if misses.has(n-8):
			print("RANGE34 open pair ",misses[n-8]," ",misses[n]," band ",band)
			pairs+=1
	strips[[k,d]]=misses

func roads():
	for old in w.chunks.values():
		for id in old.ids:w.objs.erase(id)
		old.root.free()
	w.chunks.clear()
	var cells:Dictionary=w.scenery.roads.cells
	for k in cells:
		w.scenery.pasture.recent.clear()
		w.build_chunk(k)
		var entry:Dictionary={}
		if not w.scenery.pasture.recent.is_empty():
			entry=w.scenery.pasture.recent.values()[0]
			inspect(k,entry)
			terrain_cells+=1
		for d in 4:
			if int(cells[k])&(1<<d):survey(k,d,entry)
		for id in w.chunks[k].ids:w.objs.erase(id)
		w.chunks[k].root.free()
		w.chunks.erase(k)
	for code in strips:
		var k:Vector2i=code[0]
		var d:int=code[1]
		if d%2==1:continue
		var next:=[k+DIR[d],d+1]
		verify(strips.has(next),"both sides of seam "+str(code))
		for n in range(40,48):
			if strips[code].has(n) and strips[next].has(n):
				print("RANGE34 seam pair ",strips[code][n]," ",strips[next][n]," band ",n%4)
				pairs+=1
	print("RANGE34 hubs ",districts," added=",added," in hubs=",new_in_hubs)
	print("RANGE34 ",terrain_cells," land cells, ",marks," roots, peak instances ",tier_counts," peak triangles ",maxima)
	print("RANGE34 ",windows," windows, ",strips.size()/2," seams, open ",exposed," restored ",restored," including far ",far_restored," remaining ",gaps," pairs ",pairs," ",reasons)
	verify(districts.size()==36 and windows==187*2*48,"W1 through W6")
	verify(restored>=40 and far_restored>=20 and added>=8000,"new dry cover")
	verify(fresh_gaps==0 and pairs==0 and gaps<=20,"no paired dry gaps or new unfilled strips")

# Distinct fixture starts, then a real phone-stick approach. Each pair
# keeps the same game camera and actor, hiding only the new second layer.
# One long field, verge, dry ruin, wood or estuary per fixture.
const LOOK:={
	0:Vector2(-6,11),1:Vector2(351,51),4:Vector2(-201,66),
	8:Vector2(650,156),9:Vector2(-240,159),16:Vector2(-157,-190),
	19:Vector2(674,-271),21:Vector2(-449,229),26:Vector2(-266,437),
	28:Vector2(76,39),33:Vector2(436,82),35:Vector2(413,391)}
var walked:=0.
var views:=0

func photo(label:String):
	var out:=OS.get_environment("TALES34_SHOTS")
	if out.is_empty() or DisplayServer.get_name()=="headless":return
	root.disable_3d=false
	g.hud.queue_redraw()
	for j in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	verify(image.save_webp(out.path_join("range-"+label+".webp"),false,.93)==OK,"capture "+label)
	root.disable_3d=true
	pictures+=1

func shot_pair(id:int):
	var target:Vector2=LOOK[id]
	w.enter(target)
	await process_frame
	var here:Vector2=w.pos()
	var q:=1+views%3
	g.quality=q
	g.display16.shadow_mode=(views/3)%3
	g.tune_rendering()
	verify(g.detail_quality()==q and g.sun.shadow_enabled==(g.display16.shadow_mode!=0),"independent shadows")
	var zoom:=4 if views%2==0 else 1
	for j in posmod(zoom-g.zoom_mode,g.ZOOM.size()):g.command("zoom")
	g.update_camera(2.)
	var axis:=Vector2.ZERO
	for d:Vector2i in DIR:
		var dest:=here+Vector2(d)*2.7
		if w.clear(here,dest,.41) and w.data.land(dest):
			axis=Vector2(d)
			break
	verify(not axis.is_zero_approx() and here.distance_to(target)<3.,"dry approach "+str([id,here]))
	for frame in 20:
		if frame%4==0:drive(axis)
		var before:Vector2=w.pos()
		g.step(DT)
		verify(before.distance_to(w.pos())<.47 and g.page=="","walk on camera "+str(id))
	drive(Vector2.ZERO)
	var metres:=here.distance_to(w.pos())
	walked+=metres
	verify(metres>.44 and w.data.land(w.pos()) and g.hud.touch,"phone stick "+str(id))
	g.update_camera(2.)
	var eye:Transform3D=g.camera.global_transform
	var in_view:=0
	var touched:=[]
	for k in w.chunks:
		var key:int=w.SEED+(k.x+27)*901+(k.y+27)*82117
		var rows:Array=w.chunks[k].root.find_children("Outwash34","MultiMeshInstance3D",true,false)
		for row in rows:
			if row.get_meta("area34") in Beds.FIRST:continue
			touched.append(row)
			if row.get_meta("area34")!=id:continue
			if not w.scenery.pasture.recent.has(key):continue
			var data:Dictionary=w.scenery.pasture.recent[key]
			for i in row.multimesh.visible_instance_count:
				var foot:Vector3=row.global_transform*data.fill[i].origin
				if not g.camera.is_position_in_frustum(foot) or foot.distance_to(g.hero.position)>10.:continue
				var uv:Vector2=g.camera.unproject_position(foot)/g.hud.size
				if Rect2(.17,.18,.63,.62).has_point(uv):in_view+=1
	verify(in_view>=1,"new layer in camera "+str(id))
	print("RANGE34 lens ",id," ",w.pos()," q ",q," sh ",g.display16.shadow_mode," in frustum ",in_view," walked ",snappedf(metres,.01))
	for obj in touched:obj.hide()
	await photo("%02d-before"%id)
	for obj in touched:obj.show()
	await photo("%02d-after"%id)
	verify(g.camera.global_transform==eye,"comparison did not reframe")
	views+=1

func gallery():
	for id in LOOK:await shot_pair(id)
	verify(views==12,"twelve phone views")
	if not OS.get_environment("TALES34_SHOTS").is_empty() and DisplayServer.get_name()!="headless":
		verify(pictures==24,"full pairs")
	print("RANGE34 ",views," approaches, total ",snappedf(walked,.01)," m")

# Three real exits across the same 4-way cell corner, then a return.
# Stream forward and check old GPU nodes disappear, cached transforms
# reproduce exactly and no downscaled tier blinks off at the seam.
func corner():
	var cross:=Vector2(24.,24.)
	var delta:=Vector2(2.25,2.25)
	var start_at:=cross-delta
	w.enter(start_at)
	await process_frame
	var cell:Vector2i=w.cell(start_at)
	var k:=cell-Vector2i.ONE
	var key:int=w.SEED+(k.x+27)*901+(k.y+27)*82117
	var first:Dictionary=w.scenery.pasture.recent[key]
	var count:=0
	var meter:=0.
	var marker:=false
	for visit in 3:
		g.quality=visit+1
		g.display16.shadow_mode=visit
		g.tune_rendering()
		for j in posmod(4-g.zoom_mode,g.ZOOM.size()):g.command("zoom")
		g.update_camera(2.)
		var old:WeakRef=weakref(w.chunks[k].root)
		for dest:Vector2 in [cross+delta,start_at]:
			for i in 160:
				var before:Vector2=w.pos()
				if before.distance_to(dest)<.31:break
				if i%3==0:
					g.update_camera(DT*3.)
					drive(before.direction_to(dest))
				g.step(DT)
				var moved:=before.distance_to(w.pos())
				meter+=moved
				verify(moved<.47 and g.page=="","corner motion")
			drive(Vector2.ZERO)
			for i in 12:g.step(DT)
			g.update_camera(1.)
			await process_frame
			await process_frame
			print("RANGE34 corner at ",w.pos()," cell ",w.cell(w.pos())," wanted ",dest," health ",g.hp," chunks ",w.chunks.size())
			if w.pos().distance_to(dest)>1.2:
				verify(false,"corner walker stopped "+str(w.pos()))
				return
			verify(w.chunks.size()==9 and w.scenery.pasture.recent.size()<=Pasture.CACHE_SIZE,"3 by 3 stream")
			var faces:=0
			for town in w.chunks.values():
				for row in town.root.find_children("Outwash34","MultiMeshInstance3D",true,false):
					var mesh:Mesh=row.multimesh.mesh
					faces+=row.multimesh.visible_instance_count*mesh.surface_get_array_index_len(0)/3
			worst=maxi(worst,faces)
			verify(faces<=67500 and faces>0,"3x3 mesh budget")
			if dest!=start_at:
				verify(not w.chunks.has(k) and old.get_ref()==null,"retired streamed root")
				marker=true
			else:
				verify(marker and w.chunks.has(k),"streamed back")
				var next:Dictionary=w.scenery.pasture.recent[key]
				verify(next.fill==first.fill,"same regrown patches")
				marker=false
				count+=1
	verify(count==3 and meter>25.,"corner returns")
	print("RANGE34 repeated ",count," corners by stick, ",snappedf(meter,.01),"m, maximum triangles in loaded 3x3 ",worst)

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://range34_%d.cfg"%Time.get_ticks_usec()
	shape_budget()
	await start()
	g.draft.preset()
	g.command("enter")
	g.display16.adaptive=false
	g.quality=3
	g.tune_rendering()
	g.command("world_open")
	await corner()
	await gallery()
	roads()
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("RANGE34 ",checks," checks ",pictures," shots ",failures.size()," failures")
	quit(int(not failures.is_empty()))
