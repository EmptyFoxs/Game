extends RefCounted

# Forest detours 003 and 004. Visits are recorded separately in field.bits.
# Neither an automatic approach nor opening the journal supplies a material.
const IDS=[3,4]
const STRAPS=[Vector2(1,15),Vector2(-11,14),Vector2(-15,4)]
const GROVE=[Vector2(-13,-6),Vector2(1,-12),Vector2(12,-9)]
const LABELS={3:["Рулон парусины","Кожаный обрез","Сундук Крила"],4:["Эльфийская тропа","Ход под корнями","Старое трепало"]}
const TITLES={3:["Клеймо Крила","След ножа"],4:["Лаз ученика","Погоня за эхом"]}
const LORE={
	3:["Кирилл проводит пальцем по имени на третьей пряжке. «Крил был до меня». Из перевязи выпадает записка Миры.","Зубцы ножа входят в насечки на третьей пряжке. Кирилл распарывает шов тем же лезвием. Внутри записка Миры."],
	4:["Ученик протиснулся первым. У стены лаза он оставил распорку. Теперь всякий, кто идёт следом, сможет выбраться без помощи Грыма.","Погоня бросилась к старому трепалу. Ученик выскользнул из-под корня. За дубом осталось его письмо. «Учитель! Я не бросил, я увёл их»."]}
const LENGTH=[3,4]
const HIDE=[2,1]
var cut:=[0,0]
var strips:=0
var clasp:=-1
var angle:=0
var located:=false
var plan:=-1
var tool:=false
var lever:=0

func reset():
	cut=[0,0]
	strips=0
	clasp=-1
	angle=0
	located=false
	plan=-1
	tool=false
	lever=0

func write(cfg):
	cfg.set_value("saga","briar34",[cut.duplicate(),strips,clasp,angle,located,plan,tool,lever])

func load_path(s,cfg):
	var i:int=s.current()
	if i not in IDS or not s.field.step or s.receipt:return
	var a=cfg.get_value("saga","briar34",[])
	if not a is Array or a.size()!=8:return
	if i==3:
		if not a[0] is Array or a[0].size()!=2 or not a[1] is int:return
		for j in 2:
			if a[0][j] is int:cut[j]=clampi(a[0][j],0,6-LENGTH[j])
			if a[1]&(1<<j) and cut[j]==HIDE[j]:strips|=1<<j
		if strips==3 and a[2] is int and a[2] in [0,1] and s.decision in [-1,a[2]]:clasp=a[2]
	else:
		if a[3] is int:angle=posmod(a[3],6)
		located=is_same(a[4],true) and angle==notch(s)
		if not located or not a[5] is int or a[5] not in [0,1] or s.decision not in [-1,a[5]]:return
		plan=a[5]
		tool=is_same(a[6],true)
		if a[7] is int and plan==0:lever=clampi(a[7],0,3)

func notch(s)->int:
	# Read from the side facing the witness of the letter. The old direct
	# route and players who skipped that decision still have a usable seal.
	return 4 if s.deeds.get(3)==1 else 2

func goal(i:int)->int:
	if i==3:return 0 if not strips&1 else 1 if not strips&2 else 2
	if not located:return 0
	if plan<0 or tool:return 1
	return 0 if plan==0 else 2

func hint(i:int)->String:
	if i==3:return ["Лес · вырежи парусину","Лес · раскрои кожу","Сундук Крила · собери перевязи"][goal(i)]
	if not located:return "Знак Эльфийской тропы"
	if plan<0:return "Дуб · найди ученика под корнями"
	if tool:return "Вернись за учеником к дубу"
	return "Сними распорку со знака" if plan==0 else "Трепало · уведи погоню"

func _done(s,side:int):
	var i:int=s.current()
	if side not in [0,1] or s.decision not in [-1,side]:return
	s.trace_count=s.trace_needed()
	s.decision=side
	s.field.choice[i]=side
	s.field.reset()
	s._resolve()
	s.g.wild.refresh()

func _close(s,line:String):
	s.g.panel("")
	s.g.note(line,3.5)

func preview(s):
	# The journal opens the atlas. Only the atlas's own walk button starts
	# movement. A player can study the route or back out without taking a step.
	var w=s.g.wild
	if not w.active or w.sail() or w.danger() or s.g.hp<=0:return
	s.g.tracker.note_saga()
	s.g.panel("")
	w.command("world_map")
	w.atlas.command("chart_quest")

func act(s,j:int,key:String):
	var f=s.field
	if j<0 or not f.bits&(1<<j):return
	var i:int=s.current()
	f.note=""
	if i==3:
		if j<2:
			if strips&(1<<j):return
			if key=="left" or key=="right":cut[j]=clampi(cut[j]+(1 if key=="right" else -1),0,6-LENGTH[j])
			elif key=="trim":
				if cut[j]!=HIDE[j]:f.note="Вырез захватывает прореху. Сдвинь рамку."
				else:
					strips|=1<<j
					_close(s,hint(i))
			else:return
		elif strips!=3:return
		elif clasp<0 and key in ["give","score"]:
			var side:=int(key=="score")
			if s.decision not in [-1,side]:return
			clasp=side
		elif clasp>=0 and key in ["neighbour","needles"]:
			s.deeds[3]=int(key=="needles")
			_done(s,clasp)
			return
		else:return
	elif j==0 and not located:
		if key in ["ccw","cw"]:angle=posmod(angle+(1 if key=="cw" else -1),6)
		elif key=="rub":
			if angle!=notch(s):f.note="Две метки разошлись. Совмести их с прорезями."
			else:
				located=true
				_close(s,"Под листом вырезан кинжал. Осмотри корни дуба.")
		else:return
	elif not located:return
	elif j==1:
		if plan<0 and key in ["block","lure"]:
			var side:=int(key=="lure")
			if s.decision not in [-1,side]:return
			plan=side
			_close(s,hint(i))
		elif tool and plan==0 and key in ["hinge","jack"]:
			if key=="hinge":lever=(lever+1)%4
			elif lever==2:
				_done(s,plan)
				return
			else:f.note="Упрись в камень прямо под развилкой."
		elif tool and plan==1 and key=="free":
			_done(s,plan)
			return
		else:return
	elif j==0 and plan==0 and not tool and key=="prop":
		tool=true
		_close(s,hint(i))
	elif j==2 and plan==1 and not tool and key=="strike":
		tool=true
		var point:Vector2=s.g.wild.objs[f.id(i,j)].pos
		s.g.sound.play("hit")
		s.g.ring(point,2.41,Color("e9bf72"),.74)
		_close(s,"Слышишь? Бегут сюда. Возвращайся к дубу!")
	else:return
	s.g.wild.refresh()
	s.g.save_game()

func visible(w,item:Dictionary,side:int):
	var i:int=item.chapter
	var j:int=item.mark
	var mode:=0
	if i==3:
		if j<2:mode=int(side>=0 or strips&(1<<j)!=0)
		else:mode=2+side if side>=0 else int(strips==3)
	elif j==0:mode=2 if side==0 or (side<0 and plan==0 and tool) else int(side==1 or located)
	elif j==1:mode=side+1
	elif side==1 or (side<0 and plan==1 and tool):mode=1
	var version:=mode+10*(1+side)
	if item.get("revision",-1)==version:return
	item.revision=version
	item.title=LABELS[i][j] if side<0 else TITLES[i][side]
	var root:Node3D=item.node
	for child in root.get_children():child.free()
	var batch:=MeshInstance3D.new()
	batch.name="ForestWork"
	batch.material_override=w.places._material
	batch.mesh=Carving.new().make(i,j,mode)
	root.add_child(batch)
	var role:=""
	if i==3 and j==2:role="citizen" if side!=1 else "guard"
	if i==4 and j==1 and side>=0:role="citizen"
	if i==4 and j==2 and mode==1:role="guard"
	if role!="":
		var person=w.Npc.new()
		person.name="Witness"
		root.add_child(person)
		person.setup(role)
		person.position=Vector3(.95,0.,.17)
		person.rotation.y=-.98
		person.walking(false)

func _btn(h,m:Vector2,key:String,label:String,x:float,y:float,w:float,primary:=false):
	h.button("saga_field_"+key,label,m+Vector2(x,y),w,primary,61)

func _strip(h,p:Vector2,j:int):
	var start:=p-Vector2(222,0)
	for n in 6:
		var at:=start+Vector2(n*74.,-26)
		h.draw_rect(Rect2(at,Vector2(71,52)),Color("dcc399") if j==0 else Color("a56848"))
		for r in range(4):
			h.draw_line(at+Vector2(2,r*12+5),at+Vector2(69,r*12+5),Color("512f2544"),2.)
		if n<HIDE[j] or n>=HIDE[j]+LENGTH[j]:
			for d in [-1,1]:
				h.draw_line(at+Vector2(17,26+d*16),at+Vector2(54,26-d*16),Color("381f1b"),7.,true)
	var frame:=Rect2(start+Vector2(cut[j]*74-5,-33),Vector2(LENGTH[j]*74+7,66))
	h.draw_rect(frame,Color("141621"),false,9.)
	h.draw_rect(frame,Color("67efce"),false,4.)

func _seal(h,p:Vector2,goal_angle:int):
	h.draw_circle(p,62,Color("1c1818"))
	h.draw_arc(p,45,0,TAU,48,Color("b89962"),3.,true)
	for n in 6:
		var d:=Vector2.from_angle(-PI/2.+n*PI/3.)
		h.draw_circle(p+45*d,6,Color("946e46"))
		if posmod(n-goal_angle,6) in [0,2]:
			h.draw_circle(p+d*45,14,Color("ffe4b3"),false,3.,true)
		if posmod(n-angle,6) in [0,2]:
			h.draw_line(p,p+d*45,Color("49cdb9"),5.,true)
			h.draw_circle(p+d*45,8,Color("49cdb9"))
	h.draw_circle(p,8,Color("d4973c"))

func _fulcrum(h,p:Vector2):
	h.draw_line(p+Vector2(-169,-26),p+Vector2(169,-26),Color("c88046"),11.,true)
	h.draw_line(p+Vector2(46,-27),p+Vector2(115,-59),Color("c88046"),12.,true)
	for k in 4:
		var at:=p+Vector2((k-1.5)*92,25)
		h.draw_circle(at,16,Color("858385"))
		if k==lever:h.draw_line(at,at+Vector2(0,-46),Color("e8c594"),17.,true)

func draw(h,s,p:Vector2,j:int):
	var m:=p+Vector2(329,0)
	var i:int=s.current()
	var r=s.reader
	var title:String=hint(i)
	var story:="За воротами Ясного города иди к Зелёному лесу. Ищи знаки Кирилла на южной кромке." if i==3 else "На записке Миры дуб. На стволе кинжал. Ищи первую метку у Эльфийской тропы."
	var limit:=121
	if j>=0 and s.field.bits&(1<<j):
		title=LABELS[i][j]
		if i==3:
			if j<2 and strips&(1<<j):story="Кусок уже в сумке. "+hint(i)+"."
			elif j<2:
				story="Кирилл  ·  Нужна цельная полоса. Сдвинь рамку, чтобы прорехи с крестом остались за краем."
				limit=85
				_strip(h,m+Vector2(0,196),j)
				_btn(h,m,"left","Влево",-195,292,174)
				_btn(h,m,"trim","Вырезать",0,292,196,true)
				_btn(h,m,"right","Вправо",195,292,174)
			elif strips!=3:story="Кирилл  ·  По одной перевязи каждому. Парусину ищи у дороги, кожу на старых козлах. "+hint(i)+"."
			elif clasp<0:
				story="Кирилл  ·  «Крил». Мой нож, да не моя рука. Зачем нам третья пряжка?" if s.traces.get(2)!=1 else "Кирилл  ·  «Крил». Опять, как в мучном мешке. Я сдал эту пряжку в караул ещё вчера."
				if s.decision!=1:_btn(h,m,"give","Вернуть пряжку Кириллу",0,219,515,true)
				if s.decision!=0:_btn(h,m,"score","Сравнить с ножом",0,297,515)
			else:
				story="Кирилл  ·  Дай затяну ремень. Стой… Слышишь хруст? Бумага! Мира оставила адрес и синюю линию. Кому покажешь?"
				_btn(h,m,"neighbour","Соседке Миры",0,219,515,true)
				_btn(h,m,"needles","Мастеру игл",0,297,515)
		elif j==0:
			if not located:
				story="Соседка показала две петли синей линии." if notch(s)==2 else "Мастер отогнул два зубца стальной нити."
				if not s.deeds.has(3):story="На рисунке Миры две прорези."
				story+=" Совмести оба конца с кольцами."
				limit=71
				_seal(h,m+Vector2(0,202),notch(s))
				_btn(h,m,"ccw","Влево",-195,306,172)
				_btn(h,m,"rub","Протереть",0,306,198,true)
				_btn(h,m,"cw","Вправо",195,306,172)
			elif plan==0 and not tool:
				story="Лаит  ·  Знак стоит на камне. Смотри, боковой колышек свободен. Он выдержит корень."
				_btn(h,m,"prop","Взять распорку",0,245,451,true)
			else:story="Из-под листа проступает кинжал Грыма. "+hint(i)+"."
		elif j==1:
			if not located:story="Кто-то под землёй спрашивает, чей ты ученик. У Грыма должен быть знак. "+hint(i)+"."
			elif plan<0:
				story="Ученик  ·  Кинжал? Да, я из школы Грыма. Меня зажало. Они слышат, как я скребусь. Можешь приподнять край? Или уведи их!"
				if s.decision!=1:_btn(h,m,"block","Разобрать край лаза",0,219,515,true)
				if s.decision!=0:_btn(h,m,"lure","Отвлечь погоню шумом",0,297,515)
			elif not tool:story="Ученик  ·  Не режь! Обвалится. "+hint(i)+"."
			elif plan==0:
				story="Сдвинь распорку под развилку корня. Когда я приподниму его, тяни за пояс."
				limit=83
				_fulcrum(h,m+Vector2(0,209))
				_btn(h,m,"hinge","Переставить",-133,295,243)
				_btn(h,m,"jack","Поднять",133,295,243,true)
			else:
				story="Ученик  ·  Ушли. Пока они ищут меня у трепала, прижми ветку. Я проползу под ней."
				_btn(h,m,"free","Прижать ветку",0,235,459,true)
		elif plan==1 and not tool:
			story="Ударь в трепало. В низине у дуба слышно даже эхо, а на опушке погоня увидит качающуюся колотушку."
			_btn(h,m,"strike","Ударить в трепало",0,235,460,true)
		else:story="Дубовая дощечка над ручьём. Ветер качает молоточек, но до доски тот не достаёт. "+hint(i)+"."
	r._fit(h,title,m.x,p.y+37,600,h.HIGHLIGHT,h.TITLE,30)
	r._paragraph(h,story,p+Vector2(33,66),592,limit)
	if s.field.note!="":r._fit(h,s.field.note,m.x,p.y+355,599,h.GOLD,h.BODY,19)
	if s.g.wild.active and not s.g.wild.sail() and not s.g.wild.danger():
		_btn(h,m,"resume","К герою",-206,416,169)
		_btn(h,m,"map","К цели", -18,416,176,true)
		_btn(h,m,"battle","Обычный путь",192,416,222)
	else:
		_btn(h,m,"resume","К герою",-139,416,305,true)
		_btn(h,m,"battle","Обычный путь",166,416,255)

class Carving extends "res://wild/places/atelier.gd":
	func make(i:int,j:int,mode:int)->Mesh:
		rng.seed=34030+10*i+j
		if i==3:
			if j==2:_coffer(mode)
			else:_rack(j,mode)
		elif j==0:_seal_post(mode)
		elif j==1:_passage(mode)
		else:_clapper(mode)
		return finish()

	func _rack(j:int,mode:int):
		for sign:float in S:
			for side:float in S:rod(Vector3(.74*sign,0,.37*side),Vector3(.74*sign,1.42,-.11*side),.067,BEAM,WOOD,7)
			rod(Vector3(.74*sign,.43,-.31),Vector3(.74*sign,.43,.31),.055,BRASS,WOOD,6)
		rod(Vector3(-.96,1.11,0),Vector3(.96,1.11,0),.094,OAK,WOOD,10)
		for n in 14:
			var x:=(n-7)*.086
			if mode==1 and n in range(3,11):continue
			var y:=.43+.074*cos(n*1.8)
			var c:=vary(IVORY if j==0 else Color("b86237"))
			rod(Vector3(x,1.14,0),Vector3(x,y,.167),.05,c,CLOTH,6)
			if n<3 or n>10:rod(Vector3(x,.69,.182),Vector3(x+.058,.755,.182),.022,SOOT)
		flag(.737,1.598,.05,.48,.44,ROSE if j else WATER_BLUE)

	func _coffer(mode:int):
		box(0,.42,0,1.41,.68,.851,BEAM,WOOD)
		for a:float in S:
			for b:float in S:box(a*.621,.418,b*.377,.211,.818,.161,IRON,METAL)
			box(0,.809,.418*a,1.482,.096,.096,BRASS,METAL)
		for k in 7:
			var y:=.895+sin(k*PI/6.)*.133
			if mode==0:box(0,y,(k-3)*.124,1.47,.122,.123,vary(OAK),WOOD)
			else:box(0,.857+k*.114,.454-y,1.47,.122,.123,vary(OAK),WOOD)
		if mode==0:trim(0,.653,.455,.281,.316,BRASS)
		else:
			for b in (2 if mode==2 else 3):
				ring((b-1)*.397,0,.81,.145,.889,.145,BRASS,METAL,10)
				ring((b-1)*.397,0,.889,.145,.889,.084,BRASS,METAL,10)
			box(.22,.814,.214,.556,.031,.231,IVORY,WOOD)

	func _seal_post(mode:int):
		rod(Vector3(0,-.12,0),Vector3(0,2.44,0),.167,BEAM,WOOD,8,.077)
		if mode<2:rod(Vector3(-.69,0,.04),Vector3(.041,1.41,.04),.082,OAK,WOOD,7)
		box(0,1.764,0,1.484,.498,.211,OAK,WOOD)
		for a:float in S:
			for b:float in S:rod(Vector3(a*.63,1.764+b*.08,.11),Vector3(a*.34,1.764,.11),.034,BRASS,METAL)
		trim(0,1.768,.132,.51,.431,WATER_BLUE if mode==0 else BRASS)
		if mode>0:
			rod(Vector3(0,1.638,.187),Vector3(0,1.907,.187),.067,SNOW,METAL,6,0.)
			rod(Vector3(-.126,1.685,.194),Vector3(.126,1.685,.194),.02,BRASS)
		flag(0,1.43,.16,.62,.81,WATER_BLUE)

	func _passage(mode:int):
		band(0,.36,.01,.653,.048,SOOT,WOOD,13)
		ring(0,-.37,0,.596,1.25,.378,BEAM,WOOD,11)
		ring(0,-.37,1.25,.378,1.25,0,OAK,WOOD,11)
		for a:float in S:
			for n in 4:
				var x:=a*(.377+.066*n)
				var foot:=Vector3(x*1.61+(.21 if a>0 and mode==1 else 0.),0,.94-n*.23)
				var knee:=Vector3(x,.45+.092*n+(.186 if mode==1 else 0.),.564-n*.223)
				rod(foot,knee,.086,vary(OAK),WOOD,7,.136)
				rod(knee,Vector3(a*.177,1.024,-.39),.133,vary(BEAM),WOOD,7,.198)
			for n in 7:
				var pt:=Vector3(a*rng.randf_range(.51,.91),0.,rng.randf_range(-.613,.133))
				rod(pt,pt+Vector3(.13*a,.32+.15*sin(n),.08),.109,vary(PINE),CLOTH,5,0.)
		if mode==1:rod(Vector3(.431,.03,.644),Vector3(.394,.705,.518),.094,IVORY,WOOD,6)
		elif mode==2:box(0,.089,.793,.433,.05,.316,IVORY,WOOD)
		else:rod(Vector3(-.434,.547,.564),Vector3(.419,.447,.54),.114,OAK,WOOD,7)

	func _clapper(mode:int):
		for a:float in S:rod(Vector3(a*.567,0,0),Vector3(a*.567,1.953,0),.096,BEAM,WOOD,8)
		rod(Vector3(-.732,1.854,0),Vector3(.732,1.854,0),.087,OAK,WOOD,8)
		for n in 4:box((n-1.5)*.23,1.193,-.087,.226,1.027-.051*n,.127,vary(OAK),WOOD)
		rod(Vector3(0,1.799,.13),Vector3(.452*mode,1.031,.157),.042,BRASS,METAL)
		rod(Vector3(.452*mode,1.031,.037),Vector3(.452*mode,1.031,.319),.123,IRON,METAL,10)
		if mode:flag(-.555,1.667,.217,.459,.618,ROSE)
