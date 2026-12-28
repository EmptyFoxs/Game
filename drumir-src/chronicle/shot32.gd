extends "res://house26/shot.gd"

func stage(t,_ending:bool):
	act=t.index
	_prepare_cast(t)
	_lights()
	var salt:=act<40
	var frost:=act>=44
	var floor_tint:=Color("405a69") if frost else Color("574039") if not salt else Color("635b4d")
	light.light_color=Color("a7dfff") if frost else Color("ffc28a")
	light.light_energy=.75
	block("Floor",Vector3(0,-.15,0),Vector3(9,.3,8),floor_tint)
	for x in [-2.5,2.5]:
		block("Pillar",Vector3(x,1.2,-1.7),Vector3(.4,2.4,.4),floor_tint.lightened(.24))
		_prop("lantern",Vector3(x,2.45,-1.7),"LampLeft" if x<0. else "LampRight")
	block("Fixture",Vector3(0,.39,-1.16),Vector3(1.5,.78,.67),floor_tint.darkened(.2))
	_prop("letter" if frost else "coin" if salt else "key",Vector3(0,.8,-1.16),"Clue")
	var beats:Array=t.marsh32.beats(t) if salt else t.frost32.beats(t) if frost else t.forge32.beats(t)
	if not beats.is_empty():
		var role:="guard" if frost else "herald" if salt else "smith"
		_person(beats[0].speaker,role,Vector3(.83,0,-.65),-.48)
