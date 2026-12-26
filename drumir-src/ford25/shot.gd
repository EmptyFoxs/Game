extends "res://cinema23/tableau.gd"
const Ford=preload("res://ford25/ford.gd")

func block(name:String,at:Vector3,dimensions:Vector3,tint:Color)->MeshInstance3D:
	var part:=MeshInstance3D.new()
	var shape:=BoxMesh.new()
	shape.size=dimensions
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=tint
	mat.roughness=.8
	shape.material=mat
	part.mesh=shape
	part.name=name
	add_child(part)
	part.position=at
	return part

func stage(t,_ending:bool):
	act=t.index
	_prepare_cast(t)
	_lights()
	light.position=Vector3(-1.,2.65,1.1)
	light.light_color=Color("ffdab2")
	light.light_energy=.62
	block("Water",Vector3(0,-.26,0),Vector3(18,.24,24),Color("265557"))
	for j in range(-8,9):
		block("Deck",Vector3(0,-.05,j*.39),Vector3(4.7,.17,.38),Color("8e6646").darkened(.07*posmod(j,4)))
	for j in [-2.28,2.28]:
		for k in [-2.7,0.,2.7]:block("Post",Vector3(j,.49,k),Vector3(.19,1.09,.19),Color("624731"))
		block("Rail",Vector3(j,.93,0),Vector3(.12,.11,5.8),Color("936c46"))
	block("WhiteFlag",Vector3(-2.25,1.85,-1.7),Vector3(.06,.52,.78),Color("e1dac3"))
	block("RedFlag",Vector3(2.25,1.78,-1.7),Vector3(.06,.52,.78),Color("8b2830"))
	_prop("letter",Vector3(.27,.91,-1.24))
	block("Desk",Vector3(.27,.46,-1.24),Vector3(1.1,.9,.48),Color("64523d"))
	_person(Ford.GUARD,"guard",Vector3(-.93,0,-.35),.44)
	Costume.free_hands(actors[Ford.GUARD],true)
	match act:
		16:_person("Разведчица","courier",Vector3(1.31,0,-.57),-.6)
		17:
			_person("Смотритель","gravekeeper",Vector3(.84,0,-.21),-.55)
			if t.ford.living_witness(t):_person("Свидетель","mason",Vector3(1.66,0,-1.38),-.58)
		18:
			_person("Лодочник","mason",Vector3(1.07,0,-.61),-.55)
			_prop("letter",Vector3(.55,.92,-1.1),"IvaLetter")
		19:
			_person(Ford.COPY,"guard",Vector3(.96,0,-.46),-.44)
			Costume.free_hands(actors[Ford.COPY],true)
			var witness:String="Свидетель" if t.ford.living_witness(t) else "Перевозчик"
			_person(witness,"mason",Vector3(1.62,0,-1.66),-.38)

func sound_at(_score:float)->int:return -1

func action(cam:Camera3D,sec:float,s:float,dt:float,who:String):
	_cast(dt,sec,s,who)
	var focus:=Vector3(0,1.01,-.33)
	var offset:=Vector3(.55,1.0,4.72)
	if actors.has(who):
		var body:Speaker=actors[who]
		focus=body.position+Vector3(0,1.43,.06)
		offset=Vector3(-signf(body.position.x)*.68,.29,2.64)
		if who==Ford.GUARD:
			body._rot(5,-.85,.18,-.42)
			body._rot(6,-1.27)
			body._rot(2,.16+.11*sin(sec*2.2),.18,-.07)
		elif who==Ford.COPY:
			var gesture:=smoothstep(.65,1.02,s)
			body._rot(5,-1.24-.36*gesture,.29,.36)
			body._rot(6,-.52+.26*gesture)
			body._rot(2,-.15,-.24,.08)
	if who=="Письмо Ивы":
		focus=Vector3(.46,1.04,-1.18)
		offset=Vector3(.12,1.46,1.21)
	hero.visible=who.is_empty()
	cam.fov=40.
	cam.global_position=to_global(focus+offset)
	cam.look_at(to_global(focus))
