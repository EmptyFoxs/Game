extends "world34.gd"

# All twelve settings pass through the actual buttons, on-disk checkpoint
# and fresh world instance. No transfer mutations or in-memory reloads.
func run():
	root.disable_3d=true
	path="user://refocus34_%d.cfg"%Time.get_ticks_usec()
	root.size=Vector2i(844,390)
	await start()
	for cmd in ["class0","next","next","enter"]:await press(cmd)
	await enter_trail(0)
	await press("meet")
	tick(390)
	await press("accept")
	fight(0)
	if g.page=="perks":await press("gift0")
	verify(g.stage==1 and g.hp>0,"crossing")
	await press("pause")
	await press("settings16")
	await press("settings16_reset")
	await press("settings16_auto")
	var seen:={}
	for cycle in 3:
		await press("shadows")
		for i in 4:
			if not failures.is_empty():break
			await press("quality")
			var mode:=Vector2i((i+2)%4,(cycle+2)%3)
			verify(g.quality==mode.x and g.display16.shadow_mode==mode.y,"buttons "+str(mode))
			await press("settings16_back")
			await press("resume")
			drive(Vector2.UP)
			touch(5,g.hud.action_center(0),true)
			verify(g.hud.stick_id==3 and g.hud.held.has(5),"walk and attack together")
			g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
			verify(g.page=="pause" and g.move_dir.is_zero_approx() and not g.attack_held and g.hud.stick_id==-20 and g.hud.held.is_empty() and g.hud.gestures.is_empty(),"focus clears both fingers")
			g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
			await finish()
			root.size=Vector2i(640,360) if i%2 else Vector2i(880,396)
			await start()
			await press("continue")
			verify(not g.display16.adaptive and g.detail_quality()==mode.x and g.quality==mode.x,"restored manual quality "+str(mode))
			verify(g.display16.shadow_mode==mode.y and g.sun.shadow_enabled==(mode.y!=0),"restored shadows "+str(mode))
			verify(g.stage==1 and g.abbey.visible and g.page=="" and not g.attack_held and g.move_dir.is_zero_approx(),"restored crossing "+str(mode))
			seen[mode]=true
			await press("pause")
			await press("settings16")
		if not failures.is_empty():break
	verify(seen.size()==12,"all combinations")
	await finish()
	for f in [path,path+".profiles"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	print("REFOCUS34 ",checks," checks ",seen.size()," restarts, failures ",failures.size())
	quit(int(not failures.is_empty()))
