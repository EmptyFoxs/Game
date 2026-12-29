extends "lantern33.gd"
func start():
	root.disable_3d=true
	profile="user://approach34.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	await boot(true)
	var model=preload("res://chronicle/approach34.gd").new()
	var peak:=0
	var initial=t.snapshot()
	var signatures:={}
	for i in 48:
		var n:=Node3D.new()
		game.add_child(n)
		model.site(t,i,n)
		var meshes:=n.find_children("*","MeshInstance3D",true,false)
		peak=maxi(peak,meshes.size())
		if not require(not meshes.is_empty(),"no art at "+str(i)):break
		var title:String=model.LANDMARKS[i]
		if not require(not signatures.has(title),"unique name"):break
		signatures[title]=true
		n.queue_free()
		await process_frame
	if not require(t.snapshot()==initial and t.mines.routes==[-1,-1,-1,-1],"passive scenery"):quit(1)
	print("APPROACH34 landmarks=",signatures.size()," peak=",peak," fail=",failed)
	game.queue_free()
	await process_frame
	await process_frame
	quit(int(failed or signatures.size()!=48))
