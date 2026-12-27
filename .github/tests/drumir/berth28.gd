extends "shore28.gd"

# Coordinates in dev3/4, before the five land obstacles and nine pier
# colliders existed. A DR28 save contains the position, not the boat mode.
const YARD=[Vector2(-235.32,1.76),Vector2(-230.61,1.18),Vector2(-238,7.55),
	Vector2(-232.22,7.08),Vector2(-231.28,7.09)]
const OPEN_SEA=WAY[-1]
const BANK=WAY[-2]

func run():
	root.size=Vector2i(1280,720)
	path="user://berth28_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.command("enter")
	g.muted=true
	await press("world_open")
	tick(6)
	g.save_game()
	var old:=ConfigFile.new()
	verify(old.load(path)==OK,"read profile")
	for key in old.get_section_keys("explore"):
		if key.begins_with("pier28_"):old.erase_section_key("explore",key)
	await finish()
	var points:=YARD.duplicate()
	for i in 9:points.append(Vector2(-248.83+.708*i,16.2))
	var tr:=Transfer.new()
	for i in points.size():
		var p:Vector2=points[i]
		old.set_value("explore","at",p)
		var copy=tr.decode(tr.encode(old))
		verify(copy!=null and copy.save(path)==OK,"transfer legacy profile")
		await start()
		g.command("continue")
		await process_frame
		await process_frame
		var q:Vector2=w.pos()
		var boat:=i>=YARD.size()
		print("BERTH ",i," ",p," -> ",q," sailing ",w.sail()," distance ",p.distance_to(q))
		verify(w.active and not w.valid(p,.35) and w.valid(q,.4),"free on return "+str(i))
		verify(w.data.land(p)!=boat and w.sail()==boat,"same terrain "+str(i))
		verify(p.distance_to(q)<(1.6 if boat else 3.),"local move "+str(i))
		await transfer_back()
		verify(w.sail()==boat and w.pos().distance_to(q)<.005,"stable reentry "+str(i))
		await process_frame
		await process_frame
		journey_root=w.root
		afloat=boat
		switches=0
		if boat:
			if q.y>16.2:steer(Vector2(-254.67,18.5))
			steer(OPEN_SEA)
			verify(w.sail() and switches==0,"row to sea "+str(i))
			if i==points.size()-1:
				steer(BANK)
				verify(switches==1 and not w.sail() and absf(g.hero.position.y-w.scenery.elevation(w.pos()))<.04,"ground on landing")
		else:
			if i in [1,4]:steer(Vector2(q.x,9.45))
			steer(BANK)
			verify(not w.sail() and switches==0,"walk from yard "+str(i))
		journey_root=null
		await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("BERTH28 ",checks," checks, ",steps," ticks, failures ",failures)
	quit(int(not failures.is_empty()))
