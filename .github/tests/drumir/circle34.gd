extends "witness34.gd"

# The player can leave the altar to pursue a clue and return. This pair
# starts from completed 000–025 and goes through the actual temple door.
var end_shapes:=[]
var last_lines:=[]
var observed:=0

func seen26(label:String,side:int):
	if not failed.is_empty():return
	observed+=1
	await take("memory-circle-"+label+str(side))

func circle26(side:int):
	save="user://circle34_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	for j in 26:g.saga.answers.append(side if g.saga.scene(j)[0]=="vow" else -1)
	g.saga.paid=26
	g.saga._prepare()
	await press("quarter")
	await menu_action("guide_saga")
	await press("saga_play")
	await press("saga_close")
	await venue("temple")
	if not ok(l.sites[ITEM].title=="Осколок Алтаря" and not g.saga.ready() and not g.saga.receipt,"temple entrance"):return
	await seen26("altar",side)
	await venue(ITEM)
	await seen26("dialogue",side)
	await press("saga_sign_stone" if side else "saga_sign_cord")
	await press("saga_sign_undo")
	await press("saga_sign_cord" if side else "saga_sign_stone")
	await press("saga_sign_tie" if side else "saga_sign_press")
	if not ok(g.saga.witness.notice!="" and not g.saga.ready() and g.saga.paid==26,"mistake without credit"):return
	await press("saga_sign_right" if side else "saga_sign_cut")
	await seen26("set",side)
	await press("saga_trace")
	await press("saga_close")
	await venue("exit")
	await reload_local()
	await menu_action("guide_saga")
	if not ok(g.saga.tracing and g.saga.witness.progress.get(104)==(10 if side else 3),"clue and unfinished altar"):return
	await press("saga_trace")
	await press("saga_close")
	await venue("temple")
	await venue(ITEM)
	for key in (["left","pull","left"] if side else ["cut","cool"]):await press("saga_sign_"+key)
	await seen26("final",side)
	var was:Vector2=l._pos()
	var silver:int=g.town.data.silver
	await press("saga_sign_tie" if side else "saga_sign_press")
	if not ok(g.saga.receipt and g.saga.paid==27 and g.saga.awarded and g.saga.witness.history.get(104)==[0,"temple",side] and l._pos()==was,"physical solution"):return
	if not ok(g.town.data.silver==silver+g.saga.silver(26),"payment"):return
	await seen26("receipt",side)
	await reload_local()
	if not ok(g.saga.receipt and l.sites[ITEM].title==g.saga.witness.Circle.NAME_END[side],"saved sculpture"):return
	await revisit(ITEM)
	end_shapes.append(hash(l.sites[ITEM].node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await seen26("keepsake",side)
	await menu_action("guide_saga")
	await press("saga_next")
	if not ok(g.saga.current()==27 and not g.saga.receipt and g.saga.echo(27)!="","tournament"):return
	last_lines.append(g.saga.echo(27))
	await seen26("next",side)
	await press("saga_close")
	await venue("exit")
	await venue("temple")
	await revisit(ITEM)
	ok(g.town.data.silver==silver+g.saga.silver(26) and l.sites[ITEM].result==side,"durable altar")

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		await circle26(side)
		if side and failed.is_empty():
			ok(observed==14 and end_shapes[0]!=end_shapes[1] and last_lines[0]!=last_lines[1],"distinct alterations")
			if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==14,"fourteen frames")
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("CIRCLE34 ",count," checks ",indoor_loads," loads ",local_steps," steps ",taps," taps ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
