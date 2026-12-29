extends RefCounted
const Pieces=preload("res://cinema23/pieces.gd")
const Miner=preload("res://stage23/miner.gd")
const AXLE=Vector3(0,1.11,.78)
const KNOB=Vector3(.635,0,.148)
const DRAWER=Vector3(0,.665,-.05)
const PULL=Vector3(.0,.04,.664)
const SLIDE=Vector3(0,0,.71)

func _collector(n):
	var worker:=Node3D.new()
	n.add_child(worker)
	worker.name="Collector"
	worker.position=Vector3(.29,.235,-.87)
	worker.scale=Vector3.ONE*1.13
	worker.rotation.y=PI-.14
	var mesh:=Miner.new()
	mesh.part(worker,"TollCoat",mesh.body)
	mesh.part(worker,"TollFace",mesh.head).position=Vector3(0,1.27,-.19)

func _counter(n,tool):
	var p:=Pieces.new()
	for x in [-1.,1.]:
		p.box(x,.58,0,.105,1.16,1.117,p.BEAM,p.WOOD)
		p.box(x,.14,0,.15,.28,1.23,p.SLATE,p.STONE)
		for y in [.34,.91]:p.box(x,y,0,.146,.096,1.142,p.COPPER,p.METAL)
	for i in 9:
		p.box((i-4)*.207,.307,.45,.195,.537,.105,p.OAK,p.WOOD)
	for y in [.541,.877,1.039]:
		p.box(.0,y,0,2.,.068,1.04,p.OAK,p.WOOD)
		p.box(.0,y,.519,2.04,.066,.048,p.BRONZE,p.METAL)
		for x in [-.858,.858]:p.jewel(x,y,.554,.028,p.BRASS)
	for i in 4:
		p.box((i-1.5)*.429,1.092,-.154,.276,.032,.435,p.WINE,p.CLOTH)
		p.band((i-1.5)*.429,-.277,1.106,.051,.021,p.BRASS,p.METAL)
		for j in (i%3):p.jewel((i-1.5)*.429+(j-.5)*.105,1.117,-.097,.046,p.IVORY)
	p.box(.0,.121,-.842,1.03,.257,.556,p.BEAM,p.WOOD)
	p._light(.99,1.145,-.408)
	tool.part(n,p,"Till")
	var drawer:=Pieces.new()
	drawer.box(0,0,0,1.821,.063,1.,drawer.BEAM,drawer.WOOD)
	drawer.box(0,.046,.545,1.841,.222,.094,drawer.OAK,drawer.WOOD)
	drawer.box(0,.046,.602,.492,.158,.026,drawer.IRON,drawer.METAL)
	drawer._hoop(PULL,.105,.032,.031,drawer.BRASS)
	for x in [-.195,.195]:drawer.jewel(x,.048,.639,.027,drawer.BRASS)
	drawer.box(-.106,.048,.077,1.21,.022,.682,drawer.IVORY,drawer.CLOTH)
	for i in 6:
		var z:=i*.091-.132
		drawer.box(-.332,.064,z,.627-i*.032,.013,.021,drawer.EBONY,drawer.WOOD)
		for j in (i%3+1):drawer.jewel(.087+j*.101,.073,z,.032,drawer.EBONY)
	drawer.band(.353,.279,.063,.096,.031,drawer.WINE,drawer.CLOTH)
	for i in 4:drawer.jewel(.618+.156*(i%2),.099,.119+.165*(i/2),.078,drawer.IVORY)
	tool.part(n,drawer,"Bill",DRAWER)

func _lift(n,tool):
	var support:=Pieces.new()
	for s in [-1.,1.]:
		var x:float=1.16*s
		support.box(x,1.37,.593,.152,2.74,.174,support.BEAM,support.WOOD)
		for y in [.11,1.36,2.58]:support.box(x,y,.593,.196,.118,.204,support.COPPER,support.METAL)
	support.box(0,2.69,.593,2.528,.164,.184,support.BEAM,support.WOOD)
	tool.part(n,support,"Posts")
	var shutter:=Pieces.new()
	for i in 9:shutter.box((i-4)*.24,0,0,.206,1.18,.076,shutter.IRON,shutter.METAL)
	for y in [-.504,.504]:
		shutter.box(0,y,.031,2.14,.112,.084,shutter.BRONZE,shutter.METAL)
		for i in 9:shutter.jewel((i-4)*.24,y,.078,.026,shutter.BRASS)
	tool.part(n,shutter,"Shutter")
	var w:=Pieces.new()
	w._wheel(0,0,0,.635,true)
	w.rod(Vector3(.635,0,.034),KNOB,.066,w.BRASS,w.METAL,10)
	w.jewel(KNOB.x,KNOB.y,KNOB.z,.1,w.PALE,w.GLASS)
	tool.part(n,w,"Wheel",AXLE)

func _result(n,t,tool):
	if t.choice(3)==0:
		tool.actor(n,"merchant","Mother",-1.37,.02)
		tool.actor(n,"citizen","Brother",.39,-.886)
		var p:=Pieces.new()
		for i in 3:
			p.box(-.46+.45*i,1.1,.267,.286,.036,.386,p.IVORY,p.CLOTH)
			p.band(-.46+.45*i,.186,1.122,.052,.018,p.WINE,p.CLOTH)
		tool.part(n,p,"Receipts")
	else:
		n.get_node("Bill").position=DRAWER+SLIDE
		var p:=Pieces.new()
		p.box(.04,1.55,-.52,.09,1.13,.083,p.BEAM,p.WOOD)
		p.box(.04,1.63,-.45,.715,.852,.043,p.IVORY,p.CLOTH)
		for i in 4:
			p.box(-.041,1.925-i*.126,-.419,.389-i*.03,.024,.012,p.IRON,p.METAL)
			p.jewel(.24,1.925-i*.126,-.405,.045,p.BRONZE)
		p._hoop(Vector3(.19,1.364,-.41),.097,.034,.016,p.WINE)
		tool.part(n,p,"Posted")

func revisit(item,t):
	if item.key!=t.court.TOLL:return
	if t.court.after and t.choice(3)>=0:
		if not item.has("toll34"):
			var n:=Node3D.new()
			item.node.get_parent().add_child(n)
			n.name="Toll34"
			n.position=item.node.position
			item.toll34=n
			_counter(n,t.weigh.scenery)
			_result(n,t,t.weigh.scenery)
	elif item.has("toll34"):
		item.toll34.queue_free()
		item.erase("toll34")

func sync(item,t):
	var c=t.court
	if item.get("court34",-1)==c.stage:return
	restore(item)
	item.original34=item.title
	item.title=c.title(t)
	item.court34=c.stage
	for child in item.node.get_children():child.hide()
	var n:=Node3D.new()
	item.node.add_child(n)
	item.prop34=n
	var tool=t.weigh.scenery
	_counter(n,tool)
	tool.actor(n,"guard","Guard",1.59,-.32)
	match c.stage:
		c.HEARING:
			_collector(n)
			for i in 3:
				var p:=Pieces.new()
				p.band((i-1)*.495,.251,1.083,.168,.039,p.IVORY,p.CLOTH)
				p.band((i-1)*.495,.251,1.122,.1,.034,p.WINE,p.CLOTH)
				tool.part(n,p,"Seal"+str(i))
		c.WINCH:_lift(n,tool)
		c.TAGS:_collector(n)
		c.END:_result(n,t,tool)
	pose(t)

func pose(t):
	var c=t.court
	var it=t.g.wild.objs.get(c.TOLL)
	if it==null or not it.has("prop34") or it.get("court34")!=c.stage:return
	var n=it.prop34
	match c.stage:
		c.HEARING:
			for i in 3:n.get_node("Seal"+str(i)).visible=bool(c.record&(1<<i))
		c.WINCH:
			var a:float=c.teeth*PI/3.+c.motion
			n.get_node("Wheel").rotation.z=-a
			n.get_node("Shutter").position=Vector3(0,.8+a*1.25/PI,.615)
		c.DRAWER:n.get_node("Bill").position=DRAWER+c.motion*SLIDE

func restore(item):
	if not item.has("court34"):return
	item.title=item.original34
	item.erase("court34")
	item.erase("original34")
	item.node.remove_child(item.prop34)
	item.prop34.queue_free()
	item.erase("prop34")
	for child in item.node.get_children():child.show()

func _screen(t,p:Vector3)->Vector2:
	var n=t.g.wild.objs[t.court.TOLL].prop34
	return t.g.camera.unproject_position(n.to_global(p))

func axle(t)->Vector2:return _screen(t,AXLE+Vector3.BACK*KNOB.z)
func rail(t)->Vector2:return _screen(t,DRAWER+PULL+SLIDE)-_screen(t,DRAWER+PULL)
func grip(t)->Vector2:
	var n=t.g.wild.objs[t.court.TOLL].prop34
	var wheel:bool=t.court.stage==t.court.WINCH
	var piece=n.get_node("Wheel" if wheel else "Bill")
	return t.g.camera.unproject_position(piece.to_global(KNOB if wheel else PULL))

func frame34(t,ratio:float):
	var g=t.g
	var c=t.court
	var focus:Vector3=g.floor_pos(t.road.point())+Vector3.UP*.93
	var ray:=Vector3(.26,.77,1.).normalized()
	var dist:=8.04
	if c.stage==c.WINCH:
		focus+=Vector3(0,.225,.61)
		ray=Vector3(.0,.186,1.).normalized()
		dist=5.3
	elif c.stage==c.DRAWER or (c.stage==c.END and t.choice(3)==1):
		focus+=Vector3(.0,-.1,.39)
		ray=Vector3(-.119,1.147,1.).normalized()
		dist=5.24
	else:focus=focus.lerp(g.hero.position+Vector3.UP*.87,.21)
	var right:=Vector3.UP.cross(ray).normalized()
	var width:float=t.rescue.width34(g.hud.size)+36.
	dist*=maxf(1.,724./maxf(1.,g.hud.size.x-width))
	var aim:Vector3=focus+right*(width/g.hud.size.x*dist*ratio*tan(deg_to_rad(g.camera.fov*.5)))
	g.camera.position=aim+ray*dist
	g.camera.look_at(aim)
