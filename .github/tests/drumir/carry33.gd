extends "lantern33.gd"
# Run "before" on drumir-0.32.0, then "after" on the candidate
# with the same XDG_DATA_HOME. This is separate from the APK upgrade test.
func prologue():
	await tap("trail_map")
	await tap("trail_begin")
	advance(400)
	if not require(game.page=="talk","previous guard"):return
	await tap("trail_offer")
	await tap("trail_begin")
	require(game.in_city and t.road.agreed,"previous acceptance")

func start():
	var args:=OS.get_cmdline_user_args()
	if args.size()!=2 or args[0] not in ["before","after"] or args[1] not in ["0","1","2"]:
		quit(2)
		return
	job=int(args[1])
	var prior:=args[0]=="before"
	var version:String=ProjectSettings.get_setting("application/config/version","")
	if not require_release(version,prior):return
	mask=0
	answer=int(job==2)
	evidence=job
	root.disable_3d=true
	profile="user://qa_carry33_"+PATHS[job]+".cfg"
	var path:=profile+".dr28"
	if prior:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
		await boot(true)
		await prologue()
		if not failed:
			await expedition()
		if not failed:
			var cfg:=ConfigFile.new()
			require(cfg.load(profile)==OK,"load previous hero")
			var code:String=game.profiles.transfer.encode(cfg)
			require(code.begins_with("DR28."),"previous DR28")
			var f:=FileAccess.open(path,FileAccess.WRITE)
			f.store_string(code)
			f.close()
	else:
		await boot(false)
		if not failed:
			var source:=FileAccess.get_file_as_string(path)
			var old=game.profiles.transfer.decode(source)
			require(old!=null and not old.has_section_key("chronicle","lamp33") and not old.has_section_key("city","gate33"),"legacy DR28")
			require(game.town.data.silver==(33 if job==0 else 41) and not t.can_visit_father(),"legacy balance and no invented clues")
			await returning()
	if is_instance_valid(game):
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		OS.delay_msec(75)
	print("CARRY33 ",args[0]," ",version," ",PATHS[job]," ","FAIL" if failed else "PASS")
	quit(int(failed))

func require_release(version:String,prior:bool)->bool:
	if (prior and version=="0.32.0") or (not prior and version.begins_with("0.33.0")):return true
	printerr("Unexpected project version ",version)
	quit(2)
	return false
