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

func inspect(data:Dictionary,id:int,kind:String):
	l.data=data
	l.region=id
	l.kind=kind
	l.sites.clear()
	l.nav.setup(data)
	if kind=="dungeon":l.nav.walls.append(data.gate)
	for t in data.sites:l.sites[t.key]=t
	var point:Vector2=s.witness.spot(l)
	smallest=minf(smallest,point.distance_to(data.start))
	for t in data.sites:site_gap=minf(site_gap,point.distance_to(t.pos))
	if not l.valid(point,.43) or l.nav.plan(data.start,point).is_empty() or point.distance_to(data.start)<2.2:errors.append([id,kind,point])
	if kind=="dungeon":floors+=1

func run():
	if s.trace_goal(154)!=["dungeon",3,"0"]:errors.append("sediment floor")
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
	var cfg=ConfigFile.new()
	cfg.set_value("saga","work34",{"wrong":"invalid",12:1,83:-1,88:8})
	cfg.set_value("saga","ledger34",{76:[0,"castle",1],77:[38,"inn",1],78:[0,"bed",1]})
	s.witness.read_save(cfg)
	if s.witness.history!={76:[0,"castle",1]} or s.witness.progress!={88:8}:errors.append("corrupt ledger")
	print("WORKMAP34 ",count," objectives ",rooms.size()," venues ",floors," layouts ",smallest," entry ",site_gap," other site ",errors.size()," failures ",errors.slice(0,5))
	quit(int(not errors.is_empty() or count!=179))

func _initialize():run.call_deferred()
