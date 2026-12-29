extends "witness34.gd"

# The player can leave the altar to pursue a clue and return. This pair
# starts from completed 000–025 and goes through the actual temple door.
var end_shapes:=[]
var last_lines:=[]
var observed:=0
var fibre26:=OS.get_environment("FIBRE34")=="1"
var harvest26:=0

func inspect_gate(id:int):
	if fibre26 and g.saga.current()==26 and w.objs.has(w.focus) and w.objs[w.focus].has("slot"):
		var p:Vector2=w.objs[w.focus].pos
		ok(w.chunks.has(w.cell(p)) and w.region(p)==0,"Clear City field")
	else:super.inspect_gate(id)

# A real round trip from the unfinished altar. Retry after a patrol interrupts.
func wick26(side:int):
	await press("saga_close")
	await venue("exit")
	await press("world_open")
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	if not ok(w.active and g.saga.tracing and g.saga.goal()[0]=="gather","leave on foot"):return
	for n in g.saga.trace_needed():
		if not failed.is_empty():return
		var d:Dictionary=g.assist.gather_point(0)
		if not ok(not d.is_empty(),"resource for wick"):return
		var stock:int=g.gear.materials[d.slot]
		for attempt in 3:
			if attempt:await clear_deposit()
			if not failed.is_empty():return
			await road(d.pos,"flax",d.key)
			if not failed.is_empty():return
			var work=w.harvest
			if not work.active() and w.danger():continue
			if not ok(work.active() and work.key==d.key and work.live(),"working the deposit"):return
			if n==0 and not attempt:await seen26("harvest",side)
			for step in 660:
				if not work.active() or not failed.is_empty():break
				if not work.final and work.recovery<=0. and absf(work.cursor()-work.center)<.035:await press("harvest_hit")
				advance()
			if g.saga.trace_count>n:break
		if not ok(g.saga.trace_count==n+1 and g.gear.materials[d.slot]>stock,"earned one fibre"):return
		harvest26+=1
		await relaunch()
		if not ok(g.saga.trace_count==n+1 and g.saga.witness.progress.get(104)==(10 if side else 3),"both tasks saved"):return
	await road(w.center(0)+l.DOOR,"return","door0")
	if not ok(l.active and l.kind=="city" and g.saga.ready() and g.saga.tracing,"district by the gate"):return
	await menu_action("guide_saga")
	await press("saga_watch" if not side else "saga_care")
	if not ok(g.saga.decision==1-side and not g.saga.ready() and g.saga.paid==26,"no payment for fibre"):return
	await seen26("wick",side)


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
	if fibre26:await wick26(side)
	else:await press("saga_trace")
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
	if fibre26:
		if not ok(g.saga.traces.get(26)==1-side and l.root.has_node("Evidence34") and g.saga.witness.history[104][2]==side,"distinct legacy and fibre"):return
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
			ok(observed==(18 if fibre26 else 14) and end_shapes[0]!=end_shapes[1] and last_lines[0]!=last_lines[1],"distinct alterations")
			if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==observed,"fourteen frames")
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("CIRCLE34 ",harvest26," harvests ",length_m," m ",count," checks ",indoor_loads," loads ",local_steps," steps ",taps," taps ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
