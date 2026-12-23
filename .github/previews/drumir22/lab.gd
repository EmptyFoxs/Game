extends "res://world.gd"
const OUTDOOR := false
var k:=0 if OUTDOOR else -1
var showing:=false
var extras:Node3D
var saved_light:=[]
var names=["unused","forest","cliffs"] if OUTDOOR else ["square","wood","shore","canyon","abbey"]
func _ready():
	save_path="user://demo_%d.cfg"%Time.get_ticks_usec()
	super()
	draft.job=1
	draft.preset()
	command("enter")
	set_process(false)
	set_physics_process(false)
	hud.get_parent().visible=false
	sound.set_enabled(false)
	quality=2
	shadows=true
	tune_rendering()
	sun.shadow_enabled=true
	call_deferred("cycle")
func _input(e):
	if not OS.has_feature("web") and e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_N:cycle()
func cycle():
	if not showing:
		k+=1
		if k>=names.size():
			print("LAB_DONE")
			return
		if extras:
			extras.queue_free()
			sun.rotation=saved_light[0]
			sun.light_energy=saved_light[1]
			sun.light_color=saved_light[2]
			sun.shadow_opacity=saved_light[3]
		seed(78)
		if k==1:wild.enter(wild.center(4)+(Vector2(34.,-23.) if OUTDOOR else Vector2(9.,10.)))
		if k==2:wild.enter((wild.center(10)+Vector2(29.,-26.) if OUTDOOR else wild.center(21)+Vector2(2.,6.)))
		if k==3:wild.enter(wild.center(10)+Vector2(3.,10.))
		if k==4:
			quest_taken=true
			spawn_stage(1)
			panel("")
		for i in 12:
			watch.tick(.016)
			if wild.active:wild.tick(.016)
		if in_city:town.root.set_process(false)
		hud.get_parent().visible=false
		hero.pose(.016,"idle",0.)
		var target:Vector3=hero.position+Vector3(0.,.70,-1.7)
		var offset:=Vector3(4.5,10.1,10.25) if k==0 else Vector3(6.,8.15,10.5)
		if OUTDOOR:
			target=hero.position+Vector3(-1.,1.1,-2.2)
			offset=Vector3(7.5,9.3,12.)
		camera.position=target+offset
		camera.look_at(target)
		saved_light=[sun.rotation,sun.light_energy,sun.light_color,sun.shadow_opacity]
		print("LAB ",k," ",hero.position)
	else:
		extras=Node3D.new()
		add_child(extras)
		var quad:=QuadMesh.new()
		quad.size=Vector2(2.,2.)
		var fx:=ShaderMaterial.new()
		fx.shader=preload("res://lens.gdshader")
		fx.render_priority=125
		quad.material=fx
		var field:=MeshInstance3D.new()
		field.mesh=quad
		field.extra_cull_margin=2000.
		field.position=hero.position
		field.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		extras.add_child(field)
		sun.rotation_degrees=Vector3(-32.,-47.,0.)
		sun.light_color=Color("ffdb9a")
		sun.light_energy=.75 if in_city else .81
		sun.shadow_opacity=.82
		var back:=DirectionalLight3D.new()
		back.rotation_degrees=Vector3(-27.,99.,0.)
		back.light_energy=.115
		back.light_color=Color("91c6ec")
		back.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY
		extras.add_child(back)
		if k in [1,2,3,4]:meadow()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var frame_png:=get_viewport().get_texture().get_image().save_png_to_buffer()
	if OS.has_feature("web"):
		JavaScriptBridge.get_interface("window").renderedFrame=Marshalls.raw_to_base64(frame_png)
	print("LAB_READY ",names[k],"-",("after" if showing else "before"))
	showing=not showing
	if OS.has_feature("web"):
		while not JavaScriptBridge.eval("window.nextScene===true",true):await get_tree().process_frame
		JavaScriptBridge.eval("window.nextScene=false",true)
		cycle.call_deferred()
func blade(mesh:SurfaceTool,a:Vector3,w:Vector3,u:Vector3,tint:Color):
	mesh.set_normal(Vector3.UP)
	mesh.set_color(tint.darkened(.44))
	mesh.add_vertex(a-w)
	mesh.add_vertex(a+w)
	mesh.set_color(tint.lightened(.11))
	mesh.add_vertex(a+u)
func meadow():
	var rng:=RandomNumberGenerator.new()
	rng.seed=83+k
	var mesh:=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for cluster in 680:
		var rel:=Vector2(rng.randf_range(-11,11),rng.randf_range(-11,7))
		var p:Vector2=xz(hero.position)+rel
		if rel.length()<1.3 or absf(rel.x+sin(rel.y*.6)*.8)<1.17:continue
		if wild.active and not wild.data.land(p):continue
		if k==3 and cluster%3!=0:continue
		var amt:=rng.randf_range(.50,1.03)
		var base:=Color("496e28").lerp(Color("9bac50"),rng.randf())
		if k!=1:base=Color("fcaf47").lerp(Color("ce8051"),rng.randf())
		for j in 17:
			var d:=Vector2.from_angle(rng.randf()*TAU)
			var pos:=floor_pos(p+d*rng.randf()*.34)
			var stem:=Vector3(d.x*.068,rng.randf_range(.12,.38)*amt,d.y*.076)
			blade(mesh,pos,Vector3(d.y,0,-d.x)*.026,stem,base)
			if j==0 and cluster%3==0:
				var col:=Color("fff0bc") if cluster%2==0 else Color("dfa5fa")
				for n in 5:
					var petal:=Vector2.from_angle(n*TAU/5.)
					blade(mesh,pos+stem,Vector3(petal.y,0,-petal.x)*.035,Vector3(petal.x*.082,.026,petal.y*.082),col)
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.roughness=1.
	var plant:=MeshInstance3D.new()
	plant.mesh=mesh.commit()
	plant.material_override=mat
	extras.add_child(plant)
