extends "wells34.gd"

# The laboratory pass checks the meshes on every replay seed. The live pass
# uses wells34's uninterrupted joystick / HUD route and reloads the profile.
const Sluice=preload("res://delves/sluice34.gd")
const Map=preload("res://delves/strata.gd")
var peaks:=[0,0,0,0]
var samples:=[]
var visited:=[]
var active_checks:=0

func surface(mesh:Mesh)->int:
	verify(mesh and mesh.get_surface_count()==1,"single surface")
	var a=mesh.surface_get_arrays(0)
	var box:AABB=mesh.get_aabb()
	verify(box.is_finite() and box.end.y<4.,"under gallery cap")
	var good:=true
	for v:Vector3 in a[Mesh.ARRAY_NORMAL]:
		if not v.is_finite() or v.length_squared()<.97:good=false
	verify(good,"unit normals throughout")
	return a[Mesh.ARRAY_INDEX].size()/3

func lab():
	for floor_id in 2:
		for layout in range(14 if floor_id==0 else 13):
			var m=Map.new(0,floor_id,layout)
			var before=m.result.duplicate(true)
			var previous:=0
			var coords:=Transform3D.IDENTITY
			for q in [1,2,3]:
				var art=Sluice.new()
				var fixed=art.sculpture(m,q)
				var rotor=art.rotor()
				var tris:=surface(fixed)+surface(rotor)
				if q==1:coords=art.anchor
				verify(coords==art.anchor,"quality must not move pivot")
				verify(tris>=previous and tris<11000,"mesh budget "+str(tris))
				peaks[q]=maxi(peaks[q],tris)
				previous=tris
				for basis:Transform3D in [art.anchor,art.second]:
					verify(basis!=Transform3D.IDENTITY,"missing mount %s %s"%[floor_id,layout])
					for x in [-1,0,1]:
						var b:Vector3=basis*Vector3(x,0,-.5)
						verify(not m.open(Vector2i(roundi(b.x),roundi(b.z))),"backing stays on closed cell")
				if q==3 and layout in [0,13]:
					print("SLUICE34 ",m.result.title," ",art.anchor.origin," ",art.second.origin," ",tris)
					var sig:=hash(rotor.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
					verify(sig not in samples,"distinct rotor silhouette")
					samples.append(sig)
			verify(m.result==before,"geometry changed plan")
	print("SLUICE34 27 configurations x3, peaks ",peaks)

func shot(label:String):
	if l.active and l.kind=="dungeon":
		await process_frame
		var h=l.hollows
		if l.annex:
			verify(not h._fixed and not h._drive,"annex unchanged")
		else:
			if not is_instance_valid(h._fixed) or not is_instance_valid(h._drive):
				verify(false,"missing linked assembly "+label)
				return
			var obstacles:Array=l.nav.walls.duplicate()
			var sites:Dictionary=l.sites.duplicate(true)
			var angle:float=h._stroke
			var original:Transform3D=h._drive.transform
			var id:int=h._drive.get_instance_id()
			var saved_shadow:int=g.display16.shadow_mode
			for quality in [0,1,2,3]:
				for shading in 3:
					g.quality=quality
					g.display16.shadow_mode=shading
					g.tune_rendering()
					verify(h._fixed.visible==(quality!=0) and h._drive.visible==h._fixed.visible,"retro")
					verify(h._drive.get_instance_id()==id and h._drive.transform.is_equal_approx(original),"preset retained shaft")
					verify(h._drive.material_override==h._material and h._fixed.material_override==h._material,"indoor cut")
					verify(g.sun.shadow_enabled==(shading>0) and not h._drive.cast_shadow and not h._fixed.cast_shadow,"shadows")
					verify(l.sites==sites and l.nav.walls==obstacles and is_equal_approx(h._stroke,angle),"same gates and sites")
			g.display16.shadow_mode=saved_shadow
			g.tune_rendering()
			visited.append(label)
			if l.done("secret"):
				verify(h._released,"lever engages drive")
				for i in 54:frame()
				verify(h._stroke==1. and is_equal_approx(h._drive.rotation.z,h._angle),"completed turn")
				if angle<1.:verify(h._drive.transform!=original,"shaft animated")
				active_checks+=1
	await super.shot(label)

func test_route():
	lab()
	await super.test_route()
	verify(visited==["04-cistern","06-lever","07-keeper","08-locks","09-prize"] and active_checks==2,"all live rooms")
	print("SLUICE34 live ",visited," open=",active_checks)
