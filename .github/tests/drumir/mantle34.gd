extends SceneTree

# A fixed lineup on the normal bridge uses the game's bestiary, quality
# selector, rig and camera. This is a visual fixture, not a campaign route.
const FOES=preload("res://hunt/foes.gd")
const SHAPES=preload("res://foe28/crest.gd")
var g
var images:=0
var checks:=0
var failed:=[]
var peak:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func check(value:bool,title:String):
	checks+=1
	if not value and title not in failed:
		failed.append(title)
		printerr(title)

func snap(group:int,name:String):
	var folder:=OS.get_environment("TALES34_SHOTS")
	if DisplayServer.get_name()=="headless" or folder.is_empty():return
	root.disable_3d=false
	for i in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	var path:=folder.path_join("pack%02d-%s.webp"%[group,name])
	check(root.get_texture().get_image().save_webp(path,false,.94)==OK,path)
	images+=1
	root.disable_3d=true

func details(level:int):
	g.quality=level
	g.tune_rendering()

func contour(c):
	var mesh:ArrayMesh=c._trunk.mesh
	var indices:PackedInt32Array=mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX]
	var far:PackedByteArray=mesh.get("_surfaces")[0].lods[1]
	var near_count:=(indices.size()-far.size()/2)/3
	peak=maxi(peak,near_count)
	var data:=mesh.surface_get_arrays(0)
	var points:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array=data[Mesh.ARRAY_NORMAL]
	var offsets:PackedVector2Array=data[Mesh.ARRAY_TEX_UV]
	var valid:=true
	var right:=false
	var left:=false
	var rooted:=false
	var low:=1.
	var high:=0.
	for i in range(far.size()/2,indices.size(),3):
		var a:=indices[i]
		var b:=indices[i+1]
		var d:=indices[i+2]
		var area:=(points[b]-points[a]).cross(points[d]-points[a])
		var length:=offsets[a].length()
		valid=valid and area.is_finite() and area.length_squared()>1.e-16 and normals[a].is_normalized()
		left=left or minf(offsets[a].x,offsets[b].x)<-.075
		right=right or maxf(offsets[a].x,offsets[b].x)>.075
		rooted=rooted or length<.001
		low=minf(low,length)
		high=maxf(high,maxf(length,offsets[b].length()))
	var label:String=c._species
	check(valid and rooted and left and right and low<.001 and high<c._trunk.extra_cull_margin,label+" shape")
	check(mesh.get_surface_count()==1 and near_count>350 and near_count<=2688,label+" mobile budget "+str(near_count))
	check(c._crest28.get_shader_parameter("opening28")>.99,label+" signal")

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://mantle-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.command("enter")
	g.spawn_stage(0)
	g.panel("")
	g.display16.adaptive=false
	g.display16.shadow_mode=1
	g.hud.touch=true
	check(SHAPES.FORMS.size()==FOES.SPECIES.size(),"complete roster")
	await process_frame
	var at:=Vector2(0.,.3)
	var across:=Vector2(cos(g.YAW),-sin(g.YAW))
	var away:=Vector2(sin(g.YAW),cos(g.YAW))
	g.hero.position=g.floor_pos(at+away*3.2)
	for group in 7:
		for f in g.foes:f.node.free()
		g.foes.clear()
		details(0)
		var touch:=[]
		var classic:=[]
		for member in 3:
			var key:String=FOES.SPECIES[group*3+member]
			var p:=at+across*2.42*(member-1.)
			var f=g.spawn_enemy("knight",p.x,p.y)
			f.active=true
			g.trail.ai.configure(f,key,4)
			g.aim(f.node,(away-across*.34*(member-1.)).normalized())
			var c=f.node.creature
			c.update(.016,"attack",.46)
			touch.append(c.blade())
			classic.append(c._trunk.mesh)
		g.update_camera(1.)
		await snap(group,"retro")
		for level in [1,2,3,0,3]:
			details(level)
			for i in 3:
				var c=g.foes[i].node.creature
				check(c.blade()==touch[i] and g.display16.shadow_mode==1,c._species+" contact")
				if level<2:check(classic[i]==c._trunk.mesh and c._crest28==null,c._species+" classic")
				else:contour(c)
		g.update_camera(1.)
		await snap(group,"game")
		var focus:Vector3=g.floor_pos(at)+Vector3.UP*.99
		g.camera.position=focus+Vector3(away.x,.41,away.y)*7.55
		g.camera.look_at(focus)
		g.hud.hide()
		for f in g.foes:f.node.creature.update(.016,"idle",0.)
		await snap(group,"rest")
		for f in g.foes:f.node.creature.update(.016,"attack",.46)
		await snap(group,"attack")
		g.hud.show()
		for f in g.foes:
			var c=f.node.creature
			c.update(.016,"attack",.67)
			check(c._opening28<-.29,c._species+" release")
			c.update(.2,"idle",0.)
			check(c._opening28==0.,c._species+" no stale warning")
	print("MANTLE34 ",checks," checks, peak ",peak,", poses ",images," failures ",failed)
	quit(int(not failed.is_empty()))
