extends RefCounted

# On the western approach to Gnoll Hill. Both escorts travel the actual
# cleared strip. The clock is taken from the running world, never wall time.
const INDEX=11
const ANCHOR=Vector2(-18.,9.)
const END=Vector2(-6.25,9.)
const TAG=["Корзина с клеймом","Сменный пост"]
const TITLES=["Свободная артель","Книга надсмотрщиков"]
const LORE=[
	"Эрик позвал двух возчиков. Мастер выбрался сам и назвал тех, кто ещё в клетях. У дороги теперь выдают хлеб без жетона. Таали получила обломок пряжки.",
	"Смена выдала себя стуком пряжек. Эрик вывел пленника, а дозор снял с пояса старшего список клетей. На посту дежурят Ветераны."
]
const ROUTE=11.75
const FOLLOW=1.78
const WAITING=0
const SPLIT=1
const BARE=2
const OPEN=3
const WALK=4
const THERE=5
var phase:=WAITING
var side:=-1
var metres:=0.
var clock:=-1.
var state:=""

func reset():
	phase=WAITING
	side=-1
	metres=0.
	clock=-1.
	state=""

func write(cfg):
	cfg.set_value("saga","erik34",[phase,side,metres])

func load_path(s,cfg):
	if s.current()!=INDEX or not s.field.step or s.receipt:return
	var a=cfg.get_value("saga","erik34",[])
	if not a is Array or a.size()!=3 or not a[0] is int or not a[1] is int or not a[2] is float:return
	if a[0] not in range(WAITING,THERE+1) or not is_finite(a[2]):return
	if a[0]>=WALK and (a[1] not in [0,1] or s.decision not in [-1,a[1]]):return
	phase=a[0]
	side=a[1] if phase>=WALK else -1
	metres=ROUTE if phase==THERE else clampf(a[2],0.,ROUTE) if phase==WALK else 0.

func install(field,w,k:Vector2i):
	# Work only inside this chunk. The same pair of sites must be selected
	# after a reboot regardless of which neighbouring cells have streamed.
	var c:Vector2=w.center(1)
	for n in 168:
		var lane:=n%21
		var bend:=floori(n/21.)
		var p:=c+ANCHOR+Vector2(0.,float((lane+1)/2)*(-1. if lane%2 else 1.))
		var dir:=Vector2.RIGHT.rotated(float((bend+1)/2)*(.16 if bend%2 else -.16))
		var q:=p+dir*ROUTE
		if not w.clear(p,q,.84) or not w.data.land(q):continue
		var clear:=true
		for item in w.objs.values():
			if minf(item.pos.distance_squared_to(p),item.pos.distance_squared_to(q))<8.42:
				clear=false
				break
		if not clear:continue
		for j in 2:
			w.spawn_site(k,{"key":field.id(INDEX,j),"kind":"kirill34","pos":p if j==0 else q,
				"title":TAG[j],"chapter":INDEX,"mark":j,"start":p,"end":q,"dir":dir})
		return

func _mesh(w,root:Node3D,key:String,model:Mesh):
	var batch:=MeshInstance3D.new()
	batch.name=key
	batch.mesh=model
	batch.material_override=w.places._material
	root.add_child(batch)

func _walker(w,root:Node3D,key:String,role:String,where:Vector2):
	var actor=Walker.new() if key=="RoadWalker" else w.Npc.new()
	actor.name=key
	root.add_child(actor)
	actor.setup(role)
	actor.global_position=w.g.floor_pos(where)
	if actor is Walker:actor.endpoint=actor.global_position
	actor.walking(false)
	return actor

func _actor_pos(item:Dictionary)->Vector2:
	return item.start+item.dir*minf(metres,ROUTE-.94)

func visible(w,item:Dictionary,resolved:int):
	var root:Node3D=item.node
	var origin:bool=item.mark==0
	var done:=resolved>=0
	# The world also calls this on a nearby tap and on streaming. Do not
	# count such calls as steps and never run while the journal is open.
	var revision:=100+resolved if done else mini(phase,WALK)*3+side
	if item.get("revision",-10)!=revision:
		item.revision=revision
		for child in root.get_children():child.free()
		if origin:
			_mesh(w,root,"Pannier",Work.new().hamper(OPEN if done else phase))
			if not done and phase>=WALK:
				_walker(w,root,"RoadWalker","smith" if side==0 else "guard",_actor_pos(item))
				clock=w.travel_time
			elif done and resolved==1:
				_walker(w,root,"Weaver","smith",item.start+item.dir*.92)
		else:
			_mesh(w,root,"ShiftDesk",Work.new().desk(resolved))
			if done:_walker(w,root,"Shift","merchant" if resolved==0 else "guard",item.end-item.dir*.84)
			else:_walker(w,root,"Erik","herald",item.end+item.dir.orthogonal()*.89)
		item.title=TITLES[resolved] if done else TAG[item.mark]
	if not done and origin and phase>=WALK:_follow(w,item)

func _follow(w,item:Dictionary):
	var actor=item.node.get_node("RoadWalker")
	var t:float=w.travel_time
	var dt:=clampf(t-clock,0.,.27) if clock>=0. else 0.
	clock=t
	if w.g.page!="" or phase==THERE or w.sail() or w.g.hp<=0 or dt<=0.:return
	var p:Vector2=w.pos()
	var ahead:float=(p-item.start).dot(item.dir)
	var gap:float=p.distance_to(_actor_pos(item))
	var pace:=0.
	if side==0:
		if gap>4.85:state="Вернись за мастером"
		elif ahead<metres+.83 and ahead<ROUTE-1.9:state="Иди впереди мастера"
		else:
			pace=2.86
			state="Мастер следует за тобой"
	else:
		if gap>7.1:state="Подойди ближе к дозорному"
		elif metres>=3.4 and (gap<2.87 or ahead>metres):state="Отступи на три шага"
		else:
			pace=FOLLOW
			state="Не обгоняй дозорного"
	metres=minf(ROUTE,metres+pace*dt)
	if metres>=ROUTE-.001:
		phase=THERE
		state="Передай пряжку Эрику"
		w.g.note(state+"  ·  У сменного поста",3.)
	actor.pace=2.86 if side==0 else FOLLOW
	actor.rotation.y=atan2(item.dir.x,item.dir.y)
	actor.endpoint=w.g.floor_pos(_actor_pos(item))

func hint()->String:
	if phase==THERE:return "У поста · передай пряжку"
	if phase==WALK:return (state if state!="" else "Веди мастера" if side==0 else "Следуй за дозорным")+" · %d м"%ceili(ROUTE-metres)
	return "Холм Гнолов · корзина у западной дороги"

func goal(w,item:Dictionary)->Vector2:
	if phase!=WALK:return item.pos
	if side==0 and w.pos().distance_to(_actor_pos(item))>4.85:return _actor_pos(item)
	var lead:=2.55 if side==0 else -4.5
	return item.start+item.dir*clampf(metres+lead,0.,ROUTE)

func act(s,field,j:int,cmd:String):
	if j==1:
		if phase!=THERE or cmd!="report":return
		# Record the second lead exactly once. A decision made in the
		# original underground branch retains priority.
		if s.decision==-1:
			s.trace_count=s.trace_needed()
			s.decision=side
		field.choice[INDEX]=side
		field.reset()
		s._resolve()
		s.g.wild.refresh()
		return
	if not field.bits&1:return
	if cmd in ["rush","cord","strap"] and phase<OPEN:
		if cmd==["strap","rush","cord"][phase]:
			phase+=1
			field.note=""
		else:field.note="Прижато сверху. Смотри, какая полоса целая."
	elif cmd in ["public","spy"] and phase==OPEN:
		var who:=int(cmd=="spy")
		if s.decision not in [-1,who]:return
		side=who
		phase=WALK
		field.note=""
		s.g.panel("")
		s.g.note("Веди мастера к Эрику. Держись в пяти шагах." if side==0 else "Дай дозорному уйти на три шага. Держись сзади.",4.)
	elif cmd=="restart" and phase==WALK:
		side=-1
		phase=OPEN
		metres=0.
		state=""
	else:return
	s.g.wild.refresh()
	s.g.save_game()

func draw(h,s,field,p:Vector2,j:int):
	var mid:=p+Vector2(329,0)
	s.reader._fit(h,"Эрик  ·  Дно в два слоя",mid.x,p.y+39,600,h.HIGHLIGHT,h.TITLE,32)
	var story:="«Пленные сами оставляли нам знаки. Пока не кончился уголь». Ищи корзину у западного въезда на Холм Гнолов."
	if j==1:
		story="Эрик  ·  Здесь меняют охрану. Не оставляй мастера у дороги." if phase<THERE else ("Мастер  ·  Я привёл их сюда, я и назову каждого. А пряжку передай Таали." if side==0 else "Эрик  ·  Тут номера клетей. Смотри, я рядом с каждой записал имя. Мастера вывели первым.")
		if phase==THERE:h.button("saga_field_report","Передать пряжку",mid+Vector2(0,264),456,true,64)
	elif j==0 and field.bits&1:
		if phase<OPEN:
			story="Снизу кто-то скребёт. Сними крепления, не разрезая нити. Сначала свободные, потом те, что под ними."
			_weave(h,mid+Vector2(0,199))
			for a in 3:
				if a+phase>=3:continue
				h.button("saga_field_"+["cord","rush","strap"][a],["Шнур","Прут","Ремень"][a],mid+Vector2((a-1)*190,294),179,false,57)
		elif phase==OPEN:
			story="Мастер  ·  Скажешь при всех, кто нас запер? Или я останусь приманкой?\nЭрик  ·  Вытащим тебя в обоих случаях."
			if s.decision!=1:h.button("saga_field_public","Вывести при всех",mid+Vector2(0,226),515,true,59)
			if s.decision!=0:h.button("saga_field_spy","Проследить за сменой",mid+Vector2(0,302),515,false,59)
		elif phase==WALK:
			story="Веди мастера до поста. Не уходи дальше пяти метров." if side==0 else "Дай дозорному отойти. Держись в трёх–семи метрах позади. Если остановится, смени дистанцию."
			h.button("saga_field_restart","Вернуться к выбору",mid+Vector2(0,278),433,false,59)
		else:story=hint()
	s.reader._paragraph(h,story,p+Vector2(32,72),594,76 if phase<OPEN else 125)
	if field.note!="":s.reader._fit(h,field.note,mid.x,p.y+348,601,h.GOLD,h.BODY,20)
	elif phase==WALK:s.reader._fit(h,hint(),mid.x,p.y+348,601,h.GOLD,h.BODY,20)
	h.button("saga_field_resume","Идти пешком",mid+Vector2(-136,411),328,true,62)
	h.button("saga_field_battle","Обычный путь",mid+Vector2(172,411),252,false,62)

func _weave(h,p:Vector2):
	# The uninterrupted ribbon is on top. Contrasting hems and shaped ends
	# keep the order unambiguous when hue or sound cannot be distinguished.
	h.draw_rect(Rect2(p-Vector2(245,51),Vector2(490,103)),Color("10191f"))
	for i in 8:
		var y:=p.y-40+i*11
		h.draw_line(Vector2(p.x-150,y),Vector2(p.x+150,y),Color("72442f"),7.)
	for a in 3:
		if a+phase>=3:continue
		var d:Vector2=[Vector2(1,0),Vector2(.94,.35),Vector2(.94,-.35)][a]
		var colour:Color=[Color("65dede"),Color("eab364"),Color("bb5541")][a]
		var width:float=[8.,13.,25.][a]
		var x:=p-d*132.
		var y:=p+d*132.
		h.draw_line(x,y,Color("211912"),width+7.,true)
		h.draw_line(x,y,colour,width,true)
		h.draw_line(x,y,colour.lightened(.45),2.,true)
		for t in [x,y]:h.draw_circle(t,width*.55,colour)
		h.words(["Шнур","Прут","Ремень"][a],Vector2(p.x-197,x.y),17,colour)

# Interaction scans run about six times per second. Interpolate only the mesh,
# preserving exact input, distance and progress at the simulation rate.
class Walker extends "res://folk/npc.gd":
	var endpoint:Vector3
	var pace:=0.
	func _process(dt:float):
		var target:=global_position.move_toward(endpoint,dt*pace)
		walking(target.distance_squared_to(global_position)>.0000001)
		global_position=target
		super._process(dt)

class Work extends "res://wild/places/atelier.gd":
	func hamper(phase:int)->Mesh:
		rng.seed=34011
		# Alternating radius at each stake gives the willow its over-under weave.
		for j in 16:
			var a:=TAU*j/16.
			rod(polar(0,.04,0,.405,a),polar(0,.917,0,.636,a),.028,vary(OAK),WOOD,5)
		for i in 12:
			var y:=.06+i*.074
			var r:=.408+(y-.04)*.257
			for j in 16:
				var a:=TAU*j/16.
				var b:=a+TAU/16.
				var gap:=.034 if (i+j)%2 else -.034
				rod(polar(0,y,0,r+gap,a),polar(0,y,0,r-gap,b),.039,vary(Color("bf874c")),WOOD,5)
		ring(0,0,.872,.64,.94,.64,BEAM,WOOD,16)
		ring(0,0,.94,.64,.94,.574,OAK,WOOD,16)
		if phase<3:
			for i in 9:
				var z:=(i-4)*.124
				box(0,.951,z,2.*sqrt(.578*.578-z*z),.043,.117,vary(OAK),WOOD)
			rod(Vector3(-.67,.991,0),Vector3(.67,.991,0),.042,WATER_BLUE,CLOTH,7)
			if phase<2:rod(Vector3(-.627,1.049,-.251),Vector3(.627,1.049,.251),.054,BRASS,WOOD,7)
			if phase<1:rod(Vector3(-.612,1.114,.251),Vector3(.612,1.114,-.251),.081,ROSE,CLOTH,7)
		else:
			for i in 8:
				box(-.601-i*.072,.869-i*.101,0,.119,.131,.878-.042*absf(i-3.5),OAK,WOOD)
			band(0,0,.125,.385,.035,SOOT,WOOD,14)
		return finish()

	func desk(resolved:int)->Mesh:
		rng.seed=34012
		for s:float in S:
			for t:float in S:box(.573*s,.484,.294*t,.105,.943,.101,BEAM,WOOD)
		for i in 4:box(0,.982,(i-1.5)*.211,1.447,.098,.2,vary(OAK),WOOD)
		box(-.609,1.411,-.303,.063,2.797,.064,BEAM,WOOD)
		flag(-.609,2.627,-.303,.626,.783,[BRASS,Color("36c0b3"),ROSE][resolved+1])
		if resolved==0:
			for i in 5:band((i%3-1)*.379,(floori(i/3.)-.5)*.295,1.056,.152,.134,vary(Color("e3aa56")),WOOD,9)
		else:
			for i in 4:box(.07,1.045+.038*i,0,.547,.037,.45,IVORY if i%2 else SOOT,WOOD)
			if resolved==1:
				for j in 3:rod(Vector3(.39,1.117,-.22+j*.161),Vector3(.52,1.117,-.21+j*.161),.069,BRASS,METAL,8)
		return finish()
