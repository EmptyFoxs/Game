extends "world34.gd"
# Only use the full campaign. Walk the crossing with the normal mobile
# controls. The outlying settlements below are separate streaming fixtures.
const Patches=preload("res://bank34/patches34.gd")
const Road=preload("res://bank34/roads.gd")
const Directions={2:Vector2.UP,3:Vector2.UP,7:Vector2.UP,10:Vector2.DOWN,11:Vector2.DOWN,13:Vector2.LEFT,18:Vector2.DOWN,23:Vector2.DOWN,25:Vector2.DOWN,30:Vector2.RIGHT}
var bend_shots:=OS.get_environment("BEND34_SHOTS")=="1"
var photos:=0
var samples:=0
var gaps:=0
var fixed:=0
var blocked:=0
var marks:=0
var peak:=0
var total:=0.
var passes:=0

func picture(key:String,update_view:=true):
	var out:=OS.get_environment("WELLS34_SHOTS")
	if out.is_empty() or DisplayServer.get_name()=="headless":return
	root.disable_3d=false
	if update_view:g.update_camera(1.)
	g.hud.queue_redraw()
	for j in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	verify(image.save_webp(out.path_join("fringe-"+key+".webp"),false,.93)==OK,"capture "+key)
	root.disable_3d=true
	photos+=1

func preset(q:int,sh:int):
	g.quality=q
	g.display16.shadow_mode=sh
	g.tune_rendering()
	verify(g.detail_quality()==q and g.sun.shadow_enabled==(sh!=0),"independent shadows")

func verge():
	var bank=g.abbey.get_node("Brink34")
	var old=g.abbey.get_node("Riverbank34")
	var meshes:={}
	for q in [1,0,2,3,1]:
		for shadow in 3:
			preset(q,shadow)
			verify(old.is_visible_in_tree()==(q>=2),"original bank "+str(q))
			for name in ["June","October","Wayside"]:
				var layer=bank.get_node(name)
				verify(layer.is_visible_in_tree()==(q>0 if name=="Wayside" else q==1),"tier "+name)
				verify(not layer.cast_shadow and layer.mesh.get_surface_count()==1,"draw budget")
				if meshes.has(name):verify(meshes[name]==layer.mesh,"reuse")
				meshes[name]=layer.mesh
	var faces:=0
	for id in Patches.CAP:
		var mesh:=Patches.new()._bed(id,3)
		verify(mesh.surface_get_array_index_len(0)/3*Patches.CAP[id]<=7500,"all sites capped "+str(id))
	for mesh in meshes.values():faces+=mesh.surface_get_array_index_len(0)/3
	verify(faces<22000,"two banks and hearth "+str(faces))
	# Check the real, reused phone mesh. A flat row or an empty shoulder
	# cannot pass based only on the grass density in the verge windows.
	var october:Array=meshes.October.surface_get_arrays(0)
	var points:PackedVector3Array=october[Mesh.ARRAY_VERTEX]
	var dye:PackedColorArray=october[Mesh.ARRAY_COLOR]
	var sway:PackedVector2Array=october[Mesh.ARRAY_TEX_UV]
	for shift:Vector2 in bank.BEND:
		var root_pos:=Vector2(Trail.center_x(shift.y)+shift.x,shift.y)
		var high:=0
		var low_tips:=0
		var copper:=0
		for j in points.size():
			var v:=points[j]
			if v.y<.12 or absf(sway[j].y-.61)>.01:continue
			var foot:=Vector2(v.x,v.z)
			if foot.distance_squared_to(root_pos)>1.21:continue
			verify(Trail.distance_m(foot)>1.25,"bending leaves outside the lane")
			high+=int(v.y>.34)
			low_tips+=int(v.y<.28)
			copper+=int(dye[j].r>dye[j].g*1.08)
		verify(high>0 and low_tips>0 and copper>0,"staggered autumn growth "+str([shift,high,low_tips,copper]))
	var arches:=PackedInt32Array([0,0])
	for vertex in meshes.Wayside.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if vertex.y<1.65:continue
		verify(not g.in_bounds(Vector2(vertex.x,vertex.z)),"portal outside play space")
		arches[int(vertex.z<0.)]+=1
	verify(arches[0]>20 and arches[1]>20,"two sheltered gates")
	for p in bank.feet:verify(absf(p.y)>6.5 and Trail.distance_m(p)>=1.119,"dry verge")
	var margins:=[INF,0.]
	for p in bank.runners:
		var meters:float=Trail.distance_m(p)
		verify(absf(p.y)>6.9 and meters>=1.079,"the edge stays clear of wheels and deck")
		margins[0]=minf(margins[0],meters)
		margins[1]=maxf(margins[1],meters)
	verify(margins[1]-margins[0]>.45,"grass shoulders break up in depth")
	var low:=999
	for side in [-1,1]:
		for direction in [-1,1]:
			for i in (7 if direction>0 else 9):
				var tally:=0
				for p in bank.feet:
					if p.y*direction<6.5+i*2. or p.y*direction>=8.5+i*2.:continue
					var across:float=(p.x-Trail.center_x(p.y))*side
					if across>0 and across<5.:tally+=1
				samples+=1
				low=mini(low,tally)
				verify(tally>0,"window "+str([side,direction,i]))
	print("FRINGE34 medium ",bank.feet.size()," roots, ",faces," triangles, ",samples," windows, min ",low)
	preset(1,0)

func near_terrain():
	await enter_trail(0)
	await press("meet")
	tick(390)
	await press("accept")
	fight(0)
	if g.page!="perks":return
	await press("gift0")
	verge()
	for i in 4:g.command("zoom")
	var path_here:Array=Trail.WALK.duplicate()
	var back:=path_here.duplicate()
	back.reverse()
	path_here.append_array(back.slice(1))
	for i in path_here.size():
		var p:Vector2=path_here[i]
		for j in 235:
			var from:Vector2=w.pos()
			if from.distance_to(p)<.4 or g.hp<=0 or g.page!="":break
			if j%4==0:
				g.update_camera(DT*4.)
				drive(from.direction_to(p))
				if g.hp<g.max_hp*.61 and g.cooldown[4]<=0.:skill(4)
			g.step(DT)
			var delta:float=from.distance_to(w.pos())
			total+=delta
			verify(delta<.52 and not w.active and g.in_bounds(w.pos(),.345),"real walking")
		drive(Vector2.ZERO)
		if not failures.is_empty():return
		verify(g.page=="" and g.hp>0 and w.pos().distance_to(p)<.45,"walk to "+str(p))
		if i in [0,1,5,7] or (bend_shots and i in [6,8]):
			var scene=g.abbey.get_node("Brink34")
			# Compare in one frame of simulation and at a fixed camera zoom.
			g.update_camera(1.)
			var pose:Transform3D=g.camera.global_transform
			var here:Vector2=w.pos()
			scene.hide()
			await picture("road-%d-before"%i,false)
			scene.show()
			await picture("road-%d-after"%i,false)
			verify(pose.is_equal_approx(g.camera.global_transform) and w.pos()==here,"same bend and camera on both frames")
		if i in [1,5]:
			var terraces=g.abbey.get_node("GnollHill")
			var soil:ShaderMaterial=terraces.get_node("Meadow").material_override
			var camera:Transform3D=g.camera.global_transform
			var here:Vector2=w.pos()
			soil.set_shader_parameter("ragged_bank34",false)
			await picture("edge-%d-before"%i,false)
			soil.set_shader_parameter("ragged_bank34",true)
			await picture("edge-%d-after"%i,false)
			verify(camera.is_equal_approx(g.camera.global_transform) and here==w.pos(),"hold camera and hero for paired ground frames")
		if i==7:
			preset(3,2)
			g.command("zoom")
			await picture("camp-ultra")
		if i==path_here.size()-1:await picture("cart-ultra")
		passes+=1
	verify(passes==15 and total>77.,"full campaign return")
	await press("pause")
	await press("home")
	await press("world_open")
	verify(w.active,"back on the continent")

func inspect_cell(k:Vector2i,id:int,hub:bool):
	var s=w.scenery
	var key:int=w.SEED+(k.x+27)*901+(k.y+27)*82117
	verify(s.pasture.recent.has(key),"retained "+str(k))
	if not s.pasture.recent.has(key):return
	var entry=s.pasture.recent[key]
	var data:Array=entry.key
	var edge:Vector4=data[8]
	var axis:Vector2=Directions[id]
	var side:=Vector2.RIGHT if axis.x==0. else Vector2.DOWN
	var d:=axis if hub else -axis
	var angle:=edge.x if d.x>0 else edge.y if d.x<0 else edge.z if d.y>0 else edge.w
	var town:Node=w.chunks[k].root
	var rows:=town.find_children("Outwash34","MultiMeshInstance3D",true,false)
	var got:int=entry.fill.size()
	if got>0:
		if rows.size()!=1:
			verify(false,"one live layer "+str(k))
			return
		var row=rows[0]
		verify(row.is_visible_in_tree() and not row.cast_shadow,"live details")
		verify(row.multimesh.instance_count==got and got<=Patches.LIMIT,"instance budget")
		marks+=got
		for item:Transform3D in entry.fill:
			var at:=Vector2(item.origin.x,item.origin.z)
			var global:Vector2=at+data[2]
			verify(w.data.land(global) and absf(s.elevation(global)-item.origin.y)<.001,"on land")
			verify(Road.distance(at,data[7],edge,data[5])>=1.649,"off track")
			for b:Vector3 in data[10]:
				if at.distance_to(Vector2(b.x,b.y))<b.z+.229:verify(false,"solid overgrown")
			for place:Vector2 in data[9]:
				if at.distance_to(place)<1.099:verify(false,"blocked objective")
		for q in [1,0,2,3]:
			s.quality=q
			s.update_detail({k:w.chunks[k]})
			verify(row.is_visible_in_tree()==(q>0),"switch in place")
			if q==0:continue
			var mesh:Mesh=row.multimesh.mesh
			var cost:int=row.multimesh.visible_instance_count*(mesh.surface_get_array_index_len(0)/3)
			verify(mesh.get_surface_count()==1 and cost<=7500,"triangle budget "+str(cost))
			peak=maxi(peak,cost)
	for n in 6:
		var u:=13.+2.*n if hub else -23.+2.*n
		var anchor:=axis*u+side*Road.bend(u,angle,hub)
		var tally:=[0,0,0,0]
		var diff:=[0,0,0,0]
		for group in entry.layout.values()+[entry.fill]:
			for frame:Transform3D in group:
				var offset:=Vector2(frame.origin.x,frame.origin.z)-anchor
				if absf(offset.dot(axis))>=1.:continue
				var x:=offset.dot(side)
				if absf(x)>=7.5:continue
				var index:=(0 if x<0 else 2)+(0 if absf(x)<3.6 else 1)
				if is_same(group,entry.fill):diff[index]+=1
				else:tally[index]+=1
		for j in 4:
			if tally[j]:continue
			var test:=anchor+side*(-1. if j<2 else 1.)*(2.48 if j%2==0 else 5.55)
			if not w.data.land(test+data[2]):continue
			gaps+=1
			if diff[j]:fixed+=1
			else:
				var rock:=false
				for b:Vector3 in data[10]:
					if test.distance_to(Vector2(b.x,b.y))<b.z+.23:rock=true
				if rock:blocked+=1
				print("FRINGE34 open ",id," ",test+data[2]," region ",data[3]," rock ",rock)

func field():
	for id in Directions:
		var dir:Vector2=Directions[id]
		var k:Vector2i=w.data.CELLS[id]
		w.enter(w.data.center(id)+dir*16.)
		await process_frame
		g.update_camera(1.)
		inspect_cell(k,id,true)
		inspect_cell(k+Vector2i(dir),id,false)
		var touched:Array=w.root.find_children("Outwash34","MultiMeshInstance3D",true,false)
		verify(touched.size()>0,"outlying land "+str(id))
		for obj in touched:obj.hide()
		await picture("%02d-before"%id)
		for obj in touched:obj.show()
		await picture("%02d-after"%id)
	print("FRINGE34 field ",marks," roots, ",fixed," of ",gaps," previously empty dry windows, peak ",peak," triangles")
	# New landmarks can change the number of windows that were empty before
	# verge plants. Require fixed coverage and a solid reason for every gap.
	verify(fixed>=18 and fixed+blocked==gaps,"all bare windows filled except actual rock")

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://fringe34_%d.cfg"%Time.get_ticks_usec()
	await start()
	for key in ["class0","next","next","enter"]:await press(key)
	g.muted=true
	g.display16.adaptive=false
	await near_terrain()
	if failures.is_empty():await field()
	if not OS.get_environment("WELLS34_SHOTS").is_empty() and DisplayServer.get_name()!="headless":
		verify(photos==(38 if bend_shots else 34),"complete comparisons")
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("FRINGE34 ",checks," checks ",snappedf(total,.1),"m ",photos," shots, ",failures.size()," errors")
	quit(int(not failures.is_empty()))
