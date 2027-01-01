extends RefCounted

const Figure=preload("res://portraits/figure.gd")
const ID:=192
const REGION:=35
const KEY:=768
const TRACE:=769
const STANDS:=["trail192_ash","trail192_hunt","trail192_stas"]
const SITES:=["trail192_plinth","trail192_leaf","trail192_flint"]
const PLACES:=[Vector2(355,385),Vector2(355,377),Vector2(350,377)]
const AFTER:=[
	"Ветер принёс золу прямо в глаза Владыкам. За спиной Стаса осталась серая дорожка.",
	"Оба Владыки ушли по перевёрнутому следу. Стас в безопасности за гребнем."
]
const SIGNS:=[
	"В царапине застряла пыль из горна. С такой пылью зола дольше держится в воздухе.",
	"Каменная крошка со статуи придаст ложным следам вес. Второй отпечаток ложится сам."
]
static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=6) or (k==TRACE and n<=4))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready() and result(s,TRACE if s.tracing else KEY)<0

static func install(w,k=null,_c=null):
	if k==null:
		install_local(w)
		return
	for j in STANDS.size():
		w.spawn_site(k,{"key":STANDS[j],"kind":"trail192","title":"Тринадцатый след","pos":PLACES[j],"job":j})

static func visible(s,_item:Dictionary)->bool:return live(s) or s.witness.history.has(KEY)
static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION:return ""
	if not s.tracing or l.kind!="city":return "exit"
	return SITES[[0,1,0,2,0][stage(s,TRACE)]]

static func target(w)->Vector2:
	var n:=stage(w.g.saga)
	if n==4:return PLACES[1]+Vector2(-1.,2.)
	if n==5:return PLACES[1]+Vector2(1.,5.)
	return PLACES[[0,1,2,1,1,1,0][n]]

static func hint(s)->String:
	if s.tracing:
		return ["У тринадцатой статуи осмотри царапину или возьми кремень у каменщика.",
			"Возьми лист у писаря. Сравни мелкую пыль на нём и в царапине.",
			"Приложи лист к пьедесталу. Сними пробу серой пыли.",
			"Подточи кремень у каменщика, чтобы снять стружку с камня.",
			"За статуей сколи край царапины остриём."][stage(s,TRACE)]
	return ["Обогни стену с юга. Восточнее ворот возьми золу из горна или надень башмаки у погони.",
		"Первый отступил! Зайди к погоне с востока и брось золу при встречном ветре.",
		"Погоня отстала. Отыщи Стаса к западу от двух плащей.",
		"Зайди к погоне с запада и брось золу, когда красный вымпел потянет вправо.",
		"В башмаках Стаса наступи на первую золотую метку к югу от погони.",
		"Сделай широкий шаг вправо ко второй метке ближе к горну.",
		"Оставь башмаки в золе у горна. Владыки идут по твоему следу."][stage(s)]

static func install_local(l):
	if not l.active or l.region!=REGION or l.kind!="city" or not l.sites.has("landmark"):return
	var s=l.g.saga
	var side:=result(s,TRACE)
	if side<0 and (s.current()!=ID or not s.active):return
	var n:=stage(s,TRACE)
	for j in 3:
		var key:String=SITES[j]
		if not l.sites.has(key):
			var p:Vector2=s.witness.Refuge185.place(l,3+j)
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p}
		var item:Dictionary=l.sites[key]
		if item.get("mark",[])==[n,side]:continue
		item.mark=[n,side]
		item.title=["Тринадцатая","Лист писаря","Кремень"][j] if side>=0 else [["Царапина","Пьедестал","Снять пыль","Край","Сколоть край"][n],"Взять лист","Заточить" if n==3 else "Взять кремень"][j]
		item.node.mesh=Art.new().town(j,n,side)

static func create(w,it:Dictionary,node:Node3D):
	var art=w.g.saga.witness.Sand176
	art.piece(w,node,"Drift").position.y=.19
	if it.job==1:
		it.flag=art.piece(w,node,"Wind")
		it.flag.mesh=Art.new().vane()
		it.flag.position=Vector3(.29,.16,-.45)
		it.cloaks=[]
		for i in 2:
			var cloak:MeshInstance3D=art.piece(w,node,"Shade"+str(i))
			cloak.mesh=Art.new().shade()
			it.cloaks.append(cloak)
	elif it.job==2:
		it.stas=Figure.new()
		node.add_child(it.stas)
		it.stas.make("Стас")
		it.stas.position=Vector3(-.8,-.12,.27)

static func refresh(s,it:Dictionary):
	var j:int=it.job
	var side:=result(s,KEY)
	var n:=stage(s)
	if it.get("mark",[])==[n,side]:return
	it.mark=[n,side]
	it.node.get_node("Drift").mesh=Art.new().snow(j,n,side)
	it.title=["Взять золу","Надеть башмаки","Иней"][j]
	if n in [1,3] and j==1:it.title="Ждать ветра"
	if n==2 and j==2:it.title="Позвать Стаса"
	if n>=4 and j==1:it.title="Снять башмаки"
	if n==6 and j==0:it.title="Оставить след"
	if side>=0:it.title=["Горн","Погоня ушла","Стас"][j]
	if j==1:
		it.phase=0.
		it.wind=false
		it.flag.visible=n in [3,1]
		for i in 2:
			it.cloaks[i].visible=side<0 and n!=2 and (n!=1 or i==1)
			it.cloaks[i].position=Vector3(1.56-i*3.35,.22,-.64 if n<5 else 1.8)
	elif j==2:it.stas.visible=side>=0 or n==2

static func change(g,k:int,n:int,side:=-1):
	var s=g.saga
	var line:String
	if side>=0:
		s.witness.progress.erase(k)
		s.witness.history[k]=[REGION,"field" if k==KEY else "city",side]
		line=(AFTER if k==KEY else SIGNS)[side]
		s.signal_event("kill" if k==KEY else "landmark",REGION,"")
		g.trail.speech.say(g.trail,line,"Стас")
	else:
		if n:s.witness.progress[k]=n
		else:s.witness.progress.erase(k)
		line=hint(s)
	if k==KEY:g.wild.refresh()
	else:install_local(g.locals)
	g.note(line,6.)
	g.save_game()
	if side>=0 and s.ready():s.open()

static func tick(w,p):
	if not p is Vector2 or not w.active or w.g.page!="" or w.g.hp<=0.:return
	var s=w.g.saga
	if not live(s) or s.tracing or not w.objs.has_all(STANDS):return
	var n:=stage(s)
	var it:Dictionary=w.objs[STANDS[1]]
	if n in [1,3]:
		var dt:float=clampf(w.travel_time-it.get("time",w.travel_time),0.,.12)
		it.time=w.travel_time
		it.phase+=dt
		var gust:float=sin(float(it.phase)*2.)
		it.flag.rotation.y=acos(gust)
		it.wind=(gust if n==3 else -gust)>(.18 if result(s,TRACE)==0 else .63)
		var dx:float=p.x-it.pos.x
		it.title="Бросить золу" if it.wind and (dx if n==1 else -dx)>.55 else "Ждать ветра"
	elif n in [4,5]:
		if p.distance_to(target(w))<.62:
			w.g.ring(p,.68,Color("bf9b53"),.5)
			change(w.g,KEY,6 if result(s,TRACE)==1 else n+1)
		elif n==5 and p.distance_to(PLACES[1])>6.8:
			change(w.g,KEY,4)
			w.g.note("Вторая метка пропущена. Начни у плащей.",4.)

static func use(w,it):
	if not w.active or w.g.hp<=0.:return
	var s=w.g.saga
	if it is String:
		if w.kind!="city" or w.region!=REGION or not w.near(it) or w.danger():return
		if result(s,TRACE)>=0:
			w.g.note(SIGNS[result(s,TRACE)],5.)
			return
		if not live(s) or not s.tracing:return
		var t:=stage(s,TRACE)
		match SITES.find(it):
			0:
				if t in [2,4]:change(w.g,TRACE,0,int(t==4))
				else:change(w.g,TRACE,1)
			1:
				if t==1:change(w.g,TRACE,2)
				else:w.g.note(hint(s),5.)
			2:change(w.g,TRACE,4 if t==3 else 3)
		return
	if w.pos().distance_to(it.pos)>w.DIST:return
	if result(s,KEY)>=0:
		w.g.note(AFTER[result(s,KEY)],5.)
		return
	if not live(s) or s.tracing:return
	var n:=stage(s)
	if n==2:
		if it.job==2:change(w.g,KEY,0,0)
		else:w.g.note(hint(s),5.)
	elif it.job==0 and n==6:change(w.g,KEY,0,1)
	elif it.job==0 and n!=1:change(w.g,KEY,3)
	elif it.job==1 and n in [1,3]:
		var dx:float=w.pos().x-it.pos.x
		if it.wind and (dx if n==1 else -dx)>.55:
			w.g.ring(it.pos,1.4,Color("c7c7d2"),.6)
			change(w.g,KEY,1 if n==3 else 2)
		else:w.g.note(hint(s),5.)
	elif it.job==1:change(w.g,KEY,4 if not n else 0)
	else:w.g.note(hint(s),5.)

class Art extends "res://craft24/geometry.gd":
	func shade()->Mesh:
		stone(U*.74,Vector3(.41,.81,.29),Color("302537"),CLOTH,9)
		stone(U*1.47,Vector3(.29,.36,.29),IRON,CLOTH,8)
		for d:float in S:
			jewel(.106*d,1.47,.27,.049,FIRE,LIGHT)
			rod(U*1.6+X*.19*d,U*2.05+X*.39*d,.083,IVORY,METAL,6)
		return finish()

	func vane()->Mesh:
		band(0.,0.,0.,.065,2.23,OAK,WOOD,6)
		flag(.63,2.19,0.,1.23,.61,ROSE)
		return finish()

	func snow(j:int,n:int,side:int)->Mesh:
		stone(Vector3.ZERO,Vector3(1.56,.17,1.22),SNOW,STONE,10)
		if j==0:
			band(0.,0.,.08,.56,.51,IRON,METAL,9)
			band(0.,0.,.59,.51,.06,SOOT if side==1 else FIRE,LIGHT,9)
		elif j==1 and n in [4,5]:
			var x:float=-1. if n==4 else 1.
			var z:float=2. if n==4 else 5.
			band(x,z,.085,.57,.078,BRASS,METAL,10)
			box(x,.18,z,.29,.09,.52,BEAM,WOOD)
		elif j==2 and n!=2 and side<0:
			stone(U*.28,Vector3(.7,.28,.48),SNOW,STONE,9)
		else:
			for m in 5:box(-.93+.46*m,.188,-.18+.36*(m%2),.29,.069,.17,SOOT,STONE)
		return finish()

	func town(j:int,n:int,side:int)->Mesh:
		box(0.,.39,0.,1.12,.78,.86,IRON,STONE)
		if j==0:
			stone(U*1.52,Vector3(.39,.84,.28),IVORY,STONE,8)
			stone(U*2.4,Vector3(.28,.32,.25),IVORY,STONE,8)
			rod(U*.12+Z*.44+X*.3,U*.64+Z*.44-X*.27,.034,BRASS,METAL)
			if side>=0:flag(.45,1.6,.13,.72,.54,IVORY if not side else ROSE)
		elif j==1:box(0.,.84,0.,.76,.07,.45,SOOT if n==2 else IVORY,CLOTH)
		else:rod(U*.81-X*.29,U*1.05+X*.29,.126,IRON if n!=4 else BRASS,METAL)
		return finish()
