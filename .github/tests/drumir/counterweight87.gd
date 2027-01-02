extends "supply85.gd"

# Invert the mechanism, keeping the seal, gallery route and final choice.
func weight87(side:int)->bool:
	return side==0

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://counterweight87_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 86:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=86
		g.saga.witness.history[g.saga.witness.Rain85.KEY]=[10,"city",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(10)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await road(w.center(10)+Vector2(6,11),"Canyon exterior")
		await road(w.center(10)+l.DOOR,"Canyon gates","door10")
		await ClayRoute.route86(self,side)
		if not failed.is_empty():break
		var seal:=1-side
		if not ok(Portico.mark(g.saga)==seal,"stamp from the clay sample"):break
		await traverse(3,87)
		if not failed.is_empty():break
		await play87(seal)
		if not failed.is_empty():break
		var money:int=g.town.data.silver
		await venue("dungeon")
		if not ok(l.sites.has(g.saga.fittings.MARK) and l.sites[g.saga.fittings.MARK].ticket==Portico.GRILLE,"the open grille leaves a physical trace"):break
		await approach77(g.saga.fittings.MARK)
		if not ok(g.notice.begins_with(Portico.TRACK)==weight87(seal) and g.notice.ends_with(g.saga.lead(87)[3+side]),"passage and oath recorded separately"):break
		if not ok(g.town.data.silver==money and g.saga.paid==88,"no second payment"):break
		await take("memory-lun-counterweight-return-"+str(side))
		await inside_walk("exit")
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		for pair in [outcomes86,outcomes87]:
			ok(pair.size()==2 and pair[0]!=pair[1],"two consequences at each site")
	print("COUNTERWEIGHT87 ",count," checks ",length_m," m ",reloads," transfers ",local_steps," indoor steps ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
