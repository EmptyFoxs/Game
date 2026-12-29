extends "hinter34.gd"

# This second pass covers all remaining streamed land, including the
# smallest fragments of shore not touched by any town or route survey.
const COAST:=Vector2i(1,12)
const SHOW:={0:Vector2(42,-41),3:Vector2(51,427),4:Vector2(-182,102),
	11:Vector2(181,-388),15:Vector2(-333,-285),19:Vector2(655,-283),
	24:Vector2(-353,563),27:Vector2(-43,-247),30:Vector2(-663,347),
	35:Vector2(286,339)}

class Previous extends Snapshot:
	func previous(id:int,q:int)->ArrayMesh:
		_s=SurfaceTool.new()
		_s.begin(Mesh.PRIMITIVE_TRIANGLES)
		match id:
			2:
				for i in q:_berry(i,true)
				_flake(0)
			3:
				for i in q+1:_leaf(i,false)
				_poppy(0)
			11:
				for i in mini(q,2):_wood(i,"dwarf_pine")
				if q==3:_flake(0)
				_flake(1)
			13:
				_flake(0)
				for i in q+1:_disk(i,"saxifrage")
			18:
				for i in mini(q,2):_spire(i,"lily")
				if q==3:_leaf(4,false)
				for i in 3:_leaf(i,false)
			23:
				for i in q+2:_reed(i,"glassgrass")
				_flake(1)
			25:
				_flake(0)
				for i in mini(q,2):_pillow(i,"reindeer")
				if q==3:_flake(2)
			30:
				for i in mini(q,2):_wood(i,"emberroot")
				if q==3:_flake(0)
				_flake(1)
			_:
				_understory(id,q)
		_s.index()
		return _s.commit()

var cape_checked:=false

func _measure(k:Vector2i,entry:Dictionary):
	if k==COAST:
		var rows:Array=w.chunks[k].root.find_children("Road34_*","MultiMeshInstance3D",true,false)
		if rows.size()==1:
			var node=rows[0]
			verify(entry.layout.size()==1 and entry.fill.is_empty() and entry.layout.has("bloom"),"single surviving coastal species")
			for q in [0,3,1,2,0,1]:
				w.scenery.quality=q
				w.scenery.update_detail({k:w.chunks[k]})
				verify(node.is_visible_in_tree()==(q>0) and not node.cast_shadow,"coastal quality toggle")
				if q==0:continue
				verify(node.multimesh.visible_instance_count==1 and node.visibility_range_end==0.,"one seed held across margin")
				verify(node.multimesh.mesh==w.scenery.pasture.meshes["poppy"+str(q)],"native ground cover")
			var place:Vector3=entry.layout.bloom[0].origin
			verify(place.distance_to(Vector3(-23.39914,0.,-23.05573))<.004,"last coastal root retained")
			cape_checked=true
	super._measure(k,entry)

func _verify_totals():
	verify(cape_checked,"previously omitted coastal batch")
	verify(full_count>=570 and field_count>=420 and total34>82000 and restored34.x>3000,"all remaining land")
	verify(offgrid_count>70000 and offgrid_now.x<20 and offgrid_now.y<5 and offgrid_now.z<5,"shifted half-step")
	verify(probe_count>69000 and left_now.x*5<left_then.x*4 and left_now.y<left_then.y and left_now.z<=left_then.z,"independent offset")

func run():
	probe=Previous.new()
	regions=[]
	for id in 36:
		if id not in AREAS:regions.append(id)
	lenses=SHOW
	extra_views=[11,30]
	projection_gain=1.15
	caption="COPPICE34"
	stamp="coppice"
	soil_switch="coppice34"
	await super.run()
