extends RefCounted

const ID:=242
const REGION:=34
const KEY:=968
const TRACE:=969
const SITES:=["bead242_elk","bead242_pans","bead242_drawer","bead242_press"]
const PLACES:=[Vector2(-2.04,.45),Vector2(2.09,2.67),Vector2(-2.33,3.42),Vector2(2.34,3.32)]
const AFTER:=[
	"Жемчуг лёг поверх янтаря. Из-под воротника Элкила слышно мурлыканье. На лестнице кто-то притаился.",
	"Наёмники Шада обыскивают кухню. Элкил поправляет воротник. Котёнок спит в бусине у него на затылке."
]
const SIGNS:=[
	"Мастер повесил у станка выкройку из войлока. Котёнок больше не стучит о стенки бусины.",
	"С формы сняли копию. На цепочке Шада позвякивает латунь. Настоящий амулет остался у Элкила."
]
static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=6) or (k==TRACE and n<=6))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func hint(s)->String:
	if s.tracing:return [
		"В кузнице открой ящик мастера.",
		"Слева возьми войлок для оправы, справа — латунь для подделки.",
		"У пресса справа сжимай войлок, слева отпускай. В центре вырежи круг при толщине 3–5 мм.",
		"Вложи круг в бусину у ящика. Постой рядом и прислушайся.",
		"У пресса наклони ковш слева. Веди струю к правому краю формы.",
		"Остуди отливку. Отойди от жара на пару шагов, затем сними копию.",
		"Подойди к ящику снизу. Подвесь отливку между звеньями в центре."
	][stage(s,TRACE)]
	return [
		"В таверне найди Элкила у левого стола.",
		"Слева возьми янтарь или справа прихвати ложку, чтобы отвлечь наёмников.",
		"Нанижи котёнка на нить. Проведи от янтаря слева к жемчужине справа через середину.",
		"Обведи нить вокруг шеи. Иди от жемчуга вниз, потом налево. Застегни замок.",
		"У кухонной стойки ударь ложкой по первой сковороде слева.",
		"Пока качается первая сковорода, ударь справа. Если замерла, раскачай слева.",
		"Вернись к Элкилу. Застегни бусину за его спиной, когда дозорный отвернётся."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not l.active or l.region!=REGION or not live(s):return ""
	var room:="forge" if s.tracing else "inn"
	if l.kind=="city":return room
	if l.kind!=room:return "exit"
	var n:=stage(s,job(s))
	if s.tracing:return SITES[3 if n in [2,4,5] else 2]
	return SITES[1 if n in [4,5] else 0]

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["forge","inn"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var k:=KEY if l.kind=="inn" else TRACE
	var n:=stage(s,k)
	var side:=result(s,k)
	for i in ([0,1] if k==KEY else [2,3]):
		var key:String=SITES[i]
		var keep:bool=side>=0 and (i in [0,3] or (i==1 and side==1))
		if not keep and (side>=0 or not live(s) or k!=job(s)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=PLACES[i]
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			var tool:=MeshInstance3D.new()
			tool.material_override=node.material_override
			tool.cast_shadow=node.cast_shadow
			node.add_child(tool)
			l.sites[key]={"node":node,"tool":tool,"key":key,"pos":p,"state":-1}
			if i==0:
				l.sites[key].elk=l.g.castbook.spawn(node,"Элкил",Vector2(-.06,-.72))

		var a:Dictionary=l.sites[key]
		var stamp:=n+10*(side+1)
		if a.state==stamp:continue
		a.state=stamp
		a.node.mesh=Art.new().model(i,n,side)
		a.title=["Элкил","Сковороды","Ящик","Пресс"][i]
		if keep:a.title=["Ожерелье","Переполох","","Выкройка" if side==0 else "Отливка"][i]
		a.count=0
		a.age=0.
		a.ready=false
		if i==0 and n==6 and not a.has("guard"):
			var guard:Node3D=l.streets._actor("guard",a.pos+Vector2(1.13,-.63),-.9)
			guard.reparent(a.node)
			a.guard=guard
		if a.has("guard") and n!=6:
			a.guard.queue_free()
			a.erase("guard")
		a.tool.visible=not keep and ((i==0 and n in [2,3,6]) or (i==1 and n in [4,5]) or (i==2 and n in [3,6]) or (i==3 and n in [2,4,5]))
		if i==0 and keep:
			# The clasp follows Elkil's shoulders as he turns to face the player.
			a.tool.reparent(a.elk.body,false)
			a.tool.position=Vector3.ZERO
			a.tool.mesh=Art.new().necklace(side)
			a.tool.visible=true
		elif a.tool.visible:
			a.tool.mesh=Art.new().tool(i,n)
			a.tool.position=Vector3(0.,1.15,-.38)
			a.tool.rotation=Vector3.ZERO

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,job(s))
	var i:=SITES.find(route(l))
	if i<0 or not l.sites.has(SITES[i]):return
	var a:Dictionary=l.sites[SITES[i]]
	var d:Vector2=l._pos()-a.pos
	var x:=clampf(d.x,-.6,.6)
	var edge:=int(signf(x)) if absf(x)>.31 else 0
	if n==1:
		a.title=(["Янтарь","К краю","Ложка"] if i==0 else ["Войлок","К краю","Латунь"])[edge+1]
	elif i==0 and n in [2,3]:
		var bend:=n==3
		var path:=[Vector2(.58,.05),Vector2(0.,.58),Vector2(-.58,.05)] if bend else [Vector2(-.58,0.),Vector2.ZERO,Vector2(.58,0.)]
		if d.length()>1.2:a.count=0
		if a.count<3 and d.distance_to(path[a.count])<.27:a.count+=1
		a.ready=a.count==3 and d.distance_to(path[2])<.37
		a.title=(["К жемчугу","Вниз","К замку","Застегнуть"] if bend else ["К янтарю","К центру","К жемчугу","Нанизать"])[a.count if a.ready else mini(2,a.count)]
		a.tool.position=Vector3(x,1.28,-.56+clampf(d.y,0.,.6))
	elif i==0 and n==6:
		a.age+=dt
		var turn:=sin(a.age*1.4)
		a.guard.rotation.y=turn*1.6
		a.ready=turn>.45 and d.y<-.31 and d.length()<.95
		a.title="Спрятать" if a.ready else "За спину" if d.y>=-.31 else "Он смотрит"
	elif i==1:
		a.age=maxf(0.,a.age-dt)
		a.tool.rotation.z=sin(a.age*9.)*a.age*.34
		a.tool.position=Vector3(-.49,1.39,-.45)
		a.ready=a.age>0. and edge==1 and d.length()<1.
		a.title="Ударить" if a.ready or edge==-1 else "Вправо" if a.age>0. else "Влево"
	elif i==2 and n==6:
		a.ready=d.y>.33 and d.y<.95 and absf(x)<.25
		a.tool.position=Vector3(x,1.32-clampf(d.y,0.,.59)*.48,.02)
		a.title="Подвесить" if a.ready else "К центру" if absf(x)>=.25 else "Снизу"
	elif i==2 and n==3:
		a.age=a.age+dt if d.length()<.34 else 0.
		a.ready=a.age>1.3
		a.tool.position.y=1.09+absf(sin(a.age*16.))*maxf(0.,.41-a.age*.32)
		a.title="Тишина" if a.ready else "К центру" if not a.age else "Слушай"
	elif i==3 and n==2:
		if d.length()<1.:a.age=clampf(a.age+edge*dt*2.3,0.,7.)
		var mm:=8-int(a.age)
		a.ready=mm in [3,4,5] and d.length()<.34
		a.title="Вырезать" if a.ready else ("Сжать " if mm>5 else "Отпустить " if mm<3 else "В центр ")+str(mm)+" мм"
		a.tool.position.y=1.57-.077*a.age
	elif i==3 and n==4:
		if edge==-1 and d.length()<.95:a.count=1
		if d.length()>1.1:a.count=0
		a.tool.rotation.z=-.9*a.count
		a.tool.position.x=x
		a.ready=a.count and edge==1
		a.title="Отлить" if a.ready else "Веди вправо" if a.count else "К ковшу"
	elif i==3 and n==5:
		if d.length()>1.55:a.age=minf(1.,a.age+dt)
		a.tool.position.y=1.13-a.age*.26
		a.ready=a.age>=1.
		a.title="Снять копию" if a.ready else "Отойди"

static func advance(l,n:int):
	var s=l.g.saga
	s.witness.progress[job(s)]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=job(s)
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("room",REGION,l.kind)
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Элкил")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or l.kind!=("inn" if i<2 else "forge") or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=KEY if i<2 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s) or route(l)!=key:return
	var a:Dictionary=l.sites[key]
	var n:=stage(s,k)
	var x:float=l._pos().x-a.pos.x
	if not n:advance(l,1)
	elif n==1 and absf(x)>.31 and l.near(key,1.):advance(l,2 if x<0. else 4)
	elif i==1 and x<-.31 and l.near(key,1.):
		if n==4:advance(l,5)
		a.age=3.
	elif a.ready:
		if n in [3,6]:finish_job(l,int(n==6))
		else:advance(l,n+1)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func cat():
		stone(Vector3.ZERO,Vector3(.126,.107,.113),BRASS,METAL,8)
		for d:float in S:
			rod(X*d*.062+U*.054,X*d*.107+U*.182,.066,FIRE,METAL,4,.011)
			jewel(d*.055,.012,.116,.025,WATER_BLUE,LIGHT)
		stem([Vector3(.093,0.,0.),Vector3(.18,.05,0.),Vector3(.19,.16,0.),Vector3(.154,.17,0.)],[.03,.03,.024,.01],BRASS,METAL,5)

	func pan():
		rod(-Z*.041,Z*.04,.208,IRON,METAL,10)
		rod(Z*.04,Z*.064,.16,BRONZE,METAL,10)
		rod(U*.16,U*.46,.046,OAK,WOOD)

	func tool(i:int,n:int)->Mesh:
		match i:
			0:cat()
			1:pan()
			2:
				if n==3:
					band(0.,0.,0.,.17,.078,ROSE,CLOTH)
					frame.origin=U*.134
				cat()
			3:
				if n==2:
					band(0.,0.,0.,.31,.115,IRON,METAL)
					rod(U*.11,U*.46,.067,BRASS,METAL,8)
				elif n==4:
					ring(0.,0.,0.,.135,.245,.18,IRON,METAL)
					band(0.,0.,.155,.21,.025,FIRE,LIGHT)
					rod(-X*.18+U*.083,-X*.74+U*.085,.044,BEAM,WOOD)
				else:
					band(0.,0.,0.,.151,.088,FIRE,LIGHT)
		return finish()

	func necklace(side:int)->Mesh:
		for j in 16:
			var t:=TAU*j/16.
			var slot:=j==(12 if side else 4)
			jewel(cos(t)*.273,1.472-.212*maxf(0.,sin(t))-.06*absf(sin(t)),sin(t)*.266,.083 if slot else .048,FIRE if slot else SNOW)
		return finish()

	func model(i:int,n:int,side:int)->Mesh:
		if i==1:
			for d:float in S:box(.73*d,.93,-.45,.1,1.86,.11,BEAM,WOOD)
			rod(Vector3(-.83,1.86,-.45),Vector3(.83,1.86,-.45),.062,BRASS,METAL)
			for d:float in S:
				if d<0 and n in [4,5]:continue
				frame.origin=Vector3(d*.49,1.39,-.45)
				if side==1:frame.basis=Basis(Z,d*.54)
				pan()
			return finish()
		for d:float in S:
			for e:float in S:box(d*.56,.39,-.44+e*.27,.12,.78,.11,BEAM,WOOD)
		box(0.,.786,-.44,1.48,.104,.834,OAK,WOOD)
		if i==0:
			if side>=0:
				band(.42,-.39,.841,.17,.036,SOOT,CLOTH)
				ring(.42,-.39,.877,.17,.18,.041,BRASS,METAL)
			else:
				rod(Vector3(-.58,.923,-.28),Vector3(.58,.923,-.28),.022,IVORY,CLOTH)
				jewel(-.57,.95,-.28,.13,FIRE,LIGHT)
				if n==3:
					for j in 6:
						var t:=PI*j/5.
						jewel(cos(t)*.57,1.05,-.37+.32*sin(t),.081,SNOW)
				elif n<2 or n>=4:
					rod(Vector3(.33,.913,-.25),Vector3(.56,.91,-.61),.039,BRASS,METAL)
					band(.33,-.25,.91,.099,.04,IVORY,METAL)
				else:jewel(.57,.95,-.28,.13,SNOW)
		elif i==2:
			box(-.43,.921,-.45,.46,.147,.44,ROSE,CLOTH)
			for j in 3:band(.46,-.45,.84+.07*j,.167,.068,BRASS,METAL)
			ring(0.,-.387,.846,.183,.225,.166,FIRE,METAL)
			if n==6:
				for d:float in S:
					for j in 4:jewel(d*(.11*j+.131),.937,-.075,.06,BRASS)
		else:
			for d:float in S:box(.65*d,1.292,-.5,.09,.927,.09,IRON,METAL)
			box(0.,1.779,-.5,1.42,.1,.18,IRON,METAL)
			if side==0 or n==2:
				band(0.,-.38,.842,.336,.14 if side==0 else .192,ROSE,CLOTH)
				if side==0:band(0.,-.38,.982,.18,.01,SOOT,CLOTH)
			else:
				box(0.,.89,-.38,1.13,.104,.42,BRONZE,METAL)
				for j in 5:band(j*.214-.428,-.38,.946,.1,.04,BRASS if side==1 or n in [5,6] else SOOT,METAL)
				if side==1:
					frame.origin=Vector3(0.,1.116,-.38)
					cat()
		return finish()
