extends RefCounted
## Web lighting preview. No dedicated export, hidden patch or access to the roster.
## Only the web launcher supplies these arguments after "--".
static func options(args:PackedStringArray)->Array:
	if args.size()!=8 or args[0]!="visit24":return []
	if args[1] not in ["square","forest","bridge","city","dungeon","land"]:return []
	for i in range(2,8):
		if not args[i].is_valid_int() or args[i].length()>2:return []
	var o:=[args[1],int(args[2]),int(args[3]),int(args[4]),int(args[5]),int(args[6]),int(args[7])]
	if o[1]<0 or o[1]>=36 or o[2] not in range(3) or o[3] not in [6,12,18,22]:return []
	if o[4] not in range(4) or o[5] not in range(3) or o[6] not in [0,1]:return []
	return o

static func start(g,o:Array):
	if g.page!="create" or o.is_empty() or g.profiles.base==g.SAVE:return
	g.draft.job=o[2]
	g.draft.preset()
	g.command("enter")
	g.quality=o[4]
	g.display16.adaptive=bool(o[6])
	g.display16.shadow_mode=o[5]
	g.display16.reset()
	match o[0]:
		"land":g.wild.enter(g.wild.center(o[1])+Vector2(3.,9.))
		"city","dungeon":g.locals.enter(o[1],o[0],0)
		"bridge","forest":
			g.quest_taken=true
			g.spawn_stage(1 if o[0]=="bridge" else 0)
			if o[0]=="bridge":
				g.hero.position=Vector3(0.,0.,3.6)
				g.camera_target=g.hero.position
	g.watch.elapsed=fposmod(o[3]*20.-192.-g.wild.travel_time,480.)
	g.watch.tick(.001)
	if g.wild.active:g.wild.climate._forecast(.016,true)
	g.tune_rendering()
	g.update_camera(1.)
	g.note("Проба графики   ·   "+g.display16.PRESETS[g.quality],3.)
	print("VISIT24 ",o[0]," ",g.quality," ",g.display16.shadow_mode)
