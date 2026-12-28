extends RefCounted

const Resident=preload("res://folk/npc.gd")
const Keepsakes=preload("res://wander28/keepsakes.gd")
const NAMES=[&"Aksinya",&"Savel",&"Yarina",&"Gordey"]
const OFFSETS=[Vector3(-.53,.09,.03),Vector3(.78,.09,.02),Vector3(-.90,0.,.32),Vector3(.78,0.,.99)]

# A single clock for both performers. The dialogue pauses travel, not the
# actors. Never keep a reference to the region or its save data in the cast.
class Pair extends Node3D:
	var hero:Node3D
	var outcome:=0
	var speaker:=-1
	var elapsed:=0.
	var phrase:=0.
	var period:=0.
	var emphasis:=[0.,0.]
	var turn:=[0.,0.]

	func _process(delta:float):
		elapsed+=delta
		if elapsed<period:return
		var dt:=minf(.12,elapsed)
		elapsed=0.
		period=.25
		if not is_visible_in_tree() or is_queued_for_deletion():return
		phrase+=dt
		var d2:=0.
		if speaker<0 and is_instance_valid(hero):
			d2=global_position.distance_squared_to(hero.global_position)
		var far:=d2>14.*14.
		if d2<42.*42.:period=.105 if far else 0.
		for i in 2:
			var actor:Resident=get_child(i)
			actor.visible=d2<42.*42.
			actor.distant=far
			if not actor.visible:continue
			# Restore the underlying planted pose before adding any gesture.
			actor._time+=dt
			var talking:=speaker==i
			var listening:=speaker>=0 and not talking
			var side:=1. if i==0 else -1.
			var yaw:=side*.49 if listening else (.32-actor.rotation.y if talking else 0.)
			turn[i]=move_toward(turn[i],yaw,dt*2.7)
			emphasis[i]=move_toward(emphasis[i],float(talking),dt*3.4)
			var voice:float=emphasis[i]
			actor.voice28=voice
			actor._pose()
			var beat:=sin(actor._time*4.2)
			actor._add(1,.044*voice,.26*turn[i])
			actor._add(2,voice*(.072*beat-.08),.74*turn[i],side*.038*voice)
			var lift:=voice*(.8+.16*beat)
			# Aksinya taps twice, waits, then taps once with her left hand.
			if outcome==1 and i==0 and talking:
				var t:=fposmod(phrase,3.8)
				for knock in [.53,.84,1.60]:
					lift-=.3*voice*(1.-smoothstep(.0,.13,absf(t-knock)))
			var arm:=5 if i==0 else 3
			actor._add(arm,-.18-.38*lift,0.,side*.09)
			actor._add(arm+1,-.28-.63*lift,side*.12)

func build(w,parent:Node3D,outcome:int)->Node3D:
	var old:=parent.get_node_or_null("Visitors28") as Pair
	if old:
		if not old.is_queued_for_deletion() and old.outcome==outcome:return old
		parent.remove_child(old)
		if not old.is_queued_for_deletion():old.queue_free()
	if outcome not in [1,2]:return null
	var pair:=Pair.new()
	pair.name=&"Visitors28"
	pair.process_mode=Node.PROCESS_MODE_ALWAYS
	pair.hero=w.g.hero
	pair.outcome=outcome
	parent.add_child(pair)
	for i in 2:
		var id:=(outcome-1)*2+i
		var actor:=Resident.new()
		actor.name=NAMES[id]
		actor.position=OFFSETS[id]
		if outcome==2:
			var point:=parent.global_position+actor.position
			actor.position.y=w.scenery.elevation(Vector2(point.x,point.z))-parent.global_position.y
		actor.rotation.y=.64 if i==0 else .06
		# Select the existing citizen / mason / courier / pilgrim rigs without
		# advancing the rotation of background townsfolk on the next tile.
		var next:=Resident._resident
		Resident._resident=[0,2,1,3][id]
		actor.setup("citizen")
		Resident._resident=next
		actor.distant=true
		Keepsakes.new().dress(actor,id)
		pair.add_child(actor)
		actor.set_process(false)
	pair._process(0.)
	return pair

func speak(root:Node3D,who:int):
	if not is_instance_valid(root) or not root is Pair or root.is_queued_for_deletion():return
	var pair:=root as Pair
	pair.speaker=who if who in [0,1] else -1
	pair.phrase=0.
	pair.period=0.
