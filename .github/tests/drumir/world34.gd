extends "wander28.gd"

# Exercise the real world controller. Use navigation to reach the abbey,
# isolate the wave change from the fight, then reload the actual checkpoint.
func inspect_bridge(label:String):
	var bank:Node=g.abbey.get_node("Riverbank34")
	verify(g.abbey.is_visible_in_tree() and g.stage==1 and g.bridge28._game==g,label+" bridge")
	var actors:=[g.hero]
	for f in g.foes:
		if f.kind in ["knight","archer"]:actors.append(f.node)
	verify(actors.size()==5,label+" campaign roster")
	for unit in actors:
		var receiver:Node=unit.get_node_or_null("Footfall34")
		verify(receiver!=null and receiver.unit==unit and receiver.g==g,label+" receiver on "+unit.name)
	var anchors:=PackedVector2Array()
	for q in [3,2,1,0,3]:
		for sh in 3:
			g.quality=q
			g.display16.shadow_mode=sh
			g.tune_rendering()
			verify(g.detail_quality()==q and g.sun.shadow_enabled==(sh!=0),label+" quality/shadow")
			if anchors.is_empty():anchors=bank.verge_points.duplicate()
			verify(not anchors.is_empty() and bank.verge_points==anchors,label+" stable vegetation")
			for n in ["MeadowSouth","MeadowNorth","UltraSouth","UltraNorth"]:
				var batch:Node=bank.get_node_or_null(n)
				var enabled:bool=q>=(3 if n.begins_with("Ultra") else 2)
				verify(batch!=null and batch.is_visible_in_tree()==enabled,label+" "+n+" "+str(q))

func run():
	path="user://world34_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.command("enter")
	g.muted=true
	g.display16.adaptive=false
	g.command("world_open")
	var found:=false
	for key in w.objs:
		if w.objs[key].kind=="legacy":
			g.command("site:"+str(key))
			found=true
			break
	for frame in 900:
		if not w.active or g.page!="":break
		g.step(1./60.)
	verify(found and not w.active and not g.town.last_home and g.stage==0,"via miner path")
	g.next_stage()
	await process_frame
	inspect_bridge("next")
	g.save_game()
	await finish()
	await start()
	verify(g.has_save and g.checkpoint==1,"load")
	g.command("continue")
	g.display16.adaptive=false
	await process_frame
	inspect_bridge("resume")
	g.spawn_stage(0,true)
	verify(not g.abbey.is_visible_in_tree() and g.bridge28._game==null,"exit")
	g.spawn_stage(1)
	await process_frame
	inspect_bridge("return")
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("WORLD34 ",checks," checks, failures ",failures)
	quit(int(not failures.is_empty()))
