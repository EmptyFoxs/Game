extends RefCounted

# A separate display case. One frame each time the inscription or viewing
# angle changes. Never rotate, wake or recolour the weapon held in play.
var view:SubViewport
var article:MeshInstance3D
var yaw:=0
var requested:=false

func close():
	if is_instance_valid(view):view.queue_free()
	view=null
	article=null
	yaw=0
	requested=false

func texture():
	return view.get_texture() if is_instance_valid(view) else null

func show(a):
	if requested or DisplayServer.get_name()=="headless":return
	requested=true
	_render.call_deferred(a)

func _render(a):
	if not requested:return
	requested=false
	if not is_instance_valid(a.g) or a.g.page!="arms20":return
	if not is_instance_valid(view):
		view=SubViewport.new()
		view.transparent_bg=true
		view.process_mode=Node.PROCESS_MODE_ALWAYS
		view.render_target_update_mode=SubViewport.UPDATE_DISABLED
		view.size=Vector2i(528,516)
		view.world_3d=World3D.new()
		a.g.add_child(view)
		var env:=Environment.new()
		env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color=Color("dfebff")
		env.ambient_light_energy=.75
		view.world_3d.environment=env
		for i in 2:
			var sun:=DirectionalLight3D.new()
			view.add_child(sun)
			sun.rotation=Vector3(-.43,.5,0) if i==0 else Vector3(.65,-1.3,0)
			sun.light_energy=1.53 if i==0 else 1.24
			sun.light_color=Color("ffefdd") if i==0 else Color("96d8ff")
			sun.shadow_enabled=false
		var eye:=Camera3D.new()
		view.add_child(eye)
		eye.projection=Camera3D.PROJECTION_ORTHOGONAL
		eye.position=Vector3.BACK*5.
		eye.size=2.
		article=MeshInstance3D.new()
		view.add_child(article)
	var job:int=a.g.build.job
	article.mesh=a.g.relics.art.legendary(job,a.selection,3,a.eater(),true)
	article.basis=Basis(Vector3.BACK,-.54)*Basis(Vector3.UP,.27+yaw*TAU/8.)
	var box:AABB=Transform3D(article.basis,Vector3.ZERO)*article.mesh.get_aabb()
	article.position=-box.get_center()
	view.get_camera_3d().size=maxf(box.size.x,box.size.y)*1.045
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	a.g.hud.queue_redraw()
