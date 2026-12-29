extends "res://chronicle/river34.gd"
# Reuse the archived testimony and its saved bits. Keeping those fields in
# house26 makes a decision legible to the registry and the later council.
func text(t,who:int)->Array:return t.house.dialogue(t)[who]
func say(t,who:int):
	var row:=text(t,who)
	t.house.say(t,row[1],row[0])

func decide(t,answer:int):
	t.house.entries|=1<<(t.index-t.house.FIRST)
	t.mines.resolve(t,answer)

func family(n):
	speaker(n,"merchant","Rita",Vector3(-1.054,.046,-.078),.422)
	speaker(n,"mason","Tim",Vector3(1.066,.046,-.049),-.476)

func porch(n,tool,windows:=false):
	var p:=Pieces.new()
	p.rng.seed=517
	for i in 11:p.box((i-5)*.286,-.021,0,.277,.129,2.131,p.vary(p.OAK),p.WOOD)
	for i in 12:
		if not windows or i<4 or i>9:
			p.rod(Vector3(-1.547,.111+i*.181,-.857),Vector3(1.547,.111+i*.181,-.857),.104,p.vary(p.BEAM),p.WOOD,10)
	for s in [-1.,1.]:
		p.band(1.412*s,-.731,.012,.104,2.219,p.BEAM,p.WOOD,10)
		p.band(1.412*s,-.731,.084,.145,.249,p.SLATE,p.STONE,10)
		for k in 8:
			var x:float=(.096+.196*k)*s
			p.box(x,2.537-absf(x)*.33,-.842,.213,.14,.627,p.vary(p.WINE),p.WOOD)
	p.box(0,2.085,-.821,3.139,.147,.22,p.BEAM,p.WOOD)
	tool.part(n,p,"Threshold")

func bench(n,tool):
	var p:=Pieces.new()
	for s in [-1.,1.]:
		for d in [-1.,1.]:p.band(1.261*s,.796*d,.041,.079,.692,p.BEAM,p.WOOD,9)
	p.box(0,.748,0,2.946,.123,2.039,p.OAK,p.WOOD)
	for j in 8:p.box(0,.819,(j-3.5)*.247,2.889,.026,.237,p.vary(p.BEAM),p.WOOD)
	tool.part(n,p,"Table")

func _glow(n,tool,at:Vector3,id:String):
	var p:=Pieces.new()
	p.ring(0,0,.0,.041,.092,.072,p.ROSE,p.LIGHT,8)
	p.ring(0,0,.092,.072,.268,.004,p.FIRE,p.LIGHT,8)
	p.rod(Vector3.ZERO,Vector3(.014,.184,.017),.052,p.IVORY,p.LIGHT,6,.008)
	var fire=tool.part(n,p,id,at)
	var twist=fire.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_loops()
	twist.tween_property(fire,"scale:y",.767,.276)
	twist.tween_property(fire,"scale:y",1.,.376)
	return fire

func wagon(t,n,tool):
	var p:=Pieces.new()
	for i in 5:p.box(0,.451,(i-2)*.133,1.29,.069,.128,p.OAK,p.WOOD)
	for s in [-1.,1.]:
		p.rod(Vector3(.0,.319,.39*s),Vector3(-1.463,.578,.438*s),.047,p.BEAM,p.WOOD,8)
		var at:=Vector3(0,.357,.375*s)
		p._hoop(at,.309,.046,.067,p.BEAM,16)
		for k in 8:p.rod(at,at+Vector3(.305,0,0).rotated(Vector3.BACK,k*PI/4.),.015,p.BRASS,p.METAL,6)
	p.box(.35,.639,.03,.435,.311,.475,p.BEAM,p.WOOD)
	var detour:bool=t.g.world26.profile(5).get("route",false)
	if not detour:p.box(-.239,.689,.014,.646,.39,.529,p.CHALK,p.CLOTH)
	var cart=tool.part(n,p,"Detour" if detour else "Convoy",Vector3(.736,.012,-.121))
	cart.rotation.y=.476 if detour else -.246
