extends RefCounted
# Borrow the later witnesses' road anchors only until the first seal.
const KEYS=["","passage1","witness2","passage0","witness1","passage0"]
const TITLES=["","Следы у рельса","Кузнец у отвода","Завал у входа","Торговка у телеги","Белый круг"]
const HINTS=["","По колее тянется синий шнурок. Найди его конец у отвода.",
	"Покажи кузнецу, откуда доносится восьмой удар.",
	"Возвращайся к завалу. Балку ещё держат.",
	"Торговка подбирает спасённых. Проверь, все ли вышли.",
	"У завала кто-то вывел круг мелом. Загляни внутрь."]
var stage:=0
var marks:=0
var wrong:=false

func fresh():
	stage=0
	marks=0
	wrong=false

func active(t)->bool:
	return stage>0 and t.index==0 and t.road.agreed and not t.active and not t.resume_trail

func offered(t)->bool:
	return stage==0 and t.index==0 and t.step==0 and t.road.agreed and t.choice(0)<0 and t.living.new_path(0) and t.parent_page!="title" and t.road.near()

func title()->String:return TITLES[stage]
func hint()->String:return HINTS[stage]

func write(cfg:ConfigFile):
	cfg.set_value("chronicle","rescue34",stage)
	cfg.set_value("chronicle","marks34",marks)

func read_save(t,cfg:ConfigFile):
	var n=cfg.get_value("chronicle","rescue34",0)
	if n is int and n in [1,2,3,4,5] and t.index==0 and t.road.agreed and not t.resume_trail:
		stage=n
		var seen=cfg.get_value("chronicle","marks34",0)
		marks=seen if seen is int and seen in [0,1,2,3] else 0
		if stage in [2,3,4,5]:marks=3
		if stage>=4 and t.choice(0)<0:stage=3
		if stage<=3 and t.choice(0)>=0:stage=4
		var d=t.voyage.doors
		d.left=maxi(0,t.choice(0))
		d.line="hand" if d.result==d.FOUND else "ask"
		d.heard=0

func _next(t):
	stage+=1
	wrong=false
	t.g.wild.refresh()
	t.road.depart()

func greet(t):
	if t.parent_page=="title" or not active(t) or not t.road.near():return
	if stage==3:
		t.speech.say(t,t.living.Testimony.SCENES[0].open,"Мастер")
	elif stage==4 and needs_lamp(t):
		var d=t.voyage.doors
		d._play(t,d.line)

func command(t,cmd:String)->bool:
	if cmd!="trail_rescue34" and not cmd.begins_with("rescue34_"):return false
	var g=t.g
	if g.page!="trail_map" or t.parent_page=="title" or not g.wild.active or not t.road.near():return true
	if g.tracker._danger():
		g.panel("")
		g.note("Сначала оторвись от врагов")
		return true
	if cmd=="trail_rescue34":
		if offered(t):_next(t)
		return true
	if not active(t):return true
	match stage:
		1:
			if cmd=="rescue34_rail":marks|=1
			elif cmd=="rescue34_pipe":marks|=2
			elif cmd=="rescue34_smith" and marks==3:_next(t)
		2:
			if cmd=="rescue34_tracks":wrong=true
			elif cmd=="rescue34_drain" and marks==3:
				t.living.clues[0]=1
				_next(t)
		3:
			if cmd in ["rescue34_beam","rescue34_collar"] and t.choice(0)<0:
				t.decisions[0]=int(cmd=="rescue34_collar")
				var d=t.voyage.doors
				d.left=t.choice(0)
				d.heard=0
				d.line="ask"
				_next(t)
		4:
			var d=t.voyage.doors
			if needs_lamp(t):
				if cmd in ["rescue34_hear0","rescue34_hear1"]:
					var side:=int(cmd.right(1))
					d.heard|=1<<side
					d._play(t,"dent" if side==d.left else "glass")
				elif cmd in ["rescue34_open0","rescue34_open1"] and d.heard==3:
					d.result=d.FOUND if int(cmd.right(1))==d.left else d.WRONG
					d._play(t,"hand" if d.result==d.FOUND else "empty")
			elif cmd=="rescue34_circle":_next(t)
		5:
			if cmd=="rescue34_seal":
				t.step=t.parts()
				if t.reward:g.panel("trail_reward")
				else:t.seal(false)
	g.save_game()
	g.hud.queue_redraw()
	return true

func needs_lamp(t)->bool:
	return bool(t.g.town.data.gate33&1) and t.voyage.doors.result!=t.voyage.doors.FOUND

func pair(h,at:Vector2,w:float,ids:Array,labels:Array,dy:=157):
	for i in 2:
		h.button("rescue34_"+ids[i],labels[i],at+Vector2((i*2-1)*w*.25,dy),w*.5-10,false,65)

func draw(t,h,at:Vector2,w:float):
	var j=t.journal
	var g=t.g
	var lines:Array=[]
	var action:=""
	var label:=""
	j.fit(h,title(),at+Vector2(0,-122),32,w,h.HIGHLIGHT,h.TITLE)
	if not t.road.near() or t.parent_page=="title":
		g.wild.atlas._two_lines(h,hint(),at,w,24,h.IVORY)
		h.button("trail_begin",t.road.label(),at+Vector2(0,222),w,true,67)
		return
	match stage:
		1:
			lines=["Под камнями зажат синий шнурок.","Семь ударов. Пауза. Ещё один. Откуда он?",
				"Рельс после седьмого удара молчит." if marks&1 else "Ржавчина осыпается с рельса.",
				"Восьмой отдаётся в медной трубе." if marks&2 else "На трубе отпечаток ладони."]
			pair(h,at,w,["rail","pipe"],["Коснуться рельса","Обхватить трубу"])
			if marks==3:
				action="smith"
				label="Идти к кузнецу"
		2:
			lines=["«Мастер стучит по рельсу. Семь раз.","Кто-то отвечает. Где пробить отдушину?»",
				"«Подумай. На восьмой рельс уже молчит»." if wrong else "Кузнец заносит кирку."]
			pair(h,at,w,["tracks","drain"],["Над рельсами","У водоспуска"])
		3:
			lines=["Гнол выводит когтем схему стока. Мастер кричит.",
				"«Подставь плечо! Гнол дёрнет за ошейник —",
				"меня сдёрнет с балки. А отпущу балку,",
				"ему перебьёт шею»."]
			pair(h,at,w,["beam","collar"],["Подхватить балку","Отпереть ошейник"])
		4:
			var d=t.voyage.doors
			if needs_lamp(t):
				g.wild.atlas._two_lines(h,d.LINES[d.line][1],at+Vector2(0,-37),w,22,h.IVORY)
				if g.town.data.gate33&2:j.fit(h,"Труба гудит справа" if d.left==0 else "Труба гудит слева",at+Vector2(0,41),20,w,h.GOLD,h.BODY)
				var labels:=["Слушать слева","Слушать справа"]
				for i in 2:
					if d.heard&(1<<i):labels[i]=("Слева" if i==0 else "Справа")+(" · дужка" if i==d.left else " · стекло")
				pair(h,at,w,["hear0","hear1"],labels,121)
				if d.heard==3:pair(h,at,w,["open0","open1"],["Открыть левую","Открыть правую"],221)
				return
			lines=["«Обоих довезу. Мастер всё шепчет про клеть,","а тот бережёт синий шнурок».",
				"Сын стража сам залез в телегу." if d.result==d.FOUND else "Торговка протягивает кусочек мела.",
				"«Они что-то начертили у завала. Сходи»."]
			action="circle"
			label="Вернуться к завалу"
		5:
			lines=["В круге лежит жетон с гербом Ясного города.",
				"Мастер обещал починить клеть." if t.choice(0)==0 else "Гнол показал тайный знак водоспуска.",
				"На весовой придётся взвесить подводу." if t.choice(0)==0 else "На весовой ответь на стук Мела."]
			action="seal"
			label="Забрать награду" if t.reward else "Осмотреть печать"
	j._lines(h,lines,at+Vector2(0,-59),w,22)
	if action!="":h.button("rescue34_"+action,label,at+Vector2(0,248),w,true,64)

# Keep the marker's original lamp available for later chapters. The temporary
# surface lives on its streamed tile, not in a global scene or an arena.
func decorate(item,t):
	if item.brief or not item.has("node") or item.has("prop34"):return
	var p=preload("res://cinema23/pieces.gd").new()
	p.rng.seed=3400+stage
	if stage==1:
		p.build("drain")
		for i in 4:p.box(-.44,.059,.54+i*.31,1.67,.101,.15,p.OAK,p.WOOD)
		for s in [-1.,1.]:
			p.box(-.44+s*.58,.16,1.01,.079,.11,1.26,p.IRON,p.METAL)
		p.start(Vector3(.741,1.56,.32))
		p.make("thread")
	elif stage==3:
		p.start(Vector3(0,0,-.78),0.,.90)
		p.build("set0")
		p.frame=Transform3D.IDENTITY
		p._chain(Vector3(-.56,.81,.08),Vector3(.55,1.09,.21),.38)
		p._chain(Vector3(.54,1.07,.24),Vector3(1.11,.06,-.23),.14)
		p.rod(Vector3(-1.52,2.31,-.72),Vector3(.10,1.63,-.12),.115,p.BEAM,p.WOOD,9)
	else:
		var q:=Vector3(.67,.081,0)
		for j in range(1,33):
			var a:=TAU*j/32.
			var r:=Vector3(.67*cos(a),.081,.67*sin(a))
			p.rod(q,r,.031,p.CHALK,p.STONE,6)
			q=r
		p.band(0,0,.073,.192,.052,p.BRASS,p.METAL,24)
		p.jewel(0,.143,0,.096,p.TEAL,p.GLASS)
		if t.choice(0)==0:
			p.rod(Vector3(-.8,0,-.84),Vector3(.76,.39,-.84),.151,p.BEAM)
			p.rod(Vector3(-.88,.03,-.48),Vector3(.6,.14,-.48),.113,p.OAK)
		else:
			p._hoop(Vector3(-.84,.33,-.27),.285,.049,.128,p.COPPER)
			p._chain(Vector3(-.66,.32,-.3),Vector3(.59,.22,-.6),.13)
	var obj:=MeshInstance3D.new()
	obj.mesh=p.finish()
	var surface:=ShaderMaterial.new()
	surface.shader=preload("res://stage23/stage.gdshader")
	surface.set_shader_parameter("planks",preload("res://abbey/wild/weathered_planks_diff.webp"))
	surface.set_shader_parameter("rock",preload("res://abbey/stone/mossy_rock_diff.webp"))
	surface.set_shader_parameter("relief",preload("res://abbey/stone/mossy_rock_nor_gl.webp"))
	obj.material_override=surface
	for child in item.node.get_children():child.hide()
	item.node.add_child(obj)
	item.prop34=obj
	if stage==3:
		# Both people are part of the same streamed landmark. They are
		# removed with it and never join the combat pool or NPC schedule.
		const Resident=preload("res://folk/npc.gd")
		var mason:=Resident.new()
		var resident=Resident._resident
		obj.add_child(mason)
		Resident._resident=2
		mason.setup("citizen")
		Resident._resident=resident
		mason.name="Master"
		mason.position=Vector3(-.86,0,.06)
		mason.rotation.y=-2.65
		mason.walking(false)
		var miner:=Node3D.new()
		obj.add_child(miner)
		miner.name="Mel"
		miner.position=Vector3(.81,0,.25)
		miner.rotation.y=2.48
		var sculpt:=preload("res://stage23/miner.gd").new()
		sculpt.part(miner,"ChalkMiner",sculpt.body)
		sculpt.part(miner,"ChalkFace",sculpt.head).position=Vector3(0,1.27,-.19)

func restore(item):
	item.title=item.original34
	item.erase("original34")
	if item.has("prop34"):
		item.node.remove_child(item.prop34)
		item.prop34.queue_free()
		item.erase("prop34")
		for child in item.node.get_children():child.show()

# Compose the actual encounter in the unobscured part of the playfield.
# Only the camera moves. The actor, road marker and streamed scene stay live.
func close_up(t)->bool:
	return t.g.page=="trail_map" and active(t) and t.parent_page!="title" and t.g.wild.active and t.road.near()

func width34(size:Vector2)->float:
	return clampf(size.x*.475,584.,726.)

func frame34(t,ratio:float):
	var g=t.g
	var actor:Vector3=g.hero.position
	var marker:Vector3=g.floor_pos(t.road.point())
	var focus:=marker.lerp(actor,.36)+Vector3.UP*(.52 if stage==5 else 1.02)
	var axis:=actor-marker
	axis.y=0.
	if axis.length_squared()<.04:axis=Vector3.BACK
	var away:=Vector3.UP.cross(axis).normalized()
	if away.dot(Vector3(.51,0,.86))<0.:away=-away
	# Look down at the actual handrail and chain from a clear side of
	# the pair. On narrow screens leave room for both silhouettes.
	if stage==3:away=Vector3(-.33,0.,.94).normalized()
	var ray:=(away+Vector3.UP*(.96 if stage in [1,5] else .58)).normalized()
	var right:=Vector3.UP.cross(ray).normalized()
	var width:float=width34(g.hud.size)+36.
	var pad:=maxf(1.,736./maxf(1.,g.hud.size.x-width))
	var distance:=pad*(8.45 if stage==3 else 6.55)
	var shift:float=width/g.hud.size.x*distance*ratio*tan(deg_to_rad(g.camera.fov*.5))
	var aim:Vector3=focus+right*shift
	g.camera.position=aim+ray*distance
	g.camera.look_at(aim)

func side34(t,h):
	var w:=width34(h.size)
	var center:=Vector2(h.size.x-w*.5-24.,h.size.y*.5)
	var rect:=Rect2(center-Vector2(w*.5,312),Vector2(w,624))
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false,Color(1.,1.,1.,.42))
	t.journal._frame(h,rect)
	h.words("ЗА ЗАВАЛОМ    ·    %d / 5"%stage,center+Vector2(0,-262),21,h.GOLD)
	h.linework(center+Vector2(0,-217),154)
	draw(t,h,center,w-48.)
	h.button("trail_back","Осмотреться",Vector2(164,h.size.y-66),264,false,66)
