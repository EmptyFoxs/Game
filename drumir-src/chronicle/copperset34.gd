extends RefCounted
const Pieces=preload("res://cinema23/pieces.gd")
const CROWD=[Vector2(-.81,.47),Vector2(.0,.64),Vector2(.81,.49)]
const POST=Vector2(-13,-14)

# Gate and family collision uses the same positions as the streamed models.
# Only this passage closes. All four chapter markers stay approachable.
func blocks(out:Array,p:Vector2,reach:float):
	if absf(POST.x-p.x)>reach+1.3 or absf(POST.y-p.y)>reach+1.:return
	for place in CROWD:
		var pos:Vector2=POST+place
		out.append(Vector3(pos.x,pos.y,.33))
	for i in 5:out.append(Vector3(POST.x+(i-2)*.51,POST.y,.26))

func _gate(n,t,locked:bool):
	var tool=t.weigh.scenery
	var p:=Pieces.new()
	p.build("set8")
	if locked:
		for i in 11:
			var x:float=(i-5)*.19
			p.box(x,.81,0.,.172,1.59,.11,p.OAK,p.WOOD)
			for y in [.29,1.23]:p.jewel(x,y,.093,.036,p.BRASS,p.METAL)
		for y in [.29,1.23]:p.box(0,y,.068,2.1,.094,.087,p.IRON,p.METAL)
		p._chain(Vector3(-.93,1.22,.18),Vector3(.93,1.22,.18),.28)
		p.box(.0,.88,.19,.23,.26,.09,p.BRASS,p.METAL)
		for i in CROWD.size():
			var a:Vector2=CROWD[i]
			tool.actor(n,["merchant","citizen","gravekeeper"][i],"Family"+str(i),a.x,a.y)
		tool.part(n,p,"Locked")
	else:
		p._hoop(Vector3(.87,1.46,.19),.146,.047,.044,p.BRASS)
		p.rod(Vector3(.87,1.34,.19),Vector3(.87,.89,.19),.046,p.BRASS,p.METAL,8)
		for y in [.92,1.01]:p.box(.805,y,.19,.18,.049,.074,p.BRASS,p.METAL)
		tool.part(n,p,"Key")

# A sibling survives marker visibility changes, but unloading the chunk
# destroys it. Returning on foot rebuilds the same gate from the saved choice.
func revisit(item,t):
	if item.key!=t.copper.GATE:return
	if t.copper.after and t.choice(2)>=0:
		if not item.has("square34"):
			var square:=Node3D.new()
			square.name="Arsenal34"
			item.node.get_parent().add_child(square)
			square.position=item.node.position
			item.square34=square
			_gate(square,t,t.choice(2)==0)
	elif item.has("square34"):
		item.square34.queue_free()
		item.erase("square34")

func pose(item,c):
	var plate=item.prop34.get_node("CopperPlate")
	plate.position=Vector3(.16+c.side*.214,1.108,-.332+c.row*.332)
	plate.rotation.y=0. if c.turn else PI

func _desk(n,t):
	var c=t.copper
	var tool=t.weigh.scenery
	var p:=Pieces.new()
	for x in [-1.,1.]:
		for z in [-.56,.56]:p.box(x,.445,z,.102,.89,.11,p.BEAM,p.WOOD)
	for i in 6:p.box(0,.924,(i-2.5)*.247,2.37,.113,.242,p.OAK,p.WOOD)
	p.box(0,1.,0,1.98,.026,1.15,p.WINE,p.CLOTH)
	for i in 3:
		var z:float=(i-1)*.332
		p.box(.0,1.025,z,1.846,.018,.294,p.IVORY,p.CLOTH)
		if i>0:
			for j in 3:p.box(-.635,1.043,z+(j-1)*.064,.25+i*.014+j*.023,.009,.021,p.EBONY,p.WOOD)
		else:p.band(-.64,z,1.038,.12,.023,p.ROSE,p.CLOTH,20)
		for j in c.IMPRINTS[i]:
			var x:float=.16+(j-1.5)*.214
			p.band(x,z,1.038,.075,.022,p.TEAL,p.GLASS,16)
			p.band(x,z,1.06,.049,.006,p.EBONY,p.WOOD,12)
	p._light(1.,.982,-.57)
	tool.part(n,p,"List")
	var metal:=Pieces.new()
	metal.box(0,.036,-.104,.82,.07,.071,metal.BRASS,metal.METAL)
	for i in c.IMPRINTS[0]:
		var x:float=(i-1.5)*.214
		metal.box(x,.034,-.037,.082,.062,.167,metal.COPPER,metal.METAL)
		metal.band(x,0,-.047,.046,.09,metal.BRASS,metal.METAL,12)
	tool.part(n,metal,"CopperPlate")
	tool.actor(n,"smith","Engraver",-1.42,-.51)

func _search(n,t):
	var branch:int=t.copper.lead(t)
	var tool=t.weigh.scenery
	var p:=Pieces.new()
	match branch:
		0:
			p.build("set2")
			p.jewel(.58,1.12,-.13,.155,p.BLUE,p.GLASS)
		1:
			p.build("set0")
			tool.actor(n,"smith","Captive",.0,-.25)
		2:
			p.build("drain")
			tool.actor(n,"citizen","Mira",-1.34,.45)
		3:
			tool._trace(p,3)
			p._light(.77,.07,-.03)
		4:
			tool._trace(p,4)
			tool.actor(n,"guard","Patrol",-.46,-.31)
		5:
			tool._trace(p,5)
			for i in 7:p.box((i-3)*.19,.11,-.21,.177,.146,1.41,p.OAK,p.WOOD)
			p._hoop(Vector3(.34,.3,-.12),.134,.039,.034,p.BRASS)
		_:p.build("set2")
	tool.part(n,p,"Lead"+str(branch))

func sync(item,t):
	var c=t.copper
	if item.get("copper34",-1)==c.stage:return
	restore(item)
	item.original34=item.title
	item.title=c.title(t)
	item.copper34=c.stage
	for child in item.node.get_children():child.hide()
	var n:=Node3D.new()
	item.node.add_child(n)
	item.prop34=n
	match c.stage:
		c.CALL:
			var p:=Pieces.new()
			p.build("set3")
			t.weigh.scenery.part(n,p,"Arsenal")
			t.weigh.scenery.actor(n,"smith","Master",-.47,.65)
		c.RESCUE:_search(n,t)
		c.PRINT,c.CHOICE:
			_desk(n,t)
			pose(item,c)
		c.END:_gate(n,t,t.choice(2)==0)

func restore(item):
	if not item.has("copper34"):return
	item.title=item.original34
	item.erase("copper34")
	item.erase("original34")
	item.node.remove_child(item.prop34)
	item.prop34.queue_free()
	item.erase("prop34")
	for child in item.node.get_children():child.show()

func frame34(t,ratio:float):
	var g=t.g
	var marker:Vector3=g.floor_pos(t.road.point())
	var bench:bool=t.copper.stage==t.copper.PRINT
	var focus:=marker.lerp(g.hero.position,.06 if bench else .29)+Vector3.UP*(1. if bench else .84)
	var ray:=Vector3(.0,3.2,1.).normalized() if bench else Vector3(.31,.63,.94).normalized()
	var right:=Vector3.UP.cross(ray).normalized()
	var width:float=t.rescue.width34(g.hud.size)+36.
	var distance:=maxf(1.,736./maxf(1.,g.hud.size.x-width))*(4.53 if bench else 7.72)
	var aim:Vector3=focus+right*(width/g.hud.size.x*distance*ratio*tan(deg_to_rad(g.camera.fov*.5)))
	g.camera.position=aim+ray*distance
	g.camera.look_at(aim)
