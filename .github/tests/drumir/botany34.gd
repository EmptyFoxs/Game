extends SceneTree
const Sprig=preload("res://bank34/sprigs.gd")
const Pasture=preload("res://bank34/pasture.gd")
const Geo=preload("res://wild/geo.gd")
var failed:=0
var count:=0

func check(value:bool,msg:String):
	count+=1
	if value:return
	failed+=1
	push_error(msg)

func _initialize():
	var maker:=Sprig.new()
	var seen:=[]
	for area in Geo.BIOMES.size():
		var kinds:Dictionary={}
		for base in Pasture.FORMS[Geo.BIOMES[area]]:
			var label:=Sprig.motif(area,base)
			if label!=base:kinds[label]=true
		if area not in [0,1,2,3,4,5,6,7,8,9,10,15]:
			check(kinds.is_empty(),"spill "+str(area))
			continue
		check(kinds.size()==1,"one variant "+str(area))
		for kind in kinds:
			check(not seen.has(kind),"distinct "+kind)
			seen.append(kind)
			var prev:=0
			for q in range(1,4):
				var mesh:=maker.make(kind,q)
				check(mesh.get_surface_count()==1,kind)
				var data:=mesh.surface_get_arrays(0)
				var cost:int=data[Mesh.ARRAY_INDEX].size()/3
				check(cost>prev and cost<=64 and cost<=maker.make(Sprig.BANKS[area][0],3).surface_get_array_index_len(0)/3,kind+" triangles "+str(cost))
				prev=cost
				var box:=mesh.get_aabb()
				check(box.position.y<0 and box.end.y>.05 and box.end.y<.7 and box.size.x<1.2 and box.size.z<1.2,kind+" bounds")
				for normal:Vector3 in data[Mesh.ARRAY_NORMAL]:
					check(normal.is_finite() and absf(normal.length()-1.)<.01,kind+" normal")
			print("SPRIG ",area," ",kind," ",prev)
	check(seen.size()==12,"W1 and W2 coverage")
	print("BOTANY34 ",count," checks, failures ",failed)
	quit(int(failed>0))
