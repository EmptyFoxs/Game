extends "jade143.gd"

# Begin outside the First Temple after 147. The test only supplies the old
# answers. No guards, locks, loot, dungeon state or rewards are pre-set.
const CASE_148:="line148_case"
const ORGAN_148:="line148_organ"
const PRESS_148:="line148_press"
var return_shapes148:=[]

func take(label:String):
	if label.begins_with("memory-lun-lock-"):await super.take(label)

func opening148(side:int):
	save="user://lock148_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	for n in 148:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
	g.saga.paid=148
	g.saga._prepare()
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("world_open")
	w.enter(w.center(18)+Vector2(-16,15))
	var start:Vector2=w.pos()
	await menu_action("guide_saga")
	await press("saga_play")
	await press("saga_close")
	if not ok(w.active and start==w.pos() and l.saga_world_point()==w.center(18)+l.DEPTH,"opening the journal leaves the hero outside"):return
	await road(w.center(18)+l.DEPTH,"First Temple","depth18")

func marks148()->int:return g.saga.witness.progress.get(592,0)

func court148(side:int):
	if not failed.is_empty():return
	if not ok(l.active and l.kind=="dungeon" and l.level==0 and l.region==18 and not l.annex and not l.vault,"normal first floor"):return
	var sites:=[CASE_148,ORGAN_148,PRESS_148]
	if not ok(l.sites.has_all(sites) and l.saga_site() in [CASE_148,ORGAN_148] and not g.saga.ready(),"three independent stations, no credit for descent"):return
	var positions:=[]
	for k in sites:
		var p:Vector2=l.sites[k].pos
		if not ok(l.sites[k].node.is_visible_in_tree() and l.valid(p,.46) and not l.nav.plan(l.data.start,p).is_empty(),"reachable "+k):return
		for other in positions:
			if not ok(p.distance_to(other)>2.18,"separate stops "+k):return
		positions.append(p)
	if side==0:await crossing_inside("chest")
	if not ok(l.done("chest")==(side==0) and not g.saga.ready() and marks148()==0,"ordinary chest is optional and gives only loot"):return
	await use130(PRESS_148)
	if not ok(marks148()==0 and not g.saga.ready(),"empty press cannot make an impression"):return
	await use130(sites[side])
	if not ok(marks148()==1<<side and l.saga_site()==sites[1-side],"choose either station first"):return
	await use130(sites[side])
	if not ok(marks148()==1<<side and not g.saga.ready(),"double tap is not the missing component"):return
	await portable67()
	if not ok(l.done("chest")==(side==0) and l.usable("chest")==(side==1) and marks148()==1<<side,"loot and first station survive reload"):return
	await use130(sites[1-side])
	if not ok(marks148()==3 and not g.saga.ready() and not g.saga.witness.history.has(592),"the player still has to choose at the site"):return
	await portable67()
	if not ok(marks148()==3 and l.saga_site() in [CASE_148,PRESS_148],"decision still open after transfer"):return
	await take("memory-lun-lock-before-"+str(side))
	await use130(PRESS_148 if side else CASE_148)
	var record:=[18,"dungeon",side]
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(592)==record and not g.saga.witness.progress.has(592),"physical result before the report"):return
	var here:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(148)
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	if not ok(g.saga.current()==149 and g.saga.paid==149 and g.town.data.silver==due and l._pos().distance_to(here)<.15,"only one payment and no warp"):return
	await crossing_inside("exit")
	if not ok(w.active and w.pos().distance_to(w.center(18)+l.DEPTH)<4.,"back to the entrance"):return
	await road(w.center(18)+l.DEPTH,"return","depth18")
	await portable67()
	if not ok(l.sites.has_all(sites) and l.done("chest")==(side==0) and g.saga.witness.history.get(592)==record,"same chest, same decision after leaving and returning"):return
	var money:int=g.town.data.silver
	await use130(CASE_148)
	if not ok(g.notice==g.saga.witness.Lock148.AFTER[side] and g.saga.paid==149 and g.town.data.silver==money,"return remembers the choice without new pay"):return
	var geometry:=[]
	for k in sites:geometry.append(hash(l.sites[k].node.mesh.get_faces()))
	return_shapes148.append(geometry)
	await take("memory-lun-lock-return-"+str(side))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		await opening148(side)
		await court148(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():ok(return_shapes148.size()==2 and return_shapes148[0]!=return_shapes148[1],"different objects on return")
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("LOCK148 ",count," checks ",length_m," m ",local_steps," interior steps ",reloads," DR34 ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
