extends "wander28.gd"

const Rotor=preload("res://craft24/trim.gd")

func surface(model:Mesh,label:String,limit:int):
	verify(model.get_surface_count()==1,label+" batch")
	var data:=model.surface_get_arrays(0)
	var xyz:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var tris:PackedInt32Array=data[Mesh.ARRAY_INDEX]
	var valid:bool=data[Mesh.ARRAY_TEX_UV].size()==xyz.size()
	for pos in xyz:valid=valid and pos.is_finite()
	for i in tris:valid=valid and i>=0 and i<xyz.size()
	verify(valid and tris.size()%3==0 and tris.size()>0,label+" channels")
	verify(tris.size()<=3*limit,label+" budget")
	print("MILL34 ",label," triangles ",tris.size()/3)

func run():
	path="user://mill34_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.command("enter")
	g.display16.adaptive=false
	g.quest_taken=true
	g.quality=3
	g.spawn_stage(1)
	g.tune_rendering()
	await process_frame
	var river:ShaderMaterial=g.abbey.find_child("River",true,false).material_override
	var mill=g.abbey.get_node("Relief24/Mill")
	var spray:MeshInstance3D=mill.get_node("Runoff")
	mill.set_process(false)
	verify(mill.position==Rotor.AXLE,"mill at support")
	verify(mill.position.y+mill.mesh.get_aabb().position.y< -2.2,"blades touch water")
	verify(river.shader.get_shader_uniform_list().any(func(u):return u.name=="wheel"),"wake input")
	verify(mill.material_override.shader.get_shader_uniform_list().any(func(u):return u.name=="oak"),"rotating wood grain")
	verify(spray.material_override.shader.get_shader_uniform_list().any(func(u):return u.name=="spin"),"runoff input")
	verify(spray.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"no shadow pass on spray")
	var models:={}
	for q in [3,0,1,2,3,2]:
		g.quality=q
		g.tune_rendering()
		var before:float=mill.rotation.z
		mill._process(.05)
		verify(is_equal_approx(before,mill.rotation.z)==(q<2),"quality gates motion")
		verify(spray.is_visible_in_tree()==(q>=2),"quality gates spray")
		verify(river.get_shader_parameter("craft24")==q,"wet detail")
		if q<2:continue
		if models.has(q):
			verify(models[q]==[mill.mesh,spray.mesh],"reuse geometry")
		else:
			surface(mill.mesh,"wheel%d"%q,7200)
			surface(spray.mesh,"runoff%d"%q,3100)
			models[q]=[mill.mesh,spray.mesh]
		var wake:Vector4=river.get_shader_parameter("wheel")
		verify(Vector2(wake.x,wake.y)==Vector2(Rotor.AXLE.x,Rotor.AXLE.z),"wake follows axle")
		mill._process(.12)
		verify(not is_equal_approx(wake.w,river.get_shader_parameter("wheel").w),"paddle crossings")
	# The heavy rotor slows before its churned wake disperses.
	mill.drive=0.
	mill._process(.66)
	var angle:float=mill.rotation.z
	verify(not spray.visible and river.get_shader_parameter("wheel").z>0.,"spray stops before wake")
	mill._process(2.)
	verify(river.get_shader_parameter("wheel").z==0. and is_equal_approx(angle,mill.rotation.z),"stopped wheel")
	mill.drive=1.
	mill._process(.52)
	verify(spray.visible and river.get_shader_parameter("wheel").z>0.,"water picks up again")
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("MILL34 ",checks," checks, failures ",failures)
	quit(int(not failures.is_empty()))
