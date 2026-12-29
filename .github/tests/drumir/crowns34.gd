extends "passes34.gd"

const CROWNS=[30,31,32,33,34,35]

func _alarm(id:int,indoor:bool):
	_switch(3)
	var room:=Node3D.new()
	root.add_child(room)
	var street:=Streets.new()
	var data:=street.interior(room,id,"inn") if indoor else street.city(room,id)
	var hall:=room.get_node("Halls34")
	var walls:Array=data.walls.duplicate()
	var base:ArrayMesh=hall.batch.mesh
	var tris:int=base.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()
	street.present({"siege":true})
	var attack:ArrayMesh=hall.batch.mesh
	var delta:int=attack.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()
	verify(attack!=base and tris<delta and delta<8200*3,"brass braziers in a single batch")
	verify(attack.get_surface_count()==1 and hall.get_child_count()==1,"one siege surface")
	if not indoor:verify(hall.witness.say==Hall.Crowns.ALARM[id],"witness warns of siege")
	street.present({"siege":true,"damage":31})
	verify(hall.batch.mesh==attack,"no duplicate refit")
	_switch(0)
	street.present({"siege":false})
	verify(not hall.visible and hall.batch.mesh==null,"no mesh in retro on standing down")
	if not indoor:verify(hall.witness.say==Hall.SAY[id],"peace restored")
	_switch(2)
	verify(hall.batch.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]==base.surface_get_arrays(0)[Mesh.ARRAY_VERTEX],"exactly restored")
	verify(data.walls==walls,"contacts unchanged")
	room.free()

func run():
	for id in CROWNS:
		_alarm(id,false)
		_alarm(id,true)
	await _suite(CROWNS,"CROWNS34")
