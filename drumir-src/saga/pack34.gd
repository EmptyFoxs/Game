extends RefCounted

# 024. The tracked group is a pair of frost wolves. The ledge, snare and
# fire belong to the same loaded forest tile. No daily reset of the outcome.
const Figure=preload("res://portraits/figure.gd")
const Beast=preload("res://hunt/beast.gd")
const Menu=preload("res://saga/watch16.gd")
const STOPS=[Vector2(-10,10),Vector2(-16,11),Vector2(-20,20)]
const LABELS=["Костёр Таали","Силок у корней","Волчья тропа"]
const TITLES=["Последний уголь","Затихший лес"]
const LORE=[
	"Клоп принял раненого у Таали. Гумунгус перегородил тропу, пока она меняла повязки. Между обгорелых лучин нашлась записка Грыма о двух хлыстах.",
	"Волчонок позвал взрослых. Первой за ним ушла волчица с белым ухом. Пока Таали перевязывала раненого, Клоп развернул у огня письмо Грыма."
]
var side:=-1
var stage:=0
var released:=false
var point:=Vector2.ZERO
var started:=false
var quiet:=false

func reset():
	side=-1
	stage=0
	released=false
	point=Vector2.ZERO
	started=false
	quiet=false

func write(cfg):
	cfg.set_value("saga","pack34",[side,stage,released,point,started,quiet])

func read_save(s,cfg):
	if s.current()!=24 or not s.field.step or s.receipt or not s.field.bits&1:return
	var a=cfg.get_value("saga","pack34",[])
	if not a is Array or a.size()!=6 or not a[0] is int or a[0] not in [0,1]:return
	side=a[0]
	if not a[1] is int or a[1] not in range(4):return
	if side==1:
		if not s.field.bits&2:return
		released=is_same(a[2],true)
		if not released:
			stage=mini(2,a[1])
			return
	if not s.field.bits&4:return
	stage=a[1]
	if stage!=3 or not a[3] is Vector2 or not a[3].is_finite():return
	if a[3].distance_to(s.g.wild.center(8)+STOPS[2])>7.:return
	point=a[3]
	started=is_same(a[4],true)
	quiet=started and is_same(a[5],true)

func begin(s):
	if s.g.wild.active:s.g.wild.refresh()
	s.g.note(hint(s),3.)

func goal()->int:
	if side<0 or quiet:return 0
	return 1 if side==1 and not released else 2

func hint(_s)->String:
	if quiet:return "К костру · забери письмо"
	if started:return "Защити Таали от стаи"
	if side==1 and released:return "Уведи стаю по ветру"
	if side==0:return "Разведи дым на тропе"
	return LABELS[goal()]+" · Дикий лес"

func echo(s)->String:
	if s.traces.get(24)==0:return "Волчица подхватила детёныша у решётки. В зубцах осталась тесьма. Таали велела отдать её раненому каменщику."
	if s.traces.get(24)==1:return "Зарубки у лаза повторяются на рисунке Грыма. Один ход идёт поверху, второй уводит под хлысты."
	if s.field.choice[24]==0:return "В записке два следа копоти. Грым отметил, где хлысты бьют вместе."
	return "На обороте Грым начертил низкий проход. Его выдала волчья шерсть."

func install(field,w,k:Vector2i):
	var c:Vector2=w.center(8)
	for j in STOPS.size():
		var best:=-1.
		var pos:=Vector2.INF
		for n in 240:
			var q:Vector2=c+STOPS[j]+Vector2.from_angle(2.39996*n)*sqrt(float(n))*.44
			if w.cell(q)!=k or not w.data.land(q) or not w.valid(q,1.1):continue
			if j==2 and (q.distance_to(c)<26. or q.distance_to(c)>30.):continue
			if j<2 and q.distance_to(c)>20.:continue
			var spare:=INF
			for item in w.objs.values():spare=minf(spare,q.distance_to(item.pos))
			if spare<3.:continue
			var room:=minf(5.,spare)
			for ob in w.blockers(q,5.):
				room=minf(room,q.distance_to(Vector2(ob.x,ob.y))-ob.z)
			if room>best:
				best=room
				pos=q
				if best>3.1:break
		if not pos.is_finite():continue
		w.spawn_site(k,{"key":field.id(24,j),"kind":"kirill34","pos":pos,"title":LABELS[j],"chapter":24,"mark":j})

func pending(w)->bool:
	return started and not quiet and w.packs._ambushes.has(w.packs._quest_key(point))

func killed(s):
	if not started or quiet or pending(s.g.wild):return
	var key:String=s.g.wild.packs._quest_key(point)
	for f in s.g.foes:
		if f.dead and f.clock==0. and f.has("pack") and f.pack.group==key and f.pack.role=="frost":
			quiet=true
			if s.active:s.g.note(hint(s),4.)
			return

func heat(s)->int:
	# The extra meal left a bed of embers. A white napkin lets Klop
	# approach the cub from one side without startling it.
	return 2 if s.field.choice.get(23)==0 else 1

func direction(s)->int:
	return (stage+1+int(s.field.choice.get(23)==1))%3

func _leave(s):
	s.g.panel("")
	s.g.note(hint(s),4.)

func _finish(s):
	var path:=side
	s.field.choice[24]=path
	s.field.reset()
	s._resolve()
	s.g.wild.refresh()

func act(s,key:String):
	var f=s.field
	var w=s.g.wild
	if key=="map":
		f.briar.preview(s)
		return
	if key=="battle" and side<0:
		f.reset()
		if w.active:w.refresh()
		s.g.save_game()
		return
	var j:=goal()
	if not f.bits&(1<<j) or f.nearby(s)!=j:return
	f.note=""
	if j==0:
		if quiet:
			if key=="letter":
				if w.danger():f.note="Сперва отбейся от погони."
				else:_finish(s)
			return
		if key not in ["fire","cub"]:return
		side=int(key=="cub")
		s.g.emit_event("talk",8,"Клоп")
		_leave(s)
	elif j==1:
		if key not in ["lift","prop","cut"]:return
		if key!=["lift","prop","cut"][stage]:
			stage=0
			f.note="Петля затянулась. Сперва приподними жердь."
		else:
			stage+=1
			if stage==3:
				stage=0
				released=true
				_leave(s)
	elif side==0:
		if started and pending(w):return
		if key=="leaf" and stage<3:stage+=1
		elif key=="air" and stage>0:stage-=1
		elif key=="light":
			if stage!=heat(s):
				f.note="Мало дыма. Добавь влажной листвы." if stage<heat(s) else "Огонь гаснет. Убери листву."
			else:
				var pos:Vector2=w.objs[f.id(24,2)].pos
				if w.packs._ambushes.has(w.packs._quest_key(pos)):
					f.note="Другая погоня ещё на тропе."
					return
				stage=3
				started=true
				point=pos
				w.ambush(pos,["frost"] if s.needed()==1 else ["frost","frost"])
				_leave(s)
		else:return
	else:
		if key not in ["lane0","lane1","lane2"]:return
		if int(key.right(1))!=direction(s):
			f.note="Запах крови тянет к тропе. Пережди порыв."
			stage=0
		else:
			stage+=1
			if stage==3:
				point=w.objs[f.id(24,2)].pos
				started=true
				quiet=true
				_leave(s)
	w.refresh()
	s.g.save_game()

func draw(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var j:=goal()
	var f=s.field
	var w=s.g.wild
	var line:=""
	var height:=157
	if not f.bits&(1<<j) or f.nearby(s)!=j:
		if j==0:line="У костра на юго-западной опушке Клоп держит повязку. Таали нужна помощь. Подойди к огню и заговори с ними."
		if j==1:line="У корней западнее костра в петлю попал волчонок. Ищи согнутую жердь. Пока детёныш у тропы, взрослые не уйдут."
		if j==2:line="Отведи волчонка на юго-запад к тропе. Ищи два камня с белой тканью." if side else "От костра к волчьей тропе на юго-запад. Выложи там дымовую завесу и удержи стаю."
		if quiet:line="Ступай к огню. Таали уже стоит на ногах. Клоп нашёл в мешке раненого письмо от Грыма."
	elif quiet:
		line="Клоп  ·  Я считал, он за нами гнался. А он бежал к нам. Вот, в подкладке. Письмо Грыма. Открой, пока руки у меня заняты."
		Menu.button(h,m,"letter","Развернуть записку",0,430)
	elif j==0:
		line="Таали  ·  Стрелу я достала. Теперь держи их подальше от крови. Клоп, нас ведь догоняли двое?\nКлоп  ·  Трое. Послушай. Там совсем маленький."
		Menu.button(h,m,"fire","Держать круг",-146,272)
		Menu.button(h,m,"cub","Искать малыша",146,272)
	elif j==1:
		line="Подними жердь, подставь рогатину и перережь ремень. Тогда петля не заденет лапу."
		height=91
		for n in 3:
			var at:=m+Vector2((n-1)*142,193)
			h.draw_circle(at,18.,Color("6fd7c3") if n<stage else Color("465760"))
			h.words(str(n+1),at,18,h.IVORY)
			Menu.button(h,m,["cut","lift","prop"][n],["Ремень","Жердь","Рогатина"][n],(n-1)*195,186,277)
	elif side==0:
		if pending(w):line="Клоп  ·  Отгони волков от дыма. Гумунгус прикроет Таали, пока ты держишь круг."
		else:
			line="От ужина остались угли. Нужны две охапки мокрых листьев." if heat(s)==2 else "В жаровне одна искра. Больше охапки листьев её задушит."
			height=88
			for n in 3:
				h.draw_rect(Rect2(m+Vector2((n-1)*119-50,186),Vector2(100,17)),Color("6fd7c3") if n<stage else Color("465760"))
			Menu.button(h,m,"air","Убрать",-196,185,277,false)
			Menu.button(h,m,"light","Поджечь",0,183,277)
			Menu.button(h,m,"leaf","Добавить",196,185,277,false)
	else:
		line="Проведи детёныша по ветру. Каждый порыв указывает новую тропу. Пройдено %d/3."%stage
		height=88
		for n in 3:
			var q:=m+Vector2((n-1)*194,193)
			var dir:=Vector2.UP.rotated(.87*(direction(s)-1))
			if n==1:
				h.draw_line(q-dir*29.,q+dir*29.,h.GOLD,6.)
				for sign in [-1.,1.]:h.draw_line(q+dir*29.,q+dir*29.-dir.rotated(.68*sign)*20.,h.GOLD,5.)
			Menu.button(h,m,"lane"+str(n),["Левее","Прямо","Правее"][n],(n-1)*194,182,277)
	s.reader._fit(h,hint(s),m.x,p.y+37,610,h.HIGHLIGHT,h.TITLE,28)
	s.reader._paragraph(h,line,p+Vector2(34,64),590,height)
	if f.note!="":s.reader._fit(h,f.note,m.x,p.y+355,610,h.GOLD,h.BODY,18)
	Menu.button(h,m,"resume","К герою",-201,176,416,false)
	if w.active and not w.danger():Menu.button(h,m,"map","К цели",-14,166,416)
	if side<0:Menu.button(h,m,"battle","Обычный путь",186,218,416,false)

func wolf(root:Node3D,name:String,at:Vector3,yaw:float,k:float):
	var animal:=Beast.new()
	animal.name=name
	root.add_child(animal)
	animal.position=at
	animal.rotation.y=yaw
	animal.setup("frost",false,StandardMaterial3D.new())
	animal.scale*=k
	animal.update(.01,"idle",0.)

func visible(s,item:Dictionary,done:int)->bool:
	var j:int=item.mark
	var result:=done if done>=0 else side
	if j==1 and result!=1:return false
	if j==2 and result<0:return false
	var w=s.g.wild
	var root:Node3D=item.node
	var version:=hash([result,stage,started,released,quiet,done])
	if item.get("revision",-1)==version:
		if w.pos().distance_squared_to(item.pos)<144.:
			var now:float=w.travel_time
			var dt:=clampf(now-item.get("pulse",now),0.,.2)
			item.pulse=now
			for part in root.get_children():
				if part is Figure:part.animate(dt)
				if part is Beast:part.update(dt,"idle",0.)
		return true
	item.revision=version
	for old in root.get_children():old.free()
	var prop:=MeshInstance3D.new()
	prop.name="Hearth"
	prop.material_override=w.places._material
	var after:=done>=0 or quiet
	prop.mesh=Art.new().site(j,result,stage,after,released or done==1,started)
	root.add_child(prop)
	item.title=TITLES[done] if done>=0 else LABELS[j]
	if j==0 and done<0:
		for who in ["Таали","Клоп"]:
			var actor:=Figure.new()
			root.add_child(actor)
			actor.make(who)
			actor.position=Vector3(-1.03,0,-.33) if who=="Таали" else Vector3(.95,0,-.617)
			actor.rotation.y=1. if who=="Таали" else -1.
	elif j==1 and not released and done<0:
		wolf(root,"Cub",Vector3(.105,.015,.156),-1.16,.55)
	elif j==2 and result==1 and not after and released:
		wolf(root,"Cub",Vector3(.24,.015,-.1),-2.,.55)
		wolf(root,"Mother",Vector3(-1.64,0.,.57),-1.14,.93)
		wolf(root,"Sire",Vector3(-.74,0.,1.92),-.42,1.)
	return true

class Art extends "res://wild/places/atelier.gd":
	func fire(hot:bool):
		for n in 10:
			var p:=polar(0,.003,0,.545,n*TAU/10)
			ring(p.x,p.z,0.,.172,.159,.127,vary(STONE_GREY),STONE,7)
			ring(p.x,p.z,.159,.127,.199,0.,vary(STONE_GREY),STONE,7)
		for n in 6:
			var a:=n*TAU/6.
			rod(polar(0,.056,0,.399,a),polar(0,.44,0,.121,a+.541),.07,BEAM,WOOD,6)
			if hot:
				var p:=polar(0,.13,0,.208,a)
				rod(p,Vector3(p.x+.123,.656+.15*sin(4.*a),p.z),.127,FIRE,LIGHT,7,.016)
				jewel(p.x,.412,p.z,.088,IVORY,LIGHT)

	func site(j:int,path:int,stage:int,after:bool,open:bool,lit:bool)->Mesh:
		rng.seed=340240+j
		if j==0:
			fire(not after)
			for sign:float in S:
				rod(Vector3(sign*.79,0,0),Vector3(sign*.727,1.274,0),.048,BEAM,WOOD,7)
			rod(Vector3(-.94,1.16,0),Vector3(.94,1.16,0),.034,IRON,METAL,6)
			if after:
				flag(0,1.15,0,.72,.594,IVORY if path==1 else ROSE)
				if path==1:trim(.0,.83,.074,.271,.266,WATER_BLUE)
				else:lantern(.746,.334,0,.49)
			else:
				rod(Vector3(0,1.163,.014),Vector3(0,.836,.014),.023,IRON,METAL)
				ring(0,0,.656,.148,.771,.293,IRON,METAL,13)
				band(.0,.0,.771,.293,.133,BRONZE,METAL,13)
				band(.0,.0,.902,.303,.039,BRASS,METAL,13)
			box(.104,.058,-.985,1.48,.092,.53,Color("2d6569"),CLOTH)
			for n in 4:box(-.441+n*.124,.125,-.994,.116,.053,.405,IVORY,CLOTH)
		elif j==1:
			var tip:=Vector3(.11,2.129,-.071) if open or stage>=1 else Vector3(.153,1.082,-.18)
			rod(Vector3(-.837,.012,0),Vector3(-.636,.851,0),.105,BEAM,WOOD,7)
			rod(Vector3(-.636,.851,0),tip,.073,OAK,WOOD,7,.035)
			if open or stage==2:
				rod(Vector3(.853,0,-.237),tip,.051,BRONZE,WOOD,7,.031)
			if not open:
				rod(tip,Vector3(.066,.607,0),.024,IVORY,CLOTH,5)
			for i in (6 if open else 12):
				var a:=TAU*i/12.
				var b:=TAU*(i+1)/12.
				rod(polar(.081,.062,.09,.465,a),polar(.081,.062,.09,.465,b),.031,BRONZE,METAL,5)
		else:
			if path==0:fire(lit and not after)
			for sign:float in S:
				var x:=.936*sign
				ring(x,-.882,0.,.349,.763,.145,STONE_GREY,STONE,7)
				ring(x,-.882,.763,.145,.91,0.,STONE_GREY,STONE,7)
				box(x,.636,-.88,.481,.084,.452,SNOW,CLOTH)
			if path==1:
				for i in (5 if after else stage):
					var z:=i*.36-.74
					var u:=.518*((i%2)*2-1)
					band(u,z,.057,.104,.034,BRONZE,STONE,7)
					for n in 3:band(u+(n-1)*.09,z+.142,.061,.039,.037,OAK,STONE,7)
			else:
				for n in (3 if after else stage):box(1.01,.035+.056*n,.09,.53,.046,.454,vary(PINE),CLOTH)
		return finish()
