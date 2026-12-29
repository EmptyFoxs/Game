extends RefCounted
# The first siege reward and the flight are independent. A loss drops
# armed ropes and live actors with their battlefield, but not our plan.
const Menu=preload("res://saga/watch16.gd")
const POST:="wing56_saddles"
const AT:=Vector2(4.18,4.04)
const LEFT:=Vector2(-5.42,-10.37)
const RIGHT:=Vector2(5.42,-10.37)
const HOOK:=Vector2(2.81,-4.68)
const TITLES:=["Два голоса","Медная сеть"]
const LORE:=[
	"Мать расправила крылья. «Ещё раз», — попросил Лаит. Из гнезда ответили два коротких свиста. Больше вожатые не понадобились.",
	"В сети нашли осколок. «Отнеси Доку», — попросил Лаит. «А ты?» Драконица подставила спину. «Я обещал её детям, что вернусь с ней»."]

# Only a locked plan and the settled battle travel through the save.
var way:=-1
var captured:=false
var helped:=false
var intact:=false
var pips:=0
var wings:Array=[]
var stage:=0
var flight:=0.
var struck:=0
var flying:MeshInstance3D
var pins:Array=[]
var tip_wait:=.0

func _clear():
	pips=0
	stage=0
	flight=0.
	struck=0
	tip_wait=0.
	flying=null
	pins.clear()
	wings.clear()

func reset():
	_clear()
	way=-1
	captured=false
	helped=false
	intact=false

func write(cfg):
	cfg.set_value("saga","wing56",[way,captured,helped,intact])

func read_save(s,cfg):
	reset()
	if s.current()!=56 or s.receipt or not s.field.step:return
	var a=cfg.get_value("saga","wing56",[])
	if not a is Array or a.size()!=4 or not a[0] is int or a[0] not in [0,1]:return
	way=a[0]
	captured=is_same(a[1],true)
	helped=captured and is_same(a[2],true)
	intact=captured and is_same(a[3],true)

func echo(s)->String:
	var words:="Док держит костяную трубку. «Сперва проверим броню на звон»." if s.field.choice[56]==0 else "Док принёс осколок из сети. «Проверим, как его переварят»."
	if s.traces.get(56)==0:words+=" Из башни отвечают."
	elif s.traces.get(56)==1:words+=" Рога умолкли."
	return words

func active(s)->bool:return s.current()==56 and s.field.playing(s)
func blocked(s)->bool:return active(s) and (captured or way<0)
func live(b)->bool:
	return b.active and b.region==19 and b.defending and not b._ended and way>=0 and not captured and active(b.g.saga)

func begin(s):
	s.g.locals.refresh_speaker()
	install(s.g.locals)
	s.g.note(hint(s),4.)

func victory(s):
	var b=s.g.siege
	if captured or not b.active or not b.won or not b.defending or b.region!=19:return
	# A political defense can have started without briefing the scout.
	# The player can still select a ground crew on the square.
	captured=true
	helped=way>=0 and stage>=2
	intact=b.gate_hp>0.
	if way<0:way=0 if s.deeds.get(55)!=1 else 1
	flying=null
	pins.clear()

func route(l)->String:
	if l.g.in_city:return "gate"
	if l.w.active:return "door"
	if l.kind=="siege":return "battle"
	if l.annex:return "backdoor"
	if l.region!=19 or l.kind!="city":return "exit"
	return POST if way<0 or captured else "companion"

func hint(_s)->String:
	if captured:return "Крылья  ·  вернуться к седлу"
	if way<0:return "Последний караул  ·  седло"
	return "К Лаиту  ·  два рога" if way==0 else "К Лаиту  ·  сеть у стены"

func brief(s)->String:
	if way==0:
		var name:="левого" if first(s)==0 else "правого"
		return "«Начни с "+name+" рога. Нажми у круга и повтори на другом фланге. По звуку мать отыщет предводителя. Если я нужен, зови». После боя вернись к седлу."
	return "«Натяни сеть у крюка. Встань в круг, пока враг не выстрелит по тебе. Сеть отобьёт ядро в их строй. Мать уйдёт за стену, я прикрою». После боя вернись к седлу."

func install(l):
	if not l.active or l.region!=19 or l.kind!="city":return
	var s=l.g.saga
	var done:int=s.field.choice.get(56,-1)
	if not active(s) and done<0:
		if l.sites.has(POST):
			if l.target==POST:l.stop()
			s.field.cup._clear(l,POST)
		return
	var trail:int=s.traces.get(56,s.decision)
	var rev:=[way,captured,done,trail,s.deeds.get(55,-1)]
	if l.sites.get(POST,{}).get("rev")==rev:return
	var title:String=TITLES[done] if done>=0 else ("Взлёт матери" if captured else "Пустое седло")
	s.field.cup._prop(l,POST,title,AT,Vector2.ZERO,Art.new().saddle(way if done<0 else done,done>=0,trail,rev[4]))
	l.sites[POST].rev=rev

func use(l,k:String)->bool:
	if k!=POST or not l.near(POST) or l.region!=19 or l.kind!="city":return false
	var s=l.g.saga
	if s.field.choice.has(56):s.g.note(LORE[s.field.choice[56]],5.)
	elif active(s):
		s.open()
		s.g.trail.speech.say(s.g.trail,"Отпусти повод. Она просит дать ей выбрать высоту." if captured else "Я думал, она боится взлететь. Она боится вернуться одна.","Лаит")
	return true

func near(s)->bool:
	var l=s.g.locals
	return l.active and l.region==19 and l.kind=="city" and l.near(POST)

func act(s,k:String):
	var f=s.field
	if k=="map":
		f.briar.preview(s)
		return
	if k=="battle" and not captured:
		f.reset()
		install(s.g.locals)
		s._locate()
		s.g.save_game()
		s.g.panel("")
		return
	if not near(s):return
	if k in ["sound","net"] and not captured:
		way=int(k=="net")
		install(s.g.locals)
		s.g.locals.refresh_speaker()
		s.g.save_game()
		s.g.panel("")
		s.g.note(hint(s),4.)
	elif captured and k=="loose":
		f.choice[56]=way
		f.reset()
		s._resolve()
		install(s.g.locals)

func draw(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var words:="В Мёртвых землях на площади Последнего караула лежит седло. Выбери у него снаряжение, затем найди Лаита."
	var title:=hint(s)
	if captured:
		words="Осада позади. Вернись к седлу в Последнем карауле."
		if near(s):
			title="Лаит  ·  отпусти повод"
			words="Ворота устояли. " if intact else "У пролома уже собирают раненых. "
			if helped:words+=("«Слышал? Она сама подхватила вторую ноту». " if way==0 else "«Лови! Это всё, что осталось от их ядра». ")
			else:words+=("Рога остались внизу. Седой солдат свистит за двоих. " if way==0 else "Из сети вяжут перевязь для перебитого крыла. ")
			words+="Мать разжимает зубы. «Дай мне самой выбрать высоту»."
			Menu.button(h,m,"loose","Отпустить повод",0,349)
	elif near(s):
		title="Лаит  ·  слепой полёт"
		words="«Я думал, она боится взлететь. Она боится вернуться одна». "
		words+=["Бубенец на уздечке дрогнул.","На крыле шуршит шёлк.",""][posmod(s.deeds.get(55,-1),3)]
		words+=" Проведи её по звуку рогов или поймай снаряд в сеть."
		Menu.button(h,m,"sound","Два рога",-148,277)
		Menu.button(h,m,"net","Натянуть сеть",148,277)
	elif way>=0:words=brief(s)
	s.reader._fit(h,title,m.x,p.y+37,610,h.HIGHLIGHT,h.TITLE,28)
	s.reader._paragraph(h,words,p+Vector2(34,64),590,178)
	Menu.button(h,m,"resume","К герою",-201,176,416,false)
	if s.g.wild.active and not s.g.wild.danger():Menu.button(h,m,"map","К цели",-14,166,416)
	if not captured:Menu.button(h,m,"battle","Обычный путь",186,218,416,false)

func first(s)->int:return 1 if s.deeds.get(55)==1 else 0

func _post(s)->int:
	return first(s)^int(stage==1) if way==0 else 2

func aim(s)->Vector2:return [LEFT,RIGHT,HOOK][_post(s)]
func reach(s)->float:
	# Hide lining cushions the sound, the decoy buys room for a broader net.
	return 2.84 if s.traces.get(55)==way else 2.18

func deploy(b):
	_clear()
	if not live(b):return
	var s=b.g.saga
	for j in ([0,1] if way==0 else [2]):
		var pos:Vector2=[LEFT,RIGHT,HOOK][j]
		var part=b.fort._piece(Art.new().instrument(j,false),pos,"Wing56_"+str(j))
		pins.append(part)
		if j==2:part.rotation.y=PI*.5
	b.g.note("Выбери рог по кругу. Нужны два сигнала." if way==0 else "Взведи сеть и прими залп в круге.",3.6)
	if s.decision==1:b.barrage_wait+=1.6

func _near(b)->bool:
	return b.hero_pos().distance_to(aim(b.g.saga))<=reach(b.g.saga)

func order(b):
	if not live(b) or stage>=2 or (way==1 and b.phase==2):return
	var s=b.g.saga
	var pos:=aim(s)
	if not _near(b):
		b.g.locals.walk(pos)
		return
	if way==1 and stage>0:return
	var n:=_post(s)
	pins[n if way==0 else 0].mesh=Art.new().instrument(n,true)
	stage+=1
	b.g.sound.play("signal" if stage==1 else "reply")
	b.g.ring(pos,3.1,b.GREEN,.86)
	tip_wait=.0
	if way==1:
		b.g.note("Останься в круге и прикрой сеть",2.4)
		return
	if stage==1:b.g.note("Первый голос. Теперь другой рог.",2.6)
	else:
		b.g.note("Она услышала. Держи знамя!",2.8)
		flight=-1.

# Redirect the same enemy missile, preserving its mesh and its current
# position. It enters the siege's ordinary allied splash/stun code on impact.
func rebound(b,shot:Dictionary)->bool:
	if not live(b) or way!=1 or stage!=1 or not shot.enemy:return false
	var s=b.g.saga
	if shot.target.distance_to(HOOK)>reach(s):return false
	var target:Dictionary={}
	var best:=-INF
	for enemy in b.g.foes:
		if enemy.dead:continue
		var pos:Vector2=b._pos(enemy)
		var value:=0.
		if enemy.get("sapper",false):value+=10.
		if enemy.kind=="boss":value+=6.
		if value>best:
			best=value
			target=enemy
	if target.is_empty():return false
	shot.marker.queue_free()
	shot.enemy=false
	shot.start=shot.node.position
	shot.target=b._pos(target)
	shot.end=b.g.floor_pos(shot.target,.09)
	shot.radius=4.24 if s.field.choice.get(55)==1 else 3.62
	shot.time=.0
	shot.duration=.71
	shot.watchtower=(115. if s.decision==1 else 94.)*b._scale
	b.g.ring(HOOK,3.2,b.AMBER,.8)
	b.g.sound.play("parry")
	b.g.note("Отбили ядро! Смотри за стену.",2.7)
	stage=2
	pips=1
	return true

func tick(b,dt:float):
	if not live(b):return
	var s=b.g.saga
	if stage<2:
		if way==1 and b.phase==2:return
		tip_wait-=dt
		if tip_wait<=0:
			b.g.ring(aim(s),reach(s),b.GREEN,.92)
			tip_wait=1.12
		return
	if way!=0 or flight==0.:return
	if flight<0.:
		if b.phase==0:return
		if b.captain.is_empty() or b.captain.dead:
			flight=0.
			return
		flight=1.68
		flying=b.fort._piece(Art.new().flight(),Vector2.ZERO,"Wing56_dragon")
		for d:float in [-1.,1.]:
			var span:=MeshInstance3D.new()
			span.mesh=Art.new().membrane(d)
			span.material_override=b.fort.material
			span.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			span.position=Vector3(d*.248,0.,.277)
			flying.add_child(span)
			wings.append(span)
		b.g.sound.play("echo")
	flight=maxf(0.,flight-dt)
	var x:float=b._pos(b.captain).x
	var z:float=b._pos(b.captain).y
	var t:=1.-flight/1.68
	var d:=1. if first(s)==0 else -1.
	var here_x:=x+(t-.5)*24.*d
	flying.position=Vector3(here_x,2.21+12.*(t-.5)*(t-.5),z)
	flying.rotation.y=PI*.5*d
	flying.rotation.x=(.5-t)*.74
	for j in 2:wings[j].rotation.z=(2.*j-1.)*(.13-.47*sin(t*TAU*1.7))
	if t>=.5 and pips==0:
		pips=1
		var radius:=3.65 if s.field.choice.get(55)==0 else 2.92
		b.g.ring(Vector2(x,z),radius,b.GREEN,.72)
		for f in b.g.foes:
			if f.dead or b._pos(f).distance_to(Vector2(x,z))>radius:continue
			f.stun=maxf(f.stun,3.74 if s.decision==0 else 2.18)
			f.wind=0.
			b._wound(f,48.*b._scale)
			struck+=1
	if flight==0.:
		flying.queue_free()
		flying=null
		wings.clear()

func minimap(b,h,center:Vector2,scale:float):
	if not live(b) or stage>=2 or (way==1 and b.phase==2):return
	for pin in pins:
		var pos:Vector2=b.g.xz(pin.position)
		var c:=center+pos*scale
		var main:=pos.is_equal_approx(aim(b.g.saga))
		h.draw_circle(c,8. if main else 5.,Color("09202c"))
		h.gem(c,6. if main else 4.,b.GREEN if main else b.AMBER)

func paint(b,h):
	if not live(b) or stage>=2 or (way==1 and b.phase==2):return
	var label:="К крюку" if way==1 else ("К левому рогу" if _post(b.g.saga)==0 else "К правому рогу")
	var close:=_near(b)
	if close:
		if way==0:label="Трубить  %d / 2"%(stage+1)
		elif stage==0:label="Взвести сеть"
		else:label="Жди залп  ·  %d"%ceili(maxf(0.,b.barrage_wait))
	var p:=Vector2(360.,208.)
	h.button("siege_wing56",label,p,252,close,64.)

class Art extends "res://craft24/geometry.gd":
	const SEA=Color("74d1bd")
	const HIDE=Color("5c3045")
	const BONE=Color("cebf96")

	func _horn(x:float,y:float,d:float):
		var root:=Vector3(x,y,0)
		stem([root,root+X*d*.169+U*.08,root+X*d*.332+U*.239,root+X*d*.43+U*.47,root+X*d*.42+U*.78],[.043,.048,.078,.14,.244],BONE,STONE,11,.05)
		band(x+.42*d,0,y+.78,.256,.051,BRASS,METAL,11)
		band(x+.42*d,0,y+.81,.208,.018,SOOT,METAL,11)
		rod(root,root-X*d*.143,.041,BRASS,METAL,7)

	func _sling(at:Vector3,taut:bool):
		var weak:=.051 if taut else .47
		for d:float in S:
			var arm:=at+X*d*.81
			rod(arm,arm+U*1.55,.062,BEAM,WOOD,7)
			jewel(arm.x,arm.y+1.61,arm.z,.088,BRASS,METAL)
		for i in 8:
			for j in 7:
				var p:=(i-3.5)*.228
				var q:=(j-3.5)*.228
				var base:=at+U*1.37
				var a:=base+Vector3(p,-weak*(1.-p*p/.64)-.38*(1.-q*q/.64),q*.66)
				var z:=q+.228
				var b:=base+Vector3(p,-weak*(1.-p*p/.64)-.38*(1.-z*z/.64),z*.66)
				rod(a,b,.018,BRASS if taut else BEAM,WOOD,5)
				rod(at+Vector3(a.z*1.49,a.y-at.y,a.x*.67),at+Vector3(b.z*1.49,b.y-at.y,b.x*.67),.018,BRONZE,WOOD,5)

	func instrument(j:int,used:bool)->Mesh:
		rng.seed=5604+j
		if j==2:
			_sling(Vector3.ZERO,used)
		else:
			band(0,0,.109,.327,.2,BRONZE,METAL,10)
			rod(Vector3.ZERO,U*1.11,.086,OAK,WOOD,7)
			for k in j+1:flag(-.152,1.21-k*.41,0,.393,.298,SEA if used else ROSE)
			_horn(0,1.03,1. if j==0 else -1.)
		ring(0,0,.058,.82,.061,.76,SEA if used else BRASS,METAL,17)
		return finish()

	func saddle(way:int,done:bool,trace:int,guide:int)->Mesh:
		rng.seed=5620
		for d:float in S:
			for j:float in S:
				rod(Vector3(d*.54,0,.353*j),Vector3(d*.216,1.08,.339*j),.05,OAK,WOOD,6)
			rod(Vector3(d*.365,.602,-.47),Vector3(d*.365,.602,.47),.051,BEAM,WOOD,6)
		if not done:
			for j in 10:
				var at:=(j-5)*.126
				stem([Vector3(-.637,.51,at),Vector3(-.351,.88,at),Vector3(0,1.03,at),Vector3(.351,.88,at),Vector3(.637,.51,at)],[.073,.116,.133,.116,.073],HIDE if j in range(1,9) else BRONZE,CLOTH,7)
			if guide==0:jewel(.563,.582,.553,.167,BRASS,METAL)
			if guide==1:flag(.42,.92,.56,.396,.589,SEA)
		elif way==0:
			for d:float in S:_horn(.048*d,.931,d)
		else:
			_sling(Vector3.ZERO,true)
			stone(U*1.053,Vector3(.286,.344,.315),IRON,METAL,9,.095)
		if trace==0:
			for d:float in S:stem([Vector3(d*.49,.187,.462),Vector3(d*.672,.59,.452),Vector3(d*.822,.741,.45)],[.032,.119,.003],IVORY,CLOTH,7)
		elif trace==1:
			for d:float in S:box(d*.212,.168,.517,.31,.282,.236,BRONZE,METAL)
		return finish()

	func flight()->Mesh:
		rng.seed=5612
		var c:=Vector3.ZERO
		stone(c,Vector3(.374,.31,.683),HIDE,CLOTH,9,.02)
		stem([Z*.304,Z*.718+U*.214,Z*1.1+U*.218],[.311,.19,.144],HIDE,CLOTH,9)
		stone(Z*1.168+U*.188,Vector3(.276,.223,.307),BONE,STONE,8)
		stone(Z*1.436+U*.14,Vector3(.17,.122,.214),BONE,STONE,7)
		for d:float in S:
			stem([Z*1.11+U*.243+X*d*.186,Z*.929+U*.482+X*d*.315,Z*.724+U*.63+X*d*.45],[.096,.047,.004],BONE,STONE,7)
			stem([X*d*.217-Z*.31,X*d*.348-U*.326-Z*.55,X*d*.353-U*.36-Z*.95],[.123,.088,.037],HIDE,CLOTH,7)
		stem([-Z*.485,-Z*.97-U*.07,-Z*1.42+X*.147,-Z*1.73+X*.082+U*.29],[.24,.131,.084,.006],HIDE,CLOTH,9)
		return finish()

	func membrane(d:float)->Mesh:
		rng.seed=5614
		var root:=Vector3.ZERO
		var knuckle:=X*d*.942+Z*.447+U*.37
		rod(root,knuckle,.14,HIDE,CLOTH,8,.089)
		var prev:=root-Z*.782
		face([knuckle,root,prev],HIDE,CLOTH)
		face([knuckle,prev,root],HIDE,CLOTH)
		for k in 5:
			var edge:=X*d*(.732+k*.329)-Z*(1.397-k*.34)+U*(.13-.102*k)
			face([knuckle,prev,edge],ROSE if k%2 else HIDE,CLOTH)
			face([knuckle,edge,prev],HIDE,CLOTH)
			rod(knuckle,edge,.046,BONE,STONE,6,.005)
			prev=edge
		return finish()
