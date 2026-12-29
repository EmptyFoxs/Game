extends "res://chronicle/families34.gd"

const OFFER="У замка на старой двери"
const INTRO="Испытать ключ и выслушать свидетельницу"
enum {HEAR=1,LOCK,SONG,END}
const CENTER=Vector3(.0,1.166,.554)
const ARM=.609
var cursor:=Vector2.ZERO
var angle:=0.
var ready:=false

# Alternating reliefs below the lock show the patrol in step. During
# the missing measure both figures lower their spears and the bolt lifts.
class Escapement extends Node3D:
	var gap:=2
	var step:=0
	var elapsed:=0.
	var manual:=false
	var touching:=false
	func _ready():process_mode=Node.PROCESS_MODE_ALWAYS
	func quiet()->bool:return step==gap
	func pose():
		for i in 5:
			get_node("Lit"+str(i)).visible=i==step
		for i in 2:
			var figure=get_node("Spear"+str(i))
			figure.rotation.z=((-1. if i else 1.)*1.208) if quiet() else (.162 if (step+i)%2 else -.162)
		get_node("Bolt").position.y=.233 if quiet() else 0.
	func advance():
		step=(step+1)%5
		elapsed=0.
		pose()
	func _process(dt:float):
		if manual or touching or not is_visible_in_tree():return
		elapsed+=dt
		if elapsed>(1.811 if quiet() else .738):advance()

func reset():
	stage=0
	note=""
	ready=false
	angle=0.
	data={"line":0,"manual":0,"beat":0}

func marker()->String:return "passage22"
func opening(_t)->int:return HEAR

func validate(t):
	data.line=clampi(data.line,0,1)
	data.manual=clampi(data.manual,0,1)
	data.beat=posmod(data.beat,5)
	if stage==END:stage=HEAR
	if stage>HEAR and not t.house.proof&1:stage=HEAR
	if stage==SONG and t.house.proof!=3:stage=LOCK

func title(t)->String:
	match stage:
		HEAR:return "Знакомая подпись"
		LOCK:return "Такт без шага"
		SONG:return "Когда я встану на стену"
	return "Ответ старого стража" if t.choice(22)==0 else "Знак Мела"

func hint()->String:return "Подойди к двери у костра. Посмотри, когда опускаются оба копья."
func coda(t)->Array:
	var a:=["Ты удержал тишину. Старый страж","открыл рот и сам закончил куплет."] if t.choice(22)==0 else ["Палец Мела оставил первую ноту","в пыли. Вторую вывел старый страж."]
	return a+["«Я встану на стену, когда сам","отвечу на зов».","Под ручкой метка кровельщика.","Ключ Тима открывает этот дом."]

func speak(t):
	match stage:
		HEAR:say(t,data.line)
		LOCK:t.house.say(t,"Я встану на стену, когда… Видишь? Там стёрта целая строка.","Глашатай")
		SONG:say(t,2)
		END:t.house.say(t,"Я встану на стену, когда сам отвечу на зов.","Старый страж")

func dial(t):return site(t).get_node("Escapement")
func handle()->Vector3:return CENTER+Vector3(ARM,0,0)

func grab(t,p:Vector2)->bool:
	if stage!=LOCK or p.distance_to(point(t,handle()))>65.:return false
	var movement=dial(t)
	movement.touching=true
	ready=movement.quiet()
	cursor=p
	angle=0.
	return true

func drag(t,p:Vector2):
	var hub:=point(t,CENTER)
	var delta:Vector2=p-cursor+point(t,handle())-hub
	if delta.length()<23.:return
	angle=clampf(delta.angle(),-.224,1.736)
	site(t).get_node("Key").rotation.z=-angle if ready else -minf(.139,angle)

func cancel(t):
	angle=0.
	ready=false
	if stage==LOCK and site(t)!=null:
		dial(t).touching=false
		site(t).get_node("Key").rotation.z=0.

func release(t):
	var ok:=ready and angle>=1.32
	if not ready:note="Засов ещё опущен. Жди, когда оба копья лягут."
	else:note="Доверни вправо на четверть круга. Кольцо должно оказаться внизу."
	cancel(t)
	if not ok:return
	t.house.proof|=2
	t.g.sound.play("reply")
	t.mines.start(t,SONG)

func press(t,key:String):
	match stage:
		HEAR:
			if key=="name":
				data.line=1
				t.house.proof|=1
				say(t,1)
			if key=="key":
				if not t.house.proof&1:note="Сначала дай свидетельнице опознать подпись."
				else:t.mines.start(t,LOCK)
		LOCK:
			var e=dial(t)
			if key=="manual":
				e.manual=not e.manual
				data.manual=int(e.manual)
				# Start a full phrase when switching to individual steps.
				if e.manual:
					e.step=0
					e.elapsed=0.
					e.pose()
				data.beat=e.step
				note=""
			if key=="step" and e.manual:
				e.advance()
				data.beat=e.step
				note="Тишина. Засов поднят." if e.quiet() else "Дозор проходит мимо двери."
		SONG:
			if key in ["silence","mel"] and t.house.proof==3:decide(t,int(key=="mel"))

func _plate(n,tool,t):
	var clock:=Escapement.new()
	clock.name="Escapement"
	n.add_child(clock)
	clock.manual=bool(data.manual)
	clock.gap=3 if t.choice(21)==0 else 2
	clock.step=data.beat
	var p:=Pieces.new()
	for i in 9:
		var x:float=(i-4)*.303
		p.box(x,1.221,.156,.295,2.377,.142,p.vary(p.BEAM),p.WOOD)
	for y in [.323,1.917]:
		p.box(.0,y,.259,2.79,.127,.079,p.IRON,p.METAL)
		for x in [-1.146,-.529,.529,1.146]:p.jewel(x,y,.314,.037,p.BRASS,p.METAL)
	p.box(0,1.171,.298,.667,.83,.128,p.IRON,p.METAL)
	p._hoop(Vector3(0,1.167,.38),.277,.052,.039,p.BRASS)
	p.rod(Vector3(0,1.187,.412),CENTER,.083,p.BRASS,p.METAL,12)
	var q:=Pieces.new()
	q.rod(Vector3.ZERO,Vector3(.482,0,0),.042,q.COPPER,q.METAL,12)
	q._hoop(Vector3(ARM,0,0),.164,.049,.052,q.BRASS)
	q.jewel(ARM+.114,0,.064,.039,q.PALE,q.LIGHT)
	tool.part(n,q,"Key",CENTER)
	var b:=Pieces.new()
	b.box(.0,1.397,.458,.128,.381,.109,b.BRONZE,b.METAL)
	b.box(.0,1.387,.497,.077,.099,.041,b.BRASS,b.METAL)
	tool.part(clock,b,"Bolt")
	for i in 2:
		var side:float=2*i-1
		var relic:=Pieces.new()
		relic.rod(Vector3(0,-.258,0),Vector3(0,.448,0),.027,relic.IVORY,relic.METAL,9)
		relic.rod(Vector3(0,.447,0),Vector3(0,.649,0),.068,relic.COPPER,relic.METAL,9,.002)
		tool.part(clock,relic,"Spear"+str(i),Vector3(side*1.094,1.037,.364))
	for i in 5:
		var center:=Vector3((i-2)*.426,2.136,.323)
		p._hoop(center,.116,.021,.025,p.BRASS)
		if i!=clock.gap:p.jewel(center.x,center.y,center.z,.047,p.IVORY,p.CLOTH)
		var cue:=Pieces.new()
		cue._hoop(center,.152,.041,.024,cue.CHALK)
		cue.jewel(center.x,1.941,.344,.044,cue.PALE,cue.LIGHT)
		tool.part(clock,cue,"Lit"+str(i))
	tool.part(n,p,"Lock")
	clock.pose()

func setup(t,n):
	var tool=t.weigh.scenery
	if stage==LOCK:
		_plate(n,tool,t)
		return
	porch(n,tool)
	if stage==HEAR:
		speaker(n,"courier","Woman",Vector3(-.931,.056,.092),.424)
		speaker(n,"mason","Tim",Vector3(.899,.056,.074),-.4)
		var p:=Pieces.new()
		p.box(0,.876,.229,.652,.841,.052,p.CHALK,p.CLOTH)
		for k in 5:p.box(0,.703+k*.089,.266,.489-.109*sin(k*2.),.022,.016,p.BEAM,p.WOOD)
		p.jewel(.138,.589,.279,.073,p.WINE,p.CLOTH)
		tool.part(n,p,"Signature")
	else:
		speaker(n,"guard","Elder",Vector3(-.866,.043,0),.682)
		mel(n,Vector3(1.019,.051,.189))

func outcome(t,n):
	var tool=t.weigh.scenery
	porch(n,tool)
	speaker(n,"guard","Elder",Vector3(-.969,.052,.123),.522)
	mel(n,Vector3(1.016,.049,.142))
	var p:=Pieces.new()
	p.box(0,.077,.55,1.286,.046,.775,p.CHALK,p.STONE)
	if t.choice(22)==1:
		p.band(-.158,.688,.109,.114,.019,p.EBONY,p.WOOD,11)
		p.rod(Vector3(-.06,.105,.703),Vector3(-.06,.119,.305),.029,p.BEAM,p.WOOD,7)
		p.rod(Vector3(-.06,.119,.305),Vector3(.192,.119,.343),.029,p.BEAM,p.WOOD,7)
		tool.part(n,p,"FirstNote")
	else:
		for k in 4:p.band((k-1.5)*.224,.53,.104,.071,.037,p.BRASS,p.METAL,12)
		tool.part(n,p,"Verse")

func camera(_t)->Array:
	if stage==LOCK:return [Vector3(0,1.245,.4),Vector3(0,.083,1.),6.584]
	return [Vector3(0,1.092,.053),Vector3(0,.377,1.),7.849]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	match stage:
		HEAR:
			caption(t,h,c,w,data.line)
			j._lines(h,["На краю медяка уцелели слова.","«Я встану на стену, когда…»","Ключ в руке Тима дрожит в такт","далёким шагам дозора."],c+Vector2(0,1),w,20)
			info(t,h,c,w,163)
			pair(h,c,w,242,["name","key"],["Сверить подпись","К замку"])
		LOCK:
			j._lines(h,["В паузе оба копья ложатся.","Зажми кольцо ключа в этот миг.","Поверни на четверть оборота вниз.","","Можно пройти такты по одному."],c+Vector2(0,-97),w,21)
			var hub:=point(t,CENTER)
			var tip:=point(t,handle())
			var len:=tip.distance_to(hub)
			ring(h,tip,35.)
			h.draw_arc(hub,len,.366,PI*.5,29,h.GOLD,3.,true)
			h.draw_circle(hub+Vector2.DOWN*len,8.,h.GOLD,true)
			info(t,h,c,w,135)
			if data.manual:pair(h,c,w,231,["manual","step"],["В потоке","Следующий такт"])
			else:h.button("mines34_manual","По тактам",c+Vector2(0,231),w,false,62)
		SONG:
			caption(t,h,c,w,2)
			j._lines(h,["Под ручкой видна метка Тима.","Старый страж не помнит конца песни.","Мел прижал палец к губам.","Дать стражу время или позволить","Мелу написать первую ноту?"],c+Vector2(0,6),w,20)
			pair(h,c,w,236,["silence","mel"],["Ждать","Кивнуть Мелу"])
