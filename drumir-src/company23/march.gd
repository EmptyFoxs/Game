extends RefCounted
const Resident=preload("res://folk/npc.gd")
const Signals=preload("signals28.gd")
const Relief=preload("relief28.gd")
var regalia=preload("regalia28.gd").new()
var gear=preload("gear28.gd").new()
var formation=preload("formation28.gd").new()
var members:={}
var forward:=Vector2.UP
var last:=Vector2.ZERO
var started:=false

func clear():
	for i in members.keys():dismiss(i)
	started=false

func dismiss(i:int):
	if members.has(i):
		var n=members[i].node
		if is_instance_valid(n):
			n.hide()
			n.queue_free()
		members.erase(i)

func _spawn(t,i:int,at:Vector2):
	var g=t.g
	var n
	if i==1:
		n=g.make_actor("archer",at)
		n.scale=Vector3.ONE*.91
		n.ground_height=g.hero.ground_height
	else:
		n=Resident.new()
		g.units.add_child(n)
		var old:=Resident._resident
		Resident._resident=2 if i==0 else 1
		n.setup(["citizen","","smith","priest","citizen"][i])
		Resident._resident=old
		var contact:=MeshInstance3D.new()
		contact.mesh=g.shadow_mesh
		contact.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		contact.position.y=.052
		n.add_child(contact)
		n.position=g.floor_pos(at)
		# All folk use the same clock as the formation. Only Mel has an actor rig.
		n.set_process(false)
	var kit=gear if i<2 else regalia
	kit.dress(n,i,g.get_tree().get_meta(&"sculpt24",1))
	n.name="Companion"+str(i)
	g.aim(n,forward if i==1 else -forward)
	members[i]={"node":n,"velocity":Vector2.ZERO,"act":0.,"action_at":at,"reply":false,"caption":"","remaining":0.}

func move(t,party:Array,dt:float):
	if dt<=0.:return
	var g=t.g
	var here:Vector2=g.xz(g.hero.position)
	if not started:
		forward=g.face.normalized()
		if forward.is_zero_approx():forward=Vector2.UP
	forward=formation.update(t,here,last,forward,not started,dt)
	last=here
	started=true
	var first:=Vector2.INF
	for slot in party.size():
		var i:int=party[slot]
		var goal:Vector2=formation.place(g,here,forward,slot,first)
		first=goal
		if not members.has(i):_spawn(t,i,goal)
		var m:Dictionary=members[i]
		var n=m.node
		var p:Vector2=g.xz(n.position)
		var peer:=Vector2.INF
		if party.size()==2 and members.has(party[1-slot]):
			peer=g.xz(members[party[1-slot]].node.position)
		var next:Vector2=formation.step(g,m,p,goal,here,peer,forward,slot,dt)
		var walk:bool=m.velocity.length_squared()>(.0225 if m.get("walk",false) else .0625)
		var look:=p.direction_to(next) if walk else next.direction_to(here)
		var acting:bool=m.act>0. and m.has("action_at") and m.velocity.length_squared()<3.24
		if acting:look=next.direction_to(m.action_at)
		if not look.is_zero_approx():
			# Folk rigs face +Z, while Mel uses the gnoll warrior's -Z.
			var yaw:=atan2(look.x,look.y)+(PI if i==1 else 0.)
			n.rotation.y=rotate_toward(n.rotation.y,yaw,dt*(10. if acting else 6.))
		n.position=g.floor_pos(next)
		m.walk=walk
		m.look=Vector2(sin(n.rotation.y),cos(n.rotation.y))*(-1. if i==1 else 1.)
		m.act=maxf(0.,m.act-dt)
		if i<2:
			Signals.animate(m,i,dt,walk)
		else:
			Relief.animate(m,i,dt,walk)
		m.remaining=maxf(0.,m.remaining-dt)
