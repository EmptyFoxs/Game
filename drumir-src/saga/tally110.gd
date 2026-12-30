extends RefCounted

const COURIER:=110
const TALLY:=111
const REGION:=14
const MAIN:=444
const TRACE:=441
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

class Art extends "res://craft24/geometry.gd":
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
