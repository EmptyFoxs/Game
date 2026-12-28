extends SceneTree

# Test the actual room/delve camera on foot. Enemies stand down for the
# route, after a separate live engagement framing check. No teleporting
# along the route. Test the near plane and the triangles, not a screenshot.
var g
var l
var checks:=0
var failures:=0
var frames:=0
var peak:=0.
var peak_pitch:=0.
var occlusions:=0
var shapes:=[]
var path:="user://lens28-%d.cfg"%Time.get_ticks_usec()

func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func check(ok:bool,label:String):
	checks+=1
	if ok:return
	failures+=1
	if failures<=5:push_error(label+" in "+l.kind+" at "+str(l._pos()))

func collect():
	shapes.clear()
	for part in l.root.get_children():
		if not part is MeshInstance3D or not part.mesh:continue
		var mat:Material=part.material_override
		if not mat is ShaderMaterial:continue
		if l.kind!="dungeon" and not mat.get_shader_parameter("indoor"):continue
		if l.kind=="dungeon" and mat!=l.hollows._material:continue
		shapes.append([part,part.mesh.generate_triangle_mesh()])
	check(shapes.size()>3,"missing scenery or indoor material")

func sight(point:Vector3):
	var eye:Vector3=g.camera.position
	for pair in shapes:
		var node:MeshInstance3D=pair[0]
		if not node.visible:continue
		var shape:TriangleMesh=pair[1]
		var hit:Dictionary=shape.intersect_segment(node.to_local(eye),node.to_local(point))
		if hit.is_empty():continue
		var pos:Vector3=node.to_global(hit.position)
		if point.distance_squared_to(pos)<.000001:continue
		occlusions+=1
		# Require a fully open cutaway, outside both feathered edges.
		var base:Vector2=node.material_override.get_shader_parameter("focus")
		var view:Vector2=g.xz(eye)-base
		var rel:Vector2=g.xz(pos)-base
		var t:=rel.dot(view)/view.length_squared()
		var height:=pos.y-eye.y*t
		var dy:=maxf(0.,maxf(-height,height-2.12*(1.-t)))
		check(t>0. and t<1. and pos.y>=.285 and (rel-t*view).length_squared()+dy*dy<=.39,"occlusion "+str(node.name))

func sample():
	frames+=1
	var eye:Vector3=g.camera.position
	var hero:Vector3=g.hero.position
	g.step(1./60.)
	g.update_camera(1./60.)
	peak=maxf(peak,eye.distance_to(g.camera.position))
	peak_pitch=maxf(peak_pitch,l.indoor_view.pitch)
	check(hero.distance_to(g.hero.position)<.17,"walk jumped")
	check(g.camera.position.y>l.indoor_view.ceiling+g.camera.near,"intersected near plane")
	for height in [.32,1.04,1.98]:
		var p:Vector3=g.hero.position+Vector3.UP*height
		var f:Vector2=g.camera.unproject_position(p)/g.get_viewport().get_visible_rect().size
		check(Rect2(.075,.08,.85,.82).has_point(f),"body outside frame "+str(f))
		if frames%6==0:sight(p)

func walk(key:String):
	var pos:Vector2=l.sites[key].pos
	l.walk(pos)
	for i in 1400:
		if l.trail.is_empty():break
		sample()
	for i in 9:sample()
	check(l._pos().distance_to(pos)<.35,"did not reach "+key)

func moving_gate():
	# The lever removes the very same rectangle used by the camera. Probe
	# both sides of the change without teleporting the player or opening it.
	var probe=preload("res://journey/indoor_view.gd").new()
	var nav=preload("res://journey/navigation.gd").new()
	var gate:=Rect2(.06,.58,1.,3.)
	nav.setup({"walls":[gate],"bounds":Rect2(-10,-10,20,20),"traps":[]})
	var away:=Vector3(sin(g.YAW),0,cos(g.YAW))
	var tight:float=probe.frame(nav,Vector2.ZERO,away,1.,0.,1.)
	var steep:float=probe.pitch
	nav.walls.erase(gate)
	var open:float=probe.frame(nav,Vector2.ZERO,away,1.,0.,1.)
	check(steep>.18 and probe.pitch<.01 and open>tight,"gate did not clear camera")

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path=path
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	await process_frame
	g.command("enter")
	g.hud.touch=true
	l=g.locals
	moving_gate()
	for size in [Vector2i(640,360),Vector2i(2400,1080)]:
		root.size=size
		await process_frame
		for kind in l.ROOMS+["dungeon"]:
			l.enter(0,kind)
			collect()
			if kind=="dungeon":
				var f:Dictionary=g.foes[0]
				f.active=true
				var old:Vector3=f.node.position
				f.node.position=g.hero.position+Vector3.RIGHT*6.
				g.zoom_to=1.
				g.update_camera(1.)
				check(g.lens>1.,"combat zoom suppressed")
				f.node.position=old
				for foe in g.foes:foe.dead=true
			var last:=0.
			for zoom in [.66,.76,1.,1.18,1.32]:
				g.zoom_to=zoom
				g.update_camera(1.)
				g.update_camera(1.)
				check(g.lens>last and g.lens<zoom,"zoom levels collapsed")
				last=g.lens
				for i in 6:sample()
			g.zoom_to=.66
			walk("chest" if kind=="dungeon" else kind)
			g.zoom_to=1.32
			walk("exit")
			check(g.zoom_to==1.32,"overwrote preference")
			await process_frame
		if failures>0:break
	check(peak_pitch>.12 and peak<.55,"camera discontinuity "+str(peak))
	check(occlusions>30,"no real obstacles sampled")
	print("LENS28 ",checks," checks, ",frames," ticks, ",occlusions," foreground hits, peak ",peak," pitch ",peak_pitch,", failures ",failures)
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(int(failures!=0))
