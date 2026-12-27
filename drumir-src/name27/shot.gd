extends "res://house26/shot.gd"

func stage(t,_ending:bool):
	act=t.index
	_prepare_cast(t)
	_lights()
	light.position=Vector3(-.65,2.2,1.1)
	light.light_color=Color("e7b580")
	light.light_energy=.60
	var coast:=act>=32
	block("Deck",Vector3(0,-.13,0),Vector3(9,.24,8),Color("624634") if coast else Color("423e37"))
	for x in [-2.6,2.6]:
		block("Rail",Vector3(x,.54,-.8),Vector3(.16,.12,4.4),Color("8b6648"))
	for x in [-2.,2.]:
		block("LampPost",Vector3(x,.81,-1.35),Vector3(.11,1.6,.13),Color("52605b"))
		_prop("lantern",Vector3(x,1.72,-1.35),"CouncilLamp")
	block("DrawingTable",Vector3(0,.43,-.63),Vector3(1.6,.86,.75),Color("675044"))
	_prop("letter",Vector3(-.11,.89,-.53),"HullDrawing")
	var count:=0
	for row in t.name27.lines(t):
		if actors.has(row[0]):continue
		var role:String="herald" if row[0]==t.name27.IVA else ("smith" if act==28 else "courier" if count==0 else "guard")
		_person(row[0],role,Vector3(-1.12+count*2.23,0,-.7),.52-count*.82)
		count+=1

func action(cam:Camera3D,sec:float,s:float,dt:float,who:String):
	super.action(cam,sec,s,dt,who)
	if actors.has(who) and who=="Ива":
		var body:Speaker=actors[who]
		body._rot(5,-.92+.18*sin(sec*3.),-.26,-.19)
		body._rot(6,-1.08+.15*cos(sec*3.))
