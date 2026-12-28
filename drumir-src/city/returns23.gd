extends "res://stage23/props.gd"
## The same objects that the player handled in the mines come back to town.
## One surface per stop, using the city's weather, wind and camera cutaway.
## Install solid footprints BEFORE both pedestrian grids are constructed.
const BLUE=Color("4379bf")
const AMBER=Color("e0933e")

static func state(t)->Array:
	var n:int=t.progress(0)
	return [
		t.choice(0) if n>=1 else -1,
		t.choice(1) if n>=2 else -1,
		t.choice(2) if n>=3 else -1,
		t.living.trial if n>=4 else 0,
		t.choice(6) if n>=7 else -1,
		t.living.drainage if n>=7 else 0,
		t.living.ending(t) if n>=12 else -1,
		n>=1 and t.voyage.doors.result==t.voyage.doors.FOUND,
	]

func install(city,changes:Array):
	city.set_meta("returns23",changes)
	var notes:=[]
	city.set_meta("sights23",notes)
	if changes[0]>=0:
		_lights(Vector2(17.41,-3.49),Vector2(17.33,3.54),7,changes[0]==1)
		_place(city,"ShiftLights",Vector2.ZERO)
		notes.append([Vector2(16,0),"Семь огней мастера у ворот." if changes[0]==0 else "Мел вплёл в гирлянду синие ленты Миры."])
	if changes.size()>7 and changes[7]:
		# A separate low light on the existing post leaves the seven miners' lights intact.
		_lamp_hook(0.)
		if changes[0]==1:_lamp_hook(PI)
		_place(city,"EighthLight",Vector2(17.41,-3.49))
		notes.append([Vector2(17.41,-3.49),"Фонарь с вмятиной. Рядом второй, для гнола." if changes[0]==1 else "На дужке фонаря осталась ореховая скорлупа."])
	if changes[1]>=0:
		_cart(changes[1],changes[3])
		_place(city,"SeizedWagon",Vector2(11.2,2.91),Rect2(-1.35,-.68,3.72,1.52))
		notes.append([Vector2(11.36,2.36),"Телегу с тайником отвели на рынок." if changes[1]==0 else "Стража вскрыла тайник в подводе."])
	if changes[2]>=0:
		_lights(Vector2(-3.1,-7.55),Vector2(3.1,-7.55),5 if changes[2]==0 else 1,true)
		_place(city,"FamilyLights",Vector2.ZERO)
		notes.append([Vector2(0,-7.55),"Семьи зажгли огни у храма." if changes[2]==0 else "Список спрятан. За детей горит один фонарь."])
	if changes[4]>=0:
		_rack(changes[4],changes[5])
		_place(city,"RestingHelmets",Vector2(-5.78,6.48),Rect2(-1.53,-.46,3.06,.95))
		notes.append([Vector2(-5.78,6.8),"Семь касок у кузницы. Смена дома." if changes[5]==1 else "У кузницы чинят каски спасённой смены."])
	if changes[6]>=0:
		_guard(changes[6])
		_place(city,"GuardRelics",Vector2(15.38,-2.66),Rect2(-1.25,-.7,2.5,1.32))
		notes.append([Vector2(15.38,-2.38),["От полка остался один шлем.","Стража выставила у ворот доспехи полка.","Караул снят. На барабанах лежат палочки."][changes[6]]])

# A short one-time caption in the existing notification area, never on top
# of a quest notice. No per-frame scene searches or continuous popups.
static func observe(city,g,p:Vector2):
	if g.notice_time>0.:return
	var notes:Array=city.get_meta("sights23")
	var best:=2.3*2.3
	var nearest:=-1
	for i in notes.size():
		var d:=p.distance_squared_to(notes[i][0])
		if d<best:
			nearest=i
			best=d
	if nearest>=0:
		g.note(notes[nearest][1],2.9)
		notes.remove_at(nearest)

func _place(city,label:String,at:Vector2,solid:=Rect2()):
	var node:=MeshInstance3D.new()
	node.name=label
	node.position=Vector3(at.x,0.,at.y)
	node.mesh=finish()
	node.material_override=city.material
	city.add_child(node)
	if solid.has_area():city.solids.append(Rect2(at+solid.position,solid.size))
	_vert.clear()
	_norm.clear()
	_tint.clear()
	_uv.clear()
	_idx.clear()

# Suspend the cable from existing street lamps. The lowest pendant clears
# the street by over 2.6 m. Light comes only from the shared emissive glass.
func _lights(a:Vector2,b:Vector2,count:int,blue:bool):
	for p in [a,b]:
		rod(Vector3(p.x,2.09,p.y),Vector3(p.x,3.86,p.y),.04,IRON,METAL,8)
		jewel(p.x,3.84,p.y,.092,BRASS)
	var prev:=Vector3(a.x,3.76,a.y)
	for i in range(1,25):
		var u:=float(i)/24.
		var p:=a.lerp(b,u)
		var next:=Vector3(p.x,3.76-1.52*u*(1.-u),p.y)
		rod(prev,next,.022,BRONZE,WOOD,5)
		prev=next
		if i==24 or (i*(count+1))%24:continue
		var old:=start(next-Vector3.UP*.58)
		rod(Vector3.UP*.36,Vector3.UP*.58,.017,BRASS,METAL)
		ring(0,0,.31,.215,.443,.044,BRONZE,METAL,10)
		band(0,0,.02,.149,.29,Color("50adba") if blue else AMBER,LIGHT,10)
		band(0,0,0,.181,.05,BRASS,METAL,10)
		for j in 4:
			var v:=polar(0,.018,0,.15,j*PI*.5)
			rod(v,v+Vector3.UP*.31,.016,IRON,METAL)
		if blue:
			for s in S:
				face([Vector3.ZERO,Vector3(.08*s,0,0),Vector3(.16*s,-.222,.07),Vector3(.065*s,-.15,.06)],BLUE,CLOTH)
		frame=old

func _lamp_hook(angle:float):
	var old:=start(Vector3.ZERO,angle)
	rod(Vector3(0,2.4,0),Vector3(.57,2.4,0),.035,BRASS,METAL,8)
	rod(Vector3(0,2.09,0),Vector3(.34,2.4,0),.022,IRON,METAL,6)
	rod(Vector3(.5,2.4,0),Vector3(.5,2.22,0),.019,BRONZE,METAL,6)
	_hoop(Vector3(.5,2.13,0),.107,.018,.02,BRASS)
	_light(.5,1.731,0)
	rod(Vector3(.55,1.77,0),Vector3(.67,1.45,.09),.038,BLUE,CLOTH,5)
	frame=old

func _cart(choice:int,trial:int):
	_wagon()
	# The press has been sealed with crossed ropes. The chalked wheel
	# and the stone on the deck survive only along the tracking route.
	for s in S:
		rod(Vector3(s*1.16,1.044,-.51),Vector3(-s*1.16,1.044,.51),.033,IVORY,WOOD)
	jewel(0,1.057,0,.13,ROSE)
	if choice==1:
		_hoop(Vector3(.87,.418,.643),.383,.054,.009,IVORY)
		jewel(.75,1.064,0,.205,TEAL,GLASS)
	if trial:
		box(-.65,1.207,0,.74,.34,.53,BEAM,WOOD)
		for s in S:box(-.65+.241*s,1.21,0,.062,.354,.56,BRASS,METAL)
		if trial==1:
			flag(-.62,1.963,.38,.55,.664,TEAL)
			rod(Vector3(-.62,1.059,.396),Vector3(-.62,2.011,.396),.026,BRASS,METAL)
		else:
			_chain(Vector3(-1.01,1.377,.309),Vector3(-.285,1.377,.309),.142)

func _helmet(x:float,y:float,z:float,tint:Color):
	ring(x,z,y,.24,y+.08,.218,BRASS,METAL,16)
	ring(x,z,y+.08,.218,y+.192,.184,tint,METAL,16)
	ring(x,z,y+.192,.184,y+.261,.114,tint,METAL,16)
	ring(x,z,y+.261,.114,y+.294,0.,tint,METAL,16)
	jewel(x,y+.12,z+.213,.052,BRASS)

func _rack(choice:int,drainage:int):
	for x in [-1.28,0.,1.28]:
		for s in S:rod(Vector3(x,0.,s*.292),Vector3(x,1.524,s*.18),.071,BEAM,WOOD,7)
	for row in 2:
		var y:=.548+row*.693
		box(0,y,0,2.938,.107,.82,OAK,WOOD)
		for i in 4-row:
			var x:float=(i-1.5+row*.5)*.629
			_helmet(x,y+.055,.026,IRON if drainage==1 else COPPER)
			if choice==0:
				rod(Vector3(x-.03,y-.038,.421),Vector3(x+.03,y+.041,.421),.018,IVORY)
			else:
				jewel(x,y+.171,.255,.042,AMBER,LIGHT)
	if drainage!=1:
		for x in [-1.07,.97]:
			face([Vector3(x,.57,.4),Vector3(x+.309,.57,.4),Vector3(x+.283,.117,.475),Vector3(x,.189,.475)],BLUE,CLOTH)

func _guard(ending:int):
	if ending==0:
		box(0,.178,0,1.68,.356,.79,SLATE)
		box(0,.399,0,1.83,.12,.901,STONE_GREY)
		box(0,.48,0,.768,.04,.85,DARK,CLOTH)
		var old:=start(Vector3(0,.5,0),0.,1.62)
		_helmet(0,0,0,IRON)
		frame=old
		for s in S:_light(.675*s,.461,.03)
	elif ending==1:
		_march()
	else:
		for s in S:
			var x:float=.79*s
			rod(Vector3(x,0.,-.287),Vector3(x,2.49,-.287),.05,OAK,WOOD,7)
			flag(x,2.343,-.255,.67,1.107,TEAL)
			jewel(x,2.538,-.287,.09,BRASS)
		var old:=start(Vector3(0,0,-.278),0.,.81)
		_drums()
		frame=old
