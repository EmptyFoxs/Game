extends "wander28.gd"

# Walk from Lenka around the headland, then east of the forest den.
# Going south from the pier at x=-240 would launch the boat in a narrow inlet.
const WAY=[
	Vector2(-232,9), Vector2(-226,15), Vector2(-225,32), Vector2(-223,35),
	Vector2(-223,44), Vector2(-215,52), Vector2(-214,56), Vector2(-211,60),
	Vector2(-211,72), Vector2(-216,79), Vector2(-217,91), Vector2(-218,94),
	Vector2(-222,98), Vector2(-222,109), Vector2(-229,116)
]
const Works=preload("res://belfry29/saltworks.gd")
var journey_root:Node3D

func tick(n:int):
	super(n)
	if journey_root:
		verify(w.active and w.root==journey_root and w.travel_target==null,"same map, manual movement")
		verify(g.hp>0 and not w.sail() and w.data.land(w.pos()),"living hero on dry land")

func run():
	root.size=Vector2i(1280,720)
	path="user://saltroad29_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.quality=1
	g.command("enter")
	g.muted=true
	await press("world_open")
	tick(6)
	w.enter(WAY[0])
	await process_frame
	await process_frame
	journey_root=w.root
	verify(w.focus=="pier28_lenka","start next to Lenka")
	w.use(Works.KEYS[0])
	verify(not g.locals.marks.has(Works.READ),"no remote inspection")
	for i in range(1,WAY.size()):
		steer(WAY[i])
		if not failures.is_empty():break
	verify(w.region(w.pos())==9 and not w.danger(),"safe entrance at Salt Fens")
	print("SALTROAD29 entrance ",w.pos()," steps ",steps," HP ",g.hp)
	if failures.is_empty():await weigh()
	if failures.is_empty():
		for i in range(WAY.size()-2,-1,-1):
			steer(WAY[i])
			if not failures.is_empty():break
		w.refresh()
		verify(w.focus=="pier28_lenka","return to Lenka")
	journey_root=null
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("SALTROAD29 ",checks," checks, ",steps," ticks, failures ",failures)
	quit(int(not failures.is_empty()))

func weigh():
	w.refresh()
	var clues:={}
	var story=preload("res://chronicle/trail.gd").new()
	clues[w.saltworks.inspect(story)]=true
	for level in range(36,40):
		for choice in 2:
			story.decisions[level]=choice
			story.records[1]={"quest":level+1}
			clues[w.saltworks.inspect(story)]=true
	verify(clues.size()==9,"eight previous decisions and a fresh hero")
	verify(w.focus==Works.KEYS[0],"find scales")
	var spot:Vector2=g.camera.unproject_position(g.floor_pos(Works.ORIGIN,.95))
	verify(w.tap(spot),"touch the beam")
	verify(g.locals.marks.has(Works.READ),"read the crossbar")
	steer(Works.POINTS[2])
	w.refresh()
	await press("world_use")
	verify(g.locals.marks.has(Works.SCRATCH) and not g.locals.marks.has(Works.OPEN),"wrong order recoverable")
	steer(Works.POINTS[1])
	w.refresh()
	await press("world_use")
	verify(g.locals.marks.has(Works.FIRST),"first pan low")
	journey_root=null
	await transfer_back()
	await process_frame
	await process_frame
	tick(4)
	journey_root=w.root
	verify(w.pos().distance_to(Works.POINTS[1])<.8 and g.locals.marks.has(Works.FIRST),"copy partial puzzle through DR28")
	steer(Works.POINTS[2])
	w.refresh()
	await press("world_use")
	verify(g.locals.marks.has(Works.OPEN) and not g.locals.marks.has(Works.FIRST),"drain cistern")
	journey_root=null
	await transfer_back()
	await process_frame
	await process_frame
	tick(4)
	journey_root=w.root
	verify(g.locals.marks.has(Works.OPEN),"water stayed low on return")
	verify(g.trail.progress(1)==0 and not g.locals.done("boss"),"separate story and dungeon")
	steer(Works.ORIGIN)
	w.refresh()
	journey_root=null
	await press("world_use")
	verify(g.locals.active and g.locals.kind=="belfry" and g.locals.level==0,"enter at first landing")
	if not g.locals.active:return
	g.command("nearby")
	await process_frame
	await process_frame
	journey_root=w.root
	verify(w.active and w.pos().distance_to(Works.ORIGIN)<1.,"return under the crossbar")
