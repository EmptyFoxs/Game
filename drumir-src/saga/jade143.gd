extends RefCounted

const ID:=143
const RECORD:=572
const TRACE:=573
const REGION:=33
const SITES:=["jade143_watch","jade143_pool","jade143_span","jade143_map","jade143_bell"]
const TITLES:=["Караул у входа","Зеркальный пруд","Подъёмный мост","Стол в зале","Колокол смены"]
const OUT:=[
	"Мост подняли за тобой. У Оркуса остался оттиск приказа Цао-Цао.",
	"Мост остался опущен. Беглецы провели Оркуса в зал Цао-Цао."
]
const HINT:=[
	"Найди караул. Без знака с копья вода не покажет проход.",
	"Смой с наконечника сажу в пруду. Узор проступит в воде.",
	"У моста отдай оттиск или повесь бронзовый груз на колокол смены.",
	"Смена ушла к колоколу. Опусти мост для беглецов.",
	"Пока ты один в зале, скопируй приказ со стола.",
	"Отведи беглецов к столу в зале. Они узнают подпись."
]

static func live(s)->bool:
	return s.active and s.current()==ID and not s.tracing and not s.oath and not s.scout and not s.receipt

static func in_room(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==REGION and l.level==0 and not l.vault and not l.annex

static func stage(s)->int:
	var n:int=s.witness.progress.get(RECORD,0)
	return n if n in [0,1,2,3,4,5] else 0

static func choice(s)->int:
	return s.witness.history.get(TRACE,s.witness.history.get(568,[18,"dungeon",0]))[2]

# Put the four stations and the optional diversion in separate, reachable
# rooms. Never require opening the relic grille to finish this lead.
static func positions(l)->Array[Vector2]:
	var result:Array[Vector2]=[]
	for origin:Vector2 in [l.data.start,l.sites.chest.pos,l.sites.secret.pos,l.sites.down.pos,l.sites.chest2.pos]:
		var best:=-1.
		var pick:=Vector2.INF
		for radius:float in [2.83,3.98,5.17]:
			for i in 12:
				var p:=origin+Vector2.RIGHT.rotated(TAU*i/12.)*radius
				if not l.valid(p,.83) or not l.clear_path(origin,p,.37):continue
				var gap:=p.distance_squared_to(l.data.start)
				for k in l.sites:gap=minf(gap,p.distance_squared_to(l.sites[k].pos))
				for trap in l.data.traps:gap=minf(gap,p.distance_squared_to(trap))
				for other in result:gap=minf(gap,p.distance_squared_to(other)*.45)
				if gap<=best or gap<3.6 or l.nav.plan(l.data.start,p).is_empty():continue
				best=gap
				pick=p
			if best>6.2:break
		if pick==Vector2.INF:return []
		result.append(pick)
	return result

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(RECORD,[REGION,"dungeon",-1])[2]
	if side<0 and (not live(s) or s.ready()):return
	var n:=stage(s) if side<0 else 6+side
	var mark:=choice(s)
	var points:Array[Vector2]=[]
	if l.sites.has_all(SITES):
		if l.sites[SITES[0]].state==n and l.sites[SITES[0]].mark==mark:return
		for key in SITES:points.append(l.sites[key].pos)
	else:points=positions(l)
	if points.size()!=5:return
	for i in 5:
		var key:String=SITES[i]
		var part:MeshInstance3D
		if l.sites.has(key):part=l.sites[key].node
		else:
			part=MeshInstance3D.new()
			part.name=key
			part.material_override=l.hollows._material
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			part.position=Vector3(points[i].x,0.,points[i].y)
			l.root.add_child(part)
		part.mesh=Art.new().model(i,n,mark)
		var title:String=TITLES[i]
		if i==2 and n in [4,5,7]:title="Открытый мост"
		if i==0 and n in [3,5,7]:title="Пустая будка"
		if i==4 and n in [3,5,7]:title="Караул у колокола"
		l.sites[key]={"key":key,"node":part,"title":title,"pos":points[i],"state":n,"mark":mark,"side":side}

static func route(l)->String:
	if not in_room(l) or not l.sites.has_all(SITES):return ""
	var s=l.g.saga
	if not live(s) or s.ready() or s.witness.history.has(RECORD):return ""
	return SITES[[0,1,4 if choice(s) else 2,2,3,3][stage(s)]]

static func use(l,key:String):
	if not in_room(l) or not l.near(key) or not key in SITES:return
	var s=l.g.saga
	if s.witness.history.has(RECORD):
		l.g.note(OUT[s.witness.history[RECORD][2]],5.)
		return
	if not live(s) or s.ready():return
	var n:=stage(s)
	var i:=SITES.find(key)
	if i==0 and n==0:n=1
	elif i==1 and n==1:n=2
	elif i==4 and n==2:n=3
	elif i==2 and n in [2,3]:n+=2
	elif i==3 and n in [4,5]:
		var side:=n-4
		s.witness.history[RECORD]=[REGION,"dungeon",side]
		s.witness.progress.erase(RECORD)
		s.signal_event("dungeon",REGION,"0")
		install(l)
		l.g.trail.speech.say(l.g.trail,OUT[side],"Оркус")
		l.g.save_game()
		if s.ready():s.open()
		return
	else:
		l.g.note(HINT[n],5.)
		return
	s.witness.progress[RECORD]=n
	install(l)
	var msg:String=HINT[n]
	if n==2:msg=("На оттиске знак смены. " if choice(s) else "На оттиске знак гостя. ")+msg
	l.g.note(msg,6.)
	l.g.trail.speech.say(l.g.trail,msg,"Оркус")
	l.g.save_game()

class Art extends "res://craft24/geometry.gd":
	const JADE:=Color("448e78")
	const POOL:=Color("3e8599")
	func sentry(x:float):
		band(x,0.,.04,.22,.21,IRON,METAL,9)
		stem([Vector3(x,.23,0),Vector3(x,.71,0),Vector3(x,1.14,0)],[.248,.166,.273],JADE,TILE,10)
		stone(Vector3(x,1.252,0),Vector3(.191,.245,.186),IRON,METAL,9)
		ring(x,0,1.34,.286,1.558,.026,BRASS,METAL,9)
		rod(Vector3(x+.26,.045,.093),Vector3(x+.26,1.62,.093),.031,BEAM,WOOD,6)
		jewel(x+.26,1.686,.093,.092,BRASS)
	func model(i:int,n:int,mark:int)->Mesh:
		rng.seed=1430+i
		var sounded:=n in [3,5,7]
		match i:
			0:
				ashlar(U*.087,Vector3(.563,.097,.352),.051,STONE_GREY,STONE)
				if not sounded:sentry(-.137)
				if n==0:jewel(.16,.907,.124,.125,ROSE)
				if sounded:box(0.,.202,0.,.748,.068,.14,BEAM,WOOD)
			1:
				band(0,0,.022,.829,.236,JADE,TILE,16)
				band(0,0,.256,.729,.045,POOL,GLASS,16)
				for j in 4:
					var v:=polar(0,.307,0,.49,j*PI*.5)
					stone(v,Vector3(.178,.019,.124),JADE,CLOTH,8)
				if n>=2:
					for j in mark+1:jewel(.116*j,.321,.0,.077,BRASS)
			2:
				band(0,0,.014,.841,.041,POOL,GLASS,16)
				for sign_x:float in S:
					box(.589*sign_x,.135,0,.239,.175,1.03,STONE_GREY,TILE)
					for sign_z:float in S:
						band(.568*sign_x,.431*sign_z,.159,.059,.468,JADE,TILE,8)
						jewel(.568*sign_x,.655,.431*sign_z,.076,BRASS)
					var old:=start(Vector3(.498*sign_x,.239,0))
					if n not in [4,5,7]:frame=frame.rotated_local(Z,-sign_x*1.14)
					for j in 4:
						box(-sign_x*(.062+.124*j),0.,0.,.116,.085,.747,OAK,WOOD)
					for z:float in S:box(-sign_x*.251,-.051,.289*z,.506,.052,.059,BRONZE,METAL)
					frame=old
			3:
				ashlar(U*.383,Vector3(.524,.398,.366),.074,JADE,TILE)
				box(0.,.799,0.,1.129,.07,.852,BEAM,WOOD)
				box(0.,.848,0.,.951,.022,.674,IVORY,CLOTH)
				for j in 5:box(.14*j-.28,.867,.127*cos(j),.068,.022,.228,IRON,METAL)
				if n>=6:
					for j in mark+1:jewel(-.303+j*.147,.9,.217,.078,ROSE)
					if sounded:
						# The survivors wait by the document while the sentry
						# remains at the bell across the lowered span.
						stem([Vector3(.699,.07,.092),Vector3(.699,.575,.092),Vector3(.699,.91,.092)],[.18,.13,.174],ROSE,CLOTH,8)
						stone(Vector3(.699,1.077,.092),Vector3(.144,.17,.138),BEAM,WOOD,8)
						rod(Vector3(.699,.88,.092),Vector3(.416,.9,.026),.043,ROSE,CLOTH,6)
			4:
				for x:float in S:box(.329*x,.61,0.,.074,1.22,.084,BEAM,WOOD)
				box(0.,1.197,0.,.841,.115,.118,JADE,TILE)
				var pivot:=start(U*1.133)
				if sounded:frame=frame.rotated_local(Z,-.383)
				stem([Vector3.ZERO,-U*.178,-U*.408,-U*.488],[.079,.163,.189,.253],BRONZE,METAL,12)
				jewel(0.,-.571,0.,.083,BRASS)
				frame=pivot
				if sounded:
					sentry(-.553)
					jewel(.327,.416,.093,.109,BRASS)
		return finish()
