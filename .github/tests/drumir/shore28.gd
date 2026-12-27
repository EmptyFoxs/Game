extends "wander28.gd"

# A baseline for building the next settlement. Begin at the workshop, use
# the touch stick all the way to deep water and walk back after landing.
const SITE=preload("res://wander28/log_site.gd")
const WAY=[
	SITE.HOME+Vector2(0,5.4), Vector2(-50,-30), Vector2(-55,-28),
	Vector2(-69,-28), Vector2(-72,-25), Vector2(-80,-19), Vector2(-80,-12),
	Vector2(-94,0), Vector2(-108,12), Vector2(-111,25), Vector2(-111,29),
	Vector2(-116,42), Vector2(-131,42), Vector2(-141,42), Vector2(-147,47),
	Vector2(-156,49), Vector2(-170,37), Vector2(-176,33), Vector2(-191,22),
	Vector2(-201,16), Vector2(-206,15), Vector2(-214,9), Vector2(-225,9),
	Vector2(-234.3,9.45), Vector2(-254.67,14.53)
]
var journey_root:Node3D
var switches:=0
var afloat:=false

func tick(n:int):
	super(n)
	if journey_root:
		verify(w.active and w.root==journey_root and w.travel_target==null,"same map and manual movement")
		verify(g.hp>0 and w.sail()!=w.data.land(w.pos()),"alive and on the correct terrain")
		if afloat!=w.sail():
			afloat=w.sail()
			switches+=1

func run():
	root.size=Vector2i(1280,720)
	path="user://shore28_%d.cfg"%Time.get_ticks_usec()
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
	for i in range(1,WAY.size()):
		steer(WAY[i])
		if not failures.is_empty():break
	verify(w.sail() and switches==1,"one launch")
	if failures.is_empty():
		for i in range(WAY.size()-2,-1,-1):
			steer(WAY[i])
			if not failures.is_empty():break
			if i==WAY.size()-2:
				verify(not w.sail() and absf(g.hero.position.y-w.scenery.elevation(w.pos()))<.04,"ground on landing")
	verify(not w.sail() and switches==2 and w.pos().distance_to(WAY[0])<.7,"return to the workshop on foot")
	verify(a.village.house._hood.visible,"workshop streamed back")
	journey_root=null
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("SHORE28 ",checks," checks, ",steps," ticks, failures ",failures)
	quit(int(not failures.is_empty()))
