extends "res://chronicle/river34.gd"
const OFFER="Развернуть бересту"
const INTRO="У разведчицы или через старый проход"
enum {SCOUT=1,SHOAL,STARS,READ,END}
const CENTER=Vector3(0,.462,.0)
const WHEEL=.841
const CONSTELLATION=[Vector3(.416,0,-.315),Vector3(-.465,0,-.106),Vector3(.062,0,.553)]
const TARGET=Vector3(-.356,0,.154)
const TIPS=[Vector3(-.519,.0,-.51),Vector3(.468,.0,.423)]
var moving:=false
var anchor:=Vector2.ZERO
var slide:=Vector3.ZERO
var turn:=0.

func reset():
	stage=0
	note=""
	moving=false
	data={"read":0,"path":0,"slot":0,"x":0,"z":0}

func opening(_t)->int:return SCOUT

func marker()->String:
	# The outcrop is a second reserved footprint, not a transported room.
	if stage==SHOAL or (stage==READ and data.path==0):return "witness17"
	return "passage16"

func validate(_t):
	data.read=clampi(data.read,0,1)
	data.path=clampi(data.path,0,1)
	data.slot=posmod(data.slot,8)
	data.x=clampi(data.x,-510,510)
	data.z=clampi(data.z,-370,370)
	if stage==SHOAL or stage==STARS:data.path=int(stage==STARS)
	if stage==READ and not aligned():stage=SHOAL if data.path==0 else STARS
	if stage==END:stage=SCOUT
	_restore()

func title(t)->String:
	match stage:
		SCOUT:return "Письмо без чернил"
		SHOAL:return "Лес под водой"
		STARS:return "Три прокола"
		READ:return "Кромка к воде"
	return "Тень сосны" if t.choice(16)==0 else "Свет сквозь кору"

func hint()->String:
	if marker()=="witness17":return "Встань на отмель у нижней тропы. Разверни рисунок к отражениям двух сосен."
	return "Вернись на причал Зелёного леса к разведчице. Поднеси бересту к свету."

func coda(t)->Array:
	var clue:="На обоих листах у берега след иглы." if t.ford.sign==1 else "Узел на рисунке выведен второй рукой."
	return [text(t,2)[1],clue,"«Когда давали отбой, белая ткань","чуть касалась воды. Я видела».","За камышами растут белые деревья.","Вместо листьев на них имена."]

func speak(t):
	if stage==SCOUT:say(t,data.read)
	elif stage==READ:say(t,1)
	elif stage==END:say(t,2)
	else:t.speech.say(t,_tip(),"Разведчица")

func _tip()->String:
	if stage==SHOAL:return "Поверни бересту за медную ручку. Длинная сосна на коре должна смотреть к длинной тени."
	return "Двигай бересту за середину, поворачивай за ручку. В каждом проколе должна загореться звезда."

func target_angle()->float:return 3.*PI/4. if data.path==0 else -PI*.5
func offset()->Vector3:return TARGET if data.path else Vector3.ZERO
func _restore():
	slide=Vector3(data.x*.001,0,data.z*.001) if data.path else Vector3.ZERO
	turn=data.slot*PI/4.

func align_count()->int:
	var total:=0
	for item:Vector3 in (CONSTELLATION if data.path else TIPS):
		if (slide+item.rotated(Vector3.UP,turn)).distance_to(offset()+item.rotated(Vector3.UP,target_angle()))<.101:total+=1
	return total

func aligned()->bool:
	_restore()
	return align_count()==(3 if data.path else 2)

func hub()->Vector3:return CENTER+slide
func knob()->Vector3:return hub()+Vector3(WHEEL,.057,.0).rotated(Vector3.UP,turn)

func _local(t,pos:Vector2)->Vector3:
	var cam:Camera3D=t.g.camera
	var n=site(t)
	var surface:=Plane(Vector3.UP,n.to_global(CENTER).y)
	var hit=surface.intersects_ray(cam.project_ray_origin(pos),cam.project_ray_normal(pos))
	return n.to_local(hit) if hit!=null else hub()

func grab(t,p:Vector2)->bool:
	if stage not in [SHOAL,STARS]:return false
	moving=stage==STARS and p.distance_to(point(t,hub()))<59.
	if not moving and p.distance_to(point(t,knob()))>65.:return false
	anchor=p
	note=""
	return true

func drag(t,p:Vector2):
	var diff:=_local(t,p)-_local(t,anchor)
	if moving:
		slide=Vector3(clampf(data.x*.001+diff.x,-.51,.51),.0,clampf(data.z*.001+diff.z,-.37,.37))
	else:
		var v:=Vector3(WHEEL,.0,.0).rotated(Vector3.UP,data.slot*PI/4.)+diff
		if v.length_squared()>.017:turn=atan2(-v.z,v.x)
	_pose(site(t))

func cancel(t):
	_restore()
	if site(t)!=null and stage in [SHOAL,STARS]:_pose(site(t))

func release(t):
	data.slot=posmod(roundi(turn*4./PI),8)
	data.x=roundi(slide.x*1000.)
	data.z=roundi(slide.z*1000.)
	cancel(t)
	_report(t)

func _report(t):
	var matches:=align_count()
	if aligned():
		note="Совпало. Проверь, что ближе к воде."
		t.g.sound.play("chime")
	else:note="Совпало меток   ·   "+str(matches)+" из "+str(3 if data.path else 2)

func press(t,key:String):
	match stage:
		SCOUT:
			if key=="ask":
				data.read=1
				say(t,1)
			if key in ["sand","sky"]:
				data.path=int(key=="sky")
				data.slot=0
				data.x=0
				data.z=0
				_restore()
				t.mines.start(t,STARS if data.path else SHOAL)
		SHOAL,STARS:
			if key=="view":
				if aligned():t.mines.start(t,READ)
				else:_report(t)
			elif key=="back":t.mines.start(t,SCOUT)
			elif key in ["left","right"]:
				data.slot=posmod(data.slot+(1 if key=="left" else -1),8)
				cancel(t)
				_report(t)
		READ:
			if key=="red":
				note="Красный край зовёт стрелков. Посмотри снова."
				say(t,1)
			elif key=="white" and aligned():
				t.ford.sign=1 if t.ford.proof(t) else 2
				t.mines.resolve(t,data.path)

func _pine(p,base:Vector3,tip:Vector3,color:Color):
	var length:=base.distance_to(tip)
	var lateral:=base.direction_to(tip).cross(Vector3.UP)
	p.rod(base,tip,.017,color,p.CLOTH,7)
	for i in 4:
		var f:=.28+i*.158
		var a:=base.lerp(tip,f)
		var b:=base.lerp(tip,f+.24)
		var width:=lateral*length*(.233-.045*i)
		p.face([a-width,a+width,b],color,p.CLOTH)

# Split the sheet into convex cells, one per aperture. The edge of
# each cell is sampled along the rays through the hole's rim. No depth
# trick or transparent shader is needed to see the stars through the wood.
func _drill(p):
	for center:Vector3 in CONSTELLATION:
		var polygon:Array=[]
		for k in 36:polygon.append(p.polar(.0,.0,.0,.764,TAU*k/36.))
		for neighbor:Vector3 in CONSTELLATION:
			if center==neighbor:continue
			var normal:=center.direction_to(neighbor)
			var mid:=center.lerp(neighbor,.5)
			var keep:=[]
			for k in polygon.size():
				var a:Vector3=polygon[k]
				var b:Vector3=polygon[(k+1)%polygon.size()]
				var da:float=(a-mid).dot(normal)
				var db:float=(b-mid).dot(normal)
				if da<=0.:keep.append(a)
				if (da<0. and db>0.) or (da>0. and db<0.):keep.append(a.lerp(b,da/(da-db)))
			polygon=keep
		for k in polygon.size():
			var a:Vector3=polygon[k]
			var b:Vector3=polygon[(k+1)%polygon.size()]
			var n:=maxi(1,ceili(center.direction_to(a).angle_to(center.direction_to(b))/.254))
			for j in n:
				var u:=a.lerp(b,float(j)/n)
				var v:=a.lerp(b,float(j+1)/n)
				var x:=center+center.direction_to(u)*.105
				var y:=center+center.direction_to(v)*.105
				p.face([x,u,v,y],p.IVORY,p.CLOTH)
				p.face([x,y,y-Vector3.UP*.039,x-Vector3.UP*.039],p.BEAM,p.WOOD)

func _bark(p,stars:bool):
	# Separate upper and lower lips around the drilled apertures. The
	# charcoal outlines and the luminous inserts remain visible on Retro.
	p.ring(0,0,-.025,.726,.0,.764,p.OAK,p.WOOD,36)
	if stars:_drill(p)
	else:p.ring(0,0,.0,.764,.0,.0,p.IVORY,p.CLOTH,36)
	for i in 28:
		var a:=i*TAU/28.
		var pos:Vector3=p.polar(0,.009,0,.63,a)
		var far:Vector3=p.polar(0,.009,0,.721,a+.03)
		p.rod(pos,far,.012 if i%3 else .021,p.BEAM,p.WOOD,5)
	p.rod(Vector3(.658,.037,0),Vector3(.861,.055,0),.052,p.BRASS,p.METAL,7)
	p.jewel(.84,.062,.0,.079,p.COPPER)
	if stars:
		for a in CONSTELLATION:
			p.ring(a.x,a.z,.0,.107,.018,.119,p.OAK,p.WOOD,16)
			p.ring(a.x,a.z,.018,.119,.021,.089,p.COPPER,p.METAL,16)
	else:
		for i in 2:_pine(p,Vector3(-.136+.264*i,.017,.03),TIPS[i]+Vector3.UP*.017,p.TEAL)
	p.band(0,0,.017,.089,.042,p.BRONZE,p.METAL,16)
	p.jewel(.0,.071,.0,.045,p.PALE)

func _pose(n):
	var bark=n.get_node("Bark")
	bark.position=hub()
	bark.rotation.y=turn
	var pins:Array=CONSTELLATION if data.path else TIPS
	for i in pins.size():
		var b=n.get_node("Mark"+str(i))
		b.visible=(slide+pins[i].rotated(Vector3.UP,turn)).distance_to(offset()+pins[i].rotated(Vector3.UP,target_angle()))<.101

func _device(n,tool):
	var key:=Pieces.new()
	if data.path:
		key.band(.0,.0,.163,1.424,.193,key.DARK,key.CLOTH,44)
		key.rng.seed=175
		for j in 37:
			var p:=key.polar(.0,.381,.0,key.rng.randf_range(.1,1.37),key.rng.randf_range(.0,TAU))
			key.jewel(p.x,p.y,p.z,.01,key.IVORY,key.GLASS)
	if data.path:tool.part(n,key,"Night")
	var pins:Array=CONSTELLATION if data.path else TIPS
	for i in pins.size():
		var pos:Vector3=CENTER+offset()+pins[i].rotated(Vector3.UP,target_angle())
		var g:=Pieces.new()
		if not data.path:
			var tip:=pos+pos.direction_to(CENTER)*-.461
			_pine(g,pos+Vector3.UP*.023,tip+Vector3.UP*.023,g.PINE)
		g.jewel(pos.x,pos.y+(-.073 if data.path else .051),pos.z,.047,g.PALE,g.LIGHT)
		tool.part(n,g,"Guide"+str(i))
		var lit:=Pieces.new()
		lit.jewel(pos.x,pos.y+.077,pos.z,.079,lit.FIRE,lit.LIGHT)
		tool.part(n,lit,"Mark"+str(i))
	var b:=Pieces.new()
	_bark(b,bool(data.path))
	tool.part(n,b,"Bark")
	_pose(n)

func setup(t,n):
	var tool=t.weigh.scenery
	stream(n,tool)
	if stage in [SHOAL,STARS]:
		_device(n,tool)
		return
	boards(n,tool)
	speaker(n,"courier","Scout",Vector3(-.836,.227,.117),.29)
	speaker(n,"guard","Watch",Vector3(.781,.227,-.191),-.48)
	if stage==READ:
		flag34(n,tool,true,Vector3(-1.411,.228,.247),"White")
		flag34(n,tool,false,Vector3(.94,.228,.392),"Red")
	else:
		var p:=Pieces.new()
		_bark(p,false)
		var leaf=tool.part(n,p,"Birch",Vector3(.0,1.022,.612))
		leaf.scale=Vector3.ONE*.57
		leaf.rotation.x=1.28

func outcome(t,n):
	var tool=t.weigh.scenery
	stream(n,tool)
	var p:=Pieces.new()
	if t.choice(16)==0:
		for s in [-1.,1.]:
			p.rod(Vector3(.047*s,.173,.411),Vector3(.79*s,.171,-.731),.037,p.DARK,p.WOOD,7)
			_pine(p,Vector3(.047*s,.187,.411),Vector3(.79*s,.191,-.731),p.PINE)
		tool.part(n,p,"Mirror")
	else:
		for spot in CONSTELLATION:
			p.band(spot.x,spot.z,.141,.036,.878,p.BRONZE,p.METAL,9)
			p.jewel(spot.x,1.051,spot.z,.093,p.BRASS,p.LIGHT)
		tool.part(n,p,"ThreeStars")
	flag34(n,tool,true,Vector3(-1.194,.13,-.597),"White")
	speaker(n,"courier","Scout",Vector3(.847,.148,-.734),-.53)

func camera(_t)->Array:
	if stage in [SHOAL,STARS]:return [Vector3(0,.462,.0),Vector3(.0,3.41,1.),6.75]
	return [Vector3(0,1.038,0),Vector3(.03,.443,1.),7.92]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	match stage:
		SCOUT:
			caption(t,h,c,w,data.read)
			j._lines(h,["Это кусок бересты из лат наместника.","На отмели две сосны смотрят в воду.","Разведчица нашла три прокола в коре.","Сквозь них можно увидеть звёзды."],c+Vector2(0,-4),w,20)
			h.button("mines34_ask","Что значит кромка?",c+Vector2(0,181),w,false,57)
			pair(h,c,w,251,["sand","sky"],["На отмель","По звёздам"])
		SHOAL,STARS:
			t.g.wild.atlas._two_lines(h,_tip(),c+Vector2(0,-83),w,21,h.IVORY)
			ring(h,point(t,knob()),36.)
			if data.path:
				ring(h,point(t,hub()),34.)
				for hole:Vector3 in CONSTELLATION:
					var target:=CENTER+offset()+hole.rotated(Vector3.UP,target_angle())
					var p:=point(t,target)
					h.draw_arc(p,12.,.0,TAU,24,h.GOLD,2.5,true)
			j.fit(h,"Поверни за край. Сдвинь за серединку." if data.path else "Белая точка должна попасть на кончик.",c+Vector2(0,9),20,w,h.IVORY,h.BODY)
			info(t,h,c,w,67)
			pair(h,c,w,138,["left","right"],["Поворот влево","Поворот вправо"])
			pair(h,c,w,222,["back","view"],["Другой способ","Сверить знак"])
		READ:
			caption(t,h,c,w,1)
			j._lines(h,["На кромке справа завязан узел.","Над ним след иглы, как на оттиске." if t.ford.proof(t) else "Сама печать размыта водой.","Как передать, что пора отходить?"],c+Vector2(0,17),w,21)
			info(t,h,c,w,157)
			pair(h,c,w,238,["red","white"],["Красной кромкой","Белой кромкой"])
