extends RefCounted

# A field investigation and the vow are independent decisions. The next
# book still reads the original answer to the vow, never the route here.
const CASE=232
const Job=preload("res://saga/night34.gd")
const SAY="Я велела вынести его трон. Думала, перестану ждать шагов. А ночью в пустом зале кто-то попросил меня назвать цену."
const PRICE="Жертва — Лаит. Руата просит у Ллос жизнь погибшего князя."
const WHISPER=16
const COPY=64
const STONE=Vector2(1.16,.50)
const VEILS=[Vector2(-1.33,3.14),Vector2(1.31,3.14)]
const END=["Оборванная клятва","Письмо Первожрецу"]
const AFTER=["На ткани след ладони. Руата, опустив руку, впервые произнесла имя князя вслух.","Слова на алтаре перечёркнуты. Между двумя обрывками шёлка белеет клочок записки для Лаита."]
const TRACE=["Гнездо перстня","Оттиск под клятвой"]
const RETOLD=["Родные князя забрали кольцо. В камне остался бледный ободок.","На красном воске видны две половины одного герба. Руата клялась здесь."]
const LINES=["«Отдай мне Лаита…»","«…и верну тебе князя»."]

static func shield(s)->int:return s.field.choice.get(57,-1)
static func order(s)->int:return int(shield(s)==1)
static func curb(s)->int:return 1+posmod(shield(s),3)
static func cipher(s)->int:return 1+posmod(s.traces.get(57,-1)+2,4)
static func part(s,phase:int)->int:return order(s)^int(phase==WHISPER+1)
static func primer(s)->String:
	match shield(s):
		0:return "Цельный воротник ловит голос у левой скамьи. На воске — одна риска после нуля."
		1:return "Составная броня отзывается справа. На воске — две риски после нуля."
	return "Под левой скамьёй осталась чаша. На воске — три риски после нуля."

static func read(w)->int:
	var n:int=w.progress.get(CASE,0)
	return n if (n>=COPY and n<COPY+32) or n in [WHISPER,WHISPER+1,WHISPER+2] else 0

static func evidence(w,s)->String:
	if s.tracing:return "На площади отведи княжеский перстень от скола по борозде."
	var n:=read(w)
	if n in [WHISPER,WHISPER+1]:
		return "Подойди к "+("левой" if part(s,n)==0 else "правой")+" скамье. Посмотри через обод на алтарь и задержись."
	if n==WHISPER+2:return "Обе половины клятвы слышны. Подойди к ткани у алтаря."
	if n>=COPY:return "На ткани у алтаря совмещай половины печати, пока буквы не совпадут."
	return "В храме подойди к ткани напротив пустого места. Руата ждёт у алтаря."

static func add(w,l,root:Node3D,result:int):
	var s=l.g.saga
	if result<0:
		var queen=l.g.castbook.spawn(root,"Руата",Vector2(-1.22,-.63)-STONE)
		queen.name="Ruata"
		queen.rotation.y=.43
		var finder:=MeshInstance3D.new()
		finder.name="Whispers"
		finder.material_override=root.material_override
		finder.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		finder.position=-root.position
		root.add_child(finder)
		refresh(w,s,root)
	elif s.answers.size()>58:
		var line:=MeshInstance3D.new()
		line.name="Vow"
		line.mesh=Art.new().thread(s.answers[58],s.traces.get(58,-1))
		line.material_override=root.material_override
		line.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(line)

static func refresh(w,s,node:Node3D):
	var n:=read(w)
	var rings:MeshInstance3D=node.get_node("Whispers")
	rings.mesh=Art.new().listening(n,order(s),s.traces.get(57,-1))
	rings.set_meta("eye",.0)

static func tick(l,p:Vector2,dt:float):
	var s=l.g.saga
	var w=s.witness
	if not l.sites.has(w.SITE) or l.sites[w.SITE].case_id!=CASE or not s.active or s.receipt or s.ready() or s.tracing:return
	var n:=read(w)
	if n not in [WHISPER,WHISPER+1] or l.g.hp<=0.:return
	var node:Node3D=l.sites[w.SITE].node
	var rings=node.get_node_or_null("Whispers")
	if not rings:return
	var which:=part(s,n)
	var at:Vector2=VEILS[which]
	# Direction is recovered from movement on the real floor. A hurried
	# pass or looking back at the entrance cannot register a phrase.
	var distance:=p.distance_to(at)
	var sight:=p.direction_to(l.sites.temple.pos)
	var facing:float=sight.dot(l.g.face)
	var aligned:=distance<.83 and facing>.48
	var held:=float(rings.get_meta("eye",.0))+dt if aligned else 0.
	rings.set_meta("eye",held)
	if distance<.76 and facing<.38 and not rings.get_meta("turn",false):
		l.g.note("Здесь слышно дыхание. Повернись к алтарю.",3.1)
		rings.set_meta("turn",true)
	if held<.3:return
	w.progress[CASE]=n+1
	w.notice=""
	refresh(w,s,node)
	l.g.note(LINES[which]+"  "+("К ткани у алтаря" if n>WHISPER else "К другой скамье"),5.)
	l.g.trail.speech.say(l.g.trail,LINES[which],"Ллос")
	l.g.save_game()

static func act(w,s,cmd:String):
	if not w.here(s) or s.g.hp<=0.:return
	var n:=read(w)
	w.notice=""
	if cmd=="change":
		n=0
	elif n==0:
		if cmd=="hear":n=WHISPER
		elif cmd=="wax":n=COPY
		else:return
	elif n<COPY:
		if cmd!="repeat":return
		if n!=WHISPER+2:
			w.notice="Слышна лишь часть клятвы." if n==WHISPER+1 else "У алтаря голос тонет в шелесте."
			return
		Job.close(w,s,0)
		return
	else:
		match cmd:
			"slip":n=(n&~3)|((n+1)&3)
			"press":n=(n&~12)|((n+4)&12)
			"reverse":n^=16
			"read":
				if n==COPY+16+curb(s)+4*(cipher(s)-1):
					Job.close(w,s,1)
					return
				w.notice="Печать читается с изнанки." if not n&16 else "Штрихи расходятся. Совмести обе пары."
			_:return
	w.progress[CASE]=n
	refresh(w,s,s.g.locals.sites[w.SITE].node)
	s.g.save_game()
	if n==WHISPER:
		s.g.panel("")
		s.g.note(evidence(w,s),5.)
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var n:=read(w)
	var m:=p+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Цена пустого места",m.x,m.y+36,586,h.GOLD,h.TITLE,33)
	var cue:=""
	if n==0:
		r._paragraph(h,SAY,p+Vector2(34,68),590,117)
		r._paragraph(h,primer(s),p+Vector2(34,205),590,100)
		w.button(h,m,"hear","Слушать у скамей",-147,356,276)
		w.button(h,m,"wax","Собрать оттиск",147,356,276)
		cue="Оба пути оставляют решение за тобой."
	elif n<COPY:
		r._paragraph(h,evidence(w,s),p+Vector2(34,73),592,95)
		for j in 2:
			var heard:=n==WHISPER+2 or (n==WHISPER+1 and order(s)==j)
			r._fit(h,LINES[j] if heard else "…",m.x,m.y+194+j*53,585,h.IVORY if heard else h.BRASS,h.TITLE,28)
		w.button(h,m,"change","Другой путь",-146,350)
		w.button(h,m,"repeat","Назвать цену",146,350)
		cue="Боковые кольца у прохода собирают голос."
	else:
		var x:=n&3
		var y:=(n>>2)&3
		var flip:=bool(n&16)
		r._paragraph(h,"Совмести золотые надрезы кольца с синими кромками на воске. Буквы должны читаться с изнанки.",p+Vector2(34,69),591,91)
		for j in 4:
			var a:=m+Vector2(-58+j*39,212)
			var b:=m+Vector2(-104,-58+212+j*39)
			h.draw_circle(a+Vector2(0,-24),6,r.JADE if j==curb(s) else h.BRASS)
			h.draw_circle(b+Vector2(24,0),6,r.JADE if j==cipher(s)-1 else h.BRASS)
			if j==x:h.gem(a,9,h.GOLD)
			if j==y:h.gem(b,9,h.GOLD)
		h.words("ЛЛОС" if flip else "СОЛЛ",m+Vector2(118,216),24,h.IVORY,h.TITLE)
		for j in 3:w.button(h,m,["slip","press","reverse"][j],["Вправо","Вниз","Изнанка"][j],(j-1)*193,301,181)
		w.button(h,m,"change","Другой путь",-146,378)
		w.button(h,m,"read","Читать",146,378,278,true)
		cue="Крайние зарубки ведут обратно к началу."
	r._fit(h,cue if w.notice=="" else w.notice,m.x,m.y+437,593,h.GOLD,h.BODY,19)

class Art extends "res://wild/places/atelier.gd":
	func rim(x:float,y:float,z:float,r:float,c:Color):
		for j in 20:
			var a:=j*TAU/20.
			var b:=(j+1)*TAU/20.
			rod(Vector3(x+cos(a)*r,y+sin(a)*r,z),Vector3(x+cos(b)*r,y+sin(b)*r,z),.032,c,METAL,6)

	func veil(result:int):
		for x in S:
			band(x*.522,0.,0.,.114,.158,BRONZE,METAL,9)
			rod(Vector3(x*.522,.12,0),Vector3(x*.522,1.68,0),.034,IRON,METAL,8)
			jewel(x*.522,1.698,0.,.086,ROSE,GLASS)
		rod(Vector3(-.522,1.58,0.),Vector3(.522,1.58,0.),.042,BRONZE,METAL,8)
		for i in 9:
			var x:=float(i-4)*.111
			var h:=.93-.034*absf(i-4)
			if result==0:h*=.61
			box(x,1.55-h*.5,.015*cos(i*PI*.53),.116,h,.046,PINE if result==1 else Color("5c336d"),CLOTH)
			for j in 2:box(x,1.54-h+.065*j,.022+.015*cos(i*PI*.53),.117,.026,.051,BRASS,METAL)
		if result==1:
			band(.0,.0,.0,.46,.295,STONE_GREY,STONE,8)
			band(0.,0.,.295,.397,.075,ROSE,CLOTH,10)
		else:rim(0.,1.09,.064,.201,BRASS)
		return finish()

	func listening(n:int,first:int,trace:int):
		for j in 2:
			var side:=float(2*j-1)
			var x:=side*1.72
			var active:=n==16+(j^first)
			var colour:=IVORY if active else BRONZE
			rod(Vector3(x,.0,2.688),Vector3(x,1.176,2.688),.046,IRON,METAL,9)
			rim(x,1.26,2.688,.293,colour)
			for i in 6:
				var p:=Vector3(x+cos(i*TAU/6.)*.28,1.26+sin(i*TAU/6.)*.28,2.688)
				rod(p,Vector3(x,1.26,2.688),.014,colour,METAL)
			if active:
				for k in 8:
					var p:=Vector2(x-side*.39,3.14)+Vector2.from_angle(k*TAU/8.)*.45
					band(p.x,p.y,.02,.05,.043,BRASS,METAL,7)
			if trace==0:box(x,.17,2.722,.183,.245,.084,IRON,METAL)
			elif trace==1:jewel(x,1.26,2.688,.068,WATER_BLUE,GLASS)
		return finish()

	func thread(vow:int,trail:int):
		if vow==0:
			for j in 3:
				var start58:=Vector3(-.45+.13*j,1.41,.057)
				rod(start58,start58+Vector3(.242,-1.232,.33+.086*j),.018,IVORY,CLOTH)
		else:
			box(0.,1.07,.072,.363,.303,.044,IVORY,CLOTH)
			band(.0,.14,.0,.136,.335,ROSE,CLOTH,8)
			for j in 3:box(.0,1.015+.052*j,.103,.247,.014,.02,IRON,METAL)
		if trail==0:rim(.426,.343,.24,.146,BRASS)
		elif trail==1:box(.426,.273,.24,.277,.362,.211,ROSE,CLOTH)
		return finish()

	func stone(pending:bool,trail:int):
		box(0.,.183,.0,1.55,.362,.974,STONE_GREY,STONE)
		box(.0,.477,-.13,1.20,.223,.667,SOOT,STONE)
		box(.0,.623,-.178,.89,.067,.452,BRONZE,METAL)
		for side in S:
			rod(Vector3(.491*side,.583,-.11),Vector3(.691*side,.583,.273),.027,BRASS,METAL,6)
			if pending:
				rod(Vector3(.42*side,.64,-.25),Vector3(.42*side,1.403,-.25),.026,BRASS,METAL)
		if pending:
			rim(0.,1.,0.,.327,BRASS)
			jewel(.0,1.333,0.,.112,ROSE,GLASS)
		elif trail==0:
			band(.0,-.163,.676,.236,.015,IRON,METAL,12)
			for side in S:rod(Vector3(.25*side,.656,.05),Vector3(.335*side,1.12,.062),.027,IVORY,CLOTH)
		else:
			band(.0,-.12,.658,.337,.125,ROSE,CLOTH,11)
			rim(0.,1.,0.,.227,BRASS)
			for i in 5:box((i-2)*.051,.82,.039,.033,.241,.05,IVORY,STONE)
		return finish()
