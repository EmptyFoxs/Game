extends RefCounted

# 048. The wall is a physical detour, the oath from 044 remains a separate
# route. A seal still needs the plaza and the sentries still guard the nest.
const Menu=preload("res://saga/watch16.gd")
const Figure=preload("res://portraits/figure.gd")
const SITES=[Vector2(-15,10),Vector2(-14,-13),Vector2(13,-11)]
const LABELS=["Голос крепости","Камни обогрева","Две обмотки"]
const TITLES=["Тепло под скорлупой","Ток с верхнего яруса"]
const LORE=[
	"Бэрримор впервые назвал себя и уступил птенцам полы с обогревом. У кладки дежурят босиком. До нижней башни тепло теперь не доходит.",
	"Бэрримор назвал себя, когда ворота сомкнулись за часовыми. По медной жиле к гнезду идёт ток. В верхней башне погасли окна."]
const PADS=[Vector2(-1.66,0.),Vector2(.0,-1.66),Vector2(1.66,0.)]
const ROUTES=[[0,1,2],[2,1,0],[1,0,2]]
const NAMES=["запад","север","восток"]
var circuit:=-1
var armed:=false
var progress:=0
var inner:=0
var outer:=0
var held:=.0

func reset():
	circuit=-1
	armed=false
	progress=0
	inner=0
	outer=0
	held=.0

func write(cfg):
	# A foot on the plate is not a checkpoint; a latched plate is.
	cfg.set_value("saga","keep34",[circuit,armed,progress,inner,outer])

func read_save(s,cfg):
	reset()
	if s.current()!=48 or s.oath or s.receipt or s.main_count>0 or not s.field.step or not s.field.bits&1:return
	var a=cfg.get_value("saga","keep34",[])
	if not a is Array or a.size()!=5 or not a[1] is bool:return
	for i in [0,2,3,4]:
		if not a[i] is int:return
	if a[0] not in [0,1] or a[2] not in range(4) or a[3] not in range(5) or a[4] not in range(5):return
	circuit=a[0]
	if not s.field.bits&(2<<circuit):return
	if circuit==0:
		armed=a[1]
		if armed:progress=a[2]
	else:
		inner=a[3]
		outer=a[4]
		if a[2]==3 and aligned(s):progress=3

func finished()->bool:return progress==3

func echo(s)->String:
	var line48:="Гнездо греет пол. Одень смену у башни теплее." if s.field.choice[48]==0 else "Гнездо греет ток. Верхняя башня темна. Нужен дозор."
	if s.traces.get(48)==0:line48+=" Беженцы уже внутри."
	elif s.traces.get(48)==1:line48+=" Ключ признал Бэрримора."
	return line48

func install(f,w,k:Vector2i):
	for j in 3:
		var origin:Vector2=w.center(17)+SITES[j]
		for n in 251:
			var p:=origin+Vector2.from_angle(2.39996*n)*sqrt(float(n))*.42
			if w.cell(p)!=k or not w.valid(p,.69) or not w.data.land(p):continue
			var free:=true
			if j==1:
				for offset in PADS:
					if not w.data.land(p+offset) or not w.clear(p,p+offset,.65) or w.cell(p+offset)!=k:
						free=false
						break
			if not free:continue
			for item in w.objs.values():
				if item.pos.distance_squared_to(p)<(16. if j==1 else 10.24):
					free=false
					break
			if not free:continue
			w.spawn_site(k,{"key":f.id(48,j),"chapter":48,"mark":j,"kind":"kirill34","title":LABELS[j],"pos":p})
			break

func begin(s):
	if s.g.wild.active:s.g.wild.refresh()
	if s.g.locals.active:s._locate()
	s.g.note(hint(s),4.)

func goal(_s)->int:return circuit+1

func route(l)->String:
	if l.g.in_city:return "gate"
	if l.w.active:return "door" if finished() else "forest34"
	if l.annex:return "backdoor"
	if l.kind=="siege":return "battle"
	if finished() and l.kind=="city" and l.region==17:return "landmark"
	return "exit"

func side47(s)->int:return s.field.choice.get(47,-1)

func plate(s,n:int)->int:return ROUTES[posmod(side47(s),3)][n]

func target(s)->Vector2:
	var w=s.g.wild
	if finished():return w.center(17)+s.g.locals.DOOR
	var j:=goal(s)
	var p:Vector2=w.objs.get(s.field.id(48,j),{}).get("pos",w.center(17)+SITES[j])
	if armed and circuit==0:p+=PADS[plate(s,progress)]
	return p

func mark_a(s)->int:return 1+posmod(side47(s)+1,3)
func mark_b(s)->int:return 2+posmod(s.traces.get(47,-1),3)
func aligned(s)->bool:return inner==mark_a(s) and outer==mark_b(s)

func hint(s)->String:
	if finished():return "На площадь  ·  крылатая печать"
	if circuit<0:
		var w=s.g.wild
		if w.active and w.region(w.pos())==27:return "Из Бастиона  ·  южной дорогой"
		return "У ворот Долины  ·  голос замка"
	if circuit==1:return "Подать ток  ·  две обмотки"
	if not armed:return "За стеной  ·  камни обогрева"
	if s.g.stable.is_mounted():return "У камней надо спешиться"
	return "Постой на плите  ·  %s  ·  %d/3"%[NAMES[plate(s,progress)],progress+1]

func line(s)->String:
	if finished():return "Скорлупа трещит. Осторожнее у северной башни. Перенеси отпечаток ауры на замок и пройди мимо часовых."
	var j:int=s.field.nearby(s)
	if j==0:
		var evidence:="Крошки ведут к камням." if side47(s)==0 else "На меди царапина от когтя." if side47(s)==1 else "На пороге иней."
		return evidence+" Кто здесь хозяин? Я звал и звал, а из гнезда постучали в ответ. Отдадим им тепло караульной или ток верхней башни?"
	if j==1:return "Плиты опускаются под весом. Ступи на янтарный круг, задержись до щелчка. Подними все три заслонки, пока вода не остыла."
	if j==2:return "После 4 идёт 0. Заряд поднимет обе стрелки. Перенос отдаст деление внешней обмотки внутренней."
	return "За стенами Долины Страха над чашей парит дух крепости. Послушай его у камней. Чёрный ключ можно поискать под башней."

func _walk(s):
	s.g.panel("")
	s.g.wild.refresh()
	s.g.note(hint(s),4.)
	s.g.save_game()

func act(s,cmd:String):
	var f=s.field
	if cmd=="map":
		f.briar.preview(s)
		return
	if cmd=="battle":
		f.reset()
		s._locate()
		if s.g.wild.active:s.g.wild.refresh()
		s.g.save_game()
		return
	var j:int=f.nearby(s)
	if j<0 or not f.bits&(1<<j) or s.g.wild.danger() or s.g.hp<=0 or finished():return
	f.note=""
	if j==0 and cmd in ["warm","wire"]:
		var branch:=int(cmd=="wire")
		if branch!=circuit:
			reset()
			circuit=branch
		_walk(s)
		return
	if j!=goal(s):return
	if circuit==0 and cmd=="lower":
		armed=true
		_walk(s)
	elif circuit==1:
		match cmd:
			"charge":
				inner=(inner+1)%5
				outer=(outer+1)%5
			"split":
				inner=(inner+1)%5
				outer=posmod(outer-1,5)
			"drive":
				if not aligned(s):
					f.note="Одна жила ещё холодная. Проверь обе стрелки."
					return
				progress=3
				s.g.sound.play("rune")
				_walk(s)
				return
			_:return
		s.g.wild.refresh()
		s.g.save_game()

func tick(s,dt:float):
	var w=s.g.wild
	var first:Dictionary=w.objs.get(s.field.id(48,0),{})
	if not first.is_empty() and first.node.visible and w.pos().distance_squared_to(first.pos)<196.:
		var spirit=first.node.get_node_or_null("Spirit")
		if spirit:spirit.animate(dt)
	if not armed or circuit!=0 or finished():return
	if s.g.hp<=0 or w.sail() or w.danger() or s.g.stable.is_mounted() or not w.objs.has(s.field.id(48,1)):
		held=.0
		return
	var p:=target(s)
	if w.pos().distance_squared_to(p)>.31:
		held=.0
		return
	held+=dt
	if held<.41:return
	held=.0
	progress+=1
	s.g.ring(p,.57,Color("ffda86"),.42)
	s.g.sound.play("rune")
	w.refresh()
	s.g.note(hint(s),4.)
	s.g.save_game()

# Called by the existing landmark after solving the dragon print, directly
# before its signal_event. Only then may the standard book trial begin.
func commit(s):
	if not finished() or not s.plaza.here(s):return
	s.field.choice[48]=circuit
	s.field.reset()

func draw(h,s,p:Vector2):
	if finished() and s.plaza.here(s):
		s.plaza.draw(h,s,p)
		return
	var m:=p+Vector2(329,0)
	var f=s.field
	var j:int=f.nearby(s)
	var text:=line(s)
	var clue:=""
	var tuning:=false
	if finished():clue=s.g.locals.saga_hint()
	elif j<0 or not f.bits&(1<<j):clue=s.g.locals.saga_hint()
	elif s.g.wild.danger():text="Сначала оторвись от погони."
	elif j==0:
		if circuit>=0:clue="Смена способа сбросит настройку."
		Menu.button(h,m,"warm","Нагреть пол",-146,275)
		Menu.button(h,m,"wire","Взять ток",146,275)
	elif circuit==0 and j==1:
		clue="  →  ".join([NAMES[plate(s,0)],NAMES[plate(s,1)],NAMES[plate(s,2)]])
		if not armed:Menu.button(h,m,"lower","Снять стопор",0,350)
	elif circuit==1 and j==2:
		tuning=true
		for n in 2:
			var pos:=m+Vector2((n-.5)*292,180)
			var mark:=mark_a(s) if n==0 else mark_b(s)
			var now:=inner if n==0 else outer
			for i in 5:
				var t:=pos+Vector2((i-2)*38,0)
				h.draw_circle(t,15,h.GOLD if now==i else Color("344852"))
				if i==mark:h.draw_circle(t,18,Color("7cfcd5"),false,3.,true)
				h.words(str(i),t,18,Color("12191f") if now==i else h.IVORY)
			h.words("Внутри → %d"%mark if n==0 else "Снаружи → %d"%mark,pos+Vector2(0,38),20,h.IVORY)
		Menu.button(h,m,"charge","Заряд +1 / +1",-145,274,280)
		Menu.button(h,m,"split","Перенос +1 / −1",145,274,280)
		Menu.button(h,m,"drive","Дать ток",195,186,407)
	s.reader._fit(h,hint(s),m.x,p.y+34,591,h.HIGHLIGHT,h.TITLE,28)
	s.reader._paragraph(h,text,p+Vector2(36,61),586,97 if tuning else 114)
	if f.note!="":s.reader._fit(h,f.note,m.x,p.y+345,595,h.GOLD,h.BODY,20)
	if clue!="":s.reader._fit(h,clue,m.x,p.y+198,580,s.reader.JADE,h.BODY,22)
	Menu.button(h,m,"resume","К герою",-194,181,407,false)
	if s.g.wild.active and not s.g.wild.danger():Menu.button(h,m,"map","К цели",0,161,407)
	if not tuning:Menu.button(h,m,"battle","Другой путь",195,186,407,false)

func visible(s,item:Dictionary,done:int)->bool:
	var j:int=item.mark
	var path:=done if done>=0 else circuit
	if j!=0 and j!=path+1:return false
	var root:Node3D=item.node
	var full:=done>=0 or finished()
	var stamp:=hash([done,path,full,progress if not full else 3,inner if not full else 0,outer if not full else 0,armed and not full,side47(s),s.traces.get(48,-1)])
	if item.get("revision")==stamp:return true
	item.revision=stamp
	item.title=TITLES[done] if done>=0 else LABELS[j]
	var part=root.get_node_or_null("Coils")
	if not part:
		part=MeshInstance3D.new()
		part.name="Coils"
		part.material_override=s.g.wild.places._material
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(part)
	var art:=Art.new()
	if j==0:
		var spirit=root.get_node_or_null("Spirit")
		if done>=0:
			if spirit:spirit.free()
		elif not spirit:
			spirit=Figure.new()
			root.add_child(spirit)
			spirit.make("Бэрримор")
			spirit.name="Spirit"
			spirit.position=Vector3(0,.621,0)
			spirit.scale*=.65
		art.basin(done,s.traces.get(48,-1))
	elif j==1:
		# The west and north points sit on the hillside, not on the height
		# of the central flue. Keep all three plates above the local soil.
		var levels:=[]
		for pad in PADS:levels.append(s.g.wild.scenery.elevation(item.pos+pad)-root.global_position.y)
		art.flue(ROUTES[posmod(side47(s),3)],3 if full else progress,armed,levels)
	else:art.spool(mark_a(s) if full else inner,mark_b(s) if full else outer,full)
	part.mesh=art.finish()
	return true

func seal(s,pending:bool)->Mesh:
	var art:=Art.new()
	var path:int=s.field.choice.get(48,-1)
	if pending and s.field.playing(s) and finished():path=circuit
	art.turret(path,s.traces.get(48,-1))
	return art.finish()

class Art extends "res://wild/places/atelier.gd":
	const LIT=Color("87e8da")
	const HEAT=Color("ffb04e")
	const WING=Color("644048")
	func basin(done:int,trace:int):
		band(0,0,.012,.74,.148,STONE_GREY,STONE,16)
		ring(0,0,.16,.52,.465,.31,IRON,METAL,16)
		ring(0,0,.465,.31,.625,.634,BRONZE,METAL,16)
		band(0,0,.61,.65,.044,BRASS,METAL,16)
		band(0,0,.654,.593,.014,LIT if done!=0 else HEAT,LIGHT,16)
		if done<0:return
		if done==0:
			for i in 3:
				var p:=polar(0,.669,0,.231,TAU*i/3.)
				ring(p.x,p.z,.68,.091,.87,.159,IVORY,STONE)
				ring(p.x,p.z,.87,.159,.994,.028,IVORY,STONE)
		else:
			for x in [-.26,.26]:
				band(x,0,.68,.089,.531,IRON,METAL)
				for i in 5:band(x,0,.72+.095*i,.143,.046,BRASS,METAL)
			rod(Vector3(-.26,1.197,0),Vector3(.26,1.197,0),.034,LIT,LIGHT,7)
		if trace==0:
			for j in 3:box(.69,.138+.122*j,.348,.52,.117,.276,WING if j%2==0 else OAK,CLOTH)
		elif trace==1:
			rod(Vector3(.61,.07,.375),Vector3(.61,1.066,.375),.026,BRASS,METAL,6)
			flag(.61,1.051,.375,.391,.427,WING)

	func flue(order:Array,n:int,armed:bool,levels:Array):
		band(0,0,.033,.524,.114,IRON,METAL,14)
		ring(0,0,.136,.39,.487,.287,BRONZE,METAL,12)
		for i in 3:
			var p:Vector2=PADS[order[i]]
			var ground:float=levels[order[i]]
			var v:=Vector3(p.x,.088+ground,p.y)
			rod(Vector3.UP*.091,v,.052,BRONZE,METAL,8)
			band(p.x,p.y,ground-.071,.584,.184 if i<n else .244,IRON,METAL,16)
			var y:=ground+(.114 if i<n else .174)
			band(p.x,p.y,y,.478,.032,LIT if i<n else HEAT if i==n and armed else STONE_GREY,LIGHT if i<n+int(armed) else STONE,16)
			for j in i+1:box(p.x+(j-i*.5)*.17,y+.05,p.y,.071,.027,.417,DARK,METAL)
			jewel(.194*(i-1),.496,.19,.082,HEAT if i<n else SOOT,LIGHT if i<n else METAL)
		band(0,0,.476,.307,.082,BRASS,METAL,12)
		if n==3:jewel(0,.708,0,.178,HEAT,LIGHT)

	func spool(a:int,b:int,on:bool):
		for i in 2:
			var x:float=(i-.5)*1.24
			var count:=a if i==0 else b
			band(x,0,.041,.512,.172,STONE_GREY,STONE,14)
			band(x,0,.211,.303,1.164,IRON,METAL,12)
			for j in 9:band(x,0,.283+j*.119,.362,.066,BRONZE if j%2==0 else BRASS,METAL,12)
			for j in 5:
				var at:=polar(x,1.408,0,.288,TAU*j/5.)
				jewel(at.x,at.y,at.z,.096,LIT if j==count else IVORY,LIGHT if j==count else STONE)
			band(x,0,1.383,.098,.347,BRASS,METAL)
			rod(Vector3(x,1.698,0),polar(x,1.468,0,.269,TAU*count/5.),.042,LIT,LIGHT,6)
		var p:=Vector3(-.62,1.734,0)
		for j in 6:
			var q:=Vector3(-.62+(j+1)*1.24/6.,1.734-.379*sin((j+1)*PI/6.),.0)
			rod(p,q,.031,LIT if on else IRON,LIGHT if on else METAL,8)
			p=q

	func turret(path:int,trace:int):
		band(0,0,.032,.547,.173,STONE_GREY,STONE,16)
		ring(0,0,.182,.42,.58,.334,SOOT,STONE,16)
		band(0,0,.58,.336,1.025,IRON,STONE,16)
		for i in 8:
			var p:=polar(0,1.,0,.338,TAU*i/8.)
			var prev:=start(p,TAU*i/8.)
			for j in 2:
				box(0,-.235+.552*j,.0,.101,.216,.053,HEAT if j==0 and path==0 else LIT if j==1 and path==1 else DARK,LIGHT if j==path else GLASS)
			box(0,.695,.0,.146,.215,.144,STONE_GREY,STONE)
			frame=prev
		band(0,0,1.532,.411,.108,BRONZE,METAL,16)
		for s in S:
			for j in 4:
				var p:=Vector3(.194*s,.96,.332)
				rod(p,Vector3((.803-j*.079)*s,1.45-j*.142,.021),.059,IVORY if path!=1 else LIT,METAL,7,.012)
			if trace==0:box(.407*s,.326,.303,.123,.63,.092,BEAM,WOOD)
		jewel(0,1.013,.371,.144,BRASS,METAL)
		if path==1:spike()
		if trace==1:
			rod(Vector3(.07,1.524,0),Vector3(.07,1.968,0),.027,BRASS,METAL,7)
			flag(.07,1.942,0,.53,.455,WING)

	func spike():
		rod(Vector3(0,1.577,0),Vector3(0,2.043,0),.08,BRASS,METAL,8,.031)
		jewel(0,2.055,0,.088,LIT,LIGHT)
