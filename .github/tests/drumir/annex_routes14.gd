extends SceneTree
const Plan=preload("res://delves/strata.gd")
const Loc=preload("res://journey/locations.gd")
const Annex=preload("res://delves/annex.gd")
const Chamber=preload("res://delves/chamber.gd")
var count:=0
var errors:=[]
func inspect(id:int,level:int,layout:int):
	var p=Plan.new(id,level,layout)
	var l=Loc.new()
	l.data=p.result
	l.active=true
	l.kind="dungeon"
	l.region=id
	l.level=level
	l.vault=layout==Plan.Vault.ID
	var avoid:Array[Vector2]=[]
	for site in p.result.sites:avoid.append(site.pos)
	for x in p.result.traps+p.result.enemies:avoid.append(x)
	for key in p.halls:
		var center:=Vector2(p.halls[key])
		for delta in [Vector2(2,-2),Vector2(-2,-2),Vector2(2,2),Vector2(-2,2)]:
			var at:Vector2=center+delta
			if not p.open(Vector2i(at)):continue
			var ok:=true
			for other in avoid:
				if at.distance_squared_to(other)<3.05:ok=false
			if ok:p.result.walls.append(Rect2(at-.5*Vector2.ONE,Vector2.ONE))
	l.nav.setup(l.data)
	var c=Chamber.new()
	c.clock=l.vault and l.region==20
	if not c.clock:l.nav.walls.append(l.data.gate)
	for site in l.data.sites:l.sites[site.key]=site
	var hatch=c._threshold(l)
	if not l.valid(hatch,.345) or l.nav.plan(l.data.start,hatch).is_empty():
		errors.append([id,level,layout,hatch,"hatch"])
	var a=Annex.new()
	a.carve(p,c.clock)
	var n=l.nav
	n.setup(p.result)
	for side in [-1,1]:n.walls.append(Rect2(Vector2(3.1*side,2.44)-Vector2(.54,.54),Vector2(1.08,1.08)))
	for site in p.result.sites:
		if n.plan(p.result.start,site.pos).is_empty():
			errors.append([id,level,layout,site.key,site.pos,"annex"])
	count+=1
func _initialize():
	for id in Plan.BOOK.size():
		inspect(id,0,Plan.Vault.ID)
		for floor_i in Plan.BOOK[id][1].split("|").size():
			for variant in (Plan.LAYOUTS+1):inspect(id,floor_i,variant)
	print("PATH SWEEP ",count," failures ",errors.size()," ",errors.slice(0,8))
	quit(0 if errors.is_empty() else 1)
