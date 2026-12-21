extends RefCounted

# A separate scene, lit once per preview change. No second idle renderer in play.
const Actor=preload("res://actors/actor.gd")
var view:SubViewport
var doll
var camera:Camera3D
var angle:=0

func open(g):
	close()
	angle=0
	if DisplayServer.get_name()=="headless":return
	view=SubViewport.new()
	view.size=Vector2i(430,550)
	view.transparent_bg=true
	view.world_3d=World3D.new()
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	view.process_mode=Node.PROCESS_MODE_ALWAYS
	g.add_child(view)
	var env:=Environment.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("e1e9fa")
	env.ambient_light_energy=.64
	view.world_3d.environment=env
	_light(Vector3(-.72,.6,0),1.38,Color("fff2e1"))
	_light(Vector3(-.36,PI+.9,0),1.85,Color("89c6ff"))
	_light(Vector3(-.21,-.78,0),.78,Color("eaf7ff"))
	camera=Camera3D.new()
	view.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	doll=Actor.new()
	view.add_child(doll)
	doll.setup(Actor.PROFESSIONS[g.build.job])
	doll.outfit(g.build.race,g.build.job,g.build.dye)
	doll.pose(.015,"idle",0)

func _light(rot:Vector3,energy:float,color:Color):
	var sun:=DirectionalLight3D.new()
	view.add_child(sun)
	sun.rotation=rot
	sun.light_energy=energy
	sun.light_color=color

func show_gear(g,models,loadout:Array):
	if not is_instance_valid(view):return
	var person=g.build
	var h:=float([1.,1.048,.9][person.race])
	var staff:bool=person.job==1
	doll.outfit(person.race,person.job,person.dye)
	models.dress(doll,loadout)
	g.life.dress(doll)
	g.relics.dress(doll)
	doll._enamel()
	doll.rotation.y=PI-[.245,.47,.39][person.job]+angle*TAU/8.
	doll.position.x=.055 if staff and (angle<2 or angle==7) else 0.
	camera.size=h*(2.76 if staff else 2.4)
	var center:=h*(1.215 if staff else 1.073)
	# Fit the actual tip on wide side views without shrinking front views.
	var x:=0.
	if not staff:
		var tip:float=doll.blade_points()[1].x
		var aspect:=float(view.size.x)/view.size.y
		var extent:=absf(tip)+.08
		camera.size=maxf(camera.size,(extent+.79)/aspect)
		x=signf(tip)*maxf(0.,extent-camera.size*aspect*.5)
	camera.position=Vector3(x,center+.54,6)
	camera.look_at(Vector3(x,center,0))
	view.render_target_update_mode=SubViewport.UPDATE_ONCE

func close():
	if is_instance_valid(view):
		view.queue_free()
	view=null
	camera=null
	doll=null

func texture():
	return view.get_texture() if is_instance_valid(view) else null
