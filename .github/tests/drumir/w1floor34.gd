extends "below34.gd"

const CHECKS34=[1,4,7]
var pairs34:=0

func bed_pair(id:int,vault:bool):
	if not failures.is_empty():return
	var h=l.hollows
	var material:ShaderMaterial=h._material
	var terrain:Array=l.nav.walls.duplicate()
	var position:Vector2=l._pos()
	var lever:bool=l.done("secret")
	var previous_quality:int=g.quality
	var shadow:int=g.display16.shadow_mode
	verify(material.get_shader_parameter("w1_bed34")==id,"W1 floor matches its entrance biome")
	var tag:="w1-floor-%d-"%id+("hall" if vault else "ordinary")
	for q in [0,1,3]:
		g.quality=q
		g.tune_rendering()
		verify(int(material.get_shader_parameter("craft24"))==q,"floor tier")
		verify(g.display16.shadow_mode==shadow,"shadows stay independent")
	g.quality=previous_quality
	g.tune_rendering()
	g.update_camera(2.)
	var original:Transform3D=g.camera.global_transform
	material.set_shader_parameter("w1_surface34",false)
	await photograph(tag+"-before")
	material.set_shader_parameter("w1_surface34",true)
	await photograph(tag+"-after")
	verify(g.camera.global_transform.is_equal_approx(original) and l._pos()==position and l.nav.walls==terrain and l.done("secret")==lever,"matched state and camera")
	pairs34+=1

func run():
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://w1floor34_%d.cfg"%Time.get_ticks_usec()
	root.disable_3d=true
	await start()
	l=g.locals
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:
		await button(key)
	var areas:Array=[10,15] if OS.get_cmdline_user_args().has("--clay-and-ash") else CHECKS34
	for id in areas:
		if not failures.is_empty():break
		l.enter(id,"dungeon",0)
		await process_frame
		g.update_camera(1.)
		await bed_pair(id,false)
		l.enter_vault(id)
		await process_frame
		g.update_camera(1.)
		await bed_pair(id,true)
	verify(pairs34==areas.size()*2,"ordinary floors and separate halls")
	if not shots.is_empty() and DisplayServer.get_name()!="headless":verify(captured==pairs34*2,"matched rendered pairs")
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("W1FLOOR34 ",checks," checks ",pairs34," pairs ",failures.size()," errors")
	quit(int(not failures.is_empty()))
