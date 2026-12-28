extends "wander28.gd"

# Exercise the live gate, crossing, swaps and the private wardrobe. No
# dependency on a writable project, graphics driver or user profile.
var seen:={}

func geometry33(node:MeshInstance3D,city:bool):
	var model:=node.mesh
	verify(model.get_surface_count()==1,"one draw per overlay")
	if seen.has(city):
		verify(seen[city]==model,"reuse after returning from Retro")
		return
	seen[city]=model
	var mesh:=model.surface_get_arrays(0)
	var xyz:PackedVector3Array=mesh[Mesh.ARRAY_VERTEX]
	var uv:PackedVector2Array=mesh[Mesh.ARRAY_TEX_UV]
	var ns:PackedVector3Array=mesh[Mesh.ARRAY_NORMAL]
	var colors:PackedColorArray=mesh[Mesh.ARRAY_COLOR]
	verify(xyz.size()==uv.size() and uv.size()==ns.size(),"per-face coordinates")
	var mapped:=0
	var valid:=true
	var bronze:=0
	var metal:=0
	for i in range(0,xyz.size(),3):
		var anchor:=xyz[i]
		var role:=colors[i].a
		if uv[i]!=Vector2.ZERO:
			mapped+=1
			var winding:=(uv[i+1]-uv[i]).cross(uv[i+2]-uv[i])
			valid=valid and absf(winding-4.)<.001 and ns[i].is_finite()
			valid=valid and (role<.05 or (role>.55 and role<.65))
			for j in 3:
				valid=valid and uv[i+j].abs()==Vector2.ONE
		elif role>.25 and role<.46:
			if city:
				if absf(anchor.x-21.33)>.21 or absf(anchor.z)>2.32 or anchor.y>.06:continue
			elif absf(anchor.x)<1.49 or absf(anchor.x)>3. or anchor.y>.03:continue
			if role>.36:bronze+=1
			else:metal+=1
	verify(valid and xyz.size()%3==0,"UV range and winding")
	if city:
		verify(mapped>800 and metal>700 and bronze>300,"drain at guard and individual stone edges")
	else:
		verify(mapped==168 and bronze==288 and metal==96,"42 split planks and iron keys")
	print("SURFACE33 ",node.name," triangles ",xyz.size()/3," mapped ",mapped," iron ",metal," brass ",bronze)

func tiers33(city:bool):
	g.spawn_stage(0 if city else 1,city)
	await process_frame
	var decor=g.display16.lighting.decor
	var who:Node=g.town.root if city else g.abbey
	var old:Mesh
	for q in [0,1,2,3,2,0,3]:
		g.quality=q
		g.display16.shadow_mode=(q+1)%3
		g.tune_rendering()
		var node:MeshInstance3D=who.get_node_or_null("EastGateStonework" if city else "GnollHill/BridgeBoards")
		verify(g.sun.shadow_enabled==(g.display16.shadow_mode!=0),"independent shadows")
		verify((g.hero.cape28!=null)==(q>=2),"cape tier")
		if q==0:
			if city:
				verify(not node or not node.visible,"no paving in retro")
			else:
				if old:verify(node.mesh==old,"retro boards restored")
				old=node.mesh
			await process_frame
			continue
		verify(node and node.visible,"street or deck present")
		var mat:ShaderMaterial=node.mesh.surface_get_material(0)
		verify(mat==decor.finish and mat.get_shader_parameter("grade33")==q,"live quality switch")
		geometry33(node,city)
		if q>=2:
			var cape=g.hero.cape28.thread
			var trim=g.hero.sculpt24.detail.material_override
			verify(cape.get_shader_parameter("close_up")==(q==3),"thread relief")
			verify(cape.get_shader_parameter("felt33")==preload("res://actors/wool.png"),"shared felt")
			verify(trim.get_shader_parameter("toolmarks33")==preload("res://actors/tempered.png"),"shared tool marks")
			verify(trim.get_shader_parameter("precise")==(q==3),"armour tier")

func run():
	path="user://surface33_%s.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.command("enter")
	g.muted=true
	g.quest_taken=true
	g.display16.adaptive=false
	await tiers33(true)
	await tiers33(false)
	await finish()
	print("SURFACE33 ",checks," checks, failures ",failures)
	quit(int(not failures.is_empty()))
