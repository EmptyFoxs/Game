extends RefCounted

const Crowd=preload("res://residents/traffic.gd")
const ROUTES=[["guard","herald"],["merchant","smith"],["gravekeeper","priest"],["herald","merchant"]]

# The starting city uses a different hero grid. Its passersby stop short of
# the actual vendors and still reserve the same building footprints.
static func populate(town):
	var flow:=Crowd.new()
	town.root.set_meta("town_crowd",flow)
	flow.nav.setup({"bounds":Rect2(town.BASE,-town.BASE*2.),"walls":town.root.solids})
	for key in town.npcs:
		flow.nav.walls.append(Rect2(town.SPOTS[key]-Vector2.ONE*.43,Vector2.ONE*.86))
	var reserved:=[]
	for i in ROUTES.size():
		var stops:=PackedVector2Array()
		var centers:=PackedVector2Array()
		for key in ROUTES[i]:
			var center:Vector2=town.SPOTS[key]
			for j in 32:
				var p:=center+center.direction_to(Vector2.ZERO).rotated((j+i)*2.39996)*(1.36+(j/8)*.39)
				if not flow.nav.valid(p,.4):continue
				var free:=true
				for other in reserved:
					if p.distance_squared_to(other)<1.21:free=false
				if free:
					reserved.append(p)
					stops.append(p)
					centers.append(center)
					break
		if stops.size()<2:continue
		var path:PackedVector2Array=flow.nav.plan(stops[0],stops[1],.4)
		var back:PackedVector2Array=flow.nav.plan(stops[1],stops[0],.4)
		if path.is_empty() or back.is_empty():continue
		path.append_array(back)
		var actor=town.spawn_npc("citizen",stops[0])
		var plan:={"node":actor,"points":path,"stops":stops,"tasks":ROUTES[i],"centers":centers}
		flow.add(plan,actor,{"key":"walker"+str(i),"pos":stops[0]},1.02+.12*i,340+i,.3+i*.65)
		town.walkers.append(plan)
	flow.nav.grids.clear()

static func tick(town,hero:Vector2,dt:float):
	for key in town.npcs:
		var actor=town.npcs[key]
		var p:Vector2=town.SPOTS[key]
		var greet:=p.distance_squared_to(hero)<9.
		var d:=hero-p if greet else -p
		var goal:=atan2(d.x,d.y)
		actor.rotation.y=rotate_toward(actor.rotation.y,goal,dt*3.7)
		actor.attend(angle_difference(actor.rotation.y,goal),greet,false,key)
	town.root.get_meta("town_crowd").tick(hero,"",dt,town.g.watch.hour())
