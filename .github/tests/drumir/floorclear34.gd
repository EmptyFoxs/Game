extends SceneTree

# Build the real gallery in the same order and with the same random state
# as Hollows.build. Use the resulting collision map, including every real
# pedestal in Mason._decorate, not only walls from the raw tunnel plan.
const Saga=preload("res://saga/saga.gd")
const Loc=preload("res://journey/locations.gd")
const Grym=preload("res://saga/grym34.gd")
const Plan=preload("res://delves/strata.gd")
const Vault=preload("res://delves/vaults.gd")
const Landmarks=preload("res://delves/landmarks.gd")
const Annex=preload("res://delves/annex.gd")
const Hatch=preload("res://delves/chamber.gd")
const Replay=preload("res://delves/reprise34.gd")
const Cabinet=preload("res://delves/reliquary34.gd")
const Catch=preload("res://delves/snares34.gd")

var l=Loc.new()
var s=Saga.new()
var checked:=0
var floors:=0
var caches:=0
var obstacles:=0
var anchors:=0
var failed:=[]
var tag:=""
var catalog:={}
var labels:={}

func expect(condition:bool,label:String,p:Vector2):
	checked+=1
	if not condition:
		failed.append([tag,label,p])
		if failed.size()<65:print("BLOCKED ",tag," ",label," ",p)

func point(name:String,p:Vector2,space:=.345):
	var start:Vector2=l.data.start
	expect(p.is_finite() and l.valid(p,space),name+" free",p)
	if p.is_finite():
		var path:PackedVector2Array=l.nav.plan(start,p)
		expect(not path.is_empty() and path[-1].is_equal_approx(p),name+" access",p)
	labels[name]=labels.get(name,0)+1
	anchors+=1

func grym():
	for side in [-1,1]:
		var p:=Grym.station(l.data,side)
		var title:="Grym" if side<0 else "Knife"
		point(title,p,.45)
		expect(l.clear_path(l.data.start,p,.45),title+" approach",p)
		expect(p.distance_to(l.data.start)>2.2,title+" stair",p)
		if l.data.mode:expect(p.distance_to(Replay.point(l.nav,l.data))>1.4,title+" stand",p)
		l.sites[title]={"pos":p}

func local_prop(name:String,anchor:Vector2):
	var pos:Vector2=s.fittings.position_at(l,anchor)
	point(name,pos,.47)
	for t in l.data.traps:expect(pos.distance_to(t)>1.21,name+" trap",pos)
	for k in l.sites:expect(pos.distance_to(l.sites[k].pos)>.97,name+" near "+k,pos)
	l.sites[name]={"pos":pos}

func cache(id:int,level:int,layout:int):
	tag+="/annex"
	var p=Plan.new(id,level,layout)
	var annex=Annex.new()
	annex.carve(p,id==20 and layout==Vault.ID)
	var before:int=p.result.walls.size()
	annex.draw(p)
	l.data=p.result
	obstacles+=l.data.walls.size()-before
	l.nav.setup(l.data)
	l.sites.clear()
	for site in l.data.sites:
		l.sites[site.key]=site
		point(site.key,site.pos)
	for k in l.sites:
		var pos:Vector2=l.sites[k].pos
		expect(not l.nav.plan(pos,l.sites.backdoor.pos).is_empty(),"backdoor",pos)
	caches+=1

# Test the real interaction band for the two wedges, before reaching spikes.
func can_pin(start:Vector2,trap:Vector2,path:PackedVector2Array)->bool:
	for q in path:
		var delta:Vector2=q-start
		var count:=maxi(1,ceili(delta.length()/.16))
		for n in count:
			var p:=start+delta*(float(n)/count)
			var d:=p.distance_to(trap)
			if d<.85:return false
			if d<=2.18 and l.valid(p,.345) and l.clear_path(p,trap,.04):return true
		start=q
	return false

func inspect(id:int,level:int,layout:int):
	tag="%d/%d/%d"%[id,level,layout]
	l.region=id
	l.kind="dungeon"
	l.level=level
	l.vault=layout==Vault.ID
	l.sites.clear()
	var p=Plan.new(id,level,layout)
	var before:int=p.result.walls.size()
	var builder=Landmarks.new()
	builder.draw(p)
	l.data=p.result
	obstacles+=l.data.walls.size()-before
	floors+=1
	l.nav.setup(l.data)
	l.nav.walls.append(l.data.gate)
	var guard:bool=l.vault and Vault.rule(id)==Vault.WARDEN
	for k in l.data.sites:
		l.sites[k.key]=k
		if k.key=="relic" or (k.key=="boss" and guard):
			expect(l.nav.plan(l.data.start,k.pos).is_empty(),"premature "+k.key,k.pos)
		else:point(k.key,k.pos)
	if id==0 and level==0 and not l.vault:grym()
	var hatch=Hatch.new()
	hatch.clock=id==20 and l.vault
	if not hatch.clock:
		var at:Vector2=hatch._threshold(l)
		point("hatch",at)
		l.sites["draft"]={"pos":at}
	if l.vault:
		point("cabinet",Cabinet.display_point(l.nav,l.data),.48)
	elif layout:
		var pos:=Replay.point(l.nav,l.data)
		point("reprise",pos,.425)
		l.sites["r34_start"]={"pos":pos}
	for pos in l.data.traps:
		var path:PackedVector2Array=l.nav.plan(l.data.start,pos)
		var brake:=Catch.braking(l.nav,l.data.start,pos,path)
		expect(not path.is_empty(),"trap",pos)
		if l.data.mode!=2:expect(not brake.is_empty() and l.valid(brake[-1],.345),"brake",pos)
		else:expect(can_pin(l.data.start,pos,path),"wedge",pos)
	for pos in l.data.enemies:point("patrol",pos)
	if level==0 and not l.vault:
		var bench:Vector2=s.witness.spot(l)
		point("witness",bench,.50)
		for k in l.sites:expect(bench.distance_to(l.sites[k].pos)>.97,"witness near "+k,bench)
		for t in l.data.traps:expect(bench.distance_to(t)>1.21,"witness trap",bench)
		l.sites["witness34"]={"pos":bench}
		if catalog.has(id):
			local_prop("trace",l.data.start)
			for event in catalog[id]:
				local_prop("work",l.sites[event].pos)
				var other:Vector2=l.sites.secret.pos if event=="chest" else l.sites.chest2.pos
				if l.sites[event].pos.distance_to(other)<6.:other=l.data.start
				local_prop("pass",other)
				l.sites.erase("work")
				l.sites.erase("pass")
	l.nav.walls.erase(l.data.gate)
	l.nav.grids.clear()
	if hatch.clock:point("clock",hatch._threshold(l))
	point("relic",l.sites.relic.pos)
	if guard:point("guardian",l.sites.boss.pos)
	expect(not l.nav.plan(l.sites.relic.pos,l.sites.exit.pos).is_empty(),"return",l.sites.exit.pos)

	cache(id,level,layout)

func _initialize():
	for i in range(21,270):
		for goal in [s.BOOK.CHAPTERS[i][3],s.trace_goal(i)]:
			if goal[0] not in ["chest","secret"]:continue
			if not catalog.has(goal[1]):catalog[goal[1]]=[]
			if goal[0] not in catalog[goal[1]]:catalog[goal[1]].append(goal[0])
	for id in Plan.BOOK.size():
		inspect(id,0,Vault.ID)
		for j in Plan.BOOK[id][1].split("|").size():
			for k in Plan.LAYOUTS+1:inspect(id,j,k)
		print("FLOORCLEAR34 region ",id," total ",floors," blockers ",obstacles," issues ",failed.size())
	print("FLOORCLEAR34 ",floors," floors ",caches," caches ",obstacles," blockers ",anchors," sites ",labels," checks ",checked," issues ",failed.size()," ",failed.slice(0,12))
	quit(int(not failed.is_empty() or floors!=1141 or caches!=1141))
