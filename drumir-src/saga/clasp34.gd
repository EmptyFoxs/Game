extends RefCounted

# The stone is fragile. The harvest remains a normal resource reward:
# Taali keeps the offcuts for the jig, never takes the player's inventory.
const STOPS=[Vector2(-14,-4)]
const LABELS=["Таали · обломки стрел"]
const TITLES=["Защёлка Таали","Рупор для призыва"]
const LORE=[
	"Таали оставила на застёжке отпечаток ногтя. Так она сможет открыть шов одной рукой, даже если в другой будет щит.",
	"В канале застряла красная шерстинка. Стоит Лаиту позвать, как она тянется к нему, даже против ветра."
]
const SEAM="clasp34_seam"
const SUPPORT=["Железная окалина","Древесный уголь","Кожаный лоскут","Льняное очесье","Хрустальная крошка","Пыльца эссенции"]
const DIAL=Color("7de8d4")
var lifted:=false
var scrap:=-1
var bare:=false
var hot:=false
var cut:=-1
var turn:=0
var cooled:=false
var _deposit:=""
var _search:=Vector2.INF

func reset():
	lifted=false
	scrap=-1
	bare=false
	hot=false
	cut=-1
	turn=0
	cooled=false
	_deposit=""
	_search=Vector2.INF

func write(cfg):
	cfg.set_value("saga","clasp34",[lifted,scrap,bare,hot,cut,turn,cooled])

func read_save(s,cfg):
	if s.current()!=15 or not s.field.step or s.receipt:return
	var a=cfg.get_value("saga","clasp34",[])
	if not a is Array or a.size()!=7 or not (s.field.bits&1) or not is_same(a[0],true):return
	lifted=true
	if not a[1] is int or a[1] not in range(SUPPORT.size()):return
	scrap=a[1]
	bare=is_same(a[2],true)
	hot=bare and is_same(a[3],true)
	if not hot or not a[4] is int or a[4] not in [0,1] or s.decision not in [-1,a[4]]:return
	cut=a[4]
	if a[5] is int and a[5] in range(8):turn=a[5]
	cooled=is_same(a[6],true) and turn==notch(s)

func notch(s)->int:
	return posmod(2+cut+int(s.field.choice.get(14)==1)*4,8)

func hint(s)->String:
	if not lifted:return LABELS[0]
	if scrap<0:return "Зелёный лес · добудь сырьё"
	if not bare:return "Кузница · вынь сердцевину"
	if not hot:return "Кузница · в огонь без камня"
	if cut<0:return "Кузница · выбери шов"
	return "Вставь камень Гумунгуса" if cooled else "Сомкни шов на метке %d"%notch(s)

func target(s)->Vector2:
	var w=s.g.wild
	if not lifted:
		var k:String=s.field.id(15,0)
		return w.objs[k].pos if w.objs.has(k) else w.center(4)+STOPS[0]
	if scrap>=0:return w.center(4)+s.g.locals.DOOR
	if w.active and w.region(w.pos())==4:
		if w.objs.has(_deposit) and w.available(w.objs[_deposit]):return w.objs[_deposit].pos
		if _deposit!="" or w.pos().distance_squared_to(_search)>16.:
			_search=w.pos()
			var match_site:Dictionary=s.g.assist.gather_point(4)
			_deposit=match_site.get("key","")
			if _deposit!="":return match_site.pos
	return w.center(4)+w.START

func route(l)->String:
	if l.g.in_city:return "gate"
	if l.w.active:return "door" if scrap>=0 else "gather" if lifted else "forest34"
	if l.kind=="siege":return "battle"
	if l.annex:return "backdoor"
	if l.region==4 and scrap>=0:
		if l.sites.has(SEAM):return SEAM
		if l.kind=="city":return "forge"
	return "exit"

func harvest(s,extra:String):
	var w=s.g.wild
	var work=w.harvest
	if not lifted or scrap>=0 or not w.active or not work.active() or not work.final:return
	if work.stage==work.rounds and extra==str(work.item):scrap=work.item

func _near(s)->bool:
	if not lifted:return (s.field.bits&1)!=0 and s.field.nearby(s)==0 and not s.g.wild.danger()
	var l=s.g.locals
	return scrap>=0 and l.active and l.region==4 and l.kind=="forge" and l.near(SEAM)

func install(l):
	if not l.active or l.region!=4 or l.kind!="forge":return
	var s=l.g.saga
	var done:int=s.field.choice.get(15,-1)
	if done<0 and (s.current()!=15 or not s.field.playing(s) or scrap<0):return
	var part=l.root.get_node_or_null(SEAM)
	if not part:
		part=MeshInstance3D.new()
		part.name=SEAM
		l.root.add_child(part)
		part.material_override=l.streets._material._material
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part.position=Vector3(-3.54,0.,-1.54)
	if done<0 and not l.root.has_node("Cast_Таали"):l.g.castbook.spawn(l.root,"Таали",Vector2(-2.2,-2.48))
	elif done>=0 and l.root.has_node("Cast_Таали"):l.root.get_node("Cast_Таали").free()
	l.sites[SEAM]={"key":SEAM,"pos":Vector2(-2.59,-1.37),"title":TITLES[done] if done>=0 else "Таали · шов оправы"}
	part.mesh=Art.new().bench(bare and done<0,hot and not cooled,cut if done<0 else done)

func use(l):
	var s=l.g.saga
	if s.field.choice.has(15):
		l.g.note(LORE[s.field.choice[15]],5.)
		return
	if s.current()==15 and s.field.playing(s) and _near(s):
		s.field.note=""
		s.open()

func act(s,key:String):
	if not _near(s):return
	var f=s.field
	f.note=""
	if not lifted:
		if key!="lift":return
		lifted=true
		s.g.emit_event("talk",4,"Таали")
		s.g.panel("")
		s.g.wild.refresh()
		s.g.note(hint(s),4.)
	elif not bare:
		if key=="heat":
			f.note="Таали перехватила клещи. «Вынь его. Он же живой!»"
			return
		if key!="remove":return
		bare=true
	elif not hot:
		if key=="bend":
			f.note="Холодный край крошится. Сначала в горн."
			return
		if key!="heat":return
		hot=true
	elif cut<0:
		if key not in ["clasp","call"]:return
		var side:=int(key=="call")
		if s.decision not in [-1,side]:return
		cut=side
	elif not cooled:
		match key:
			"left","right":turn=posmod(turn+(-1 if key=="left" else 1),8)
			"back":
				cut=-1
				turn=0
			"join":
				if turn!=notch(s):
					f.note="Края дрожат. Поверни прорезь к метке на оправе."
					return
				cooled=true
			_:return
	else:
		if key!="seat" or s.decision not in [-1,cut]:return
		f.choice[15]=cut
		s.trace_count=s.trace_needed()
		s.decision=cut
		f.reset()
		s._resolve()
		install(s.g.locals)
		return
	if key not in ["left","right"]:install(s.g.locals)
	s.g.save_game()

func _button(h,m:Vector2,key:String,label:String,x:int,width:int,y:=286,bright:=true):
	h.button("saga_field_"+key,label,m+Vector2(x,y),width,bright,66)

func _dial(h,s,m:Vector2):
	var center:=m+Vector2(0,174)
	h.draw_circle(center,49.,Color("111b21"))
	h.draw_arc(center,48.,0.,TAU,48,Color("ae7552"),9.,true)
	for j in 8:
		var d:=Vector2.from_angle(TAU*j/8.-PI*.5)
		var q:=center+d*48.
		var color:Color=h.GOLD if j==notch(s) else Color("402e29")
		h.draw_circle(q,8. if j==notch(s) else 4.,color)
		if j==turn:
			h.draw_line(center,q,DIAL,5.,true)
			h.draw_circle(q,5.,DIAL)
	h.draw_circle(center,10.,DIAL)
	s.reader._fit(h,"Прорезь %d"%turn,m.x-190,m.y+180,214,DIAL,h.BODY,22)
	s.reader._fit(h,"Метка %d"%notch(s),m.x+190,m.y+180,214,h.GOLD,h.BODY,22)
	_button(h,m,"left","‹  Влево",-202,178)
	_button(h,m,"join","Сомкнуть",0,190)
	_button(h,m,"right","Вправо  ›",202,178)
	_button(h,m,"back","Другой шов",186,218,416,false)

func draw(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var r=s.reader
	var body:=""
	var align:=false
	if not _near(s):
		if not lifted:body="Обойди ручей со стороны леса. Там, где ломались стрелы, на коленях стоит Таали. В траве что-то вспыхивает в такт твоему пульсу."
		elif scrap<0:body="Таали забрала клещи. Добудь в Зелёном лесу любое сырьё. В кузнице пойдут в дело даже обрезки. Саму добычу оставишь себе."
		else:body="Войди в ворота Зелёного леса. Таали ждёт в кузнице, у горна слева. Обрезки для работы у тебя с собой."
	elif not lifted:
		body="Таали  ·  Под лапой ещё тепло. Смотри, с этой стороны шов разошёлся. Пока он держался, я чувствовала пульс в ладони."
		if s.field.choice.get(14)==1:body="Таали  ·  Лопнула тетива. Вместе с ней и шов на оправе. Зажмёшь пальцами — снова слышно, как он рычит."
		elif not s.field.choice.has(14):body="Таали  ·  Слышишь? Отец учил меня узнавать Камень Души на слух. Стоит разжать пальцы, и пульс пропадает."
		_button(h,m,"lift","Поднять камень в оправе",0,411)
	elif not bare:
		body=SUPPORT[scrap]+" пригодится для формы. Мастер тянется к камню клещами. В щели под ободком всё ещё пульсирует свет."
		_button(h,m,"remove","Вынуть камень",-145,279)
		_button(h,m,"heat","Вместе в горн",145,279)
	elif not hot:
		body="Гумунгус тихо сопит в ладони Таали. Мастер примеряет пустой ободок к форме. Медный край белеет на сгибе."
		_button(h,m,"bend","Согнуть сразу",-145,279)
		_button(h,m,"heat","Прогреть ободок",145,279)
	elif cut<0:
		body="Таали  ·  Запаяешь наглухо — запрем его внутри. Сделай защёлку под мой ноготь. Или оставь канал, чтобы Лаит мог позвать его сам."
		for n in 2:
			if s.decision in [-1,n]:_button(h,m,"call" if n else "clasp","Канал Лаита" if n else "Защёлка Таали",290*n-145,279)
	elif not cooled:
		align=true
		body="Поверни прорезь к золотой метке."
		_dial(h,s,m)
	else:
		body="Таали отпустила шов. Капля на нём больше не шипит. Из ладони в ответ на голос Лаита донёсся вздох."
		_button(h,m,"seat","Вставить камень",0,412)
	r._fit(h,hint(s),m.x,p.y+37,609,h.HIGHLIGHT,h.TITLE,29)
	r._paragraph(h,body,p+Vector2(34,62),590,48 if align else 163)
	if s.field.note!="":r._fit(h,s.field.note,m.x,m.y+354,607,h.GOLD,h.BODY,18)
	_button(h,m,"resume","К герою",-202,176,416,false)
	if s.g.wild.active and not s.g.wild.danger():_button(h,m,"map","К цели",-14,166,416)
	if not lifted:_button(h,m,"battle","Обычный путь",186,218,416,false)

func visible(s,item:Dictionary,done:int)->bool:
	var rev:=done+2 if done>=0 else int(lifted)
	var root:Node3D=item.node
	if item.get("revision",-1)!=rev:
		item.revision=rev
		item.title=TITLES[done] if done>=0 else "Стрелы у ручья" if lifted else LABELS[0]
		for node in root.get_children():node.free()
		var part:=MeshInstance3D.new()
		part.name="Feathers"
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part.material_override=s.g.wild.places._material
		part.mesh=Art.new().arrows(rev,s.field.choice.get(14)==1)
		root.add_child(part)
		if rev==0:
			var actor=preload("res://portraits/figure.gd").new()
			root.add_child(actor)
			actor.make("Таали")
			actor.position=Vector3(-.89,0,-.54)
			actor.rotation.y=1.14
	elif rev==0 and s.g.wild.pos().distance_squared_to(item.pos)<144.:
		var now:float=s.g.wild.travel_time
		root.get_node("Cast_Таали").animate(clampf(now-item.get("tick",now),0.,.2))
		item.tick=now
	return true

class Art extends "res://wild/places/atelier.gd":
	func arrows(rev:int,bow:bool)->Mesh:
		rng.seed=3415
		for j in 6:
			var p:=Vector3(-.37+.17*j,.035,-.43+.09*sin(2.*j))
			var v:=Vector3(.054+.12*cos(3.5*j),.21+.044*j,-.14-.06*j)
			rod(p,p+v,.021,OAK,WOOD,5)
			rod(p+v*.67,p+v,.053,ROSE if j%2 else IVORY,CLOTH,6,.019)
		if bow:
			for j in 9:
				var a:=PI*j/9.
				var b:=PI*(j+1)/9.
				rod(Vector3(cos(a),.06,-.31*sin(a)),Vector3(cos(b),.06,-.31*sin(b)),.044,OAK,WOOD,6)
			rod(Vector3(-1,.065,.0),Vector3(1,.065,.0),.013,IVORY,CLOTH,5)
		if rev==0:
			band(.146,.12,.056,.15,.073,BRASS,METAL,12)
			jewel(.146,.23,.12,.151,WATER_BLUE,LIGHT)
		if rev>=2:
			rod(Vector3(.52,.06,-.5),Vector3(.52,1.12,-.5),.04,BEAM,WOOD,7)
			for j in 4:
				var a:=Vector3(.52+j*.137,1.073+.063*sin(2.*j),-.51+.028*j)
				var b:=Vector3(.52+(j+1)*.137,1.073+.063*sin(2.*j+2.),-.482+.028*j)
				face([a,b,b-Vector3.UP*.31,a-Vector3.UP*.31],WATER_BLUE if rev==2 else ROSE,CLOTH)
		return finish()
	func bench(bare:bool,hot:bool,side:int)->Mesh:
		rng.seed=34151
		ring(0,0,.02,.41,.71,.315,BEAM,WOOD,12)
		for y in [.11,.64]:band(0,0,y,.414-y*.119,.064,IRON,METAL,12)
		band(0,0,.71,.46,.093,IRON,METAL,14)
		band(0,0,.807,.35,.081,DARK,METAL,14)
		var a:=BRASS if not hot else FIRE
		var m:=METAL if not hot else LIGHT
		ring(0,0,.89,.24,.98,.235,a,m,22)
		ring(0,0,.98,.235,.98,.184,a,m,22)
		ring(0,0,.98,.184,.89,.18,BRONZE,METAL,22)
		if not bare:jewel(0,1.,0,.179,WATER_BLUE,LIGHT)
		if side==0:box(.23,.98,0,.145,.099,.197,a,m)
		if side==1:rod(Vector3(0,.937,.208),Vector3(.11,1.08,.427),.047,a,m,9,.122)
		return finish()
