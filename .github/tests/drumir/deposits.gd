extends SceneTree

const Deposits=preload("res://wild/deposits.gd")
# Sampled from the 0.12 world, including an island and a mainland mine.
const OLD={
	"r2331249_1":Vector2(-17.68391,2.322205),
	"r2413366_2":Vector2(17.05844,47.07445),
	"r1825032_6":Vector2(-706.7886,-271.8745),
	"r1825933_4":Vector2(-686.9858,-278.6053),
	"r1519990_0":Vector2(544.8163,-460.8949),
	"r1520891_7":Vector2(562.4445,-465.5467)}
var g
var w
var checks:=0
var failures:=0
var profile:="user://deposits_%d.cfg"%Time.get_ticks_usec()
var old_found:={}
var profiles:={}
var sources:={}
var counts:=[]
var seen:={}
var points:=[]
var coast_key:=""
var coast_pos:=Vector2.ZERO

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,message:String):
	checks+=1
	if not ok:
		failures+=1
		push_error("Deposits: "+message)

func contracts(i:int,local:Array):
	var previous:int=w.data.RESOURCES[w.biome(i)][0]
	var current:Dictionary=g.life.offer(i,0)
	check(current.mat==local[0] and current.goal in [2,3],"current board "+str(i))
	var cfg:=ConfigFile.new()
	cfg.set_value("life","order",current.duplicate())
	g.life.read_save(cfg)
	check(g.life.order==current,"current order survives reload "+str(i))
	cfg.set_value("life","order",{"kind":0,"from":i,"mat":previous,"goal":99999})
	g.life.read_save(cfg)
	var old:Dictionary=g.life.order
	check(old.mat==previous and old.goal==(2 if previous>=4 else 3),"preserve old target, recompute quantity "+str(i))
	check(local.find(old.mat) in [0,1],"legacy material within reach "+str(i))
	cfg.set_value("life","order",{"kind":0,"from":i,"mat":-9})
	g.life.read_save(cfg)
	check(g.life.order==current,"reject invalid material "+str(i))

func survey():
	# Tile the entire chart with disjoint 3x3 streamed windows. Inspect
	# spawned objects with their actual collision geometry and map region.
	for i in w.count():
		counts.append([0,0,0,0,0,0])
		points.append([])
	var low:Vector2i=w.cell(w.data.LOW)
	var high:Vector2i=w.cell(w.data.HIGH)
	for x in range(low.x,high.x+1,3):
		for y in range(low.y,high.y+1,3):
			w.stream(Vector2(x+1,y+1)*w.CELL,true)
			for item in w.objs.values():
				if not item.has("slot") or item.key.begins_with("starter"):continue
				var key:String=item.key
				var i:int=w.region(item.pos)
				var name:String=w.hub_name(i)
				var n:int=item.slot
				check(not seen.has(key),"duplicate "+key)
				seen[key]=true
				check(item.kind==w.data.KINDS[n] and item.title==Deposits.label(i,n),name+" material "+key)
				check(w.data.land(item.pos) and w.valid(item.pos,.36),name+" standable "+key)
				if OLD.has(key):
					old_found[key]=true
					check(item.pos.distance_to(OLD[key])<.002,name+" legacy position "+key)
					check(not w.available(item) and not item.node.visible,name+" depletion "+key)
				if key.begins_with("coast") and coast_key.is_empty():
					coast_key=key
					coast_pos=item.pos
				counts[i][n]+=1
				check(item.pos.distance_squared_to(w.center(i))>=17.*17.,name+" clear town")
				var gap:=INF
				for p in points[i]:gap=minf(gap,p.distance_to(item.pos))
				check(gap>=(6. if w.data.port(i) else 14.),name+" spaced out "+key)
				points[i].append(item.pos)
				for station in w.sites.get(w.cell(item.pos),[]):
					check(station.pos.distance_squared_to(item.pos)>=16.,name+" story clearance "+key)
			await process_frame

func verify_region(i:int):
	var name:String=w.hub_name(i)
	var origin:Vector2=w.center(i)
	var local:Array=w.resources(i)
	check(local==Deposits.LOCAL[i] and local.size()==3 and local[0]==Deposits.primary(i),name+" map")
	check(not profiles.has(Deposits.NAMES[i]) and not sources.has(Deposits.SOURCES[i]),name+" distinct resource name")
	profiles[Deposits.NAMES[i]]=true
	sources[Deposits.SOURCES[i]]=true
	contracts(i,local)
	var row:Array=counts[i]
	var fraction:float=float(row[local[0]])/points[i].size()
	check(row.min()>0 and fraction>=.70 and fraction<=.78,name+" all six and local majority "+str(row))
	var old:int=w.data.RESOURCES[w.biome(i)][0]
	check(row[old]>=2,name+" local supply covers pre-update contracts")
	w.stream(origin,true)
	var available:=0
	var in_town:=0
	var nearby:=[0,0,0,0,0,0]
	for item in w.objs.values():
		if not item.has("slot") or w.region(item.pos)!=i or item.key.begins_with("starter"):continue
		if w.cell(item.pos)==w.cell(origin):in_town+=1
		nearby[item.slot]+=1
		if w.available(item):available+=1
	var close_ratio:float=float(nearby[local[0]])/nearby.reduce(func(a,b):return a+b,0)
	check(nearby.min()>0 and close_ratio>=.70 and close_ratio<=.78,name+" nearby mix "+str(nearby))
	check(available>=3,name+" book and local quests")
	if w.data.port(i):
		check(w.objs.has("t_"+w.tales.voyage.lamp(i)) and w.clear(origin,origin+Vector2(0,-7),.4),name+" accessible beacon")
	else:check(in_town<=1,name+" no piles outside gates")
	print("   ",name," ",Deposits.label(i,local[0])," ",row)

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path=profile
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	w=g.wild
	check(w.count()==36 and Deposits.LOCAL.size()==36 and Deposits.SOURCES.size()==36,"full atlas")
	w.enter(w.START)
	for j in 3:
		var key:="starter"+str(j)
		check(w.objs.has(key) and w.objs[key].slot==j and w.available(w.objs[key]),"starting material "+key)
	var dry:={"starter1":77.}
	for key in OLD:dry[key]=88.
	var legacy:=ConfigFile.new()
	legacy.set_value("explore","clock",42.)
	legacy.set_value("explore","empty",dry)
	w.unload()
	w.read_save(legacy)
	w.enter(w.START,true)
	check(not w.available(w.objs.starter1),"legacy starter cooldown")
	var initial:={}
	for item in w.objs.values():
		if item.has("slot"):initial[item.key]=[item.pos,item.slot]
	await survey()
	# 0.12 shipped 4,397 nodes including three tutorial samples.
	check((seen.size()+3)*2<=4397,"less than half as many sites as 0.12")
	check(Deposits.label(7,0)=="Песчаник (Руда)" and Deposits.label(10,0)=="Красный железняк (Руда)","local mines")
	for i in w.count():
		verify_region(i)
		await process_frame
	for n in 6:
		var hint:String=g.crafting.source(g.crafting.P.RAW[n])
		var found:=false
		for i in w.count():
			if Deposits.primary(i)==n and hint.contains(w.hub_name(i)):found=true
		check(found,"crafting hints point to rich regions "+str(n))
	check(old_found.size()==OLD.size(),"all legacy keys retained")
	w.stream(w.START,true)
	for key in initial:
		check(w.objs.has(key) and initial[key]==[w.objs[key].pos,w.objs[key].slot],"deterministic after streaming "+key)
	check(not coast_key.is_empty(),"island supplements")
	if not coast_key.is_empty():
		w.depleted[coast_key]=90.
		var cfg:=ConfigFile.new()
		w.write(cfg)
		w.unload()
		w.read_save(cfg)
		w.enter(w.START,true)
		check(not w.available(w.objs.starter1),"starter cooldown persists")
		w.stream(coast_pos,true)
		check(not w.available(w.objs[coast_key]),"new island cooldown persists")
		w.travel_time=91.
		w.refresh()
		check(w.objs[coast_key].node.visible,"island deposit recovers")
		w.stream(w.START,true)
		check(w.objs.starter1.node.visible,"starter recovers")
	print("DEPOSITS ",profiles.size()," regions, ",seen.size()+3," nodes, ",checks," checks, ",failures," failures")
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	quit(1 if failures else 0)
