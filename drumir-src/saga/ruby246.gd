extends RefCounted

const ID:=246
const REGION:=35
const KEY:=984
const TRACE:=985
const SITES:=["ruby246_comb","ruby246_bead"]
const AFTER:=[
	"На гребне горят семь огоньков. В рубине Дурин разглядел Гамми. Медвежонок запутался в терновнике.",
	"От горна на стену легла тень рюкзака. Дурин обвёл углём пряжку. Вот где лямка Гамми зацепилась за ветку."
]
const SIGNS:=[
	"Гамми услышал своё имя. На стекле над восьмой бусиной остался отпечаток красной лапы.",
	"Две нити пересеклись у щели в своде. Туда смотрел Гамми. Из щели падают колючки."
]
const MARKS:=[Vector2(-.54,.4),Vector2(.54,.4),Vector2(0.,-.58)]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=6) or (k==TRACE and n<=4))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and (s.tracing or (not s.oath and not s.scout))
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func room(l)->bool:
	return l.active and l.region==REGION and l.kind=="dungeon" and not l.level and not l.vault and not l.annex and l.sites.has_all(["exit","chest"])

static func hint(s)->String:
	var l=s.g.locals
	if s.tracing:
		if not room(l) and stage(s,TRACE):return "Вернись в Застывший караул к лотку у открытого сундука."
		if not room(l) or not l.done("chest"):return "Открой сундук в первом зале Застывшего караула."
		return [
			"В лотке семь бусин для бороды. Подними восьмую, с красной лапой.",
			"Слева позови Гамми. Справа проследи, куда он смотрит.",
			"Встань в центр. Когда бусина разгорится, произнеси первый слог имени.",
			"Останься в центре и на следующей вспышке закончи имя.",
			"Обойди обе нижние метки в любом порядке. Сверху закрепи нити там, где взгляды сходятся."
		][stage(s,TRACE)]
	if stage(s) and (not l.active or l.kind!="forge" or l.region!=REGION):return "Вернись к Дурину в кузницу. Рубин ждёт у горна."
	return [
		"В кузнице у горна верни Дурину рубин из бороды.",
		"Слева возьми призму и освети гребень. Справа раздуй мехи, чтобы увидеть тень.",
		"Разведи лучи до крайних косиц. Подними призму вверх и закрепи свет.",
		"Сдвинь призму в центр. Зажги вторую и шестую косицы.",
		"Опусти призму вниз и удержи свет на последней паре. Загляни в рубин.",
		"Дважды качни мехи вверх и вниз. Закрой клапан внизу.",
		"Встань слева от рубина. Закрой рукой лишний свет и обведи тень на стене."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not l.active or l.region!=REGION or not live(s):return ""
	if l.kind=="city":return "dungeon" if s.tracing else "forge"
	if not s.tracing:return SITES[0] if l.kind=="forge" else "exit"
	if not room(l):return "exit"
	return SITES[1] if l.done("chest") else "chest"

static func place(l)->Vector2:
	if l.kind=="forge":return Vector2(-2.74,1.84)
	for anchor in ["chest","secret","down","relic","exit","draft","chest2"]:
		if not l.sites.has(anchor):continue
		var points:Array=l.g.saga.witness.Lock148.around(l,[l.sites[anchor].pos],SITES)
		if not points.is_empty():return points[0]
	return Vector2.INF

static func install(l):
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return
	var trace:=room(l)
	if not trace and l.kind!="forge":return
	var s=l.g.saga
	var key:String=SITES[int(trace)]
	var k:=TRACE if trace else KEY
	var n:=stage(s,k)
	var side:=result(s,k)
	if side<0 and (not live(s) or k!=job(s)):
		if l.sites.has(key):
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has(key):
		var p:=place(l)
		if not p.is_finite():return
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(p.x,0.,p.y)
		node.material_override=l.hollows._material if trace else l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		var tool:=MeshInstance3D.new()
		tool.material_override=node.material_override
		tool.cast_shadow=node.cast_shadow
		node.add_child(tool)
		l.sites[key]={"node":node,"tool":tool,"key":key,"pos":p,"state":-1}
		if not trace:l.sites[key].dwarf=l.g.castbook.spawn(node,"Дурин",Vector2(.97,-.68))
	var a:Dictionary=l.sites[key]
	var mark:=n+10*(1+side)
	if a.state==mark:return
	a.state=mark
	a.ready=false
	a.age=0.
	a.count=0
	a.title=("Бусина" if trace else "Дурин") if side<0 else (["Лапа","Две нити"] if trace else ["Гребень","Тень"])[side]
	a.node.mesh=Art.new().build(trace,n,side)
	a.tool.visible=side<0 and n>=2
	if a.tool.visible:
		a.tool.scale=Vector3.ONE
		a.tool.position=Vector3.ZERO
		a.tool.mesh=Art.new().moving(trace,n)
		tick_local(l,0.)

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var key:=route(l)
	if key not in SITES or not l.sites.has(key):return
	var s=l.g.saga
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	var n:=stage(s,job(s))
	if n==1:
		var edge:=int(signf(d.x)) if absf(d.x)>.31 else 0
		a.title=(["Позвать","К краю","Взгляд"] if s.tracing else ["Призма","К краю","Мехи"])[1+edge]
	elif n>=2:
		if s.tracing:bead(a,n,d,dt)
		else:comb(a,n,d,dt)

static func comb(a:Dictionary,n:int,d:Vector2,dt:float):
	var y:=clampf(d.y,-.6,.6)
	if n<=4:
		# The ruby splits a beam into two. The spread spans one to three teeth.
		a.tool.scale.x=2.-y/.6
		var gap:=d.y-.6*(n-3)
		var paired:=absf(gap)<.25 and absf(d.x)<.34
		a.age=a.age+dt if paired else 0.
		a.ready=paired and (n<4 or a.age>=.8)
		a.title=["1 и 7","2 и 6","Гамми"][n-2] if a.ready else "Держи" if paired else "К оси" if absf(d.x)>=.34 else "Вверх" if gap>0. else "Вниз"
	elif n==5:
		if d.length()>1.15:a.count=0
		var end:=Vector2.DOWN*(.58 if a.count%2 else -.58)
		if a.count<4 and d.distance_to(end)<.29:a.count+=1
		a.ready=a.count==4 and d.distance_to(Vector2.DOWN*.58)<.29
		a.title="Клапан" if a.ready else "Вниз" if a.count%2 or a.count==4 else "Вверх"
		a.tool.scale.y=1.-y*.87
		a.tool.position.y=.79
	else:
		a.tool.position.x=clampf(d.x,-.62,.62)
		a.ready=d.distance_to(Vector2.LEFT*.6)<.31
		a.title="Обвести" if a.ready else "Влево"

static func bead(a:Dictionary,n:int,d:Vector2,dt:float):
	if n<4:
		a.age+=dt
		var glow:=.5-.5*cos(a.age*3.)
		a.tool.position=Vector3(0.,1.23,-.34)
		a.tool.scale=Vector3.ONE*(.48+glow*.85)
		a.ready=glow>.74 and d.length()<.34
		a.title=("Гам!" if n==2 else "Ми!") if a.ready else "К центру" if d.length()>=.34 else "Жди"
	else:
		var mask:int=a.count
		for j in 2:
			if d.distance_to(MARKS[j])<.31:mask|=1<<j
		if mask!=a.count:
			a.count=mask
			a.node.mesh=Art.new().build(true,n,-1,mask)
		a.tool.position=Vector3(clampf(d.x,-.54,.54),1.19-clampf(d.y,-.58,.4)*.68,-.28)
		a.ready=mask==3 and d.distance_to(MARKS[2])<.3
		a.title="Связать" if a.ready else ["К меткам","Вправо вниз","Влево вниз","Вверх"][mask]

static func advance(l,n:int):
	var s=l.g.saga
	s.witness.progress[job(s)]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.danger() or l.g.hp<=0.:return
	if (i and not room(l)) or (not i and l.kind!="forge"):return
	var s=l.g.saga
	var k:=TRACE if i else KEY
	var side:=result(s,k)
	if side>=0:
		l.g.note(SIGNS[side] if i else AFTER[side],6.)
		return
	if not live(s) or k!=job(s):return
	if i and not l.done("chest"):
		l.g.note(hint(s),6.)
		return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	if not n:advance(l,1)
	elif n==1 and absf(d.x)>.31 and d.length()<1.:advance(l,2 if d.x<0. else 4 if i else 5)
	elif not a.ready:l.g.note(hint(s),6.)
	elif (i and n==2) or (not i and n in [2,3,5]):advance(l,n+1)
	else:
		side=int(n==(4 if i else 6))
		s.witness.progress.erase(k)
		s.witness.history[k]=[REGION,l.kind,side]
		s.signal_event("chest" if i else "room",REGION,"" if i else "forge")
		install(l)
		var line:String=SIGNS[side] if i else AFTER[side]
		l.g.note(line,6.)
		l.g.trail.speech.say(l.g.trail,line,"Дурин")
		l.g.save_game()
		if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func paw(y:float,z:float):
		jewel(0.,y,z,.165,ROSE,LIGHT)
		for j in 4:jewel((j-1.5)*.14,y+.27-.05*absf(j-1.5),z,.073,ROSE,LIGHT)

	func moving(trace:bool,n:int)->Mesh:
		if trace:
			jewel(0.,0.,0.,.19 if n<4 else .1,FIRE,LIGHT)
			if n<4:paw(-.07,.14)
		elif n<=4:
			for h:float in S:
				rod(U*.66-Z*.24,X*(h*.2)+U*1.1-Z*.32,.015,FIRE,LIGHT)
				jewel(h*.2,1.1,-.32,.048,IVORY,LIGHT)
		elif n==5:
			ring(0.,-.04,0.,.37,.28,.24,ROSE,CLOTH,12)
			band(0.,-.04,.28,.28,.065,OAK,WOOD)
			rod(U*.31,Z*.43+U*.31,.063,BRASS,METAL)
		else:
			box(0.,1.26,-.23,.52,.91,.054,SOOT,METAL)
			box(0.,.74,-.23,.11,.4,.11,OAK,WOOD)
		return finish()

	func build(trace:bool,n:int,side:int,mask:=0)->Mesh:
		for h:float in S:
			box(h*.63,.31,-.33,.19,.62,.48,OAK,WOOD)
			rod(X*h*.76+U*.58-Z*.55,X*h*.76+U*1.84-Z*.55,.052,BRASS,METAL)
		box(0.,.62,-.32,1.73,.14,.81,BEAM,WOOD)
		box(0.,1.22,-.55,1.49,1.14,.09,IRON if trace else DARK,GLASS if trace else METAL)
		box(0.,1.8,-.54,1.63,.09,.17,BRASS,METAL)
		if trace:
			for j in 7:jewel((j-3)*.2,.76,-.18,.089,IVORY,METAL)
			if side==0:paw(1.2,-.39)
			elif n<=1:jewel(0.,1.28,-.39,.21,ROSE,GLASS)
			if n==4 or side==1:
				for j in 2:
					var p:=Vector3((j*2-1)*.54,.92,-.39)
					jewel(p.x,p.y,p.z,.086,BRASS)
					if side==1 or mask&(1<<j):rod(p,U*1.59-Z*.39,.026,FIRE,LIGHT)
				jewel(0.,1.59,-.39,.11,ROSE,LIGHT)
			return finish()
		if side==1 or n==6:
			box(0.,1.22,-.485,1.37,1.,.046,IVORY,CLOTH)
			for h:float in S:
				rod(U*.79-Z*.448,X*(h*.48)+U*1.61-Z*.448,.071,BEAM,WOOD)
				box(h*.16,1.31,-.385,.065,.41,.041,SOOT,METAL)
				box(0.,1.31+h*.173,-.385,.35,.063,.041,SOOT,METAL)
			rod(X*.16+U*1.32-Z*.38,X*.59+U*1.1-Z*.38,.049,ROSE,CLOTH)
		else:
			for j in range(-3,4):
				var lit:=side==0 or (n in [3,4] and absi(j)>5-n)
				for q in 5:jewel(j*.2+.024*(1-2*(q%2)),1.68-.115*q,-.42,.083,BRONZE if q%2 else BRASS)
				jewel(j*.2,1.1,-.405,.101,FIRE if lit else IRON,LIGHT if lit else METAL)
			if side==0:paw(.86,-.21)
		if n and n!=5:jewel(0.,.79,-.23,.152,ROSE,LIGHT)
		return finish()
