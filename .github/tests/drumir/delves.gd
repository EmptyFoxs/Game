extends SceneTree

const Hollows=preload("res://delves/hollows.gd")
const DIRECTIONS=[Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP]

# Use only the exported rectangles, not the builder's internal map. A hero
# with a 0.35 m radius must fit the whole way, before and after the lever.
func reachable(floor_data:Dictionary,sealed:bool)->Dictionary:
	var blocks:={}
	var walls:Array=floor_data.walls.duplicate()
	if sealed:walls.append(floor_data.gate)
	for rect in walls:
		var b:Rect2=rect.grow(.35)
		for y in range(ceili(b.position.y),floori(b.end.y)+1):
			for x in range(ceili(b.position.x),floori(b.end.x)+1):
				blocks[Vector2i(x,y)]=true
	var todo:=[Vector2i(floor_data.start)]
	var found:={}
	while not todo.is_empty():
		var p:Vector2i=todo.pop_back()
		if found.has(p) or blocks.has(p) or not floor_data.bounds.has_point(p):continue
		found[p]=true
		for d in DIRECTIONS:todo.append(p+d)
	return found

func _initialize():
	var dungeon:=Hollows.new()
	var count:=0
	var seen:={}
	var triangles:=0
	var started:=Time.get_ticks_msec()
	for region in 36:
		assert(not dungeon.name_of(region).is_empty())
		var n:=dungeon.floors(region)
		assert(n>=1 and n<=4)
		for level in n:
			count+=1
			var area:=Node3D.new()
			var floor_data:=dungeon.build(area,region,level)
			var label:="%s / %s"%[dungeon.name_of(region),floor_data.title]
			assert(not seen.has(label),label)
			seen[label]=true
			var mesh:MeshInstance3D=area.get_node("Галереи")
			assert(mesh.mesh.get_surface_count()==1 and mesh.material_override!=null,label)
			var indices:int=mesh.mesh.surface_get_array_index_len(0)
			assert(indices>3000,label)
			triangles=maxi(triangles,floori(indices/3.))
			var nav=preload("res://journey/navigation.gd").new()
			nav.setup(floor_data)
			nav.walls.append(floor_data.gate)
			var before:=reachable(floor_data,true)
			var after:=reachable(floor_data,false)
			assert(before.has(Vector2i(floor_data.start)),label)
			assert(after.size()>before.size(),label)
			var sites:={}
			for s in floor_data.sites:
				assert(not s.title.is_empty() and not sites.has(s.key),label)
				sites[s.key]=s.pos
				assert(nav.plan(floor_data.start,s.pos).is_empty()==(s.key=="relic"),label+" route "+s.key)
				assert(after.has(Vector2i(s.pos)),label+" "+s.key)
				assert(before.has(Vector2i(s.pos))==(s.key!="relic"),label+" "+s.key)
			assert(sites.has_all(["exit","chest","chest2","secret","relic","boss" if level==n-1 else "down"]),label)
			assert(sites.size()==6,label)
			assert(floor_data.enemies.size()>=2 and floor_data.traps.size()>=1,label)
			for p in floor_data.enemies+floor_data.traps:assert(before.has(Vector2i(p)),label)
			dungeon.tick(.05,floor_data.start)
			assert(area.get_node("Решётка").visible and not area.get_node("Реликвия").visible,label)
			dungeon.unlock()
			nav.walls.erase(floor_data.gate)
			nav.grids.clear()
			assert(not nav.plan(floor_data.start,sites.relic).is_empty(),label+" open vault")
			dungeon.tick(.08,sites.relic)
			assert(not area.get_node("Решётка").visible and area.get_node("Реликвия").visible,label)
			dungeon.take("relic")
			assert(not area.get_node("Реликвия").visible,label)
			for k in ["chest","chest2"]:
				dungeon.take(k)
				assert(area.get_node(k).rotation.x<-.5,label)
			for i in floor_data.traps.size():
				dungeon.disarm(i)
				assert(not area.get_node("Ловушка%d"%i).visible,label)
			area.free()
			dungeon.tick(.1,floor_data.start)
	assert(count==85)
	check_surface()
	print("Verified %d dungeon floors in %d ms, max %d static triangles"%[count,Time.get_ticks_msec()-started,triangles])
	quit()

func check_surface():
	var scenery=preload("res://wild/scenery.gd").new()
	var geo=preload("res://wild/geo.gd").new()
	scenery.is_land=geo.land
	var entrance:=Vector2(-8.6,0)
	var protected:=[entrance,-entrance,Vector2(0,5),Vector2.ZERO,Vector2(-4,2),Vector2(-4,-3),Vector2(4,-2)]
	for i in scenery.Outcrops.LANDSCAPES:
		for hub in [true,false]:
			var area:=Node3D.new()
			var c:Vector2=geo.center(i)
			area.position=Vector3(c.x,0,c.y)
			var blocks:Array=scenery.build(geo.BIOMES[i],9281+i,area,hub,protected,i,entrance)
			assert(area.has_node("Soil"))
			if hub:assert(area.has_node("Approach_"+scenery.Outcrops.LANDSCAPES[i]))
			for solid in blocks:
				for p in protected:assert(p.distance_to(Vector2(solid.x,solid.y))>solid.z+.36)
			area.free()
