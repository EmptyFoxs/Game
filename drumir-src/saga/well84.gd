extends RefCounted

const ID:=84
const REGION:=7
const KEY:=336
const FLASK:=337
const PUMP:="well84_pump"
const RACK:="well84_rack"
const SHADE:="well84_shade"
const AFTER:=["Два бурдюка под навесом","Запас воды у караульной отметки"]
const REPORT:=[
	"Алексей оставил воду под полосатой тканью. В каньоне бурдюки подадут к людям из укрытия.",
	"Алексей оставил запас в мерной стойке. Дозор передаст воду у своего щита в каньоне."
]
const FLASK_TITLE:="Фляга и карта проводника"
const FLASK_AFTER:=["Фляга у запасной воды","Карта колодцев на прилавке"]
const FLASK_REPORT:=[
	"Проводник оставил флягу возле запасной воды. По меткам на горлышке видно, сколько можно раздать.",
	"Проводник отдал карту. У каждого колодца обозначено, сколько воды он даёт в сухой месяц."
]

static func live(s)->bool:
	return s.active and s.current()==ID and not s.receipt and not s.oath and not s.tracing and not s.ready()

static func phase(s)->int:
	var n:int=s.witness.progress.get(KEY,0)
	return n if n in [1,2,3,7] else 0

static func recommended(s)->int:
	return s.witness.history.get(s.witness.Cradle83.FORGE,[13,"forge",0])[2]

static func next(s)->String:
	if phase(s)==7:return RACK if recommended(s) else SHADE
	return RACK if not phase(s)&1 else PUMP

static func hint(s)->String:
	var state:=phase(s)
	if state==7:
		return ("Дурин советует стойку. " if recommended(s) else "Дурин советует навес. ")+"Отнеси воду под навес для людей или на стойку дозора. Выбор за тобой."
	if state==0:return "За стенами Фронтира найди стойку бурдюков и колодец. Если рукоять заедает, проверь деревянный штифт."
	if not state&1:return "Отнеси пустые бурдюки к колодцу. Они висят на стойке южнее ворот."
	if not state&2:return "У колодца выправь штифт. Без него рукоять не держит давление."
	return "Рукоять держится. Подойди к колодцу с бурдюками."

static func anchors(w,k:Vector2i,c:Vector2,special:Array,things:Array):
	if k!=w.data.CELLS[REGION]:return
	var d:=[Vector2(-8.6,15.2),Vector2(10.4,11.6),Vector2(1.6,23.4)]
	for i in d.size():
		var local:Vector2=d[i]
		var key:String=[PUMP,RACK,SHADE][i]
		special.append(local)
		things.append({"key":key,"kind":"well84","title":["Последний колодец","Стойка бурдюков","Навес водоносов"][i],"pos":c+local,"job":i})

static func create(w,item:Dictionary,holder:Node3D):
	var m:=MeshInstance3D.new()
	m.name="Station84"
	m.mesh=Art.new().field(item.job,-1)
	m.material_override=w.scenery._style(false)
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(m)

static func appearance(s,item:Dictionary):
	var result:int=s.witness.history.get(KEY,[REGION,"city",-1])[2]
	var phase_id:=result if result==item.job else -1
	if result==0:phase_id=0 if item.job==2 else -1
	if result<0 and phase(s)==7:phase_id=-3
	if item.get("packed84",-2)==phase_id:return
	item.packed84=phase_id
	item.node.get_node("Station84").mesh=Art.new().field(item.job,phase_id)
	item.title=AFTER[phase_id] if phase_id>=0 else ["Последний колодец","Стойка бурдюков","Навес водоносов"][item.job]
	if phase_id==-3:item.title=["Колодец","Вода для дозора","Вода для людей"][item.job]

static func visible(s,item:Dictionary)->bool:
	if s.active and s.current()==ID and not s.receipt and not s.witness.history.has(KEY):return true
	var known:Array=s.witness.history.get(KEY,[])
	return not known.is_empty() and item.job==(1 if known[2] else 2)

static func use(w,item:Dictionary):
	var g=w.g
	var s=g.saga
	if not live(s):
		var result:int=s.witness.history.get(KEY,[REGION,"city",-1])[2]
		if result>=0:g.note(REPORT[result],5.)
		return
	var state:=phase(s)
	if state==7 and item.key in [SHADE,RACK]:
		var by_guard:=int(item.key==RACK)
		s.witness.history[KEY]=[REGION,"city",by_guard]
		s.witness.progress.erase(KEY)
		for j in s.needed():s.signal_event("gather",REGION,"")
		g.trail.speech.say(g.trail,REPORT[by_guard],"Алексей")
		s.open()
	elif state==7 or item.key==SHADE:
		g.note(hint(s),6.)
		return
	elif item.key==RACK:
		s.witness.progress[KEY]=state|1
		g.note("Алексей оставил два пустых бурдюка.",4.)
	elif not state&2:
		s.witness.progress[KEY]=state|2
		g.note("Штифт сел в паз. Теперь рукоять повернётся на полный оборот.",4.)
	elif state&1:
		s.witness.progress[KEY]=7
		g.note(hint(s),7.)
		g.trail.speech.say(g.trail,hint(s),"Алексей")
	else:
		g.note("Воды хватит на два бурдюка. Принеси их со стойки.",4.)
	g.save_game()

static func market(w,s,cmd:String):
	var state:int=w.progress.get(FLASK,0)&7
	w.notice=""
	if cmd=="neck":
		state|=1
	elif cmd=="map":
		state|=2
	elif cmd=="ink" and state==3:
		w.Night.close(w,s,0)
		return
	else:
		w.notice="Нужны обе метки. Сверь горлышко с первым значком на карте."
	w.progress[FLASK]=state
	s.g.save_game()
	s.g.hud.queue_redraw()

static func panel(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var state:int=w.progress.get(FLASK,0)
	var r=s.reader
	r._fit(h,FLASK_TITLE,m.x,m.y+43,582,h.GOLD,h.TITLE,29)
	r._paragraph(h,"Проводник меняет флягу на карту. Сначала узнай, сколько воды размечено на горлышке и где первый колодец.",p+Vector2(42,82),570,88)
	r._paragraph(h,("Три риски — по одной на связку бурдюков. " if state&1 else "")+("На карте первый колодец с таким же знаком." if state&2 else ""),p+Vector2(42,190),570,75)
	w.button(h,m,"neck","Осмотреть горлышко",-143,281,274,bool(state&1))
	w.button(h,m,"map","Развернуть карту",143,281,274,bool(state&2))
	w.button(h,m,"ink","Подвести итог",0,375,371,state==3)
	r._fit(h,w.notice,m.x,m.y+431,583,h.GOLD,h.BODY,20)

class Art extends "res://craft24/geometry.gd":
	func field(mode:int,packed:int)->Mesh:
		rng.seed=840+mode
		if mode==2:
			for x:float in [-.82,.82]:
				for z:float in [-.49,.49]:box(x,.86,z,.088,1.72,.088,BEAM,WOOD)
			for i in 7:
				box((i-3)*.274,1.72-.012*abs(i-3),0.,.28,.075,1.34,IVORY if i%2 else Color("548a7b"),CLOTH)
			box(0.,.21,0.,1.54,.14,.72,OAK,WOOD)
			if packed==0:
				for x:float in [-.35,.35]:
					stone(Vector3(x,.51,0),Vector3(.24,.29,.23),Color("a27954"),CLOTH,12,.024)
					rod(Vector3(x,.73,0),Vector3(x,.86,0),.065,IVORY,CLOTH,8)
			return finish()
		if mode==0:
			band(0.,0.,.14,.57,.37,STONE_GREY,STONE,20)
			ring(0.,0.,.49,.59,.58,.46,STONE_GREY,STONE,20)
			band(0.,0.,.323,.463,.035,Color("274c52"),GLASS,18)
			for x:float in [-.55,.55]:box(x,.87,.06,.14,1.74,.149,BEAM,WOOD)
			rod(Vector3(-.64,1.14,.06),Vector3(.75,1.14,.06),.06,OAK,WOOD,10)
			rod(Vector3(.74,1.14,.06),Vector3(.77,1.42,.06),.035,IRON,METAL,8)
			rod(Vector3(.77,1.42,.06),Vector3(.77,1.42,.32),.04,OAK,WOOD,8)
			rod(Vector3(0,1.18,.06),Vector3(0,.63,.06),.015,IVORY,CLOTH,6)
			band(0.,.06,.62,.104,.137,OAK,WOOD,10)
			if packed>=0:
				flag(-.42,1.52,.18,.71,.44,Color("629485"))
				for z:float in [-.31,.08]:stone(Vector3(.77,.19,z),Vector3(.141,.224,.15),Color("aaa787"),CLOTH,10,.032)
		else:
			for x:float in [-.67,.67]:box(x,.64,.07,.12,1.31,.14,OAK,WOOD)
			box(0.,1.17,.055,1.52,.114,.17,BEAM,WOOD)
			for x:float in [-.36,.29]:
				stone(Vector3(x,.82,.125),Vector3(.147,.26,.122),Color("947450"),CLOTH,10,.047)
				rod(Vector3(x,.95,.127),Vector3(x,1.16,.127),.023,IVORY,CLOTH,7)
			flag(.65,1.54,.09,.43,.46,Color("856b42") if packed<0 else Color("365d81"))
			if packed>=0:jewel(.29,1.43,.12,.08,BRASS,METAL)
		return finish()
	func stand(result:int)->Mesh:
		rng.seed=841
		for x:float in [-.51,.51]:box(x,.46,0.,.14,.92,.473,BEAM,WOOD)
		box(0.,.91,0.,1.24,.11,.73,OAK,WOOD)
		if result!=0:
			box(.158,1.002,0.,.61,.05,.44,IVORY,CLOTH)
			for i in 4:jewel(.158+.216*sin(i*2.),1.05,.116*cos(i*1.6),.034,WATER_BLUE,CLOTH)
		if result!=1:
			stone(Vector3(-.31,1.147,.027),Vector3(.116,.24,.109),Color("8d6245"),CLOTH,10,.025)
			rod(Vector3(-.3,1.3,.025),Vector3(-.3,1.42,.02),.046,BRASS,METAL,9)
		return finish()
