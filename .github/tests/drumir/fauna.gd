extends SceneTree

# Exercise live encounter slots in the same streamed world as the player.
# This suite does not inject drops, substitute terrain or force a spawn.
const Rules=preload("res://wild/packs/ranges.gd")
const Book=preload("res://wild/packs/bestiary.gd")
var g
var w
var p
var checks:=0
var errors:=[]
var fields:=0
var rare:=0
var groups:=[]
var seen:={}
var families:={}
var lines:={}
var habits:={}

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,what:String):
	checks+=1
	if not ok and not errors.has(what):
		errors.append(what)
		printerr("FAIL ",what)

func population():
	var lo:=Vector2i((w.data.LOW/p.GROUP_STEP).floor())
	var hi:=Vector2i((w.data.HIGH/p.GROUP_STEP).ceil())
	for i in w.count():groups.append({"sightings":{},"rare":0,"nearest":{},"slots":0})
	for x in range(lo.x,hi.x):
		for y in range(lo.y,hi.y):
			var k:=Vector2i(x,y)
			var a:Dictionary=p._field(k)
			if a.is_empty():continue
			var row:Array=Rules.DENIZENS[a.area]
			var data:Dictionary=groups[a.area]
			var sightings:Dictionary=data.sightings
			fields+=1
			var again:Dictionary=p._field(k)
			check(a.roles==again.roles and a.dir==again.dir and a.pos==again.pos,"unstable patrol "+a.key)
			check(a.roles.size() in [1,2,3] and not a.roles.has("warden"),"boss or overfull "+a.key)
			check(a.pos.distance_to(w.center(a.area))>=26. and a.pos.distance_to(p.lair(a.area))>=15.,"protected site "+a.key)
			data.slots+=a.roles.size()
			for j in a.roles.size():
				var role:String=a.roles[j]
				check(Book.DROPS.has(role) and Book.VITALITY.has(role) and role in row.slice(0,4),"unlisted creature "+role)
				sightings[role]=sightings.get(role,0)+1
				seen[role]=true
				for other in j:
					check(Rules.offset(a,j).distance_to(Rules.offset(a,other))>1.38,"overlapping formation "+a.key)
			if not a.guest:continue
			rare+=1
			data.rare+=1
			check(a.roles==[row[0],row[3]],"rare group "+a.key)
			if data.nearest.is_empty() or data.nearest.pos.distance_to(w.center(a.area))>a.pos.distance_to(w.center(a.area)):
				data.nearest=a
	check(rare>0 and rare<fields*.13,"visitors outweigh residents")
	for role in Book.VITALITY:
		if role!="warden":check(seen.has(role),"removed creature "+role)
	for i in w.count():
		var row:Array=Rules.DENIZENS[i]
		var count:Dictionary=groups[i].sightings
		var area:String=w.hub_name(i)
		families[row[4]]=true
		lines[row[5]]=true
		habits[row[6]]=true
		check(w.monster_names(i).begins_with(row[4]) and not p.habit(i).is_empty(),"chart mismatch "+area)
		check(p.visitor_name(i)==Rules.SHORT[row[3]] and groups[i].rare>0,"missing visitor "+area)
		check(count.has(row[0]) and count.has(row[1]) and (row[2]==null or count.has(row[2])),"missing resident "+area)
		for role in count:
			if role==row[0]:continue
			check(count[row[0]]>count[role],"resident not dominant "+area)
	check(families.size()==36 and lines.size()==8 and habits.size()==10,"missing regional identities")

func live(i:int):
	var target:Dictionary=groups[i].nearest
	if target.is_empty():return
	var row:Array=Rules.DENIZENS[i]
	var area:String=w.hub_name(i)
	w.enter(target.pos)
	await process_frame
	for j in 18:g.step(1./30.)
	var pair:={}
	for f in g.foes:
		if f.pack.group==target.key:pair[f.pack.member]=f
		if f.pack.story or not f.pack.group.begins_with("f"):
			check(not f.pack.has("habit"),"altered scripted encounter "+area)
	check(pair.size()==2,"missing field pair "+area)
	if pair.size()!=2:return
	var local:Dictionary=pair[0]
	var visitor:Dictionary=pair[1]
	check(local.title.contains(row[4]) and local.pack.role==row[0] and local.pack.native,"wrong breed "+area)
	check(local.node.find_child("Territory"+str(i),true,false)!=null,"missing ornament "+area)
	check(visitor.pack.guest and visitor.pack.role==row[3] and visitor.title.begins_with("Гость"),"wrong guest "+area)
	for f in pair.values():
		check(w.data.land(f.pack.home) and w.region(f.pack.home)==i,"illegal spawn "+area)
		check(f.pack.habit==row[6] and f.pack.line==row[5],"lost formation "+area)
		var next:=Rules.next_goal(f.pack.duplicate())
		check(next.is_finite() and next.distance_to(f.pack.home)<3.1,"unbounded patrol "+area)
	var slot:int=Book.DROPS[visitor.pack.role]
	var count:int=g.gear.materials[slot]
	g.damage_foe(visitor,999999.,Vector2.ZERO,true)
	g.damage_foe(visitor,999999.,Vector2.ZERO,true)
	check(g.gear.materials[slot]==count+2 and p._expiry.has(visitor.pack.key),"wrong visitor reward "+area)
	check(not local.dead and not p._expiry.has(local.pack.key),"whole pack expired "+area)
	for j in 4:g.step(1./30.)
	check(not local.dead,"leader vanished "+area)

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://fauna_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.command("enter")
	w=g.wild
	p=w.packs
	population()
	for i in w.count():await live(i)
	print("FAUNA | territories=",families.size()," outdoor roles=",seen.size()," groups=",fields," visitors=",rare," formations=",lines.size()," habits=",habits.size()," checks=",checks," failures=",errors)
	quit(0 if errors.is_empty() else 1)
