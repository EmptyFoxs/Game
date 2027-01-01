extends RefCounted

const ID:=217
const REGION:=8
const KEY:=868
const TRACE:=869
const SITES:=["luck217_av","luck217_scale","luck217_wax","luck217_tree","luck217_well"]
const AFTER:=[
	"Авось разложил на ящике карту торговых рядов. Половина добычи теперь его.",
	"Под красной печатью стоит имя Авось. Рудокоп обещал вернуть Диа кирку с первого заработка."
]
const SIGNS:=[
	"Из зарубки на коре отвечает сам Авось. Теперь он узнаёт своё имя.",
	"Вода коснулась второго узла. Эхо поднимается со второго яруса прямо по корню."
]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=6) or (k==TRACE and n<=3))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func hint(s)->String:
	if s.tracing:return [
		"Позови Ава у дупла. Из-под корней ответят два голоса.",
		"Первый голос — Лаит. Ответь на вторую вспышку или измерь глубину у колодца.",
		"Останови отвес, когда он коснётся воды. Если промахнёшься, дождись нового спуска.",
		"Приложи мокрую верёвку к корню и сосчитай узлы."
	][stage(s,TRACE)]
	return [
		"Найди рудокопа Ава у ящика с добычей.",
		"Разложи руду на обе чаши, стоя на кругах под ними. Или возьми перо у красной печати.",
		"Слева уже есть руда. Встань под правой чашей и положи туда вторую половину.",
		"Справа уже есть руда. Положи вторую половину на левую чашу.",
		"Отнеси равную долю Аву.",
		"Встань у синей точки. Проведи перо вдоль строки к красной печати, не сходя с линии.",
		"Передай подписанную расписку Аву."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if l.kind!="city":return "exit"
	if s.tracing:return SITES[[3,3,4,3][stage(s,TRACE)]]
	return SITES[[0,1,1,1,0,2,0][stage(s)]]

static func title(i:int,n:int,side:int)->String:
	match i:
		0:return ("Торговые ряды" if side==0 else "Расписка") if side>=0 else ("Отдать долю" if n==4 else "Отдать расписку" if n==6 else "Ав")
		1:return "Поровну" if n==4 else "Разделить руду"
		2:return "Подпись" if n==6 else "К синей точке" if n==5 else "Взять перо"
		3:return ("Зарубка" if side==0 else "Два узла") if side>=0 else ["Позвать Ава","Слушай эхо","Дупло","Сверить узлы"][n]
		_:return "Остановить" if n==2 else "Опустить отвес"

static func install(l):
	if not l.active or l.region!=REGION or l.kind!="city" or not l.sites.has("exit"):return
	var s=l.g.saga
	# The chapter may have changed without leaving the square. Remove only
	# the visitor from the previous chapter, never another quest's speaker.
	if (applies(s) and s.active or result(s,KEY)>=0) and l.sites.has("companion") and l.visitor=="Авось":
		if l.target=="companion":l.stop()
		l.sites.companion.node.hide()
		l.sites.companion.node.queue_free()
		l.sites.erase("companion")
		l.visitor=""
	for i in 5:
		var key:String=SITES[i]
		var k:=KEY if i<3 else TRACE
		var n:=stage(s,k)
		var side:=result(s,k)
		# Only the miner and his marked tree stay after the work is handed in.
		if not ((live(s) and k==job(s)) or (side>=0 and i in [0,3])):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,[0,4,5,2,1][i])
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			# Keep the working strip in front of the pan and the writing desk.
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"pos":p,"key":key,"state":-1}
			if i==0:
				l.sites[key].person=l.g.castbook.spawn(node,"Авось",Vector2(-.65,-.42))
			elif i>=2:
				var tip:=MeshInstance3D.new()
				tip.mesh=Art.new().marker(i)
				tip.material_override=node.material_override
				tip.cast_shadow=node.cast_shadow
				node.add_child(tip)
				l.sites[key].tip=tip
		var it:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if mark==it.state:continue
		it.state=mark
		it.title=title(i,n,side)
		it.node.mesh=Art.new().build(i,n,side)
		it.age=0.
		it.lit=false
		it.stroke=-1.
		if i>=2:
			it.tip.visible=(i==2 and n==5) or (i==3 and n==1) or (i==4 and n==2)
			it.tip.position=[Vector3(-.78,.87,-.77),Vector3(0.,1.25,.33),Vector3(0.,1.64,0.)][i-2]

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
	s.witness.history[k]=[REGION,"city",side]
	if k==KEY:s.signal_event("meet",REGION,"Авось")
	else:s.signal_event("landmark",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Авось")
	l.g.save_game()
	if s.ready():s.open()

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.kind!="city" or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,job(s))
	if s.tracing and n==1 and l.sites.has(SITES[3]):
		var tree:Dictionary=l.sites[SITES[3]]
		tree.age=fmod(tree.age+dt,4.6)
		var first:bool=tree.age>=.6 and tree.age<1.47
		tree.lit=tree.age>=2.25 and tree.age<3.48
		tree.tip.visible=first or tree.lit
		tree.tip.position.y=1.25 if first else .43
		tree.title="Лаит" if first else "Ответить Аву" if tree.lit else "Слушай эхо"
	elif s.tracing and n==2 and l.sites.has(SITES[4]):
		var well:Dictionary=l.sites[SITES[4]]
		well.age=fmod(well.age+dt,3.7)
		var depth:=minf(well.age/2.,1.)
		well.tip.position.y=1.64-depth
		well.lit=depth>=.96 and well.age<3.15
		well.title="Тяни!" if well.lit else "Жди воды"
	elif not s.tracing and n==5 and l.sites.has(SITES[2]):
		# The nib must start on the blue dot and travel continuously to the seal.
		var wax:Dictionary=l.sites[SITES[2]]
		var d:Vector2=l._pos()-wax.pos
		if absf(d.y)>.45 or d.x<wax.stroke-.31 or d.x>wax.stroke+.32:wax.stroke=-1.
		if d.distance_to(Vector2(-.78,0.))<.27:wax.stroke=-.78
		if wax.stroke>=-.78:
			wax.stroke=maxf(d.x,wax.stroke)
			wax.title="Веди перо"
			wax.tip.position.x=wax.stroke
			if wax.stroke>=.68:advance(l,6)
		else:
			wax.tip.position.x=-.78
			wax.title="К синей точке"

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.kind!="city" or l.region!=REGION or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=KEY if i<3 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	var it:Dictionary=l.sites[key]
	if i==0 and n==0:advance(l,1)
	elif i==0 and n in [4,6]:finish_job(l,0 if n==4 else 1)
	elif i==1 and n in [1,2,3,5]:
		var d:Vector2=l._pos()-it.pos
		var bowl:=2 if d.x<0. else 3
		if absf(absf(d.x)-.78)>.36 or absf(d.y)>.58:l.g.note("Встань на круг под одной из чаш.",5.)
		elif n==bowl:l.g.note("Эта чаша уже полна. Перейди на другую сторону.",5.)
		else:advance(l,4 if n in [2,3] else bowl)
	elif i==2 and n in [1,2,3]:advance(l,5)
	elif i==3 and n==0:advance(l,1)
	elif i==3 and n==1 and it.lit:finish_job(l,0)
	elif i==4 and n==1:advance(l,2)
	elif i==4 and n==2 and it.lit:advance(l,3)
	elif i==3 and n==3:finish_job(l,1)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func marker(i:int)->Mesh:
		if i==2:
			rod(Vector3.ZERO,U*.91+X*.39,.054,SOOT,WOOD)
			rod(U*.39+X*.17,U*1.09+X*.47,.148,WATER_BLUE,CLOTH,6,.014)
		elif i==3:
			for d:float in S:
				for j in 3:jewel(.18*d*(1.+j),.09*j,.04,.094,FIRE,LIGHT)
		else:
			rod(Vector3.ZERO,U*1.13,.032,BEAM,WOOD)
			jewel(0.,.02,0.,.132,BRASS)
			for j in 2:jewel(0.,.39+.33*j,0.,.07,ROSE)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=2170+i
		if i in [1,2]:start(-Z*.94,0.)
		match i:
			0:
				box(.19,.34,0.,1.1,.66,.79,OAK,WOOD)
				for d:float in S:box(.19+d*.44,.35,0.,.093,.71,.81,IRON,METAL)
				if side<0:
					for j in 6:stone(Vector3(.19+.27*cos(j),.76,.18*sin(j)),Vector3(.17,.15,.14),BRASS,METAL,6)
				else:
					box(.19,.73,0.,.91,.053,.64,IVORY,CLOTH)
					if side==0:
						for j in 3:box(.19,.77,.17*(j-1),.76,.03,.047,BEAM,WOOD)
						for d:float in S:box(.19+.21*d,.78,0.,.056,.03,.51,WATER_BLUE,GLASS)
					else:
						for j in 3:box(.1,.77,-.17+.11*j,.54,.03,.03,SOOT,WOOD)
						band(.47,.16,.77,.127,.072,ROSE,CLOTH)
			1:
				band(0.,0.,0.,.29,.18,IRON,METAL)
				rod(Vector3.ZERO,U*1.45,.076,BRASS,METAL)
				for d:float in S:
					var full:=n==4 or (n==2 and d<0.) or (n==3 and d>0.)
					var x:=.78*d
					var y:=.53 if full else .79
					band(x,.94,.05,.34,.037,BRASS if full else WATER_BLUE,GLASS)
					rod(U*1.32,Vector3(x,y+.62,0.),.062,BEAM,WOOD)
					for z:float in S:rod(Vector3(x,y+.62,0.),Vector3(x,y,.31*z),.025,BRASS,METAL)
					ring(x,0.,y,.23,.18,.37,BRASS,METAL)
					if full:
						for j in 3:jewel(x+.14*cos(2.*j),y+.17,.14*sin(j*2.),.129,IRON)
			2:
				for d:float in S:box(.73*d,.42,0.,.13,.84,.72,BEAM,WOOD)
				box(0.,.78,0.,2.12,.11,.83,OAK,WOOD)
				box(0.,.846,0.,1.92,.027,.61,IVORY,CLOTH)
				box(0.,.87,.17,1.56,.023,.046,SOOT if n==6 else BRASS,WOOD)
				band(-.78,.17,.89,.113,.062,WATER_BLUE,GLASS)
				band(.78,.17,.89,.164,.076,ROSE,CLOTH)
				if n==5:
					box(0.,.04,.94,1.56,.046,.08,BRASS,METAL)
					band(-.78,.94,.07,.19,.056,WATER_BLUE,GLASS)
					band(.78,.94,.07,.19,.056,ROSE,CLOTH)
				if n==6:
					for j in 6:box(-.55+.22*j,.88,.11,.05,.034,.14+.16*sin(j),SOOT,WOOD)
			3:
				rod(Vector3.ZERO,U*2.23,.32,BEAM,WOOD,9,.148)
				for d:float in S:
					rod(U*.24,X*.83*d+Z*.29,.17,BEAM,WOOD,8,.056)
					rod(U*.97,U*1.74+X*.64*d,.14,BEAM,WOOD)
					for j in 4:stone(U*(1.93+.31*sin(j))+X*d*.23*j-Z*.27,Vector3(.53,.49,.56),vary(PINE,.85,1.38),CLOTH,9)
				jewel(0.,1.1,.214,.175,SOOT)
				if side==0:
					for d:float in S:rod(Vector3(.17*d,.48,.29),U*.91+Z*.29,.045,IVORY,WOOD)
					box(0.,.64,.32,.23,.05,.042,IVORY,WOOD)
				if side==1:
					for j in 2:band(0.,0.,.42+.25*j,.34,.083,ROSE,CLOTH)
			4:
				band(0.,0.,0.,.63,.61,STONE_GREY)
				band(0.,0.,.61,.51,.043,WATER_BLUE,GLASS)
				for d:float in S:rod(X*.53*d+U*.51,X*.53*d+U*1.84,.064,BEAM,WOOD)
				rod(X*-.65+U*1.83,X*.65+U*1.83,.08,OAK,WOOD)
		return finish()
