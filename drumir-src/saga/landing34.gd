extends RefCounted

const ID:=68
const WORK:=272
const REGION:=7
const SITES:=["landing34_guide","landing34_rope"]
const TITLES:=["Тропа посыльного","Трос у посадочной плиты"]
const AFTER:=["Очищенная тропа","Закрытый створ"]
const REMEMBER:=["Отряд ушёл по синей тропе. У внешней стены оставили воду и носилки.","Первый отряд задержали за створом. У жёлтого троса теперь висит расписание пропуска."]
const CHECKS:=[Vector2(-4.3,2.8),Vector2(6.3,-3.)]

static func active(s)->bool:
	return s.active and s.current()==ID and not s.receipt and not s.ready() and not s.tracing

static func pending(w)->int:
	return int(w.progress.get(WORK,0))&3

static func near(s)->int:
	var l=s.g.locals
	if not l.active or l.kind!="city" or l.region!=REGION:return -1
	for i in 2:
		if l.near(SITES[i]):return i
	return -1

static func remove(l,key:String):
	if not l.sites.has(key):return
	l.sites[key].node.queue_free()
	l.sites.erase(key)

static func station(l,i:int)->Vector2:
	var landmark:Vector2=l.sites.landmark.pos
	var desired:Vector2=landmark+CHECKS[i]
	var best:=Vector2.INF
	var score:=INF
	for ring:float in [3.3,4.8,6.3,8.2,10.]:
		for j in 16:
			var point:Vector2=landmark+Vector2.RIGHT.rotated(j*TAU/16.)*ring
			if not l.valid(point,.55) or not l.clear_path(landmark,point,.355):continue
			var spacing:=INF
			for key in l.sites:
				if key!=SITES[i]:spacing=minf(spacing,point.distance_squared_to(l.sites[key].pos))
			if spacing<6.:continue
			var d:float=point.distance_squared_to(desired)
			if d<score:
				best=point
				score=d
	return best

static func install(l):
	if not l.active or l.region!=REGION or l.kind!="city":return
	var s=l.g.saga
	var selected:int=-1
	if s.witness.history.has(WORK):
		selected=s.witness.history[WORK][2]
	for i in 2:
		var show:=active(s) or selected==i
		if not show:
			remove(l,SITES[i])
			continue
		var phase:=2 if selected==i else int(bool(pending(s.witness)&(1<<i)))
		if l.sites.has(SITES[i]) and l.sites[SITES[i]].phase==phase:continue
		remove(l,SITES[i])
		var point:=station(l,i)
		if not point.is_finite():continue
		var prop:=MeshInstance3D.new()
		prop.name=SITES[i]+str(phase)
		prop.mesh=Marker.new().build(i,phase)
		prop.material_override=l.streets._material._material
		prop.position=Vector3(point.x,0.,point.y)
		prop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(prop)
		l.sites[SITES[i]]={"key":SITES[i],"title":AFTER[i] if phase==2 else TITLES[i],"pos":point,"node":prop,"phase":phase}

static func opened(l,key:String)->bool:
	if not key in SITES:return false
	if not l.near(key):return true
	var s=l.g.saga
	var i:=SITES.find(key)
	if l.sites[key].phase==2:
		l.g.note(REMEMBER[i],4.)
	elif active(s):
		s.open()
		l.g.trail.speech.say(l.g.trail,
			"Тут прошла семья, перечисленная Оксаной. Они знают обход." if i==0 else "Трос сменили по караульной книге. Отсюда можно прикрыть плиту.",
			"Алексей")
	return true

static func act(s,key:String):
	if not active(s):return
	var i:=near(s)
	if i<0:return
	var w=s.witness
	if key=="check":
		w.progress[WORK]=pending(w)|(1<<i)
	elif key=="send" and pending(w)&(1<<i):
		w.history[WORK]=[REGION,"city",i]
		w.progress.erase(WORK)
		s.signal_event("landmark",REGION,"")
	else:return
	install(s.g.locals)
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(h,s,p:Vector2):
	var i:=near(s)
	if i<0:return
	var seen:=bool(pending(s.witness)&(1<<i))
	var mid:=p+Vector2(329,0)
	var guide:bool=s.traces.get(67,-1)==0
	var caption:String=["На песке видны следы семей из списка Оксаны. Дорога огибает плиту и выводит к колодцу." if guide else "По краям свежие следы. Через обход можно вывести людей с плиты.","У стойки новый трос. Караульный может задержать следующий отряд у створок."][i]
	s.reader._fit(h,TITLES[i],mid.x,p.y+44,600,h.GOLD,h.TITLE,29)
	s.reader._paragraph(h,caption+"\n"+(["Тропа свободна. Передай Алексею маршрут.","Трос держится. Можно передать сигнал караулу."][i] if seen else "Сначала проверь проход. Решение можно принять после осмотра обоих путей."),p+Vector2(45,94),568,204)
	s.plaza.button(h,mid,"landing_check","Проверить обход" if i==0 else "Проверить натяжение",0,276,442.,not seen)
	if seen:s.plaza.button(h,mid,"landing_send","Провести людей" if i==0 else "Дать сигнал дозору",0,366,442.,true)

class Marker extends "res://wild/places/atelier.gd":
	func build(i:int,phase:int)->Mesh:
		rng.seed=680+i
		for side:float in S:
			box(side*.48,.49,0,.13,.99,.16,BEAM,WOOD)
			band(side*.48,0,.93,.102,.078,BRASS,METAL,8)
		if i==0:
			for n in range(1,5 if phase else 3):
				box(sin(n)*.39,.035,n*.37,.3,.069,.09,BRASS,STONE)
			flag(-.48,1.05,0,.52,.57,WATER_BLUE)
			if phase==2:barrel(.8,.06,.27,.8)
		else:
			var high:=.92 if phase else .37
			rod(Vector3(-.47,.93,0),Vector3(0,high,-.03),.051,IVORY,WOOD,7)
			rod(Vector3(0,high,-.03),Vector3(.47,.93,0),.051,IVORY,WOOD,7)
			if phase==2:flag(.48,1.09,0,.57,.62,BRASS)
		return finish()
