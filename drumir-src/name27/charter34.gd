extends RefCounted

# The seal, the keeper and the second witness all belong to the real gate.
# Interacting approaches it at walking speed. Only the lens changes on arrival.
const STAND=Vector2(20.22,1.65)
const KEY="charter34"
var coming:=false
var leaf:=0

func available(g)->bool:
	return g.in_city and g.trail.name27.charter>=0 and is_instance_valid(g.watch.streets.root) and g.watch.streets.root.has_node("NewCharter")

func request(g):
	if not available(g) or g.page!="":return
	g.town.visit("",STAND)
	coming=true
	update(g)

func update(g):
	if not coming:return
	if not available(g) or g.page!="" or not g.town.target.is_empty():
		coming=false
		return
	var p:Vector2=g.xz(g.hero.position)
	if p.distance_to(STAND)<.48:
		g.town.stop()
		g.town.speaker=KEY
		g.aim(g.hero,p.direction_to(Vector2(21.65,.5)))
		g.hero.pose(.16,"idle",0)
		g.panel("talk")
		g.update_camera(1.)
		read(g,0)
	elif g.town.route.is_empty():coming=false

func shown(g)->bool:
	return g.page=="talk" and g.town.speaker==KEY and available(g)

func read(g,i:int):
	if not shown(g):return
	leaf=i
	g.trail.speech.say(g.trail,lines(g)[1],"Глашатай")

func lines(g)->Array:
	var t=g.trail
	var city:Array=t.name27.city(t)
	match leaf:
		0:return [city[0],city[1]]
		1:return ["Договор у ворот",t.name27.agreement(t)]
	var list:=PackedStringArray()
	for i in t.name27.PEOPLE.size():
		if t.name27.heard&(1<<i):list.append(t.name27.PEOPLE[i])
	return ["Подписи на обороте",", ".join(list) if list.size() else "Оборот пуст. В описи приложений остались рисунок Ивы и мел с борта лодки."]

func frame(g):
	var center:Vector3=g.watch.streets.root.get_node("NewCharter").global_position
	# The contract is on the south face. Keep the gate wall behind it.
	var focus:=center+Vector3(0.,.94,.0)
	var aspect:float=g.get_viewport().get_visible_rect().size.aspect()
	var aim:=focus-Vector3.UP*.61
	g.camera.position=aim+Vector3(-1.3,1.69,5.45)*maxf(1.,1.55/aspect)
	g.camera.look_at(aim)

func label(h):
	var g=h.game
	if not available(g):return
	if g.xz(g.hero.position).distance_squared_to(STAND)>64.:return
	h.button("charter34_read","Устав у ворот",Vector2(h.size.x*.5,h.size.y-122),292,true,66)

func draw(h):
	var p:Vector2=h.size*.5
	var g=h.game
	var t=g.trail
	var top:float=h.size.y-260.
	var rect:=Rect2(p.x-560,top,1120,240)
	h.grad(Rect2(0,0,h.size.x,110),Color("040b16cc"),Color("040b1600"),true)
	h.draw_colored_polygon(h.bevel(rect,18),Color("09141bf5"))
	h.rim(rect,18,h.GOLD,Color("715a3c"))
	var info:=lines(g)
	t.journal.fit(h,info[0],Vector2(p.x,top+39),34,990,h.GOLD,h.TITLE)
	g.wild.atlas._two_lines(h,info[1],Vector2(p.x,top+96),1040.,23,h.IVORY)
	for n in 3:
		h.button("charter34_"+str(n),["Устав","Договор","Оборот"][n],Vector2(p.x-394+n*261,top+185),247,n==leaf,67)
	h.button("resume","К игре",Vector2(p.x+390,top+185),245,false,67)
