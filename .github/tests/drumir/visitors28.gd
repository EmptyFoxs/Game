extends SceneTree

const Visitors=preload("res://wander28/visitors.gd")
const Resident=preload("res://folk/npc.gd")
const Sites=preload("res://wander28/wander.gd")
var checks:=0
var failed:=0
var actors:=Visitors.new()
var hero:=Node3D.new()
var holder:=Node3D.new()
var land:=preload("res://wild/scenery.gd").new()

func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func verify(ok:bool,what:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(what)

func joint(actor:Resident,bone:int)->Quaternion:
	return actor._rig.get_bone_pose_rotation(actor._bones[bone])

func grade(pair,level:int):
	set_meta(&"sculpt24",level)
	call_group(&"sculpt24",&"refit_sculpt24")
	for actor:Resident in pair.get_children():
		var face:=actor.find_child("Silhouette24",true,false)
		verify(is_instance_valid(face)==(level>=2),"face follows detail "+str(level))
		verify(not actor.is_processing(),"single clock")
		var item:=actor.find_child("*",true,false)
		var worn:=actor._attire24
		for candidate in actor.find_children("*","MeshInstance3D",true,false):
			if candidate!=worn and candidate!=face:item=candidate
		verify(item is MeshInstance3D and item.skin==worn.skin and item.get_node(item.skeleton)==actor._rig,"live attachment")
		verify(item.mesh.get_surface_count()==1 and item.mesh.surface_get_array_len(0)<3000,"one lightweight surface")
		var joints:PackedInt32Array=item.mesh.surface_get_arrays(0)[Mesh.ARRAY_BONES]
		var hand:=&"handL" if actor.get_index()==0 else &"handR"
		var found:=false
		for k in range(0,joints.size(),4):
			if item.skin.get_bind_name(joints[k])==hand:found=true
		verify(found,"story prop follows active hand")

func stage(choice:int):
	var w:={"g":{"hero":hero},"scenery":land}
	var p:Vector2=Sites.POINTS[2-choice]
	holder.position=Vector3(p.x,land.elevation(p),p.y)
	hero.position=holder.position+Vector3.BACK*2.
	var before:=Resident._resident
	var pair=actors.build(w,holder,choice)
	verify(before==Resident._resident,"town sequence unchanged")
	verify(actors.build(w,holder,choice)==pair,"idempotent build")
	verify(pair.get_child_count()==2 and pair.name==&"Visitors28","one pair")
	var names:=[["Aksinya","Savel"],["Yarina","Gordey"]]
	for i in 2:
		var actor:Resident=pair.get_child(i)
		verify(actor.name==names[choice-1][i],"identity")
		for leg in [9,12]:
			var foot:=actor._rig.to_global(actor._rig.get_bone_global_pose(actor._bones[leg])*Vector3(0,-.093,0))
			var surface:=holder.position.y+.09 if choice==1 else land.elevation(Vector2(foot.x,foot.z))
			verify(absf(surface-foot.y)<.012,"sole planted "+str(foot)+" vs "+str(surface))
	for level in [0,1,2,3,0,3]:grade(pair,level)
	paused=true
	var start:float=pair.get_child(0)._time
	await process_frame
	await process_frame
	verify(pair.get_child(0)._time>start,"animation during dialogue pause")
	for i in 2:
		var actor:Resident=pair.get_child(i)
		var hand:=6 if i==0 else 4
		var rest:=joint(actor,hand)
		actors.speak(pair,i)
		for j in 17:pair._process(.03)
		verify(pair.speaker==i and pair.emphasis[i]>.95 and pair.emphasis[1-i]<.05,"speaker changes")
		verify(rest.angle_to(joint(actor,hand))>.17,"active hand lifts")
		verify(pair.turn[1-i]*(-1 if i==0 else 1)>.45,"listener turns to peer")
	paused=false
	actors.speak(pair,-1)
	hero.position=holder.position+Vector3.RIGHT*20.
	pair._process(.45)
	verify(pair.speaker==-1 and pair.get_child(0).distant,"lower detail")
	hero.position+=Vector3.RIGHT*33.
	pair._process(.3)
	start=pair.get_child(0)._time
	pair._process(.3)
	verify(not pair.get_child(0).visible and pair.get_child(0)._time==start,"no distant animation")
	hero.position=holder.position
	pair._process(.3)
	verify(pair.get_child(0).visible and pair.get_child(0).sculpt24.tier==3,"back in focus")
	pair.hide()
	pair.queue_free()
	var again=actors.build(w,holder,choice)
	verify(again!=pair and holder.get_node("Visitors28")==again and holder.get_child_count()==1,"same frame replacement")
	await process_frame
	verify(not is_instance_valid(pair),"old group unloaded")
	verify(actors.build(w,holder,0)==null and holder.get_child_count()==0,"no visitors without a light")
	await process_frame

func run():
	root.add_child(holder)
	root.add_child(hero)
	actors.speak(null,-1)
	for choice in [1,2]:await stage(choice)
	print("VISITORS28 checks=",checks," failed=",failed)
	quit(1 if failed>0 else 0)
