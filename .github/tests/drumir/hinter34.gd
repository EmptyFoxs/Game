extends "woodline34.gd"

const AREAS:=[1,6,7,9,10,21,28]
const Geo=preload("res://wild/geo.gd")
var census:={}
var opened:={}
var plain:={}
var empty:={}
var blind:={}
# Observe the two CPU arrays at the planner boundary, before the renderer
# discards its headless buffers. Only the reference lives in this test.
class Snapshot extends Beds:
	var before:={}
	var micros:=[]
	func advance(draw:Dictionary,fill:Array,s,cover,special:Array,blocks:Array,bridges:Array)->Dictionary:
		before[s._world]=[draw,fill.duplicate()]
		var start:=Time.get_ticks_usec()
		var current:=super.advance(draw,fill,s,cover,special,blocks,bridges)
		micros.append(Time.get_ticks_usec()-start)
		return current

	func previous(id:int,q:int)->ArrayMesh:
		_s=SurfaceTool.new()
		_s.begin(Mesh.PRIMITIVE_TRIANGLES)
		match id:
			1:
				for i in q+1:_spray(i,Color("9eac83"),.44,.16)
				if q>=2:_plume(0)
			6:
				for i in mini(q,2):_cattail(i,false)
				for i in q+1:_rush(i)
			7:
				var a:=BED+UP*.237+Vector3.RIGHT*.036
				_pad(BED,a,.094,Color("678752"))
				_pad(a-UP*.08,a+UP*.12-Vector3.RIGHT*.114,.068,Color("85a455"))
				if q>=2:_pad(a-UP*.11,a+UP*.09+Vector3.RIGHT*.15,.056,Color("89a960"))
				if q==3:_thorn(0)
			9:
				for i in q:_joint(i)
				for i in mini(q,2):_crust(i,Color("ded5b9"))
			10:
				for i in q:_flake(i,true)
				for i in q+1:_spear(i,.71)
			21:
				for i in q:_reed(i,"kelp")
				for i in mini(q,2):_reed(i+1,"rye")
			28:
				for i in q+1:_disk(i,"mint")
				for i in mini(q,2):_flower(i)
		_s.index()
		return _s.commit()

var probe:=Snapshot.new()
var regions:=AREAS
var caption:="HINTER34"
var stamp:="hinter"
var soil_switch:="hinter34"
var projection_gain:=1.3
var extra_views:=[1,9]
var old_mesh:={}
var restored34:=Vector3i.ZERO
var total34:=0
var full_count:=0
var offgrid_before:=Vector3i.ZERO
var offgrid_now:=Vector3i.ZERO
var offgrid_count:=0
var probe_count:=0
var left_then:=Vector3i.ZERO
var left_now:=Vector3i.ZERO
var field_count:=0
var pair_count:=0
var projected:=[0.,0.,0.,0.]
var projected_then:=[0.,0.,0.,0.]
var original_cost:=[0,0,0,0]
var now_cost:=[0,0,0,0]

func _area(mesh:ArrayMesh)->float:
	var f:=mesh.get_faces()
	var a:=0.
	for k in range(0,f.size(),3):
		a+=absf((f[k+1]-f[k]).cross(f[k+2]-f[k]).y)*.5
	return a

func _meshes():
	for id in regions:
		for q in [1,2,3]:
			var old:=probe.previous(id,q)
			old_mesh[id*4+q]=old
			var after:=probe._bed(id,q)
			var then:=old.surface_get_array_index_len(0)/3
			var now:=after.surface_get_array_index_len(0)/3
			verify(now<=then and now*Beds.CAP[id]<=7500,"same or lower triangle count "+str([id,q,then,now]))
			verify(_area(after)>projection_gain*_area(old),"larger projected leaves "+str([id,q]))
			projected[q]+=_area(after)
			projected_then[q]+=_area(old)
			original_cost[q]+=then
			now_cost[q]+=now
			var radius:=0.
			for pt:Vector3 in after.get_faces():radius=maxf(radius,Vector2(pt.x,pt.z).length())
			verify(radius<.57,"footprint "+str([id,q,radius]))
	print(caption," triangles for ",regions.size()," patches ",original_cost," -> ",now_cost," projection excluding occlusion ",projected_then," -> ",projected)


func _slot(at:Vector3)->int:
	return floori((at.z+24.)/3.2)*16+floori((at.x+24.)/3.2)

func _dots(draw:Dictionary,fill:Array,offset:=Vector3.ZERO)->PackedInt32Array:
	var out:=PackedInt32Array()
	out.resize(256)
	for key in draw:
		var set34:Array=draw[key]
		for i in set34.size():
			out[_slot(set34[i].origin+offset)]|=7 if i<ceili(.34*set34.size()) else 6 if i<ceili(.73*set34.size()) else 4
	for i in fill.size():
		out[_slot(fill[i].origin+offset)]|=7 if i<ceili(.5*fill.size()) else 6 if i<ceili(.82*fill.size()) else 4
	return out

func _measure(k:Vector2i,entry:Dictionary):
	var data:Array=entry.key
	var id:int=data[3]
	if id not in regions:return
	if not census.has(id):
		census[id]=0
		plain[id]=0
		opened[id]=0
		empty[id]=Vector3i.ZERO
		blind[id]=Vector3i.ZERO
	census[id]+=1
	if not data[7]:plain[id]+=1
	var prev:Array=probe.before[data[2]]
	var prior:=_dots(prev[0],prev[1])
	var marks34:=_dots(entry.draw,entry.fill)
	# Offset the entire lattice by half a window so the result is not
	# restricted to the same 3.2 m samples used by the renderer.
	var b:=_dots(prev[0],prev[1],Vector3(1.6,0.,1.6))
	var a:=_dots(entry.draw,entry.fill,Vector3(1.6,0.,1.6))
	# Independent probe grid, not used for placement.
	var second_then:=_dots(prev[0],prev[1],Vector3(.7,0.,2.1))
	var second_now:=_dots(entry.draw,entry.fill,Vector3(.7,0.,2.1))
	for j in 256:
		if j%16 in [0,15] or j<16 or j>=240:continue
		var anchor:=Vector2(j%16,j/16)*3.2-Vector2(24.,24.)
		var point:=Vector2(j%16,j/16)*3.2-Vector2(23.1,24.5)
		if Road.distance(point,data[7],data[8],data[5])>=9. and cause(point,entry)=="open":
			probe_count+=1
			for q in 3:
				if not second_then[j]&(1<<q):left_then[q]+=1
				if not second_now[j]&(1<<q):left_now[q]+=1
		if Road.distance(anchor,data[7],data[8],data[5])<9. or cause(anchor,entry)!="open":continue
		offgrid_count+=1
		for q in 3:
			if not b[j]&(1<<q):offgrid_before[q]+=1
			if not a[j]&(1<<q):offgrid_now[q]+=1
	inspect(k,entry)
	for key in entry.draw:
		var same:={}
		for item in prev[0][key]:same[item]=true
		for item in entry.draw[key]:same.erase(item)
		verify(same.is_empty() and prev[0][key].size()==entry.draw[key].size(),"unchanged primary roots")
	verify(prev[1].size()==entry.fill.size(),"unchanged batch size")
	for code in 240:
		if code%16==15:continue
		var p:=Vector2(code%16,code/16)*3.2-Vector2(22.4,22.4)
		if Road.distance(p,data[7],data[8],data[5])<9. or cause(p,entry)!="open":continue
		opened[id]+=1
		for q in 3:
			if not prior[code]&(1<<q):empty[id][q]+=1
			if not marks34[code]&(1<<q):blind[id][q]+=1

func _verify_totals():
	verify(full_count>=130 and field_count>=95 and total34>21000 and restored34.x>1700,"large far-field sample")
	verify(offgrid_count>18000 and offgrid_now.x<20 and offgrid_now.y<10 and offgrid_now.z<5,"staggered windows")
	verify(probe_count>18000 and left_now.x*4<left_then.x*3 and left_now.y<left_then.y and left_now.z<=left_then.z,"independent stagger")

func _sweep():
	for old in w.chunks.values():
		for id in old.ids:w.objs.erase(id)
		old.root.free()
	w.chunks.clear()
	var cells:={}
	probe.micros.clear()
	var low:Vector2i=w.cell(w.data.LOW)
	var high:Vector2i=w.cell(w.data.HIGH)
	for z in range(low.y,high.y+1):
		for x in range(low.x,high.x+1):
			var k:=Vector2i(x,z)
			if w.data.region(Vector2(k)*48.) in regions:cells[k]=true
	for k in cells:
		w.scenery.pasture.recent.clear()
		probe.before.clear()
		w.build_chunk(k)
		if not w.scenery.pasture.recent.is_empty():_measure(k,w.scenery.pasture.recent.values()[0])
		for id in w.chunks[k].ids:w.objs.erase(id)
		w.chunks[k].root.free()
		w.chunks.erase(k)
	for id in regions:
		print(caption," id ",id," cells ",census[id]," without roads ",plain[id]," at >9m ",opened[id]," empty ",empty[id]," -> ",blind[id])
		restored34+=empty[id]-blind[id]
		total34+=opened[id]
		full_count+=census[id]
		field_count+=plain[id]
		verify(blind[id]==Vector3i.ZERO and empty[id].x>0,"no vacant open square "+str(id))
	var us:=probe.micros
	us.sort()
	_verify_totals()
	print(caption," ",field_metres," m in ",lenses.size()," separate approaches")
	print(caption," alternate ",probe_count," ",left_then," -> ",left_now)
	print(caption," staggered ",offgrid_count," ",offgrid_before," -> ",offgrid_now)
	print(caption," ",full_count," dry and wet cells, ",field_count," roadless. ",total34," open squares. Regained ",restored34,". Planner µs p50/p95 ",us[us.size()/2]," / ",us[floori(.95*us.size())])

# Each site is a separate stream fixture. The stick and collision checks
# control the last 20 steps. The two photos use a single live field clock.
const FIELDS:={1:Vector2(344,91),6:Vector2(138,-237),7:Vector2(49,255),
	9:Vector2(-292,194),10:Vector2(485,263),21:Vector2(-447,229),28:Vector2(91,93)}

var lenses:=FIELDS

func _showcase(id:int):
	var target:Vector2=lenses[id]
	w.enter(target)
	await process_frame
	for j in posmod(4-g.zoom_mode,g.ZOOM.size()):g.command("zoom")
	g.update_camera(2.)
	var from:Vector2=w.pos()
	var dir:=Vector2.ZERO
	for axis:Vector2i in DIR:
		var to:=from+Vector2(axis)*2.7
		if w.clear(from,to,.41) and w.data.land(to):
			dir=Vector2(axis)
			break
	verify(dir!=Vector2.ZERO and from.distance_to(target)<3.,"viable approach "+str([id,from]))
	for j in 20:
		if j%4==0:drive(dir)
		var prev:Vector2=w.pos()
		g.step(DT)
		verify(w.pos().distance_to(prev)<.47 and g.page=="","walk "+str(id))
	drive(Vector2.ZERO)
	g.update_camera(2.)
	var dist:=from.distance_to(w.pos())
	field_metres+=dist
	verify(dist>.45 and g.hud.touch and w.data.land(w.pos()),"touch "+str(id))
	var start_at:Vector2=w.pos()
	var key:Vector2i=w.cell(start_at)
	var chunk_data:Dictionary=w.scenery.pasture.recent[w.SEED+(key.x+27)*901+(key.y+27)*82117]
	var r:Array=chunk_data.key
	var d:=Road.distance(start_at-r[2],r[7],r[8],r[5])
	print(caption," lens ",id," point ",start_at," area ",r[3]," road ",d," links ",r[7]," metres ",dist)
	verify(d>=9. and r[3]==id,"far start "+str(id))
	g.hud.visible=false
	for q in [0,1,2,3]:
		grade(q)
		var rows:=[]
		var earth:=[]
		var sites:=0
		var far_sites:=0
		for k in w.chunks:
			var record:int=w.SEED+(k.x+27)*901+(k.y+27)*82117
			if not w.scenery.pasture.recent.has(record):continue
			var pack:Dictionary=w.scenery.pasture.recent[record]
			var district:int=pack.key[3]
			if district not in regions:continue
			var old:Array=probe.before[pack.key[2]]
			var top:Node3D=w.chunks[k].root
			var soil=top.get_node("Soil").material_override
			earth.append(soil)
			for row in top.find_children("*","MultiMeshInstance3D",true,false):
				var extra:bool=row.name=="Outwash34"
				if not extra and not str(row.name).begins_with("Road34_"):continue
				verify(row.is_visible_in_tree()==(q>0) and not row.cast_shadow,"quality toggle")
				if q==0:continue
				var kind:=String(row.name).trim_prefix("Road34_")
				var values:Array=pack.fill if extra else pack.draw[kind]
				var prev:Array=old[1] if extra else old[0][kind]
				var mesh:MultiMesh=row.multimesh
				verify(values.size()==prev.size() and prev.size()==mesh.instance_count,"fixed upload")
				rows.append([mesh,prev,values,mesh.mesh,old_mesh[district*4+q] if extra else mesh.mesh])
				if not extra or district!=id:continue
				for j in mesh.visible_instance_count:
					var p:Vector3=row.global_transform*values[j].origin
					var length34:=p.distance_to(g.hero.position)
					if length34>13. or not in_shot(p):continue
					sites+=1
					if length34>=6.:far_sites+=1
		if q==0:continue
		print(caption," shot ",id," q ",q," live patches ",sites," beyond 6 m ",far_sites)
		verify(sites>=2 and far_sites>0,"patches in view "+str([id,q,sites,far_sites]))
		if q!=1 and (q!=3 or id not in extra_views):continue
		var pose:Transform3D=g.camera.global_transform
		var clock_before:float=w.travel_time
		for prev in [true,false]:
			for row in rows:
				var buf:MultiMesh=row[0]
				buf.mesh=row[4] if prev else row[3]
				var arr:Array=row[1] if prev else row[2]
				for j in arr.size():buf.set_instance_transform(j,arr[j])
			for soil in earth:soil.set_shader_parameter(soil_switch,not prev)
			await photo(stamp+"-%02d-q%d-"%[id,q]+("before" if prev else "after"))
		verify(g.camera.global_transform==pose and w.pos()==start_at and clock_before==w.travel_time,"fixed comparison")
		pair_count+=1
	g.hud.visible=true

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://"+stamp+"34_%d.cfg"%Time.get_ticks_usec()
	await start()
	for key in ["class0","next","next","enter","world_open"]:await press(key)
	g.muted=true
	shape_budget()
	_meshes()
	w.scenery.pasture.patches=probe
	w.scenery.pasture.recent.clear()
	g.display16.adaptive=false
	for id in lenses:await _showcase(id)
	verify(pair_count==lenses.size()+extra_views.size() and field_metres>6.,"all views")
	if not OS.get_environment("TALES34_SHOTS").is_empty() and DisplayServer.get_name()!="headless":
		verify(pictures==2*pair_count,"complete pairs")
	_sweep()
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print(caption," ",checks," checks ",pictures," shots ",failures.size()," failures")
	quit(int(not failures.is_empty()))
