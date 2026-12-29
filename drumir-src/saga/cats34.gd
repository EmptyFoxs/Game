extends RefCounted

# 030. The patrol and captive move in world metres, only on an active clock.
# Access through the wall, the independent tunnel clue and the final allegiance
# are separate records. A guest from 029 can help, never lock an option.
const Menu=preload("res://saga/watch16.gd")
const STOPS=[Vector2(-16,11),Vector2(-6.9,11)]
const LABELS=["Крытый воз","Лестница Котов"]
const TITLES=["Снятые кандалы","Знак вместо пошлины"]
const LORE=["Пленный сам открыл лестницу изнутри.","У караула остался знак отряда. Лестница открыта."]
const ECHO=["На медной плите две вмятины. Освобождённый кузнец проверил её кандалами.","У лестницы сменилась стража. Коты разглядели чужой знак и стали считать людей по головам."]
const GATE="cats34_gate"
const INSIDE=Vector2(-3.8,14.1)
const MAX_LEAD=4.2
const PERIOD=6.4
var side:=-1
var distance:=0.
var clock:=0.
var caught:=false
var cut:=-1
var through:=false

func reset():
	side=-1
	distance=0.
	clock=0.
	caught=false
	cut=-1
	through=false

func write(cfg):
	cfg.set_value("saga","cats34",[side,distance,clock,cut,through])

func read_save(s,cfg):
	if s.current()!=30 or not s.field.step or s.receipt or not s.field.bits&1:return
	var a=cfg.get_value("saga","cats34",[])
	if not a is Array or a.size()!=5 or not a[0] is int or a[0] not in [0,1]:return
	if not a[1] is float or not is_finite(a[1]) or not a[2] is float or not is_finite(a[2]):return
	side=a[0]
	clock=fposmod(a[2],PERIOD)
	if side==0:distance=clampf(a[1],0.,span())
	elif a[3] is int and a[3] in range(3):cut=a[3]
	through=bool(s.field.bits&2) and is_same(a[4],true) and (distance==span() if side==0 else cut==lock_for(s))

func live(s)->bool:return s.current()==30 and s.field.playing(s)
func runner(s)->bool:return s.promise(30)==0
func lock_for(s)->int:return 0 if runner(s) else 2
func span()->float:return STOPS[0].distance_to(STOPS[1])-1.04
func goal()->int:return 0 if side<0 else 1

func begin(s):
	if s.g.wild.active:s.g.wild.refresh()
	if s.g.locals.active:s.witness.install(s.g.locals)
	s.g.note(hint(s),4.)

func route(l)->String:
	if l.g.in_city:return "gate"
	if l.w.active:return "door" if through else "forest34"
	if l.kind=="siege":return "battle"
	if l.annex:return "backdoor"
	if through and l.kind=="city" and l.region==28:return GATE
	return "exit"

func site(w,j:int)->Vector2:
	var key:String=w.g.saga.field.id(30,j)
	return w.objs[key].pos if w.objs.has(key) else w.center(28)+STOPS[j]

func target(s)->Vector2:
	var w=s.g.wild
	if through:return w.center(28)+s.g.locals.DOOR
	if side!=0 or distance==span():return site(w,goal())
	var next:=site(w,0)+Vector2.RIGHT*distance
	return next if w.pos().distance_to(next)>MAX_LEAD else next+Vector2.RIGHT*1.5

func hint(s)->String:
	if through:
		if s.g.locals.active and s.g.locals.region==28 and s.g.locals.kind=="city":return "Внутренняя стена  ·  "+("Гонец" if runner(s) else "Капитан")
		return "Войди в квартал Замка Котов"
	if side<0:return "Крытый воз к юго-западу от замка"
	if side==1:return "Смени знак отряда на пропуск у лестницы"
	if distance==span():return "Сними с пленника кандалы у лестницы"
	if s.g.stable.is_mounted():return "Спешься у воза"
	if s.g.wild.active and s.g.wild.pos().distance_to(site(s.g.wild,0)+Vector2.RIGHT*distance)>MAX_LEAD:return "Пленный отстал. Вернись за ним."
	if caught:return "Замри. Дождись поворота дозора."
	return "Веди пленника  ·  %d м до лестницы"%ceili(span()-distance)

func _leave(s):
	s.g.panel("")
	s.g.wild.refresh()
	s.g.note(hint(s),4.)
	s.g.save_game()

func _pause(s):
	s.field.reset()
	if s.g.wild.active:s.g.wild.refresh()
	if s.g.locals.active:
		install(s.g.locals)
		s.witness.install(s.g.locals)
	s.g.save_game()

func act(s,key:String):
	var g=s.g
	var f=s.field
	var w=g.wild
	if key=="battle":
		_pause(s)
		return
	if key=="map":
		f.briar.preview(s)
		return
	if key=="again" and side>=0 and not through:
		reset()
		f.bits=1
		if w.active:w.refresh()
		f.note="Начни заново у воза."
		g.save_game()
		return
	if through:
		var l=g.locals
		if not l.active or l.region!=28 or l.kind!="city" or not l.near(GATE) or key not in ["mira","vets"]:return
		f.choice[30]=side
		f.reset()
		s._resolve(int(key=="vets"))
		install(l)
		return
	var j:=goal()
	if f.nearby(s)!=j or not f.bits&(1<<j):return
	f.note=""
	if j==0:
		if key not in ["lead","trade"]:return
		side=int(key=="trade")
		_leave(s)
		return
	if side==0:
		if key!="free" or distance<span():
			f.note="Он ещё у стены. Подойди к пленнику."
			return
	elif key in ["top","mid","base"]:
		cut=["top","mid","base"].find(key)
		w.refresh()
		g.save_game()
		return
	elif key!="pay":return
	elif cut!=lock_for(s):
		f.note="Две половины не сходятся. Переверни плашку."
		return
	through=true
	_leave(s)

func _meet(l)->bool:return l.active and l.kind=="city" and l.region==28 and not l.annex and not l.vault

func install(l):
	if not _meet(l):return
	var s=l.g.saga
	var keep:int=s.field.choice.get(30,-1)
	var meeting:bool=through and live(s)
	var version:=Vector2i(keep,int(runner(s)))
	if l.sites.has(GATE) and l.sites[GATE].get("seal")==version and (keep>=0 or meeting):return
	if l.sites.has(GATE):
		if l.target==GATE:l.stop()
		s.field.cup._clear(l,GATE)
	if not meeting and keep<0:return
	var name:String=TITLES[keep] if keep>=0 else "Гонец у Миры" if runner(s) else "Капитан у стены"
	s.field.cup._prop(l,GATE,name,INSIDE,Vector2(-.04,.18),Art.new().stairs(keep if keep>=0 else side,true))
	l.sites[GATE].seal=version
	var root:Node3D=l.root.get_node(GATE)
	if meeting:
		var guard=l.w.Npc.new()
		guard.name="Courier" if runner(s) else "Captain"
		root.add_child(guard)
		guard.setup("herald" if runner(s) else "guard")
		guard.position=Vector3(-1.05,0.,.33)
		guard.rotation.y=.88
		var mira=l.g.castbook.spawn(root,"Мира",Vector2(.93,.07))
		mira.name="Mira"

func use(l,key:String)->bool:
	if key!=GATE or not l.near(GATE):return false
	var s=l.g.saga
	if s.field.choice.has(30):l.g.note(LORE[s.field.choice[30]],4.)
	elif live(s) and through:
		s.field.note=""
		s.open()
	return true

# Each guard crosses the open lane in both directions and looks where he walks.
# The courier removes the first guard. A prisoner freezes on sight, never dies,
# and walks on again once the real patrol has passed.
func patrol(n:int)->Vector2:
	var turn:=clock*TAU/PERIOD+(.0 if n==0 else 1.65)
	return Vector2(2.53+4.16*n,2.49*sin(turn))

func facing(n:int)->Vector2:
	var turn:=clock*TAU/PERIOD+(.0 if n==0 else 1.65)
	return Vector2.UP if cos(turn)<0. else Vector2.DOWN

func watches(n:int,p:Vector2)->bool:
	var d:=p-patrol(n)
	return d.dot(facing(n))>0. and d.length_squared()<8.53 and absf(d.x)<.76+absf(d.y)*.43

func _move(actor,at:Vector2,dir:Vector2,walk:bool,g):
	actor.global_position=g.floor_pos(at)
	actor.rotation.y=atan2(dir.x,dir.y)
	actor.walking(walk)

func _pose(s,root:Node3D,origin:Vector2,moving:bool):
	for n in 2:
		if n==0 and runner(s):continue
		_move(root.get_node("Watch"+str(n)),origin+patrol(n),facing(n),true,s.g)
	var man=root.get_node("Prisoner")
	_move(man,origin+Vector2.RIGHT*distance,Vector2.RIGHT,moving,s.g)
	man.get_node("Shawl").visible=caught

func tick(s,dt:float):
	if side!=0 or through:return
	var g=s.g
	var w=g.wild
	var key:String=s.field.id(30,0)
	if not w.objs.has(key):return
	var root:Node3D=w.objs[key].node
	if not root.visible or not root.has_node("Prisoner"):return
	var origin:=site(w,0)
	var hero:Vector2=w.pos()-origin
	if hero.length_squared()>729.:return
	clock=fposmod(clock+dt,PERIOD)
	var person:=Vector2.RIGHT*distance
	var ahead:bool=hero.x>distance+.66 or (distance>span()-1.92 and hero.x>span()-.74)
	var follows:bool=hero.distance_to(person)<=MAX_LEAD and absf(hero.y)<2.55 and ahead
	var blocked:=false
	if distance<span():
		for n in 2:
			if n==0 and runner(s):continue
			if watches(n,hero) or watches(n,person):blocked=true
	var moving:bool=follows and not blocked and distance<span() and not w.sail() and not g.stable.is_mounted() and g.hp>0
	if blocked!=caught:
		caught=blocked
		if caught and follows:g.note("Пленный пригнулся. Дай пройти дозору.",2.)
	var before:=distance
	if moving:distance=minf(span(),distance+dt*2.94)
	_pose(s,root,origin,moving)
	if distance==span() and before<span():
		w.refresh()
		g.note(hint(s),4.)
		g.save_game()

func _batch(w,root:Node3D,mesh:Mesh,key:String)->Node3D:
	var prop:=MeshInstance3D.new()
	prop.name=key
	prop.material_override=w.places._material
	prop.mesh=mesh
	root.add_child(prop)
	return prop

func visible(s,item:Dictionary,done:int)->bool:
	var root:Node3D=item.node
	var j:int=item.mark
	if done<0 and j==1 and side<0:return false
	var rev:=hash([done,side,cut,through,runner(s)])
	if item.get("revision",-1)==rev:return true
	item.revision=rev
	for old in root.get_children():old.free()
	var w=s.g.wild
	var end:=done>=0 or through
	var result:=done if done>=0 else side
	item.title=TITLES[done] if done>=0 else LABELS[j]
	if j==1:
		_batch(w,root,Art.new().stairs(result if end else -1,false,cut),"Wall")
		if not end and side==1:
			var guard=w.Npc.new()
			root.add_child(guard)
			guard.setup("guard")
			guard.position=Vector3(1.2,0,.12)
		return true
	_batch(w,root,Art.new().cart(end,result,runner(s)),"Cart")
	if end:return true
	if side<0 or side==1:
		var guide=w.Npc.new()
		root.add_child(guide)
		guide.setup("herald" if runner(s) else "guard")
		guide.position=Vector3(.81,0,-.53)
		return true
	for n in 2:
		if n==0 and runner(s):continue
		var watch=w.Npc.new()
		watch.name="Watch"+str(n)
		root.add_child(watch)
		watch.setup("guard")
		_batch(w,watch,Art.new().sight(),"View")
	var man=w.Npc.new()
	man.name="Prisoner"
	root.add_child(man)
	man.setup("smith")
	_batch(w,man,Art.new().shawl(),"Shawl")
	_pose(s,root,item.pos,false)
	return true

func draw(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var f=s.field
	var g=s.g
	var l=g.locals
	var w=g.wild
	var j:=goal()
	var line:=""
	var height:=162
	if through:
		if not _meet(l) or not l.near(GATE):
			line="Войди через ворота Замка Котов. Слева под внутренней стеной "+("гонец ждёт тебя с Мирой." if runner(s) else "капитан читает список. Рядом Мира.")
		else:
			line=("Гонец  ·  Я добежал. Но мать осталась в книге Бастиона.\n" if runner(s) else "Капитан  ·  За выписку вас пропущу. За гонцом уже идут.\n")+"Мира  ·  У нас две лестницы. Спрячешь людей со мной или отдашь план Черепу?"
			Menu.button(h,m,"mira","Дружба с Мирой",-148,279)
			Menu.button(h,m,"vets","Клятва Ветеранам",148,279)
	elif not f.bits&(1<<j) or f.nearby(s)!=j:
		if side<0:line="На юго-западном подходе к Замку Котов стоит воз. Кто-то под ним скребёт ложкой по дну. Найди пленника, прежде чем у ворот сменится караул."
		elif side==0 and distance<span():line="Веди кузнеца вдоль стены. Выйди на пару шагов вперёд, оставайся рядом. В красном секторе он замрёт. Дождись, пока часовой отвернётся."
		else:line="К востоку от воза под стеной есть лестница. Найди её у двух медных полос."
	elif j==0:
		line=("Гонец  ·  Ты дал мне уйти. Я отвлеку первого часового. У второго ходит только верхний зубец." if runner(s) else "Капитан  ·  Я видел список. Патрулей два. Мой нижний оттиск подойдёт к скобе.")+" Веди кузнеца тихо или отдай знак за проход."
		Menu.button(h,m,"lead","Под прикрытием",-146,276)
		Menu.button(h,m,"trade","Отдать знак",146,276)
	elif side==0:
		if distance<span():line="Смотри, куда идёт часовой. Не беги к лестнице один. Вернись к кузнецу, держись в двух шагах впереди него."
		else:
			line="Кузнец  ·  Отвернись. Вот так, петля снята. Это я бил ложкой. Знал, что у Ветеранов хоть кто-нибудь услышит."
			Menu.button(h,m,"free","Передать ключ кузнецу",0,420)
	else:
		height=85
		line="Часовой  ·  От знака нужна "+("верхняя насечка гонца." if runner(s) else "нижняя печать капитана.")+" Выставь зубец на скобе."
		for i in 3:
			var x:float=m.x-184.+i*184.
			for z in 3:
				h.draw_rect(Rect2(Vector2(x-18,p.y+144+z*12),Vector2(36 if i==z else 17,8)),h.GOLD if i==cut else h.IVORY)
			Menu.button(h,m,["top","mid","base"][i],["Верх","Середина","Низ"][i],(i-1)*184,174,218,i==cut)
		Menu.button(h,m,"pay","Сдать знак",0,411,294)
	s.reader._fit(h,hint(s),m.x,p.y+37,610,h.HIGHLIGHT,h.TITLE,28)
	s.reader._paragraph(h,line,p+Vector2(34,64),590,height)
	if f.note!="":s.reader._fit(h,f.note,m.x,p.y+355,610,h.GOLD,h.BODY,18)
	Menu.button(h,m,"resume","К герою",-201,176,416,false)
	if w.active and not w.danger():Menu.button(h,m,"map","К цели",-14,166,416)
	if side!=-1 and not through:Menu.button(h,m,"again","Сменить путь",186,218,416,false)
	else:Menu.button(h,m,"battle","Обычный путь",186,218,416,false)

class Art extends "res://wild/places/atelier.gd":
	func sight()->Mesh:
		for sign:float in S:
			for n in 4:
				var a:=float(n)/4.
				var b:=a+.175
				rod(Vector3(sign*(.72+a),.074,.2+a*2.14),Vector3(sign*(.72+b),.074,.2+b*2.14),.036,ROSE,CLOTH,4)
			rod(Vector3(.197*sign,.09,1.47),Vector3(0,.09,1.806),.057,BRASS,METAL,4)
		return finish()

	func shawl()->Mesh:
		flag(0,1.42,.191,.493,.698,ROSE)
		return finish()

	func cart(open:bool,path:int,saved:bool)->Mesh:
		rng.seed=34300
		box(-.51,.531,-.82,1.89,.21,.907,BEAM,WOOD)
		for sign:float in S:
			var x:float=-.51+sign*.64
			var center:=Vector3(x,.358,-.282)
			for i in 12:
				var a:=TAU*i/12.
				var b:=a+TAU/12.
				var spoke:=center+Vector3(cos(a),sin(a),0)*.35
				rod(spoke,center+Vector3(cos(b),sin(b),0)*.35,.054,BRONZE,WOOD,6)
				if i%2==0:rod(center,spoke,.029,OAK,WOOD,6)
			jewel(x,.358,-.227,.087,BRASS)
		for i in 3:
			var x:float=-1.21+.68*i
			for j in 7:
				var a:=PI*j/7.
				var b:=a+PI/7.
				var from:=Vector3(x,.65+.793*sin(a),-.82+.5*cos(a))
				var to:=Vector3(x,.65+.793*sin(b),-.82+.5*cos(b))
				rod(from,to,.029,OAK,WOOD,5)
				if not open or i==0:
					var u:=Vector3(.645,0,0)
					face(PackedVector3Array([from,from+u,to+u,to]),vary(IVORY),CLOTH)
		if not open:
			flag(-1.141,1.253,-.314,.311,.714,WATER_BLUE if saved else ROSE)
			if not saved:trim(-1.141,.932,-.268,.134,.143,BRASS)
		elif path==0:
			rod(Vector3(-.12,.117,.08),Vector3(-.5,.07,.335),.023,IRON,METAL,6)
			band(-.525,.34,.079,.091,.021,BRASS,METAL,8)
		return finish()

	func stairs(path:int,inside:bool,tooth:=-1)->Mesh:
		rng.seed=34301
		for i in 4:
			var z:=.479-i*.258
			box(0,.093+i*.164,z,1.38,.187,.329,vary(STONE_GREY),STONE)
			for sign:float in S:box(sign*.516,.19+i*.164,z,.098,.033,.283,BRONZE,METAL)
		for sign:float in S:
			box(sign*.608,1.,-.53,.201,2.,.23,BEAM,WOOD)
			band(sign*.608,-.53,2.,.165,.162,BRASS,METAL,8)
		if path==-1:
			for j in 6:box(-.463+j*.185,1.324,-.48,.076,1.471,.132,IRON,METAL)
			for i in 3:box(0,1.634-i*.292,-.364,.965 if i==tooth else .512,.117,.122,BRASS if i==tooth else BRONZE,METAL)
		elif path==0:
			for sign:float in S:
				for n in 9:
					var a:=TAU*n/12.
					var b:=a+TAU/12.
					var at:=Vector3(sign*.615,1.448,-.35)
					rod(at+.203*Vector3(cos(a),sin(a),0),at+.203*Vector3(cos(b),sin(b),0),.042,IRON,METAL,5)
		else:
			flag(.451,1.909,-.32,.483,.945,ROSE)
			trim(.451,1.57,-.245,.285,.355,BRASS)
		if inside:box(.0,2.111,-.53,1.893,.177,.31,OAK,WOOD)
		return finish()
