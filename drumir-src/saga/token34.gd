extends RefCounted
# At Mira's bedside compare the torn rim and matching holes. Both the
# engraving and the edge are visible without speech, colour or a time limit.
const SITE:="runner34"
const PATCH:=Vector2(-3.11,-3.21)
const KNICKS:=[0,1,4]
const COLD:=Color("658096")
const IVORY:=Color("f4dfad")
const TURQUOISE:=Color("78d7b2")
const EDGE:=Color("dda04e")
var visited:=false
var angle:=2
var compared:=false
var missed:=false

func reset():
	visited=false
	angle=2
	compared=false
	missed=false

func read_save(cfg:ConfigFile):
	reset()
	visited=is_same(cfg.get_value("saga","visited34",false),true)
	var v=cfg.get_value("saga","dial34",2)
	if v is int and v>=0 and v<8:angle=v
	compared=angle==0 and is_same(cfg.get_value("saga","match34",false),true)
	missed=not compared and is_same(cfg.get_value("saga","scratch34",false),true)

func write(cfg:ConfigFile):
	cfg.set_value("saga","visited34",visited)
	cfg.set_value("saga","dial34",angle)
	cfg.set_value("saga","match34",compared)
	cfg.set_value("saga","scratch34",missed)

func _piece(parent:Node3D,shape:Mesh,at:Vector3,tint:Color):
	var node:=MeshInstance3D.new()
	var finish:=StandardMaterial3D.new()
	finish.albedo_color=tint
	finish.roughness=.67
	node.mesh=shape
	node.material_override=finish
	node.position=at
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node

func install(l):
	var saga=l.g.saga
	if l.region!=0 or l.kind!="house":return
	if saga.current()!=0 and not saga.traces.has(0):return
	if not saga.traces.has(0) and not saga.active and saga.decision<0:return
	visited=true
	var outcome:int=saga.traces.get(0,saga.decision)
	var title:String=["Шнурок Миры","Запись связиста","Жетон у кровати"][outcome if outcome>=0 else 2]
	l.sites[SITE]={"key":SITE,"pos":PATCH,"title":title}
	var prop:=Node3D.new()
	prop.name="Token34"
	l.root.add_child(prop)
	prop.position=Vector3(-4.56,.97,-3.7)
	if outcome==0:
		var cord:=TorusMesh.new()
		cord.inner_radius=.25
		cord.outer_radius=.32
		cord.rings=18
		cord.ring_segments=6
		_piece(prop,cord,Vector3.ZERO,Color("34a7ff")).name="Cord"
		return
	if outcome==1:
		var paper:=BoxMesh.new()
		paper.size=Vector3(.53,.038,.74)
		_piece(prop,paper,Vector3.ZERO,IVORY).name="Paper"
		var stroke:=BoxMesh.new()
		stroke.size=Vector3(.34,.012,.028)
		for j in 4:_piece(prop,stroke,Vector3(0,.023,-.23+.105*j),Color("533021"))
		return
	var token:=CylinderMesh.new()
	token.top_radius=.22
	token.bottom_radius=.25
	token.height=.08
	token.radial_segments=12
	_piece(prop,token,Vector3.ZERO,EDGE).name="Coin"

func here(s)->bool:
	return s.g.locals.active and s.g.locals.region==0 and s.g.locals.kind=="house" and s.g.locals.near(SITE)

func use(l):
	var s=l.g.saga
	if s.traces.has(0) or (s.current()==0 and s.decision>=0):
		l.g.note("Мать оставила Мире синий шнурок." if s.traces.get(0,s.decision)==0 else "Связист записал на полях три удара и ещё два.",4.)
		return
	if not s.active or s.current()!=0 or s.receipt or s.finished():return
	s.tracing=true
	s.open()

func adjust(s,action:String):
	if not here(s) or compared:return
	match action:
		"left":angle=posmod(angle-1,8)
		"right":angle=(angle+1)%8
		"press":
			compared=angle==0
			missed=not compared
		_:return
	s.g.save_game()

func paint(h,p:Vector2,turn:int,light:Color):
	h.draw_circle(p,86.,Color("0c1218"))
	h.draw_circle(p,79.,light)
	h.draw_circle(p,72.,Color("2e2421"))
	h.draw_arc(p,55.,0.,TAU,56,light,2.,true)
	for n in 8:
		var d:=Vector2.UP.rotated(n*TAU/8.)
		if posmod(n-turn,8) in KNICKS:
			h.draw_circle(p+d*75.,14.,Color("0c1218"))
			h.draw_circle(p+d*49.,6.,light)
		else:h.draw_line(p+d*64.,p+d*69.,light,3.,true)
	h.words("М" if turn==0 else "?",p,43,light,h.TITLE)

func draw(h,s,p:Vector2):
	h.words("Сколы на меди",p+Vector2(329,42),33,IVORY,h.TITLE)
	if not here(s):
		h.words("Дом гонцов в Квартале Художников",p+Vector2(329,162),26,IVORY)
		h.words("Проверь жетон слева у кровати.",p+Vector2(329,215),23,TURQUOISE)
		h.button("saga_close_site34","Вернуться к герою",p+Vector2(329,365),416,true,71)
		return
	h.words("Совмести три выемки, поворачивая правый жетон.",p+Vector2(329,91),22,IVORY)
	paint(h,p+Vector2(192,217),0,COLD)
	paint(h,p+Vector2(466,217),angle,EDGE)
	h.words("Кромка царапает воск. Сверь пару соседних сколов." if missed else "Слепок матери                                        Находка",p+Vector2(329,335),21,TURQUOISE)
	for i in 3:
		h.button("saga_rim34_"+["left","press","right"][i],["Влево","Сверить","Вправо"][i],p+Vector2(129+200*i,404),178,i==1,73)
