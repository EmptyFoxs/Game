extends "res://chronicle/forest34.gd"
const OFFER="Сесть рядом с Ивой"
const INTRO="Оставить за Ивой последний штрих"
enum {WISH=1,GIVE,ACT,END}
const SCRIPT=[
	[Vector2(-.432,-.09),Vector2(-.432,.089),Vector2(-.207,-.09),Vector2(-.207,.089)],
	[Vector2(-.121,.089),Vector2(-.121,-.079),Vector2(.012,-.079),Vector2(.068,-.043),Vector2(.009,.002),Vector2(-.121,.002),Vector2(.032,.002),Vector2(.09,.049),Vector2(.06,.089),Vector2(-.121,.089)],
	[Vector2(.166,.089),Vector2(.276,-.096),Vector2(.382,.089)],
	[Vector2(.212,.013),Vector2(.342,.013)]]
class Hand extends Node3D:
	var trail:WeakRef
	var paths:Array
	var clock:=.0
	func _ready():process_mode=Node.PROCESS_MODE_ALWAYS
	func _process(dt:float):
		var t=trail.get_ref()
		if not t or t.index!=35 or not t.mines.close_up(t):return
		var r=t.mines.room
		if r.stage!=r.ACT or r.site(t)!=get_parent():return
		if r.data.ink>=paths.size():
			set_process(false)
			r.finish_name(t)
			return
		clock+=minf(.087,dt)
		var k:int=r.data.ink
		var line:Array=paths[k]
		var weight:=clampf(clock/.122,0.,1.)
		get_node("Chalk").position=line[0].lerp(line[1],weight)
		var pen=get_node("Ink"+str(k))
		pen.show()
		pen.scale.x=maxf(.007,weight)
		get_parent().get_node("Iva/IvaHead").rotation.x=-.301-.065*sin(float(k)*.37)
		if weight>=1.:
			r.data.ink+=1
			clock=.0
func reset():
	data={"mode":0,"ink":0,"line":0,"given":0}
	stage=0
	note=""
	held=false
	drift=0.
func marker()->String:return "passage35"
func opening(_t)->int:return WISH
func validate(_t):
	for key in ["mode","given","line"]:data[key]=clampi(data[key],0,1)
	data.ink=clampi(data.ink,0,15)
	if stage==END or (stage==ACT and not data.given):stage=WISH
	if stage!=ACT:
		data.given=0
		data.ink=0
func title(_t)->String:return ["","Восьмая строка","Последний штрих","Рука Ивы","Меня зовут Ива"][stage]
func hint()->String:return "К корме старой лодки. Ива сама решит, что вписать в последнюю строку."
func coda(t)->Array:return ["Мел скрипит по доскам." if not t.choice(35) else "В свете фонаря проступили буквы.","«Я закончила. Меня зовут Ива».","Она кладёт ложку на край борта.","Собиратель больше не говорит","её голосом. В Ясном городе","пора решить судьбу стены."]
func speak(t):
	if stage==WISH:say(t,data.line)
	if stage==ACT:t.name27.say(t,"Я не отдам их снова. Пишу за себя.","Ива")
	if stage==END:t.name27.say(t,"Я закончила. Меня зовут Ива.","Ива")
func finish_name(t):
	if stage!=ACT or data.ink<15 or not data.given:return
	t.name27.signed_name=true
	t.mines.resolve(t,data.mode)
	t.g.save_game()
	t.g.hud.queue_redraw()
func press(t,key:String):
	if stage==WISH:
		if key=="collector":
			data.line=1
			say(t,1)
		elif key in ["chalk","lantern"]:
			data.mode=int(key=="lantern")
			t.mines.start(t,GIVE)
	elif stage==GIVE and key=="back":t.mines.start(t,WISH)
func can_drag()->bool:return stage==GIVE
func handle()->Vector3:return Vector3(1.104,.575,.319) if data.mode else Vector3(-1.064,.551,.322)
func goal()->Vector3:return Vector3(-.916,.708,-.362) if data.mode else Vector3(.724,.656,-.261)
func complete_drag(t):
	data.given=1
	t.mines.start(t,ACT)
func _signature(t,n,done:bool):
	var tool=t.weigh.scenery
	var hand:=Hand.new()
	hand.name="Signature"
	hand.trail=weakref(t)
	hand.paths=[]
	n.add_child(hand)
	for line in SCRIPT:
		for i in range(1,line.size()):
			var a:Vector2=line[i-1]
			var b:Vector2=line[i]
			var start:=Vector3(a.x,.463,.3+a.y)
			var end:=Vector3(b.x,.463,.3+b.y)
			var j:=hand.paths.size()
			var p:=Pieces.new()
			p.rod(Vector3.ZERO,Vector3(a.distance_to(b),0,0),.012,p.IVORY,p.CLOTH,7)
			var mark=tool.part(hand,p,"Ink"+str(j),start)
			mark.rotation.y=-a.angle_to_point(b)
			mark.visible=done or j<data.ink
			hand.paths.append([start,end])
	if done:hand.set_process(false)
	else:
		var q:=Pieces.new()
		q.rod(Vector3.ZERO,Vector3(.042,.197,-.073),.028,q.CHALK,q.CLOTH,7)
		tool.part(hand,q,"Chalk",hand.paths[mini(data.ink,hand.paths.size()-1)][0])
func _boat(t,n,mode:int,done:bool):
	var tool=t.weigh.scenery
	stern(n,tool,true)
	iva(n,Vector3(.968,.418,-.582),2.284)
	var p:=Pieces.new()
	if mode:
		var hook:=Pieces.new()
		hook.band(-1.114,-.362,.428,.028,.802,hook.BRONZE,hook.METAL)
		hook.rod(Vector3(-1.11,1.214,-.362),Vector3(-.878,1.214,-.362),.026,hook.BRASS,hook.METAL,9)
		tool.part(n,hook,"Hook")
		p._hoop(Vector3(0,.401,0),.097,.022,.022,p.BRASS)
		for y in [.0,.296]:p.band(0,0,y,.143,.056,p.BRONZE,p.METAL,10)
		for i in 4:p.band(.124*cos(i*PI*.5),.124*sin(i*PI*.5),.035,.017,.314,p.IRON,p.METAL,8)
		var obj=tool.part(n,p,"Gift",Vector3(-.916,.708,-.362) if done or stage==ACT else handle())
		_glow(obj,tool,Vector3.UP*.057,"Wick")
	elif not done and stage==GIVE:
		p.rod(Vector3(-.164,-.059,0),Vector3(.116,.06,.0),.045,p.CHALK,p.CLOTH,9)
		tool.part(n,p,"Gift",handle())
	if done or stage==ACT:_signature(t,n,done)
func setup(t,n):_boat(t,n,data.mode,false)
func outcome(t,n):_boat(t,n,t.choice(35),true)
func camera(_t)->Array:return [Vector3(.0,.653,.011),Vector3(.0,1.971,1.),6.867]
func controls(t,h,c:Vector2,w:float):
	if stage==WISH:
		caption(t,h,c,w,data.line)
		h.button("mines34_collector","Выслушать Собирателя",c+Vector2(0,171),w,false,55)
		pair(h,c,w,241,["chalk","lantern"],["Дать мел","Дать свет"])
	elif stage==GIVE:
		t.journal.fit(h,"Подвесь фонарь на крюк." if data.mode else "Подай мел Иве справа.",c,21,w,h.IVORY,h.BODY)
		guides(t,h,c,w)
	else:t.journal._lines(h,["«Я не отдам их снова.","Пишу за себя»."],c,w,21)
