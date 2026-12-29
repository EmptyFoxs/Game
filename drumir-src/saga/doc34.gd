extends RefCounted

# Doc keeps his two scraps on the rack. No material from the player's
# inventory is consumed, and there is no timer on either kind of fitting.
const Menu=preload("res://saga/watch16.gd")
const BODY:="doc57_foundling"
const RACK:="doc57_stock"
const FIGURE:="Doc57"
const HERE:=Vector2(-1.90,1.06)
const THERE:=Vector2(2.56,.34)
const TITLES:=["Плечом к воротам","Открытое сердце"]
const LORE:=[
	"Док принял первый удар рядом с големом. Тот устоял. А наклониться за обронённой трубкой уже не смог. Док положил её ему в ладонь.",
	"Голем присел за раненым, сталь разошлась на груди. Док сшил ему нагрудник из своего фартука. «Стрелу не удержит. Зато здесь карман для писем»."]
const AFTER:=["Парные щиты","След на стали"]
const RETURN:=[
	"Носильщики поделили лист башни надвое. Передняя пара подняла щиты, задняя пронесла раненого по открытой лестнице.",
	"Док показал вмятину на стальном нагруднике. «Вот где первый голем подставил грудь вместо подмастерья»."]
const TINT:=Color("80e2ce")
const STEEL:=Color("7891a4")
const SLOT:=[3,7,14,12]
const PINS:=[[2,4,7,8,18],[1,7,10,13,16]]
const DIR:=[Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]
var job:=-1
var tested:=0
var fed:=false
var plate:=0
var pad:=Rect2()

func reset():
	job=-1
	tested=0
	fed=false
	plate=0
	pad=Rect2()

func write(cfg):
	cfg.set_value("saga","doc57",[job,tested,fed,plate])

func read_save(s,cfg):
	reset()
	if s.current()!=57 or not s.field.step or s.receipt:return
	var a=cfg.get_value("saga","doc57",[])
	if not a is Array or a.size()!=4 or not a[0] is int or a[0] not in [0,1]:return
	if not a[1] is int or a[1] not in range(4) or not a[2] is bool or not a[3] is int:return
	if a[2] and a[1]!=3:return
	job=a[0]
	tested=a[1]
	fed=a[2]
	plate=initial(s)
	if not fed:return
	if job==0 and a[3] in range(16):plate=a[3]
	if job==1 and a[3] in range(20) and a[3] not in pins(s):plate=a[3]

func echo(s)->String:
	var line:="Дроу миновал дозор. Голем не сумел обернуться." if s.field.choice[57]==0 else "Голем вынес дроу из-под обвала. В кармане нашлась записка для Руаты."
	if s.traces.get(57)==0:return line+" На щите выцарапан путь в храм."
	if s.traces.get(57)==1:return line+" Вмятина похожа на след жала."
	return line

func shrapnel(s)->bool:return s.field.choice.get(56)==1
func rolled(s)->bool:
	return s.answers.size()>52 and s.witness.history.get(208)==[17,"forge",1]
func scrap(s)->int:return int(rolled(s))
func pins(s)->Array:return PINS[int(shrapnel(s))]
func initial(s)->int:return 0 if job==1 else (6 if rolled(s) else 9)
func ready()->bool:return fed and ((job==0 and plate==15) or (job==1 and plate==19))

func begin(s):
	s._locate()
	s.g.note(hint(s),4.)

func active(s)->bool:return s.current()==57 and s.field.playing(s)

func site()->String:return RACK if job>=0 and not fed else BODY

func route(l)->String:
	if l.g.in_city:return "gate"
	if l.w.active:return "door"
	if l.annex:return "backdoor"
	if l.kind=="siege":return "battle"
	if l.region==17:
		if l.kind=="city":return "castle"
		if l.kind=="castle":return site()
	return "exit"

func hint(s)->String:
	if job<0:return "Замок · Док у голема"
	if not fed:return "Обрезки Дурина · "+("проба на удар" if shrapnel(s) else "проба на звон")
	if ready():return "Док · последняя мерка"
	return "Голем · сомкни ворот" if job==0 else "Голем · подвижный шов"

func near(s)->bool:
	var l=s.g.locals
	return active(s) and l.active and l.region==17 and l.kind=="castle" and l.near(site()) and s.g.hp>0.

func _drop(l,key:String):
	if not l.sites.has(key):return
	if l.target==key:l.stop()
	l.g.saga.field.cup._clear(l,key)

func install(l):
	if not l.active or l.kind!="castle" or l.region!=17:return
	var s=l.g.saga
	var done:int=s.field.choice.get(57,-1)
	var live:=active(s)
	var doc=l.root.get_node_or_null(FIGURE)
	if not live or site()!=RACK:_drop(l,RACK)
	if not live and done<0:
		_drop(l,BODY)
		if doc:doc.free()
		return
	if not doc:
		doc=l.g.castbook.spawn(l.root,"Док",HERE+Vector2(-1.22,.91))
		doc.name=FIGURE
	if live and site()==RACK and not l.sites.has(RACK):
		s.field.cup._prop(l,RACK,"Обрезки Дурина",THERE,Vector2.ZERO,Art.new().bench(shrapnel(s)))
	var stage:=done if done>=0 else (job if ready() else -1)
	var steel:int=s.traces.get(57,-1) if done>=0 else s.decision
	var state:=[stage,done,fed,steel]
	if l.sites.get(BODY,{}).get("model")==state:return
	var title:String=TITLES[done] if done>=0 else "Док и голем"
	s.field.cup._prop(l,BODY,title,HERE,Vector2.ZERO,Art.new().golem(stage,steel,fed or done>=0))
	l.sites[BODY].model=state
	l.sites[BODY].subject34=doc
	l.sites[BODY].aim34=1.18
	l.root.get_node(BODY).rotation.y=.63

func tick(l,p:Vector2,dt:float):
	# The heavy collar limits the golem's turn. A porter can follow a call.
	var obj:MeshInstance3D=l.root.get_node(BODY)
	var done:int=l.sites[BODY].model[0]
	var d:=p-HERE
	var aim:=.63
	if d.length_squared()<24. and d.length_squared()>.26:
		aim+=clampf(wrapf(atan2(d.x,d.y)-aim,-PI,PI),-.84,.84)*(.11 if done==0 else 1.)
	obj.rotation.y=lerp_angle(obj.rotation.y,aim,1.-exp(-dt*3.))
	obj.rotation.x=.035*sin(l.g.elapsed*2.3) if done==1 else 0.

func use(l,key:String)->bool:
	if key not in [BODY,RACK] or l.kind!="castle" or l.region!=17:return false
	var s=l.g.saga
	if s.field.choice.has(57):
		l.g.note(LORE[s.field.choice[57]],6.)
		return true
	if not near(s) or key!=site():
		l.g.note(hint(s),4.)
		return true
	s.field.note=""
	s.open()
	s.g.trail.speech.say(s.g.trail,say(s),"Док")
	return true

func say(s)->String:
	if job<0:return "Он учится у того, что глотает. Сомкнём ворот — выдержит таран, но не нагнётся за раненым. Оставим шов для наклона — прямо над сердцем. Кому он нужнее?"
	if not fed:
		if shrapnel(s):return "Ударь осколком из сети по обоим обрезкам. Мифрил пружинит. Подай его голему."
		return "Лаит дал костяную трубку. Дунь над каждым обрезком. Мифрил вернёт два отзвука. Подай его голему."
	if ready():
		if job==0:return "А если раненый упадёт под воротами? Он не сможет поднять его. Поможешь мне дежурить рядом?"
		return "Видишь, какая щель? Если он пригнётся за мной, я сам прикрою её рукой."
	if job==0:return "Сомкни все четыре зубца. Нажмёшь зубец — он и соседи поменяют положение."
	return "Перекати чешуйку к звезде. Веди пальцем по пазу. До упора она не остановится."

func update(s):
	s.g.save_game()
	s.g.hud.queue_redraw()

func leave(s):
	install(s.g.locals)
	update(s)
	s.g.panel("")
	s.g.note(hint(s),4.)

func act(s,k:String):
	var f=s.field
	if k=="map":
		if s.g.locals.active:s.g.locals._menu("sites")
		else:f.briar.preview(s)
		return
	if k=="old" and job<0:
		f.reset()
		s._locate()
		s.g.save_game()
		return
	if not near(s):return
	f.note=""
	if job<0:
		if k not in ["guard","carry"]:return
		job=int(k=="carry")
		plate=initial(s)
		leave(s)
		return
	if k=="change":
		job=1-job
		plate=initial(s)
		install(s.g.locals)
	elif not fed:
		if k in ["tap0","tap1"]:
			tested|=1<<int(k.right(1))
		elif k in ["feed0","feed1"]:
			if tested!=3:f.note="Нужны обе пробы. Вторая покажет разницу."
			elif int(k.right(1))!=scrap(s):f.note="Голем выплюнул железо. Сравни следы ещё раз."
			else:
				fed=true
				leave(s)
				return
		else:return
	elif ready() and k=="sign":
		f.choice[57]=job
		f.reset()
		s._resolve()
		install(s.g.locals)
		s.g.ring(HERE,1.24,TINT,.54)
		return
	elif k=="reset":
		plate=initial(s)
		install(s.g.locals)
	elif ready():return
	elif job==0 and k in ["0","1","2","3"]:
		plate^=SLOT[int(k)]
		if ready():install(s.g.locals)
	elif job==1 and k in ["west","east","north","south"]:move(s,["west","east","north","south"].find(k))
	else:return
	update(s)

func grab(s,pos:Vector2)->bool:
	return job==1 and fed and not ready() and near(s) and pad.has_point(pos)

func release(s,start:Vector2,delta:Vector2):
	if not grab(s,start) or delta.length()<24.:return
	move(s,(int(delta.x>0.) if absf(delta.x)>absf(delta.y) else 2+int(delta.y>0.)))
	update(s)

func move(s,dir:int):
	var at:=Vector2i(plate%5,floori(plate/5.))
	var before:=plate
	while plate!=19:
		var p:Vector2i=at+DIR[dir]
		if p.x not in range(5) or p.y not in range(4) or p.x+p.y*5 in pins(s):break
		at=p
		plate=at.x+at.y*5
	s.field.note="Здесь упор. Наклони в другую сторону." if plate==before else ""
	if ready():install(s.g.locals)

func _tests(h,s,m:Vector2):
	for j in 2:
		var x:=(j*2-1)*148
		var at:=m+Vector2(x,157)
		var seen:=bool(tested&(1<<j))
		var good:=j==scrap(s)
		var cold:=STEEL.lightened(.27) if seen else STEEL
		h.draw_colored_polygon(h.bevel(Rect2(at-Vector2(57,13),Vector2(114,34)),11),cold)
		if seen:
			if shrapnel(s):
				if good:h.draw_line(at+Vector2(-15,-7),at+Vector2(19,14),h.IVORY,3.,true)
				else:h.draw_circle(at,13,Color("293b47"))
			else:
				for n in (2 if good else 1):h.draw_arc(at,28+10*n,PI*1.13,PI*1.87,21,h.GOLD,3.,true)
		h.words(("Цел" if good else "Вмятина") if seen and shrapnel(s) else ("Два отзвука" if good else "Один отзвук") if seen else "?",at+Vector2(0,40),21,h.IVORY)
		Menu.button(h,m,"tap"+str(j),"Ударить" if shrapnel(s) else "Дунуть",x,274,250)
		Menu.button(h,m,"feed"+str(j),"Дать голему",x,274,323,false)

func _gates(h,m:Vector2):
	for j in 4:
		var x:=(2*j-3)*71
		var closed:=bool(plate&(1<<j))
		var at:=m+Vector2(x,188)
		var rim:=TINT if closed else STEEL
		h.draw_rect(Rect2(at-Vector2(66,6),Vector2(132,12)),h.BRASS)
		for d in [-1,1]:
			var center:=at+Vector2(0,(17 if closed else 34)*d)
			h.draw_colored_polygon(h.bevel(Rect2(center-Vector2(49,16),Vector2(98,32)),9),rim)
			h.draw_circle(center,6,Color("2b444e"))
		Menu.button(h,m,str(j),["I","II","III","IV"][j],x,126,287)
		for k in 4:
			if SLOT[j]&(1<<k):h.draw_circle(m+Vector2(x+15*k-22,336),4.2,h.GOLD)

func _groove(h,s,m:Vector2):
	pad=Rect2(m+Vector2(-149,126),Vector2(298,222))
	h.draw_rect(pad,Color("13202b"))
	for i in 20:
		var at:=pad.position+Vector2(33+(i%5)*58,30+floori(i/5.)*54)
		if i in pins(s):
			h.draw_colored_polygon(h.bevel(Rect2(at-Vector2(26,24),Vector2(52,48)),7),STEEL)
			h.draw_circle(at,8,h.BRASS)
		else:
			h.draw_circle(at,5,h.BRASS)
			if i==19:
				for n in 4:h.draw_line(at,at+Vector2.UP.rotated(n*PI/2.)*20,h.GOLD,6.,true)
			if i==plate:
				h.gem(at,21,TINT)
				if s.plaza.working==57:h.draw_line(at,at+s.plaza.arrow.limit_length(49),h.IVORY,4.,true)
	# A player may also turn the trough with large buttons.
	Menu.button(h,m,"west","Лево",-222,124,187,false)
	Menu.button(h,m,"north","Вверх",-222,124,269,false)
	Menu.button(h,m,"east","Право",222,124,187,false)
	Menu.button(h,m,"south","Вниз",222,124,269,false)

func draw(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var here:=near(s)
	pad=Rect2()
	s.reader._fit(h,hint(s),m.x,p.y+32,602,h.HIGHLIGHT,h.TITLE,30)
	var words:="В замке Долины Страха за картой войны Док осматривает голема. Подойди к нему. Обломки башни Доминошки ждут у кузницы."
	if job>=0:words="В замке подойди к горсти обрезков на столике напротив голема." if not fed else "Док ждёт у голема в замке. Вернись к нему для примерки."
	if here:words=say(s)
	var doing:=here and job>=0 and not ready()
	s.reader._paragraph(h,words,p+Vector2(37,58),584,65 if doing else 167)
	if here:
		if job<0:
			Menu.button(h,m,"guard","Прикрыть ворота",-149,276,276)
			Menu.button(h,m,"carry","Нести раненых",149,276,276)
		elif not fed:_tests(h,s,m)
		elif ready():
			var reply:="Пробный щит примет первый удар." if s.decision==1 else "Прикрытие у носильщиков уже есть." if s.decision==0 else "В кузнице ещё стоит башня. Стали хватит на одну работу."
			s.reader._fit(h,reply,m.x,p.y+227,591,TINT,h.BODY,21)
			Menu.button(h,m,"sign","Дежурить рядом" if job==0 else "Нести вместе",0,341,292)
		elif job==0:_gates(h,m)
		else:_groove(h,s,m)
		if job>=0:Menu.button(h,m,"change","Сменить службу",162,286,417,false)
	if (s.g.wild.active and not s.g.wild.danger()) or (s.g.locals.active and not here):
		Menu.button(h,m,"map","К цели",-13,152,417)
	if job<0:Menu.button(h,m,"old","Обычный путь",188,210,417,false)
	elif here and fed and not ready():Menu.button(h,m,"reset","Заново",-60,141,417,false)
	Menu.button(h,m,"resume","К герою",-217,162,417,false)
	if s.field.note!="":s.reader._fit(h,s.field.note,m.x,p.y+370,592,h.GOLD,h.BODY,19)

# The bent axle supports the entire frame. Stop the wheel that would
# roll away, lift the low end, then put a prop under the crossbeam.
func setup(w)->int:
	var n:int=w.progress.get(229,0)
	return n if n in [0,2,6,7] else 0

func heavy(s)->int:return int(s.traces.get(56)==1)
func lift(w,s,k:String):
	var n:=setup(w)
	var low:=heavy(s)
	w.notice=""
	match k:
		"left","right":
			var j:=int(k=="right")
			if n&4:w.notice="Рама приподнята. Подведи под неё подпорку."
			elif n&2:
				if j!=low:w.notice="Здесь упор. Подведи рычаг под просевшее колесо."
				else:n|=4
			elif j==low:w.notice="При подъёме дальнее колесо укатится. Подопри его."
			else:n=2
		"brace":
			if not n&4:w.notice="Не влезает. Приподними просевший край."
			else:n=7
		"axle":
			if n!=7:w.notice="Ось держит вес башни. Освободи её."
			else:
				w.Night.close(w,s,0)
				return
		_:return
	w.progress[229]=n
	s.g.locals.sites[w.SITE].node.mesh=Art.new().tower(-1,n)
	update(s)

func tower_view(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var n:=setup(w)
	var low:=heavy(s)
	var tilt:=(1 if low else -1)*(.082 if n<4 else 0.)
	var axle:=m+Vector2(0,207 if n<4 else 190)
	var beam:=Vector2(156,0).rotated(tilt)
	s.reader._fit(h,"Башня Доминошки",m.x,m.y+31,590,h.HIGHLIGHT,h.TITLE,30)
	var tip:="Колесо просело "+("справа." if low else "слева.")+" Прежде чем поднять край, заклинь другое колесо."
	if n==2:tip="Упор держит. Подведи рычаг под просевшее колесо."
	if n==6:tip="Колёса наравне. Подопри раму под башней."
	if n==7:tip="Вес на козлах. Освободи ось и реши, кому достанется сталь."
	s.reader._paragraph(h,tip,m+Vector2(-292,59),584,89)
	h.draw_line(axle-beam,axle+beam,h.BRASS,15.)
	for i in 2:
		var side:=i*2-1
		var hub:=axle+side*beam
		h.draw_circle(hub,41.,STEEL,false,8.,true)
		for j in 6:h.draw_line(hub,hub+Vector2.UP.rotated(j*TAU/6.+tilt)*41,STEEL,4.)
		h.gem(hub,12,h.GOLD)
		if i!=low and n>=2:h.draw_colored_polygon([hub+Vector2(side*27,41),hub+Vector2(side*62,41),hub+Vector2(side*50,13)],TINT)
		if i==low and n>=4:h.draw_line(hub+Vector2(side*16,40),hub+Vector2(side*96,17),TINT,10.)
		if n<4:w.button(h,m,"right" if i else "left",("Рычаг" if n else "Клин")+" "+("справа" if i else "слева"),side*144,298,273,true)
	if n==7:
		for side in [-1,1]:h.draw_line(axle,axle+Vector2(side*35,58),TINT,11.)
	s.reader._fit(h,w.notice,m.x,m.y+353,589,h.GOLD,h.BODY,19)
	if n<7:w.button(h,m,"brace","Подпереть раму",-144,414,272,n==6)
	w.button(h,m,"axle","Снять ось",144 if n<7 else 0,414,272,n==7)

class Art extends "res://craft24/geometry.gd":
	const SILVER=Color("96d1da")
	const BARK=Color("59545b")
	const PATINA=Color("3c7883")
	const ORE=Color("9ab1bf")
	const TOWEL=Color("965037")

	func bench(fragment:bool)->Mesh:
		rng.seed=574
		for v in S:
			for u in S:
				rod(Vector3(.58*v,0.,.38*u),Vector3(.48*v,.76,.31*u),.079,BEAM,WOOD,6)
		box(0.,.76,0.,1.36,.111,.87,OAK,WOOD)
		for i in 2:
			var x:=i*.68-.34
			ashlar(Vector3(x,.86,.15),Vector3(.24,.047,.13),.04,ORE,METAL)
			trim(x,.69,.439,.13,.12,BRASS)
		if fragment:stone(Vector3(0,.96,-.17),Vector3(.23,.17,.16),IRON,METAL,9)
		else:stem([Vector3(-.54,.98,-.19),Vector3(.17,.89,-.23),Vector3(.43,1.05,-.16)],[.145,.078,.057],IVORY,STONE,9)
		return finish()

	func golem(job:int,trace:int,fed_now:bool)->Mesh:
		rng.seed=5703
		var flex:=job==1
		var fitted:=job>=0
		var shine:=SILVER if fitted else PATINA
		var drop:=.22 if flex else 0.
		band(0,0,0,.74,.052,IRON,METAL,16)
		band(0,0,.052,.722,.029,BRONZE,METAL,16)
		for v:float in S:
			var foot:=Vector3(.323*v,.204,.15+.11*v)
			ashlar(foot,Vector3(.185,.119,.29),.067,BARK,STONE)
			rod(foot,Vector3(.25*v,1.036-drop,0),.127,BRONZE,METAL,8)
			stone(Vector3(.298*v,.546-drop*.5,.15),Vector3(.194,.19,.19),IRON,METAL,7,.02)
			band(.304*v,foot.z,.267,.188,.165,shine,METAL,9)
			var arm:=Vector3(.621*v,1.578-drop,.01)
			var hand:=Vector3(.683*v,1.21-drop,.483 if flex else .207)
			var wrist:=Vector3(.617*v,1.14-drop,.705) if flex else Vector3(.68*v,.868,.35)
			rod(arm,hand,.171,BARK,STONE,9)
			rod(hand,wrist,.218,IRON,METAL,9,.165)
			rod(hand,hand.lerp(wrist,.25),.236,shine,METAL,9)
			stone(wrist,Vector3(.188,.143,.18),BRONZE,METAL,8,.04)
			for j in 3:
				var knuckle:=wrist+Vector3(.107*(j-1),-.04,.127)
				rod(knuckle,knuckle+Vector3(.003,-.137,-.061),.053,BARK,STONE,6)
			stone(arm,Vector3(.29,.305,.33),shine,METAL,9,.027)
			jewel(arm.x,arm.y,.347,.055,BRASS)
			if flex:
				rod(wrist-Z*.617,wrist+Z*.354,.062,OAK,WOOD,7)
				rod(wrist+Z*.325,wrist+Z*.418,.069,BRASS,METAL,7)
		if flex:
			box(0,.839,.673,1.18,.073,.69,TOWEL,CLOTH)
			for i in 3:box(-.445+i*.089,.885,.673,.043,.017,.687,IVORY,CLOTH)
		var y:=1.-drop
		band(0,0,y-.243,.346,.342,BRONZE,METAL,10)
		ring(0,0,y-.02,.348,y+.73,.558,BARK,STONE,11)
		for j in 3:
			var a:=y+.132+j*.148
			var r:=.385+j*.049
			ring(0,0,a,r,a+.128,r+.072,shine if fitted else IRON,METAL,12)
			if flex:box(0,a+.066,r+.042,.161,.145,.076,DARK,STONE)
		band(0,0,y+.687,.471,.091,BRASS,METAL,12)
		var core:=Vector3(0,y+.452,.561)
		stone(core,Vector3(.155,.169,.09),SILVER if fed_now else FIRE,LIGHT,9,.02)
		if job==0:
			for j in 2:
				ring(0,0,y+.587+j*.153,.513,y+.784+j*.153,.655,SILVER,METAL,13)
				band(0,0,y+.731+j*.153,.633,.041,BRASS,METAL,13)
		stone(Vector3(0,y+.912,.06),Vector3(.321,.332,.309),IRON,METAL,11,.026)
		band(0,.06,y+.927,.342,.087,shine,METAL,12)
		for v:float in S:
			jewel(v*.133,y+.864,.351,.061,FIRE,LIGHT)
			rod(Vector3(.218*v,y+.934,.249),Vector3(.315*v,y+1.158,.04),.037,BRASS,METAL,6)
		if trace==1:
			ashlar(core+Z*.086,Vector3(.247,.201,.037),.026,ORE,METAL)
			rod(core-X*.126+Z*.127,core+X*.128+U*.116+Z*.127,.021,BARK,METAL)
		elif trace==0:
			for v:float in S:
				rod(Vector3(.82*v,.29,-.18),Vector3(.82*v,.34,.156),.28,BRONZE,METAL,10)
				jewel(.82*v,.34,.193,.116,ORE,METAL)
		return finish()

	func tower(result:int,n:int)->Mesh:
		rng.seed=5729
		if result>=0:
			for v:float in S:
				rod(Vector3(.48*v,0,0),Vector3(.435*v,1.14,0),.074,OAK,WOOD,6)
			box(0,.802,0,1.36,.089,.125,BEAM,WOOD)
			if result==0:
				for v:float in S:
					var mid:=Vector3(.382*v,.73,.125)
					rod(mid,mid+Z*.086,.37,BRONZE,METAL,12)
					rod(mid+Z*.086,mid+Z*.129,.319,IRON,METAL,12)
					rod(mid+Z*.128,mid+Z*.188,.278,ORE,METAL,12,.001)
					jewel(mid.x,mid.y,.319,.109,BRASS)
			else:
				stone(Vector3(0,.87,.18),Vector3(.535,.523,.227),ORE,METAL,10,.04)
				for i in 3:ring(0,.141,.414+i*.12,.389,.511+i*.12,.441,PATINA,METAL,10)
				rod(Vector3(-.19,.896,.397),Vector3(.211,1.08,.39),.033,IRON,METAL,6)
			return finish()
		for v:float in S:
			var at:=Vector3(.61*v,.339,.145)
			rod(at-Z*.316,at+Z*.058,.322,BEAM,WOOD,11)
			rod(at+Z*.058,at+Z*.101,.334,IRON,METAL,11)
			for j in 6:
				var p:=at+Z*.11
				rod(p,p+U.rotated(Z,j*TAU/6.)*.31,.033,OAK,WOOD,5)
			jewel(at.x,at.y,.288,.101,BRASS,METAL)
			rod(Vector3(.52*v,.438,0.),Vector3(.386*v,1.89,0.),.08,BEAM,WOOD,6)
			if n==7:rod(Vector3(.335*v,0.,.23),Vector3(0.,.641,.23),.072,OAK,WOOD,6)
		box(0,.646,0.,1.291,.143,.65,OAK,WOOD)
		for j in 4:box(.24*j-.35,1.217,-.12,.219,.999,.152,OAK,WOOD)
		for j in 2:box(0,.874+j*.674,.141,1.1,.116,.083,ORE,METAL)
		box(0,1.78,0.,1.28,.126,.76,BEAM,WOOD)
		for j in 3:box(.437*j-.437,1.934,.277,.211,.285,.21,IRON,METAL)
		return finish()
