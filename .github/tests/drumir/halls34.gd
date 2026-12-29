extends "wells34.gd"

const Streets=preload("res://districts/streets.gd")
const Hall=preload("res://districts/halls34.gd")
const Nav=preload("res://journey/navigation.gd")
const IDS=[2,3,5,6,8,9]

var outlines:={}
var titles:=[]
var peak:=0
var completed:=0
var panels:=0

func _switch(q:int):
	set_meta(&"sculpt24",q)
	call_group(&"sculpt24",&"refit_sculpt24")

# Orthographic silhouette sampled on the actual working furniture. Ignore
# colour and small trim. A reskinned table must fail this comparison.
func _outline(vertices:PackedVector3Array)->PackedInt32Array:
	var bins:=PackedInt32Array()
	bins.resize(32)
	for p in vertices:
		if p.y<.097:continue
		var x:=absf(p.x)-3.
		if x<0. or x>3.3:continue
		var index:=(0 if p.x<0 else 8)+(16 if p.z>2.35 else 0)+clampi(int(x*2.42),0,7)
		bins[index]=maxi(bins[index],roundi(p.y*4.))
	return bins

func _plan(nav,sites:Dictionary,keys:Array,start:Vector2,vertices:PackedVector3Array):
	for key in keys:
		var dest:Vector2=sites[key]
		var walk:PackedVector2Array=nav.plan(start,dest,.35)
		verify(not walk.is_empty() and walk[-1].is_equal_approx(dest),"unreachable "+key)
		for p in walk:
			verify(nav.clear(start,p,.35),"through obstacle "+key)
			start=p
		var clear:=true
		for v in vertices:
			if v.y>.1 and v.y<2.06 and Vector2(v.x,v.z).distance_to(dest)<.457:
				clear=false
				break
		verify(clear,"obstruction around "+key)

func _fixture(id:int,inn:bool):
	_switch(0)
	var district:=Streets.new()
	var place:=Node3D.new()
	root.add_child(place)
	var data:=district.interior(place,id,"inn") if inn else district.city(place,id)
	var original:Array=data.walls.duplicate()
	var local=place.get_node("Halls34")
	verify(local and not local.visible and local.batch==null,"Retro allocation")
	verify(local.original.size()==(5 if inn else 0),"restorable objects")
	for mesh in local.original:verify(mesh.is_visible_in_tree(),"original furniture")
	_switch(2)
	verify(local.visible and local.get_child_count()==1,"one batch")
	var model:MeshInstance3D=local.batch
	var mesh:=model.mesh
	verify(model.material_override==district._material._material and not model.cast_shadow,"shared cut and shadow cost")
	verify(mesh.get_surface_count()==1,"one surface")
	var a:=mesh.surface_get_arrays(0)
	var vertices:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
	var triangles:int=a[Mesh.ARRAY_INDEX].size()/3
	verify(triangles<8200 and triangles>300,"budget "+str(id)+" / "+str(inn)+" "+str(triangles))
	peak=maxi(peak,triangles)
	var valid:=true
	for n in vertices.size():
		var normal:Vector3=a[Mesh.ARRAY_NORMAL][n]
		if not normal.is_normalized() or not vertices[n].is_finite():
			valid=false
			break
	verify(valid,"finite geometry "+str(id))
	var nav:=Nav.new()
	nav.setup(data)
	var sites:={}
	for site in data.sites:sites[site.key]=site.pos
	if inn:
		var silhouette:=_outline(vertices)
		var minimum:=32
		for old in outlines:
			var diff:=0
			for j in silhouette.size():
				if silhouette[j]!=outlines[old][j]:diff+=1
			minimum=mini(minimum,diff)
			verify(diff>=9,"silhouette too close "+str([id,old,diff]))
		outlines[id]=silhouette
		verify(data.title==Hall.NAMES[id] and data.title not in titles,"inn name")
		titles.append(data.title)
		var fits:=true
		var height_max:=0.
		for v in vertices:
			height_max=maxf(height_max,v.y)
			if v.y<=.099:continue
			var p:=Vector2(v.x,v.z)
			var covered:=false
			for wall:Rect2 in data.walls:
				if wall.grow(.291).has_point(p):
					covered=true
					break
			if not covered:fits=false
		verify(fits and height_max<3.414,"fits existing bays "+str(id))
		sites.guest=Vector2(-2.39,.68)
		sites.patron=Vector2(2.54,.48)
		_plan(nav,sites,["inn","guest","patron","exit"],data.start,vertices)
		print("HALLS34 ",id," ",data.title," triangles ",triangles," height ",height_max," min silhouette difference ",minimum)
	else:
		_plan(nav,sites,["landmark","inn","dungeon","exit"],data.start,vertices)
		print("HALLS34 ",id," ",data.title," triangles ",triangles)
	for q in [3,1,0,2,3]:
		_switch(q)
		verify(local.visible==(q>=2) and local.batch.mesh==mesh,"reuse after switch")
		if inn:
			var floor_mat:ShaderMaterial=place.get_node("Paving").material_override
			var preset:Array=Hall.FINISH[id] if q>1 else local.previous
			for j in 3:verify(floor_mat.get_shader_parameter(["flags","bumps","dust"][j])==preset[j],"floor restored")
			verify(local.lights.size()==2,"light budget")
			for j in 2:
				var expected:Color=Hall.FINISH[id][j+3] if q>1 else local.light_hues[j]
				verify(local.lights[j].light_color.is_equal_approx(expected),"light restored")
		for part in local.original:verify(part.visible==(q<2),"furniture swaps atomically")
		verify(data.walls==original,"fixed contact plan")
	place.free()
	completed+=1

func _interact(key:String,page:String):
	await menu("guide_walk:"+key)
	for i in 900:
		if g.page!="" or not failures.is_empty():break
		frame()
	verify(l.near(key) and g.page==page,"activation "+key)
	panels+=1

func _live():
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://halls34_%d.cfg"%Time.get_ticks_usec()
	shots=OS.get_environment("HALLS34_SHOTS")
	root.disable_3d=true
	await start()
	l=g.locals
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:
		await button(key)
	for id in IDS:
		if not failures.is_empty():break
		# Isolated entrances. Walk from there using the same guide as a player.
		l.enter(id,"city")
		await process_frame
		verify(l.kind=="city" and l.region==id and l.root.has_node("Halls34/Carving"),"square active")
		await shot("%02d-square"%id)
		await _interact("landmark","district")
		verify(l.guide=="landmark","monument")
		await button("guide_back")
		await _interact("citizen2","life")
		verify(g.life.greeting==Hall.SAY[id],"street story")
		await button("life_back")
		await visit("inn")
		verify(l.kind=="inn" and l.region==id and l.root.has_node("Halls34/Carving"),"hall active")
		await shot("%02d-hall"%id)
		await _interact("inn","life")
		verify(g.life.city==id and g.life.page=="inn","innkeeper service")
		await button("life_back")
		await shot("%02d-counter"%id)
		await visit("exit")
		verify(l.kind=="city" and l.region==id and l.near("inn"),"return from "+str(id))
		await shot("%02d-door"%id)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func run():
	_switch(3)
	for id in IDS:
		for other in ["house","temple","market","castle","cellar","forge"]:
			var room:=Node3D.new()
			root.add_child(room)
			Streets.new().interior(room,id,other)
			verify(not room.has_node("Halls34"),"only remodel the inn")
			room.free()
	for id in IDS:
		_fixture(id,false)
		_fixture(id,true)
	verify(outlines.size()==6 and completed==12,"all 12 areas")
	if failures.is_empty():await _live()
	verify(panels==18,"all HUD activations")
	if not shots.is_empty() and DisplayServer.get_name()!="headless":verify(captured==24,"all requested views")
	print("HALLS34 areas ",completed," peak ",peak," checks ",checks," steps ",steps," taps ",taps," captures ",captured," failures ",failures)
	quit(int(not failures.is_empty()))
