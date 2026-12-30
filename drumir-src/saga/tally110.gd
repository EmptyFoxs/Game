extends RefCounted

const COURIER:=110
const TALLY:=111
const REGION:=14
const MAIN:=444
const TRACE:=441
const MARKET:=445
const MARKET_TITLE:="Цена ста тысяч"
const SITES:=["tally110_roll","tally110_axle","tally110_courier"]
const LABELS:=["Поверочный список Клопа","Ведомость у пустой телеги","Курьер без шнура"]
const CLUES:=[
	"В списке шесть отрядов. Под каждым одна и та же поздняя пометка об отправке.",
	"Под обломком оси висит ярлык на десять тысяч. Седьмой строки нет, и возничий не собирался в путь."
]
const AFTER:=[
	"Курьер оставил чужой пароль на сверке у ворот. Стас выслушал его отдельно от дозора.",
	"У ворот снята старая бирка. Курьеры штаба теперь называют новый пароль."
]
const KITCHEN:=[
	"У котла зарубка на пятьдесят порций. Ряды всего два, оба пусты.",
	"По дороге стоит двадцать полевых кухонь. Если варить в две смены, обоз прокормит две тысячи людей."
]
const MARKET_AFTER:=[
	"На рынке оставлен заказ поварам Первохрама. Запасной котёл не увезли в обоз.",
	"На рынке вывесили длину колонны. Караул знает, когда открыть боковой проход."
]

static func active(s)->bool:
	return s.current()==(COURIER if s.tracing else TALLY) and s.active and not s.oath and not s.scout and not s.receipt and not s.ready() and s.goal()[0]=="meet"

static func known(s)->int:return s.witness.progress.get(MAIN,0)&3

static func result(s)->int:return s.witness.history.get(TRACE,[REGION,"city",-1])[2]

static func install(l):
	if l.kind!="city" or l.region!=REGION:return
	var s=l.g.saga
	var working:=active(s)
	var end:=result(s)
	var positions:Array[Vector2]=[]
	for i in SITES.size():
		var key:String=SITES[i]
		var has_main:bool=working and not s.tracing
		var traced:bool=s.witness.progress.has(TRACE)
		var state:=-1
		if i<2 and has_main:state=int(bool(known(s)&(1<<i)))
		if i==2:
			if working and s.tracing:state=int(traced)
			elif end>=0:state=2+end
		var at:=Vector2.INF
		if l.sites.has(key):
			var previous:Dictionary=l.sites[key]
			at=previous.pos
			if state==previous.state:
				positions.append(at)
				continue
			previous.node.free()
			l.sites.erase(key)
		if state<0:continue
		if not at.is_finite():
			var center:Vector2=l.sites.companion.pos if l.sites.has("companion") else l.data.start
			if i==1 and l.sites.has("market"):center=l.sites.market.pos
			at=s.witness.Palms80.place(l,center,2*i+1,positions,SITES)
		positions.append(at)
		var node:=MeshInstance3D.new()
		node.name=key
		node.mesh=Art.new().prop(i,state)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.position=Vector3(at.x,0.,at.y)
		l.root.add_child(node)
		var title:String=LABELS[i] if state<2 else ["Сверка у ворот","Новый пароль штаба"][end]
		l.sites[key]={"key":key,"title":title,"pos":at,"node":node,"state":state}

static func visit(l,key:String)->bool:
	var i:=SITES.find(key)
	if i<0:return false
	var s=l.g.saga
	var state:int=l.sites[key].state
	if state>=2:l.g.note(AFTER[state-2],6.)
	elif active(s):
		if i==2:
			s.witness.progress[TRACE]=1
			s.accounts.evidence[COURIER]=1
			var line:="Шнур я отдал на перевязь. Пароль услышал ночью, у носилок."
			if s.witness.Mirror109.castle_result(s)==1:
				line="Пароль назвал человек с печатью Асмодея. Я не видел, кто шёл за мной."
			l.g.note(line,6.)
			l.g.trail.speech.say(l.g.trail,line,"Курьер")
		else:
			s.witness.progress[MAIN]=known(s)|(1<<i)
			l.g.note(CLUES[i],6.)
		install(l)
		l.g.save_game()
	return true

static func directions(l)->String:
	var s=l.g.saga
	if s.tracing:return SITES[2] if not s.witness.progress.has(TRACE) else "companion"
	for i in 2:
		if not (known(s)&(1<<i)):return SITES[i]
	return l.g.saga.accounts.route(l)

static func market_act(w,s,cmd:String):
	var state:int=w.progress.get(MARKET,0)&3
	w.notice=""
	match cmd:
		"measure":state|=1
		"count":state|=2
		"order","column":
			if state!=3:w.notice="Нужны объём котла и число кухонь."
			else:
				var chosen:=int(cmd=="column")
				w.Night.close(w,s,chosen)
				s.g.trail.speech.say(s.g.trail,MARKET_AFTER[chosen],"Повар")
				return
		_:return
	w.progress[MARKET]=state
	s.g.save_game()
	s.g.hud.queue_redraw()

static func market_draw(w,h,s,o:Vector2):
	var m:=o+Vector2(329,0)
	var r=s.reader
	var state:int=w.progress.get(MARKET,0)&3
	r._fit(h,MARKET_TITLE,m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Клоп сверяет список с обозом. Узнай, на сколько людей приходится одна полевая кухня и сколько таких кухонь прошло.",o+Vector2(43,76),572,94)
	for i in 2:
		r._paragraph(h,KITCHEN[i] if state&(1<<i) else ["Котёл ещё не осмотрен.","Ведомость ещё не прочитана."][i],o+Vector2(43,171+65*i),572,60)
	w.button(h,m,"measure","Прочитать мерку котла",-145,310,273,bool(state&1))
	w.button(h,m,"count","Посчитать кухни",145,310,273,bool(state&2))
	w.button(h,m,"order","Оставить заказ поварам",-144,382,271)
	w.button(h,m,"column","Отметить длину обоза",145,382,273)
	r._fit(h,w.notice,m.x,m.y+442,575,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func market(result:int)->Mesh:
		rng.seed=1113
		ashlar(Vector3(0.,.38,.05),Vector3(.54,.44,.47),.04,STONE_GREY,STONE)
		ring(-.11,0.,.59,.38,.33,.303,IRON,METAL,20)
		band(-.11,0.,.48,.263,.11,BRONZE,METAL,20)
		for i in 5:box(-.22+i*.054,.64,.342,.022,.10,.03,BRASS,METAL)
		box(.50,.73,.088,.29,.089,.49,OAK,WOOD)
		if result>=0:
			box(.50,.787,.09,.23,.035,.32,IVORY,CLOTH)
			if result==1:
				for i in 3:box(.50,.808,.02+i*.07,.155,.013,.022,SOOT,CLOTH)
		return finish()

	func prop(i:int,state:int)->Mesh:
		rng.seed=1100+i
		match i:
			0:
				ashlar(Vector3(0.,.16,0.),Vector3(.43,.17,.30),.04,STONE_GREY,STONE)
				box(0.,.57,0.,.14,.89,.21,BEAM,WOOD)
				box(0.,1.02,0.,.74,.40,.12,OAK,WOOD)
				for j in 6:
					box(-.22+float(j%3)*.22,.97+.158*floori(j/3.),.077,.145,.066,.020,IVORY,CLOTH)
			1:
				box(0.,.11,.02,.97,.22,.43,OAK,WOOD)
				rod(Vector3(-.68,.31,.03),Vector3(.63,.33,.08),.07,IRON,METAL,11)
				box(.16,.217,.18,.24,.038,.19,IVORY,CLOTH)
			2:
				ashlar(Vector3(0.,.10,0.),Vector3(.56,.12,.34),.04,STONE_GREY,STONE)
				box(-.20,.43,0.,.13,.70,.13,BEAM,WOOD)
				box(.20,.43,0.,.13,.70,.13,BEAM,WOOD)
				box(0.,.79,0.,.69,.16,.24,OAK,WOOD)
				if state>0:box(0.,.823,.119,.37,.083,.033,Color("86ab9d") if state==3 else IVORY,CLOTH)
		return finish()
