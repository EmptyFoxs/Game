extends RefCounted

const ID:=205
const REGION:=7
const KEY:=820
const TRACE:=821
const SITES:=["spirit205_stone","spirit205_prism","spirit205_guard","spirit205_left","spirit205_right","spirit205_staff"]
const TEMPLE:=[Vector2(-2.95,3.95),Vector2(3.65,3.97),Vector2(0.,1.05)]
const AFTER:=[
	"Страж отпустил визарда. Над тропой в Инферно остался его силуэт.",
	"Страж унёс слепок голоса. Визард нашёл в камне проход в Инферно."
]
const SIGNS:=[
	"На посохе два прощальных узла. Оковы души ослабли.",
	"Посох звенит в лад с призмой. Её первая грань уже настроена."
]

# The chains keep only the last successful blow. A reflection is stored
# separately from its direction so leaving the floor never loses the voice.
static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=7) or (k==TRACE and n<=5))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready() and result(s,TRACE if s.tracing else KEY)<0

static func room(l)->bool:
	return l.active and l.region==REGION and l.kind=="dungeon" and not l.level and not l.vault and not l.annex and l.sites.has_all(["exit","secret","chest"])

static func hint(s)->String:
	if s.tracing:return [
		"В храме возьми ленты с двух стоек или качни посох у алтаря.",
		"Возьми вторую ленту справа.",
		"Возьми вторую ленту слева.",
		"Свяжи обе ленты у посоха. Товарищи ждут у входа.",
		"Слева от посоха встань на золотой круг и слушай.",
		"Отнеси отзвук на правую стойку. Сравни его с камертоном."
	][stage(s,TRACE)]
	if not room(s.g.locals):return "На первом ярусе под Фронтиром найди камень или призму."
	return [
		"Освободи дух из оков или поймай отражение голоса в призму.",
		"Ударь, когда первый обруч разойдётся и покажется золото.",
		"Бей по второй скобе, когда снова увидишь золото.",
		"Дух идёт за тобой. Доведи его до стража.",
		"У призмы совмести стрелку с бирюзовой гранью. Два поворота.",
		"Ещё один поворот призмы до бирюзовой грани.",
		"Отражение совпало. Сними слепок у камня, не трогай призму.",
		"Отдай стражу слепок голоса. Настоящий голос останется у тебя."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if l.kind=="city":return "temple" if s.tracing else "dungeon"
	if s.tracing:return SITES[[5,4,3,5,5,4][stage(s,TRACE)]] if l.kind=="temple" else "exit"
	return SITES[[0,0,0,2,1,1,0,2][stage(s)]] if room(l) else "exit"

static func title(i:int,n:int,side:int)->String:
	if side>=0:return ["Камень","Призма","Страж","Ленты","Камертон","Посох"][i]
	match i:
		0:return ["Разбить оковы","Ждать просвет","Ждать просвет","Дух свободен","Грань не та","Грань не та","Снять слепок","Пустая грань"][n]
		1:return "Повернуть" if n in [4,5,6] else "Поймать голос"
		2:return "Провести духа" if n==3 else ("Отдать слепок" if n==7 else "Страж")
		3:return "Стойка" if n>=4 else ("Лента снята" if n in [1,3] else "Алая лента")
		4:
			if n>=4:return "Сверить отзвук" if n==5 else "Камертон"
			return "Лента снята" if n in [2,3] else "Белая лента"
		_:return ["Качнуть посох","Посох","Посох","Завязать узлы","Слушать слева","Посох"][n]

static func install(l):
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return
	var temple:bool=l.kind=="temple"
	if not temple and not room(l):return
	var s=l.g.saga
	var k:=TRACE if temple else KEY
	var n:=stage(s,k)
	var side:=result(s,k)
	var keys:=SITES.slice(3) if temple else SITES.slice(0,3)
	if side<0 and (not applies(s) or not s.active):
		for key in keys:
			if not l.sites.has(key):continue
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	var points:Array=TEMPLE
	if not temple and not l.sites.has_all(keys):
		points=s.witness.Lock148.around(l,[l.sites.secret.pos,l.sites.chest.pos,l.data.start],SITES)
		if points.size()!=3:return
	for j in 3:
		var i:=j+3 if temple else j
		var key:String=SITES[i]
		if not l.sites.has(key):
			var p:Vector2=points[j]
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material if temple else l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"mark":-1}
			if i in [0,1,2,5]:
				var part:=MeshInstance3D.new()
				node.add_child(part)
				part.material_override=node.material_override
				part.cast_shadow=node.cast_shadow
				part.mesh=Art.new().piece(i)
				l.sites[key].part=part
		var item:Dictionary=l.sites[key]
		var mark:=n+10*(1+side)
		if item.mark==mark:continue
		item.mark=mark
		item.title=title(i,n,side)
		item.node.mesh=Art.new().build(i,n,side)
		item.age=0.
		item.open=false
		if i==0:
			item.part.visible=n in [1,2]
			item.part.position.y=.87
		elif i==1:
			item.part.position.y=1.04
			item.part.rotation.y=(6-n)*TAU/3. if n in [4,5,6] else 0.
		elif i==2:
			item.part.visible=n==3 or side==0
			item.part.position=Vector3(-.13,.62,.81)
			if n==3:item.part.position+=l.g.hero.position-item.node.position
		elif i==5:item.part.visible=n==4

static func change(l,n:int,side:=-1):
	var s=l.g.saga
	var k:=TRACE if s.tracing else KEY
	var line:String
	if side<0:
		s.witness.progress[k]=n
		line=hint(s)
	else:
		s.witness.progress.erase(k)
		s.witness.history[k]=[REGION,l.kind,side]
		if k==TRACE:s.signal_event("room",REGION,"temple")
		else:s.signal_event("dungeon",REGION,"0")
		line=SIGNS[side] if k==TRACE else AFTER[side]
		l.g.trail.speech.say(l.g.trail,line,"Павший")
	install(l)
	l.g.note(line,6.)
	l.g.save_game()
	if side>=0 and s.ready():s.open()

static func tick(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0.:return
	var s=l.g.saga
	if not live(s):return
	if s.tracing:
		if l.kind!="temple" or stage(s,TRACE)!=4 or not l.sites.has(SITES[5]):return
		var staff:Dictionary=l.sites[SITES[5]]
		var quiet:bool=l._pos().distance_to(staff.pos+Vector2.LEFT*1.15)<.48
		staff.age=staff.age+dt if quiet else 0.
		staff.part.position.y=.2+.18*sin(staff.age*TAU)
		if staff.age>=1.4:
			l.g.sound.play("echo")
			change(l,5)
		return
	if not room(l) or not l.sites.has_all(SITES.slice(0,3)):return
	var n:=stage(s)
	if n==3:
		var guard:Dictionary=l.sites[SITES[2]]
		var p:Vector2=l._pos()
		var old:Vector2=l.g.xz(guard.node.position+guard.part.position)
		var follow:=p+(old-p).limit_length(.88)
		if not l.clear_path(p,follow,.22):follow=p
		guard.age+=dt
		guard.part.position=Vector3(follow.x,.79+.1*sin(guard.age*4.),follow.y)-guard.node.position
	if n not in [1,2] or l.danger():return
	var stone:Dictionary=l.sites[SITES[0]]
	stone.age=fmod(stone.age+dt,3.)
	var lift:=.5-.5*cos(TAU*stone.age/3.)
	stone.part.position.y=.87+.91*lift
	stone.open=lift>.71
	stone.title="Ударить!" if stone.open else "Ждать просвет"

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.near(key) or l.region!=REGION or not l.active or l.g.hp<=0. or l.danger():return
	if (l.kind!="temple" if i>=3 else not room(l)):return
	var s=l.g.saga
	var k:=TRACE if i>=3 else KEY
	var side:=result(s,k)
	if side>=0:
		l.g.note(SIGNS[side] if i>=3 else AFTER[side],6.)
		return
	if not live(s) or s.tracing!=(i>=3):return
	var n:=stage(s,k)
	match i:
		0:
			if n==0:change(l,2 if result(s,TRACE)==0 else 1)
			elif n in [1,2] and l.sites[key].open:
				l.g.sound.play("parry")
				change(l,n+1)
			elif n==6:change(l,7)
			else:l.g.note(hint(s),5.)
		1:
			if n==0:change(l,5 if result(s,TRACE)==1 else 4)
			elif n in [4,5,6]:change(l,n+1 if n<6 else 4)
			else:l.g.note(hint(s),5.)
		2:
			if n in [3,7]:change(l,0,int(n==7))
			else:l.g.note(hint(s),5.)
		3,4:
			if n==5 and i==4:change(l,0,1)
			elif n<4:change(l,n|(1<<(i-3)))
			else:l.g.note(hint(s),5.)
		5:
			if n==3:change(l,0,0)
			elif n==0:change(l,4)
			else:l.g.note(hint(s),5.)

class Art extends "res://craft24/geometry.gd":
	func piece(i:int)->Mesh:
		match i:
			0:
				for j in 2:band(0.,0.,j*.29,.5,.12,IRON,METAL,12)
				for a:float in S:box(a*.43,.16,0.,.09,.53,.1,BRONZE,METAL)
			1:
				rod(Vector3.ZERO,Z*.63,.065,BRASS,METAL)
				jewel(0.,0.,.62,.13,FIRE,LIGHT)
			2:
				ring(0.,0.,.18,.43,1.17,.19,WATER_BLUE,CLOTH,10)
				stone(U*1.35,Vector3(.19,.24,.17),SNOW,GLASS,9)
				for a:float in S:
					rod(Vector3(a*.18,1.,0.),Vector3(a*.42,1.22,.39),.08,SNOW,CLOTH)
					jewel(.075*a,1.36,.162,.032,WATER_BLUE,LIGHT)
			5:
				band(-1.15,0.,.04,.37,.045,BRASS,METAL)
				band(-1.15,0.,.09,.27,.05,WATER_BLUE,GLASS)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		match i:
			0:
				band(0.,0.,0.,.66,.36,STONE_GREY)
				jewel(0.,.91,0.,.54,SOOT if n==3 or side==0 else WATER_BLUE,GLASS)
				if n in [1,2]:band(0.,0.,.97,.42,.13,BRASS,METAL)
			1:
				rod(Vector3.ZERO,U*.93,.16,BEAM,WOOD)
				ring(0.,0.,.8,.75,.91,.75,BRONZE,METAL,12)
				for j in 3:
					var p:=Z.rotated(U,TAU*j/3.)*.61
					jewel(p.x,.98,p.z,.15,WATER_BLUE if not j else IVORY,GLASS)
			2:
				band(0.,0.,.0,.54,.28,STONE_GREY)
				ring(0.,0.,.28,.44,1.46,.36,IRON,METAL,8)
				stone(U*1.67,Vector3(.28,.35,.24),BRONZE,METAL,9)
				for a:float in S:jewel(.11*a,1.66,.23,.06,FIRE,LIGHT)
				rod(Vector3(-.51,0.,.23),Vector3(-.51,2.23,.23),.055,OAK,WOOD)
				if side==1:jewel(-.51,2.25,.23,.21,WATER_BLUE,LIGHT)
			3,4:
				rod(Vector3.ZERO,U*1.26,.095,BEAM,WOOD)
				if n<4 and not (n&(1<<(i-3))) and side!=0:flag(0.,1.19,0.,.54,.75,ROSE if i==3 else IVORY)
				if i==4:
					for a:float in S:rod(U*1.2,U*1.93+X*.16*a,.037,BRASS,METAL)
			5:
				band(0.,0.,.04,.52,.28,STONE_GREY)
				rod(U*.21,U*1.83,.078,OAK,WOOD)
				jewel(0.,1.93,0.,.25,WATER_BLUE if side!=1 else FIRE,LIGHT)
				if side==0:
					for a:float in S:flag(0.,1.57,0.,a*.49,.79,IVORY if a>0 else ROSE)
		return finish()
