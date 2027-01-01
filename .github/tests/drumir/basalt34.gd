extends "garden93.gd"

func ground34():
	await road(w.center(34)+l.DOOR,"Citadel courtyard","door34")
	if not ok(l.active and l.kind=="city" and l.region==34,"reachable basalt courtyard"):return
	var ground:MeshInstance3D=l.root.get_node("Paving")
	var material:ShaderMaterial=ground.material_override
	var shadow:bool=g.sun.shadow_enabled
	var pos:Vector2=l._pos()
	if not ok(material.get_shader_parameter("district")==34 and material.get_shader_parameter("room")==0.,"correct outdoor material"):return
	material.set_shader_parameter("fort_court34",false)
	await take("memory-lun-citadel-basalt-before")
	material.set_shader_parameter("fort_court34",true)
	await take("memory-lun-citadel-basalt-after")
	if not ok(l._pos()==pos and shadow==g.sun.shadow_enabled,"same camera position and shadow setting"):return
	await venue("market")
	var market:MeshInstance3D=l.root.get_node("Paving")
	if not ok(market.material_override.get_shader_parameter("room")==1. and market.material_override.get_shader_parameter("fort_court34")==false,"interior stays on its previous material path"):return
	await venue("exit")
	await portable67()
	if not failed.is_empty():return
	var reloaded:MeshInstance3D=l.root.get_node("Paving")
	ok(l.kind=="city" and reloaded.material_override.get_shader_parameter("fort_court34")==true,"basalt treatment returns from the market and after reload")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	save="user://basalt34_%d.cfg"%Time.get_ticks_usec()
	await launch()
	for k in ["class0","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("world_open")
	w.enter(w.center(34)+l.DOOR+Vector2(2,2))
	await ground34()
	if failed.is_empty() and not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==2,"one matched pair")
	await retire()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	print("BASALT34 ",count," checks ",length_m," m ",reloads," transfer ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
