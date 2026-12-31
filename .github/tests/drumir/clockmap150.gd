extends "workmap34.gd"

# With the gate still shut, either starting action and the archive must
# remain reachable without stepping on a trap or sharing an interaction.
func run():
	l.g={"saga":s}
	l.active=true
	l.kind="dungeon"
	l.region=20
	for j in FloorPlan.LAYOUTS+1:
		l.data=FloorPlan.new(20,0,j).result
		l.nav.setup(l.data)
		l.nav.walls.append(l.data.gate)
		l.sites.clear()
		for site in l.data.sites:l.sites[site.key]=site
		l.sites.draft={"pos":preload("res://delves/chamber.gd").new()._threshold(l)}
		var anchors:=[l.data.start,l.sites.chest.pos,l.sites.secret.pos]
		var points:Array[Vector2]=s.witness.Lock148.around(l,anchors)
		if points.size()!=3:
			errors.append([j,points])
			continue
		for i in 3:
			var p:=points[i]
			count+=1
			if not l.valid(p,.83) or not l.clear_path(anchors[i],p,.37):errors.append([j,i,"approach"])
			if l.nav.plan(l.data.start,p).is_empty():errors.append([j,i,"route"])
			for k in l.sites:site_gap=minf(site_gap,p.distance_to(l.sites[k].pos))
			for t in l.data.traps:site_gap=minf(site_gap,p.distance_to(t))
			for other in i:smallest=minf(smallest,p.distance_to(points[other]))
	print("CLOCKMAP150 ",count," fixtures, spacing ",smallest," existing/trap gap ",site_gap," errors ",errors)
	quit(int(not errors.is_empty() or count!=39 or smallest<2.82 or site_gap<1.89))
