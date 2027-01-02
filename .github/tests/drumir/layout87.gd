extends "fittingmap34.gd"

# Geometry and reloading only. counterweight87 and portico87 drive real touch routes.
const Bolt=Fit.Portico87

func run():
	s.setup(g)
	l.setup(g)
	l.kind="dungeon"
	l.active=true
	l.hollows=Halls.new()
	s.active=true
	s.view="chapter"
	for i in Bolt.ID:s.answers.append(0 if s.scene(i)[0]=="vow" else -1)
	s._prepare()
	s.tracing=true
	l.region=Bolt.REGION
	for layout in 13:
		for side in 2:
			l.root=Node3D.new()
			l.sites.clear()
			l.marks.clear()
			s.count=0
			s.witness.history[s.witness.Clay86.KEY]=[10,"city",side]
			l.data=Plan.new(l.region,0,layout).result
			l.nav.setup(l.data)
			l.nav.walls.append(l.data.gate)
			for site in l.data.sites:l.sites[site.key]=site
			l.sites.draft={"pos":Chamber.new()._threshold(l)}
			f.reset()
			var legacy:=ConfigFile.new()
			legacy.set_value("saga","fittings34",{Bolt.GRILLE:[3,2+side,0]})
			f.read_save(legacy)
			f.install(l)
			verify(f.route(l)==Fit.PLACE and not l.sites.has(Bolt.BLOCK),"old ring and passage before the upgrade")
			at(Fit.PLACE)
			g.page="saga"
			s.command("saga_fit_line")
			f.install(l)
			verify(l.sites.has_all(Bolt.RIG),"both anchors on plan "+str(layout))
			if l.sites.has_all(Bolt.RIG):
				check_line(layout,side)
			l.root.free()
	g.hud.free()
	print("LAYOUT87 ",plans," layout/seal pairs, ",markers," anchors, min ",nearest," m, failures ",failed.size()," ",failed.slice(0,5))
	quit(int(not failed.is_empty() or markers!=52))

func check_line(layout:int,side:int):
	var route:Vector2=l.sites[Fit.PLACE].pos
	for station in Bolt.RIG:
		var p:Vector2=l.sites[station].pos
		verify(l.valid(p,.45) and not l.nav.plan(route,p).is_empty(),"no route "+str([layout,station,p]))
		nearest=minf(nearest,route.distance_to(p))
		verify(route.distance_to(p)>3.,"short haul "+str([layout,station,route,p]))
		route=p
		markers+=1
	at(Bolt.WEIGHT)
	f.use(l,Bolt.BLOCK)
	f.use(l,Bolt.WEIGHT)
	verify(f.route(l)==Bolt.BLOCK and not s.ready(),"no remote use or early weight")
	at(Bolt.BLOCK)
	f.use(l,Bolt.BLOCK)
	var cfg:=ConfigFile.new()
	f.write(cfg)
	f.read_save(cfg)
	verify(f.route(l)==Bolt.WEIGHT and not s.ready(),"counterweight after load")
	# The player can still choose to undo the line at the bolt.
	at(Fit.PLACE)
	g.page="saga"
	s.command("saga_fit_key"+str(1-side))
	verify(f.route(l)==Fit.PLACE and not s.ready() and not l.sites.has(Bolt.BLOCK) and not l.sites.has(Bolt.WEIGHT),"line taken off")
	s.command("saga_fit_key"+str(side))
	s.command("saga_fit_pull")
	verify(s.ready() and f.archive.get(Bolt.GRILLE)==1 and not l.done("secret"),"manual fallback retains bypass")
	plans+=1
