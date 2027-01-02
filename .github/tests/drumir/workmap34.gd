extends SceneTree

# Geometry preflight for each venue. Independent of the playthrough.
const Saga=preload("res://saga/saga.gd")
const Streets=preload("res://districts/streets.gd")
const FloorPlan=preload("res://delves/strata.gd")
const Local=preload("res://journey/locations.gd")
var s=Saga.new()
var l=Local.new()
var errors:=[]
var rooms:={}
var floors:=0
var smallest:=1e4
var site_gap:=1e4
var count:=0
var rescue_sites:=0

func inspect(data:Dictionary,id:int,kind:String):
	l.data=data
	l.region=id
	l.kind=kind
	l.sites.clear()
	l.nav.setup(data)
	if kind=="dungeon":l.nav.walls.append(data.gate)
	for t in data.sites:l.sites[t.key]=t
	if id==16:
		var spots:Array=s.witness.Ward164.SPOTS.get(kind,[])
		if kind=="temple":spots=s.witness.Hearth165.SPOTS
		if kind=="city":spots=s.witness.Choir166.SPOTS
		for p:Vector2 in spots:
			rescue_sites+=1
			if not l.valid(p,.43) or l.nav.plan(data.start,p).is_empty():errors.append([kind,"blocked rescue",p])
	var point:Vector2=s.witness.spot(l)
	smallest=minf(smallest,point.distance_to(data.start))
	for t in data.sites:site_gap=minf(site_gap,point.distance_to(t.pos))
	if not l.valid(point,.43) or l.nav.plan(data.start,point).is_empty() or point.distance_to(data.start)<2.2:errors.append([id,kind,point])
	if kind=="dungeon":floors+=1

func run():
	if s.trace_goal(154)!=["dungeon",3,"0"]:errors.append("sediment floor")
	if s.trace_goal(165)!=["room",16,"market"]:errors.append("Hestia's market")
	if s.trace_goal(166)!=["room",16,"cellar"]:errors.append("echo under the square")
	if s.trace_goal(218)!=["room",8,"inn"]:errors.append("Mimin in the inn")
	if s.BOOK.CHAPTERS[219][3]!=["city",8]:errors.append("ticket by the cart")
	if s.BOOK.CHAPTERS[220][3]!=["room",8,"house"]:errors.append("supper at home")
	for i in range(17,270):
		for task in [s.BOOK.CHAPTERS[i][3],s.trace_goal(i)]:
			if task[0] not in ["room","city","dungeon"]:continue
			var kind:String=task[2] if task[0]=="room" else task[0]
			var id:int=task[1]
			count+=1
			var pair:=kind+str(id)
			if rooms.has(pair):continue
			rooms[pair]=true
			if kind=="dungeon":
				for j in FloorPlan.LAYOUTS+1:inspect(FloorPlan.new(id,0,j).result,id,kind)
			else:
				var node:=Node3D.new()
				root.add_child(node)
				var district=Streets.new()
				inspect(district.city(node,id) if kind=="city" else district.interior(node,id,kind),id,kind)
				node.free()
	for k in s.witness.LABEL:
		for r in [-1,0,1]:
			var m:Mesh=s.witness.Bench.new().build(k,r,92)
			if m.get_surface_count()!=1 or m.get_aabb().size.length()>3.:errors.append([k,r,"mesh"])
	if rescue_sites!=14:errors.append("missing First City rescue sites")
	var cfg=ConfigFile.new()
	cfg.set_value("saga","work34",{"wrong":"invalid",12:1,83:-1,88:8})
	cfg.set_value("saga","ledger34",{76:[0,"castle",1],77:[38,"inn",1],78:[0,"bed",1]})
	s.witness.read_save(cfg)
	if s.witness.history!={76:[0,"castle",1]} or s.witness.progress!={88:8}:errors.append("corrupt ledger")
	# A trace in a neighbouring room must not count as the primary rescue.
	var ledgers:={656:[16,"house",0],657:[16,"house",1],660:[16,"temple",0],661:[16,"market",1],664:[16,"city",0],665:[16,"cellar",1]}
	cfg.set_value("saga","ledger34",ledgers)
	cfg.set_value("saga","work34",{656:255,657:255,660:255,661:255,664:255,665:255})
	s.witness.read_save(cfg)
	if s.witness.history!=ledgers or not s.witness.progress.is_empty():errors.append("First City records")
	cfg.set_value("saga","ledger34",{656:[16,"city",0],657:[15,"house",0],660:[16,"market",1],661:[16,"temple",0],664:[16,"cellar",1],665:[16,"city",0]})
	s.witness.read_save(cfg)
	if not s.witness.history.is_empty():errors.append("First City records from the wrong venue")
	if s.BOOK.CHAPTERS[227][3]!=["dungeon",12,"0"]:errors.append("ore samples on the first floor")
	if s.trace_goal(229)!=["room",12,"forge"]:errors.append("copper in the forge")
	if s.trace_goal(263)!=["room",0,"inn"] or s.trace_goal(265)!=["room",0,"inn"]:errors.append("two separate tasks in the inn")
	if s.trace_goal(264)!=["room",0,"castle"]:errors.append("music box comb in the castle")
	if s.trace_goal(267)!=["room",0,"temple"] or s.BOOK.CHAPTERS[269][3]!=["room",0,"house"]:errors.append("prophecy and final channel")
	if count!=188:errors.append(["expected 188 objectives",count])
	print("WORKMAP34 ",count," objectives ",rooms.size()," venues ",floors," layouts ",smallest," entry ",site_gap," other site ",errors.size()," failures ",errors.slice(0,5))
	quit(int(not errors.is_empty()))

func _initialize():run.call_deferred()
