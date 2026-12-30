extends RefCounted

const ID:=149
const KEY:=596
const TRACE:=597
const REGION:=33
const SITES:=["pillar149_root","pillar149_roof","pillar149_shadow"]
const TITLES:=["Корни Столба","Зеркало под карнизом","Солнечная плита"]
const AFTER:=[
	"Луккезе скрепил подлинник нефритом. Гонцы несут в Склеп Хроноса приказ с целой печатью.",
	"В тени проступили обратные буквы. Луккезе вскрыл печать и оставил на площади план входа в Склеп Хроноса."
]
const HINT:=[
	"У Столба сними узор с корней и направь свет от карниза на площадь. Начни с любой стороны.",
	"Узор корней на матрице. Поверни зеркало под карнизом, чтобы луч прошёл через прорезь.",
	"Луч попал на плиту. Прижми матрицу к корням Столба.",
	"Запечатай приказ у корней или разломи печать на солнечной плите, чтобы прочесть оборот."
]

static func live(s)->bool:
	return s.active and s.current()==ID and not s.tracing and not s.oath and not s.scout and not s.receipt
static func town(l)->bool:
	return l.active and l.kind=="city" and l.region==REGION
static func stage(s)->int:
	return int(s.witness.progress.get(KEY,0))&3
static func target(s)->int:
	# The cut in the matrix depends on how the guest was received.
	# The channel filled with molten wax exposes the opposite edge.
	var mirror:bool=s.witness.history.get(592)==[18,"dungeon",1]
	if s.witness.history.get(TRACE)==[33,"dungeon",1]:mirror=not mirror
	return 4 if mirror else 2
static func angle(s)->int:
	var saved:=int(s.witness.progress.get(KEY,0))>>2
	return target(s) if stage(s)&2 and saved==0 else saved
static func here(s)->bool:
	if not live(s) or s.ready() or stage(s)&2:return false
	var l=s.g.locals
	return town(l) and l.sites.has(SITES[1]) and l.near(SITES[1])

static func locate(l)->Array[Vector2]:
	var points:Array[Vector2]=[]
	# The root is beside the actual pillar, the mirror near the temple,
	# and the shadow tablet across the square towards the market.
	for key in ["landmark","temple","market"]:
		var anchor:Vector2=l.sites[key].pos
		var best:=Vector2.INF
		var score:=INF
		for r:float in [2.7,3.6,4.7,6.2,8.]:
			for j in 16:
				var p:=anchor+Vector2.RIGHT.rotated(TAU*j/16.)*r
				if not l.valid(p,.76) or not l.clear_path(p,anchor,.23):continue
				var gap:=p.distance_squared_to(l.data.start)
				for other in l.sites:gap=minf(gap,p.distance_squared_to(l.sites[other].pos))
				for q in points:gap=minf(gap,p.distance_squared_to(q)*.2)
				if gap<4.85:continue
				var cost:=r+.18*p.length()-minf(12.,gap)*.07
				if cost>=score or l.nav.plan(l.data.start,p).is_empty():continue
				score=cost
				best=p
			if best.is_finite():break
		if not best.is_finite():
			best=l.g.saga.witness.Palms80.place(l,l.data.start,points.size()+1,points,SITES)
		points.append(best)
	return points

static func install(l):
	if not town(l):return
	var s=l.g.saga
	var result:int=s.witness.history.get(KEY,[33,"city",-1])[2]
	if result<0 and (not live(s) or s.ready()):
		for k in SITES:
			if l.sites.has(k):
				l.sites[k].node.free()
				l.sites.erase(k)
		return
	var n:=stage(s) if result<0 else 3
	var turn:=angle(s) if result<0 else target(s)
	var stamp:=n+4*turn+32*(1+result)
	var points:Array[Vector2]=[]
	if l.sites.has_all(SITES):
		if l.sites[SITES[0]].state==stamp:return
		for k in SITES:points.append(l.sites[k].pos)
	else:points=locate(l)
	for i in SITES.size():
		var k:String=SITES[i]
		var prop:MeshInstance3D
		if l.sites.has(k):prop=l.sites[k].node
		else:
			prop=MeshInstance3D.new()
			prop.name=k
			prop.position=Vector3(points[i].x,0.,points[i].y)
			prop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			prop.material_override=l.streets._material._material
			l.root.add_child(prop)
		prop.mesh=Art.new().model(i,n,turn,result)
		var title:String=TITLES[i]
		if i==0 and result==0:title="Печать Луккезе"
		if i==2 and result==1:title="План склепа"
		if i==2 and n==3 and result<0:title="Вскрыть печать"
		if i==0 and n==3 and result<0:title="Запечатать приказ"
		l.sites[k]={"key":k,"pos":points[i],"title":title,"node":prop,"state":stamp,"side":result}

static func route(l)->String:
	if not town(l) or not l.sites.has_all(SITES):return ""
	var s=l.g.saga
	if not live(s) or s.ready():return ""
	return SITES[[int(target(s)==4),1,0,2 if target(s)==4 else 0][stage(s)]]

static func remember(l,n:int):
	var s=l.g.saga
	s.witness.progress[KEY]=n
	install(l)
	l.g.note(HINT[n&3],6.)
	l.g.trail.speech.say(l.g.trail,HINT[n&3],"Луккезе")
	l.g.save_game()

static func use(l,key:String):
	if not town(l) or not l.near(key):return
	var s=l.g.saga
	if s.witness.history.has(KEY):
		l.g.note(AFTER[s.witness.history[KEY][2]],6.)
		return
	if not live(s) or s.ready():return
	var i:=SITES.find(key)
	var n:=stage(s)
	if i==1 and not n&2:
		s.witness.notice=""
		s.open()
	elif i==0 and not n&1:
		remember(l,1|n|(angle(s)<<2))
	elif n==3 and i in [0,2]:
		var side:=int(i==2)
		s.witness.history[KEY]=[REGION,"city",side]
		s.witness.progress.erase(KEY)
		s.signal_event("city",REGION,"")
		install(l)
		l.g.trail.speech.say(l.g.trail,AFTER[side],"Луккезе")
		l.g.save_game()
		if s.ready():s.open()
	else:l.g.note(HINT[n],6.)

static func act(w,s,cmd:String):
	if not here(s):return
	var a:=angle(s)
	if cmd=="fix149":
		if a==target(s):
			w.notice=""
			s.g.panel(s.return_page)
			remember(s.g.locals,stage(s)|2|(a<<2))
			return
		w.notice="Луч лёг на камень. Ищи прорезь между зубцами."
	elif cmd in ["left149","right149"]:
		a=posmod(a+(1 if cmd=="right149" else -1),6)
		w.progress[KEY]=stage(s)|(a<<2)
		w.notice=""
		install(s.g.locals)
		s.g.save_game()
	else:return
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var c:=m+Vector2(0,199)
	var r=s.reader
	r._fit(h,"Свет под карнизом",m.x,m.y+28,558,h.GOLD,h.TITLE,30)
	r._fit(h,"Направь луч между двумя нефритовыми зубцами.",m.x,m.y+63,574,h.IVORY,h.BODY,20)
	h.draw_circle(c,102.,Color("10212a"))
	h.draw_arc(c,96.,0.,TAU,48,Color("a98149"),3.)
	for i in 6:
		var ray:=Vector2.UP.rotated(i*TAU/6.)
		if target(s)==i:
			for sign_x:float in [-1.,1.]:
				var end:=c+ray*96.+ray.orthogonal()*17.*sign_x
				h.draw_line(end-ray*13.,end+ray*13.,r.JADE,10.)
		else:h.draw_circle(c+ray*96.,9.,Color("716452"))
	var v:=Vector2.UP.rotated(angle(s)*TAU/6.)
	h.draw_line(c,c+v*115.,h.GOLD,5.)
	h.draw_circle(c,18.,r.JADE)
	h.draw_line(c-v.orthogonal()*16.,c+v.orthogonal()*16.,h.IVORY,4.)
	w.button(h,m,"left149","Влево",-139,348,258)
	w.button(h,m,"right149","Вправо",139,348,258)
	w.button(h,m,"fix149","Закрепить зеркало",0,425,356,angle(s)==target(s))
	r._fit(h,w.notice,m.x,m.y+480,564,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	const JADE:=Color("47a482")
	func model(i:int,n:int,turn:int,result:int)->Mesh:
		rng.seed=1490+i
		ashlar(U*.163,Vector3(.536,.168,.427),.049,STONE_GREY,STONE)
		match i:
			0:
				band(0,0,.327,.34,.613,JADE,TILE,10)
				for j in 5:
					rod(polar(0,.61,0,.289,TAU*j/5.),polar(0,.33,0,.511,TAU*j/5.),.073,BRONZE,METAL,7)
				band(0,0,.929,.399,.063,BRASS,METAL,12)
				if n&1:box(0.,1.,0.,.573,.03,.416,IVORY,CLOTH)
				if result==0:jewel(0.,1.053,.051,.117,ROSE)
			1:
				for x:float in S:
					box(.379*x,.915,0.,.063,1.21,.085,BEAM,WOOD)
					box(.228*x,1.474,0.,.565,.083,.49,JADE,TILE)
				band(0,0,.347,.253,.197,BRONZE,METAL,8)
				var prev:=start(U*.963)
				frame=frame.rotated_local(Z,-turn*TAU/6.)
				rod(Z*-.04,Z*.062,.302,BRASS,METAL,12)
				rod(Z*.062,Z*.084,.261,IVORY if n&2 else JADE,TILE,12)
				jewel(0.,.224,.107,.066,ROSE)
				frame=prev
			2:
				box(0.,.356,0.,.972,.056,.764,JADE,TILE)
				if result==1:
					box(0.,.398,0.,.845,.027,.633,IVORY,CLOTH)
					for j in 4:box(-.25+.137*j,.423,-.15+.096*j,.191,.023,.08,IRON,METAL)
				else:
					for j in 6:
						var tip:=polar(0,.407,0,.281,TAU*j/6.)
						rod(U*.4,tip,.022,BRASS,METAL,6)
					if n&2:jewel(0.,.431,0.,.121,IVORY)
		return finish()
