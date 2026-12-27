extends "res://ford25/shot.gd"
const House=preload("res://house26/house.gd")

func stage(t,_ending:bool):
	act=t.index
	_prepare_cast(t)
	_lights()
	var night:=act==21
	light.position=Vector3(.35,2.05,.42)
	light.light_color=Color("ffc18b")
	light.light_energy=.74 if night else .52
	if night:
		block("Night",Vector3(0,2.3,-3.3),Vector3(11,5.5,.18),Color("16212c"))
	block("Floor",Vector3(0,-.13,0),Vector3(9,.24,9),Color("615043"))
	for x in [-3.1,3.1]:
		block("Post",Vector3(x,1.5,-2.32),Vector3(.2,3.1,.2),Color("59412f"))
	block("Lintel",Vector3(0,2.93,-2.32),Vector3(6.6,.23,.24),Color("80553a"))
	block("Counter",Vector3(0,.46,-.37),Vector3(1.5,.91,.64),Color("6c5038"))
	_prop("letter",Vector3(.27,.93,-.49),"List")
	_prop("lantern",Vector3(-.53,.93,-.39))
	if act in [21,22,23,27]:_prop("letter",Vector3(-.19,.93,-.31),"Copy")
	if t.house.owner in [1,3] or act<=23:_person(House.RITA,"merchant",Vector3(-1.42,0,-.22),.48)
	if t.house.owner in [2,3] or act<=23:_person(House.TIM,"mason",Vector3(1.35,0,-.29),-.41)
	_person(House.CLERK,"herald",Vector3(0,0,-1.31),.08)
	Costume.free_hands(actors[House.CLERK],false)
	var extras={"Фонарщица":"courier","Свидетельница":"gravekeeper","Лесник":"mason","Трактирщица":"merchant"}
	var index:=0
	for line in t.house.dialogue(t):
		if actors.has(line[0]):continue
		_person(line[0],extras.get(line[0],"citizen"),Vector3(-1.82+3.65*index,0,-1.48),.18- .46*index)
		index+=1

func action(cam:Camera3D,sec:float,s:float,dt:float,who:String):
	_cast(dt,sec,s,who)
	var focus:=Vector3(0,1.03,-.26)
	var offset:=Vector3(.72,1.25,4.8)
	if actors.has(who):
		var body:Speaker=actors[who]
		if who==House.CLERK:
			var step:=smoothstep(.12,.93,s)
			if act==21:body.position.x+=step*.69
			body._rot(5,-1.15+.19*sin(sec*3.),-.13,-.28)
			body._rot(6,-.91)
		elif who==House.TIM:
			body._rot(5,-1.12,.13,.21)
			body._rot(6,-.74)
		focus=body.position+Vector3(0,1.41,.15)
		offset=Vector3(-body.position.x*.25,.26,2.66)
	if act==21:
		var poise:=smoothstep(-.55,1.1,s)
		light.position.x=lerpf(-.58,.7,poise)
		light.light_energy=lerpf(.71,.48,poise)
	hero.visible=who.is_empty()
	cam.fov=39.
	cam.global_position=to_global(focus+offset)
	cam.look_at(to_global(focus))
