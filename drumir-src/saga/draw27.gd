extends RefCounted

# 027. A guest number can be earned at the shields or challenged on the sand.
# Its colour belongs to the bracket. The optional ambush has its own decision.
const Figure=preload("res://portraits/figure.gd")
const Menu=preload("res://saga/watch16.gd")
const STOPS=[Vector2(0,9),Vector2(-10,11),Vector2(-3,16)]
const LABELS=["Эрик · турнирная сетка","Три щита Ветеранов","Песок у трибуны"]
const TITLES=["Красная лента Лаита","Снятый номер"]
const LORE=[
	"Эрик вписал Лаита в сетку и вручил ему пропуск с печатью. На гвозде судьи осталась красная лента победителя.",
	"Один номер носили двое. Эрик вычеркнул второе имя. Стас унёс лишний номер и надорванный синий шнур."
]
const SHIELDS=[Vector2(-1.66,0),Vector2(0,-1.66),Vector2(1.66,0)]
const TRACKS=[Vector2(-2.14,-.65),Vector2(.12,1.51),Vector2(2.16,-1.15)]
var proof:=false
var side:=-1
var armed:=false
var stage:=0

func reset():
	proof=false
	side=-1
	armed=false
	stage=0

func write(cfg):
	cfg.set_value("saga","draw27",[proof,side,armed,stage])

func read_save(s,cfg):
	if s.current()!=27 or s.field.step==0 or s.receipt or not s.field.bits&1:return
	var a=cfg.get_value("saga","draw27",[])
	if not a is Array or a.size()!=4 or not is_same(a[0],true):return
	proof=true
	if not a[1] is int or a[1] not in [0,1]:return
	side=a[1]
	if not s.field.bits&(1<<(side+1)) or not is_same(a[2],true):return
	armed=true
	if a[3] is int and a[3] in range(4):stage=a[3]

func begin(s):
	if s.g.wild.active:s.g.wild.refresh()
	s.g.note(hint(s),3.)

func gift(s)->int:
	return s.witness.history.get(104,[0,"temple",-1])[2]

func goal()->int:
	return 0 if side<0 or stage==3 else side+1

func target(s,pos:Vector2)->Vector2:
	if armed and stage<3:
		var n:=2-stage if gift(s)==1 else stage
		return pos+(SHIELDS if side==0 else TRACKS)[n]
	return pos

func hint(s)->String:
	if stage==3:return "Вернись к Эрику за пропуском"
	if side==-1:return "Эрик · к югу от Седьмой башни"
	if not armed:return LABELS[goal()]
	if s.g.stable.is_mounted():return "Спешься у трибуны"
	return ("Ударь по золотому щиту  ·  %d/3" if side==0 else "Ступи в след с раздвоенной пяткой  ·  %d/3")%stage

func _leave(s):
	s.g.panel("")
	s.g.wild.refresh()
	s.g.note(hint(s),4.)
	s.g.save_game()

func act(s,key:String):
	var f=s.field
	var w=s.g.wild
	if key=="map":
		f.briar.preview(s)
		return
	if key=="battle":
		f.reset()
		if w.active:w.refresh()
		s.g.save_game()
		return
	if key=="again" and side!=-1 and stage!=3:
		side=-1
		armed=false
		stage=0
		f.bits=1
		if w.active:w.refresh()
		f.note="Эрик держит твой номер. Вернись к доске."
		s.g.save_game()
		return
	var j:=goal()
	if not f.bits&(1<<j) or f.nearby(s)!=j:return
	f.note=""
	if j==0:
		if stage==3:
			if key!="seal":return
			if w.danger():
				f.note="Вплотную к судье подошла погоня."
				return
			f.choice[27]=side
			f.reset()
			s._resolve()
			w.refresh()
			return
		if not proof:
			if key not in ["print","cord","number"]:return
			if key!=["print","cord","number"][gift(s)]:
				f.note="Подделка. Проверь, что оставил мастер."
				return
			proof=true
			w.refresh()
			s.g.save_game()
			return
		if key not in ["shields","track"]:return
		side=int(key=="track")
		s.g.emit_event("talk",31,"Эрик")
		_leave(s)
	elif not armed and key=="stand":
		armed=true
		_leave(s)

# Called after the actual attack pose. The stroke is registered once, including
# low frame rates where the sword sweeps across the shield between samples.
func _strike(g,p:Vector2,dt:float)->bool:
	if g.build.job==1:
		for bolt in g.bolts:
			if bolt.echo or bolt.get("judged27",false):continue
			var next:Vector2=bolt.p+bolt.dir*minf(dt*15.,bolt.left)
			var at_hand:bool=bolt.left==9.2 and g.contact(g.wild.pos(),bolt.p,p,.54)<=1.
			if not at_hand and g.contact(bolt.p,next,p,.54)>1.:continue
			if not g.clear_path(bolt.p,p) or g.intercept(bolt.p,p)!=null:continue
			bolt.judged27=true
			return true
		return false
	if g.state!="attack" or g.hero_hit.get("judged27",false):return false
	var swing:Dictionary=g.hero_hit
	var edge:PackedVector3Array=g.hero.blade_points()
	var last:PackedVector3Array=swing.get("old27",edge)
	swing.old27=edge
	if edge.size()!=2 or last.size()!=2 or not swing.done:return false
	var origin:Vector2=g.wild.pos()
	if g.face.dot(p-origin)<0. or not g.clear_path(origin,p) or g.elements.props.obstruction(origin,p,.06)!=null:return false
	var from:float=g.phase-dt/g.length_sec
	if from>g.BLADE_END:return false
	var lo:=clampf((g.BLADE_LOCK-from)*g.length_sec/dt,0.,1.)
	var hi:=clampf((g.BLADE_END-from)*g.length_sec/dt,0.,1.)
	var steps:=clampi(ceili(last[1].distance_to(edge[1])/.075),1,24)
	for n in steps+1:
		var weight:=lerpf(lo,hi,float(n)/steps)
		if g.blade_contact(last[0].lerp(edge[0],weight),last[1].lerp(edge[1],weight),g.floor_pos(p,.24),.53,1.65)!=null:return true
	return false

func tick(s,dt:float):
	if dt<=0. or not armed or stage==3:return
	var g=s.g
	var w=g.wild
	var key:String=s.field.id(27,goal())
	if not w.objs.has(key) or w.sail() or g.stable.is_mounted() or g.hp<=0:return
	var p:=target(s,w.objs[key].pos)
	if side==0:
		if w.pos().distance_squared_to(p)>81. or not _strike(g,p,dt):return
		if g.build.job!=1:g.hero_hit.judged27=true
		g.sparks(p,Color("ffbe67"))
	else:
		if w.pos().distance_squared_to(p)>.57 or g.state!="run":return
		g.ring(p,.6,Color("9cefff"),.33)
	stage+=1
	w.refresh()
	g.note(hint(s),4.)
	g.save_game()

func draw(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var j:=goal()
	var f=s.field
	var w=s.g.wild
	var line:=""
	var height:=165
	if not f.bits&(1<<j) or f.nearby(s)!=j:
		if j==0:line="Выйди к Южному замку. У турнирной доски на песке Эрик принимает вызов из Восточного замка."
		if stage==3:line="Найди Эрика у доски между воротами и трибуной. Судья примет пропуск только из твоих рук."
		if j==1:line="К западу от Эрика стоят три щита. Подойди и займи место в отборе."
		if j==2:line="Две пары сапог. Два правых каблука с одинаковой трещиной. Иди к синей перевязи южнее Эрика."
	elif stage==3:
		line="Эрик  ·  Три щита подряд. Теперь и враги не скажут, что я вписал своего. Дай сюда пропуск, Лаит." if side==0 else "Эрик  ·  Оба вышли под твоим номером. Второй исчез между ударами гонга. Пусть Стас сравнит обрывки шнура."
		Menu.button(h,m,"seal","Вписать Лаита" if side==0 else "Снять дублёра",0,430)
	elif j==0 and not proof:
		line="Эрик  ·  На доске два Лаита. Оба клянутся, что были у Алтаря. "+["Акилум прислал слепок ладони. Как сверим?","Акилум протянул нить от алтаря. Как сверим?","Образца нет. На пропуске уцелела одна семёрка."][gift(s)]
		for n in 3:Menu.button(h,m,["number","cord","print"][n],["Цифра","Узел","Ладонь"][n],(n-1)*194,182,277)
	elif j==0:
		line="Лаит  ·  Мой пропуск настоящий. Хочу победить, пока под моим именем никто не вышел на песок. Или выследим второго?"
		Menu.button(h,m,"shields","Выиграть отбор",-146,272)
		Menu.button(h,m,"track","Искать второго",146,272)
	elif side==0:
		line="Эрик  ·  Золотая кайма отмечает цель. Веди кнопку удара к щиту. Сбей все три клинком или посохом. Промах не отнимет очко."
		if not armed:Menu.button(h,m,"stand","Встать в круг",0,418)
	else:
		line="Лаит  ·  У меня каблук цел. Видишь вмятину с двумя краями? Пешком по трём таким следам. Ступай туда, где ещё блестит песок."
		if not armed:Menu.button(h,m,"stand","Склониться над песком",0,418)
	if side!=-1 and stage!=3:
		Menu.button(h,m,"again","Сменить путь",186,218,416,false)
	else:Menu.button(h,m,"battle","Обычный путь",186,218,416,false)
	s.reader._fit(h,hint(s),m.x,p.y+37,610,h.HIGHLIGHT,h.TITLE,28)
	s.reader._paragraph(h,line,p+Vector2(34,64),590,height)
	if f.note!="":s.reader._fit(h,f.note,m.x,p.y+355,610,h.GOLD,h.BODY,18)
	Menu.button(h,m,"resume","К герою",-201,176,416,false)
	if w.active and not w.danger():Menu.button(h,m,"map","К цели",-14,166,416)

func visible(s,item:Dictionary,done:int)->bool:
	var j:int=item.mark
	var result:=done if done>=0 else side
	if j!=0 and (result!=j-1 or done>=0):return false
	var w=s.g.wild
	var root:Node3D=item.node
	var memory:=gift(s)
	var version:=hash([result,stage,proof,armed,done,memory])
	if item.get("revision",-1)==version:
		if w.pos().distance_squared_to(item.pos)<144.:
			var now:float=w.travel_time
			var dt:=clampf(now-item.get("pulse",now),0.,.2)
			item.pulse=now
			for actor in root.get_children():
				if actor is Figure:actor.animate(dt)
		return true
	item.revision=version
	for old in root.get_children():old.free()
	var prop:=MeshInstance3D.new()
	prop.name="Draw"
	prop.material_override=w.places._material
	prop.mesh=Art.new().site(j,memory,stage,proof,armed,done)
	root.add_child(prop)
	item.title=TITLES[done] if done>=0 else LABELS[j]
	if j==0 and done<0:
		var actor:=Figure.new()
		root.add_child(actor)
		actor.make("Эрик")
		actor.position=Vector3(1.19,0,-.12)
		actor.rotation.y=-.76
	return true

class Art extends "res://wild/places/atelier.gd":
	func board(memory:int,opened:bool,done:int):
		for sign:float in S:
			box(.843*sign,.842,0,.121,1.684,.117,BEAM,WOOD)
			band(.843*sign,0,1.685,.103,.091,BRASS,METAL,7)
			rod(Vector3(.843*sign,.84,-.02),Vector3(.843*sign,.04,-.531),.064,BEAM,WOOD,6)
		for n in 5:box(0,.673+.202*n,0,1.655,.197,.092,vary(OAK),WOOD)
		for n in 2:
			var x:=n*.778-.387
			box(x,1.085,.061,.626,.712,.023,IVORY,CLOTH)
			for i in 4:box(x-.047,1.329-i*.116,.08,.337-.031*i,.022,.02,BEAM,WOOD)
			if n==0 and memory==0:
				box(x,.849,.081,.112,.098,.028,ROSE,CLOTH)
				for i in 4:box(x-.05+.033*i,.935,.083,.019,.084-.011*absf(i-1.5),.026,ROSE,CLOTH)
				rod(Vector3(x-.036,.843,.087),Vector3(x-.104,.905,.087),.018,ROSE,CLOTH)
			if n==0 and memory==1:
				for i in 3:
					var z:=.102+.013*i
					rod(Vector3(x-.312,.855-.037*i,z),Vector3(x+.301,1.374-.029*i,z),.019,WATER_BLUE,CLOTH)
			if opened or done==0:jewel(x+.197,.832,.112,.067,ROSE if n==0 else BRASS)
		if done==0:
			flag(-.704,1.57,.135,.334,1.34,ROSE)
			trim(-.704,.983,.2,.167,.234,BRASS)
		elif done==1:
			for sign:float in S:
				var end:=Vector3(.182*sign,.727,.13)
				rod(Vector3(.681*sign,1.43,.126),end,.047,WATER_BLUE,CLOTH,6)
				for strand in 3:rod(end,end+Vector3(.07*(strand-1),-.22,.038),.018,IVORY,CLOTH,5)
			box(.393,1.09,.105,.682,.802,.023,BEAM,WOOD)

	func shield(q:Vector2,hot:bool,down:bool):
		var x:=q.x
		var z:=q.y
		band(x,z,.0,.343,.118,IRON,METAL,10)
		box(x,.487,z,.105,.849,.117,BEAM,WOOD)
		var hub:=Vector3(x,.162,z+.359) if down else Vector3(x,1.031,z)
		var normal:=Vector3.UP if down else Vector3(0,.24,1).normalized()
		if not down:rod(hub+Vector3(0,-.586,0),hub,.071,BEAM,WOOD)
		rod(hub,hub+normal*.126,.554,BRASS if hot else IRON,METAL,18)
		rod(hub+normal*.124,hub+normal*.163,.453,ROSE if hot else BEAM,WOOD,18)
		rod(hub+normal*.161,hub+normal*.194,.315,IVORY if hot else BRONZE,CLOTH,16)
		rod(hub+normal*.192,hub+normal*.291,.207,BRASS if hot else IRON,METAL,12,.137)
		if hot:trim(x,1.907,z,.26,.245,BRASS)

	func print_pair(q:Vector2,hot:bool,done:bool):
		for sign:float in S:
			var x:=q.x+.255*sign
			var z:=q.y+.264*sign
			var color:=WATER_BLUE if done else IVORY if hot else BRONZE
			band(x,z,.051,.191,.033,color,STONE,11)
			for half:float in S:box(x+half*.104,.077,z+.245,.124,.051,.168,color,STONE)
			if hot:
				box(x,.104,z,.213,.028,.042,BRASS,METAL)
				for n in 8:
					var a:=TAU*n/8.
					rod(polar(x,.076,z,.247,a),polar(x,.076,z,.247,a+.51),.023,BRASS,METAL,5)

	func site(j:int,memory:int,count:int,proof:bool,armed:bool,done:int)->Mesh:
		rng.seed=34027+j
		if j==0:board(memory,proof,done)
		else:
			for i in 3:
				var order:=2-i if memory==1 else i
				if j==1:shield(SHIELDS[i],armed and order==count,order<count)
				else:print_pair(TRACKS[i],armed and order==count,order<count)
			if j==2:
				for sign:float in S:
					box(sign*.713,.315,-.638,.091,.633,.095,OAK,WOOD)
					rod(Vector3(sign*.713,.596,-.638),Vector3(0,.361,-.638),.035,WATER_BLUE,CLOTH,6)
				flag(-.36,.443,-.647,.264,.293,WATER_BLUE)
			else:band(0,0,.037,.369,.033,BRASS,METAL,13)
		return finish()
