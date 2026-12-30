extends "below34.gd"

# Starting outside region 09 and granting only level-appropriate experience
# keeps the route focused on real lifts, doors, rewards and repeated descents.
const SALT:=9
var pairs:=0
var levels_seen:={}
var captures:=0

func capture_basin(label:String):
	if l.kind!="dungeon" or l.annex or l.vault:return
	var galleries:MeshInstance3D=l.root.get_node_or_null("Галереи")
	if not is_instance_valid(galleries):
		verify(false,"cave geometry is present")
		return
	var material:ShaderMaterial=galleries.material_override
	var data:Array=galleries.mesh.surface_get_arrays(0)
	var vertices:PackedVector2Array=data[Mesh.ARRAY_TEX_UV]
	var tips:=0
	for uv in vertices:
		if uv.x==4. and uv.y>2.99:tips+=1
	verify(tips>=35 and tips%35==0,"seven salt needles per basin")
	verify(material.get_shader_parameter("brine34")==true,"regional material")
	levels_seen[l.level]=true
	var pose:Transform3D=g.camera.global_transform
	var here:Vector2=l._pos()
	var marks:Dictionary=l.marks.duplicate()
	for q in [0,1,2,3]:
		g.quality=q
		g.display16.shadow_mode=1
		g.tune_rendering()
		verify(material.get_shader_parameter("craft24")==q and g.sun.shadow_enabled,"independent profile and shadows")
		if q==0:
			await photograph(label+"-retro")
			captures+=1
			continue
		for changed in [false,true]:
			material.set_shader_parameter("brine34",changed)
			await photograph(label+"-"+str(q)+("-after" if changed else "-before"))
			captures+=1
		pairs+=1
	verify(l._pos()==here and l.marks==marks and g.camera.global_transform==pose,"same pose, gate and loot")

func shot(label:String):
	if label in ["area-09-0","area-09-1"]:await capture_basin(label)

func vault(id:int):
	verify(id==SALT,"salt spiral")
	await menu("guide_vault")
	verify(l.vault and l.region==SALT and l.sealed("secret") and l.objective()=="chest","spiral needs the key")
	await visit("chest")
	verify(l.done("chest") and l.objective()=="secret","key exposes the lever")
	await pull()
	await restore_room(SALT,0,true)
	await visit("relic")
	verify(l.vault_done(SALT) and not l.usable("relic"),"salt rose taken once")
	await visit("exit")
	if not failures.is_empty():return
	await visit("dungeon")
	verify(l.region==id and l.level==0 and not l.vault and l.done("relic") and not l.usable("relic"),"revisit after treasury")
	if l.danger():fight()
	if not failures.is_empty():return
	var coins:int=g.town.data.silver
	var here:Vector2=l._pos()
	await button("pause")
	await button("title")
	await finish()
	await start()
	l=g.locals
	await button("continue")
	verify(l._pos().distance_to(here)<.12 and l.done("relic") and l.vault_done(id),"both treasure records survive")
	saves+=1
	await visit("exit")
	verify(l.kind=="city" and l.region==id and g.town.data.silver==coins,"return without second reward")

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://basins34_%d.cfg"%Time.get_ticks_usec()
	await start()
	l=g.locals
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:
		await button(key)
	var level:int=w.level(SALT)+4
	w.gain(g.town.Growth.threshold(level)-g.town.data.xp,0,[])
	await district(SALT)
	if failures.is_empty():
		verify(w.active and not l.active and w.region(w.pos())==SALT,"return to the world")
		verify(levels_seen.size()==2 and pairs==6 and captures==14,"all crystal profiles")
		if DisplayServer.get_name()!="headless" and not shots.is_empty():verify(captured==14,"all fourteen frames")
	print("BASINS34 ",checks," checks ",steps," steps ",casts," attacks ",taps," taps ",saves," restores ",captured," pictures ",failures)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(int(not failures.is_empty()))
