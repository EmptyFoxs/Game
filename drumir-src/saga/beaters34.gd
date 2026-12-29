extends RefCounted

# The gap opens only when the specific company occupying it has fallen.
# Choices and the last battlefield stay visible even if the party leaves.
const Figure=preload("res://portraits/figure.gd")
const STOPS=[Vector2(16,-5),Vector2(-20,-20),Vector2(20,-20)]
const LABELS=["Кирилл · дуб у ручья","Брод · пешие у настила","Северная просека · ловчие"]
const TITLES=["Низкая зарубка","Пустые стремена"]
const LORE=[
	"Пешие перешли по жердям. Последним Кирилл перенёс мальчишку со стрелой в сапоге. Медведь прорвал цепь и упал. Над лапой застыл Лаит.",
	"Мы увели конных вдоль просеки за пустой попоной. Медведь пробил строй и рухнул. Лаит держит у его лапы пустой Камень Души."
]
var marks:=0
var side:=-1
var stage:=0
var origin:=Vector2.ZERO
var started:=false
var cleared:=false

func reset():
	marks=0
	side=-1
	stage=0
	origin=Vector2.ZERO
	started=false
	cleared=false

func write(cfg):
	cfg.set_value("saga","beaters34",[marks,side,stage,origin,started,cleared])

func read_save(s,cfg):
	if s.current()!=13 or not s.field.step or s.receipt or not s.field.bits&1:return
	var a=cfg.get_value("saga","beaters34",[])
	if not a is Array or a.size()!=6 or not a[0] is int or a[0] not in range(4):return
	marks=a[0]
	if marks!=3 or not a[1] is int or a[1] not in [0,1] or s.decision not in [-1,a[1]]:return
	side=a[1]
	if not s.field.bits&(2<<side) or not a[2] is int or a[2] not in range(4):return
	stage=a[2]
	if stage!=3 or not is_same(a[4],true) or not a[3] is Vector2 or not a[3].is_finite():return
	if a[3].distance_to(s.g.wild.center(4)+STOPS[side+1])>4.4:return
	origin=a[3]
	started=true
	cleared=is_same(a[5],true)

func goal()->int:return side+1

func hint()->String:
	if cleared:return "Дай Кириллу знак · "+LABELS[goal()]
	if started:return "Останови стрелков · "+LABELS[goal()]
	return LABELS[goal()]

func pending(w)->bool:
	return started and not cleared and w.packs._ambushes.has(w.packs._quest_key(origin))

func killed(s):
	var w=s.g.wild
	if not w.active or not started or cleared or pending(w):return
	var group:String=w.packs._quest_key(origin)
	for f in s.g.foes:
		if f.dead and f.clock==0. and f.has("pack") and f.pack.group==group:
			cleared=true
			s.g.save_game()
			s.g.note(hint(),4.)
			return

func arrow(s)->int:
	# A repaired bow covers the outer bank. The amber stamp identifies
	# the hunting signal. Both cues are repeated visibly for a silent game.
	return int(s.traces.get(12)==1)

func act(s,j:int,key:String):
	var f=s.field
	var w=s.g.wild
	if j!=goal() or not f.bits&(1<<j):return
	f.note=""
	if j==0:
		if key in ["low","high"] and marks<3:marks|=1<<int(key=="high")
		elif marks==3 and key in ["foot","riders"]:
			var choice:=int(key=="riders")
			if s.decision not in [-1,choice]:return
			side=choice
			s.g.panel("")
			s.g.note(hint(),4.)
		else:return
	elif cleared:
		if key!="wave" or s.decision not in [-1,side] or w.danger():return
		s.trace_count=s.trace_needed()
		s.decision=side
		f.choice[13]=side
		f.reset()
		s._resolve()
		w.refresh()
		return
	elif stage<3:
		if side==0:
			if key not in ["reed","stone"]:return
			if int(key=="stone")==((stage+arrow(s))%2):stage+=1
			else:f.note="На воде дрожит тень стрелы. Переведи людей под укрытие."
		else:
			if key not in ["pin","stirrup","cloth"]:return
			if key==sequence(s)[stage]:stage+=1
			else:f.note="Пряжка держит. Придётся начать с другого конца."
	elif key=="stand" and not pending(w):
		var p:Vector2=w.objs[f.id(13,j)].pos
		if w.packs._ambushes.has(w.packs._quest_key(p)):
			f.note="Сначала отведи от брода прежнюю погоню."
			return
		origin=p
		started=true
		w.ambush(p,["archer"] if s.needed()==1 else ["archer","archer"])
		s.g.panel("")
		s.g.note(hint(),4.)
	else:return
	w.refresh()
	s.g.save_game()

func sequence(s)->Array:
	return ["cloth","pin","stirrup"] if arrow(s) else ["pin","stirrup","cloth"]

func button(h,m:Vector2,key:String,label:String,x:int,width:int,y:=289):
	h.button("saga_field_"+key,label,m+Vector2(x,y),width,true,66)

func draw(h,s,p:Vector2,j:int):
	var r=s.reader
	var m:=p+Vector2(329,0)
	var title:=hint()
	var body:="На опушке у дуба Кирилл ищет разрыв в цепи загонщиков. Выйди к знаку и коснись зарубок на стволе."
	var height:=165
	if j!=goal() or not s.field.bits&(1<<j):
		if side>=0:body="Иди к северной просеке. Замани конных за пустой попоной." if side else "Пешие сбились у настила. Подскажи, где им укрыться от стрел."
	elif j==0:
		title="Отметины на дубе"
		if marks!=3:
			body="Кирилл  ·  Один ход я прикрою. Ты поведёшь по другому. Глянь внимательнее, кто здесь прошёл?"
			height=114
			for n in 2:
				var x:=(n*2-1)*145
				var show:bool=(marks&(1<<n))!=0
				for a in 3:
					var point:=m+Vector2(x-28+a*28,207-n*22)
					h.draw_line(point+Vector2(-6,12),point+Vector2(6,-12),h.GOLD if show else h.BRASS,5.,true)
				r._fit(h,("След шпоры" if n else "Вода в лапте") if show else "Соскоблить мох",m.x+x,m.y+233,266,h.IVORY,h.BODY,19)
				button(h,m,"high" if n else "low","У седла" if n else "В траве",x,272)
		else:
			body="Кирилл  ·  Снизу ведут босых, высоко ветки сбиты шпорами. У брода можно вывести людей. На просеке — увести конных в сторону."
			for n in 2:
				if s.decision in [-1,n]:button(h,m,"riders" if n else "foot","По следу конных" if n else "Помочь пешим",(n*2-1)*148,282)
	elif cleared:
		body="Между двумя щитами открылся проход. Кирилл машет с того берега. Медведь повернул голову и смотрит прямо на тебя."
		if s.g.wild.danger():body+=" Сначала отбей остальных."
		else:button(h,m,"wave","Махнуть Кириллу",0,396)
	elif pending(s.g.wild):body="Стрелки держат край цепи. Прикрой выход и вернись сюда после боя."
	elif stage==3:
		body="Сдвинь последнюю жердь. Стрелки увидят тебя, зато люди успеют пройти." if side==0 else "Подними попону над седлом. Когда всадники уйдут, тебе останутся стрелки."
		r._fit(h,s.assistance() if s.assisted() else "На краю цепи два стрелка.",m.x,m.y+209,596,h.GOLD,h.BODY,21)
		button(h,m,"stand","Поднять попону" if side else "Сдвинуть жердь",0,384)
	elif side==0:
		title="Под стрелами · группа %d из 3"%(stage+1)
		body="Следопыт прикрывает камыши. После каждой группы он меняет берег." if not arrow(s) else "У камня блеснул знакомый знак на смоле. Сюда не стреляют. С каждым залпом укрытие меняется."
		height=118
		for n in 2:
			var sheltered:bool=(stage+arrow(s))%2==n
			var tone:Color=Color("76c8b3") if sheltered else Color("e29275")
			var x:=(n*2-1)*145
			for a in 3:
				var pt:=m+Vector2(x-40+a*40,188)
				if sheltered:h.draw_arc(pt+Vector2.DOWN*21,17,PI,TAU,13,tone,5.,true)
				else:
					h.draw_line(pt,pt+Vector2.DOWN*27,tone,3.,true)
					h.draw_polyline(PackedVector2Array([pt+Vector2(-6,20),pt+Vector2(0,27),pt+Vector2(6,20)]),tone,3.,true)
			r._fit(h,"Под прикрытием" if sheltered else "Под обстрелом",m.x+x,m.y+235,255,tone,h.BODY,20)
			button(h,m,"stone" if n else "reed","Камень" if n else "Камыши",x,270)
	else:
		title="Пустое седло · узел %d из 3"%(stage+1)
		body="Уздечка с клеймом из смолы. Под попоной скрыта чека. Она держит стремя." if arrow(s) else "Следопыт поднял край седла. Сначала чека, иначе стремя не снять. Под ним зажата попона."
		r._fit(h,["Всё на месте.","Освобождён первый ремень.","Осталась одна застёжка."][stage],m.x,m.y+213,591,h.GOLD,h.BODY,22)
		for n in 3:
			if ["pin","stirrup","cloth"][n] not in sequence(s).slice(0,stage):
				button(h,m,["pin","stirrup","cloth"][n],["Чека","Стремя","Попона"][n],(n-1)*191,181)
	r._fit(h,title,m.x,p.y+38,609,h.HIGHLIGHT,h.TITLE,29)
	r._paragraph(h,body,p+Vector2(33,61),592,height)
	if s.field.note!="":r._fit(h,s.field.note,m.x,m.y+350,604,h.GOLD,h.BODY,19)
	button(h,m,"resume","К герою",-202,176,415)
	if s.g.wild.active and not s.g.wild.danger():button(h,m,"map","К цели",-16,170,415)
	if not started:button(h,m,"battle","Обычный путь",188,222,415)

func visible(s,item:Dictionary,done:int):
	var j:int=item.mark
	var path:=done if done>=0 else side
	if j>0 and j!=path+1:return false
	var mode:=done+16 if done>=0 else marks if j==0 else stage+int(cleared)
	if item.get("revision",-1)==mode:
		if j==0 and item.node.has_node("Cast_Кирилл") and s.g.wild.pos().distance_squared_to(item.pos)<144.:
			var now:float=s.g.wild.travel_time
			var dt:=clampf(now-item.get("pulse",now),0.,.2)
			item.pulse=now
			if dt>0.:item.node.get_node("Cast_Кирилл").animate(dt)
		return true
	item.revision=mode
	var root:Node3D=item.node
	for child in root.get_children():child.free()
	var part:=MeshInstance3D.new()
	part.name="Blind"
	part.material_override=s.g.wild.places._material
	part.mesh=Blind.new().build(j,mode,path)
	root.add_child(part)
	if j==0 and done<0:
		var actor:=Figure.new()
		root.add_child(actor)
		actor.make("Кирилл")
		actor.position=Vector3(-.98,0,.19)
		actor.rotation.y=1.03
	item.title=TITLES[done] if done>=0 else LABELS[j]
	return true

class Blind extends "res://wild/places/atelier.gd":
	func build(j:int,mode:int,path:int)->Mesh:
		rng.seed=34130+j
		if j==0:
			ring(0,0,.013,.36,1.28,.249,BEAM,WOOD,12)
			ring(0,0,1.28,.249,2.071,.105,OAK,WOOD,10)
			for n in 7:
				var a:=n*TAU/7.
				rod(polar(0,.58,0,.17,a),polar(0,.05,0,.74,a-.243),.136,BEAM,WOOD,7,.024)
				var tip:=polar(0,1.89+.21*sin(5.*a),0,.871,a)
				rod(Vector3(0,1.52+.081*sin(a),0),tip,.091,OAK,WOOD,7,.045)
				for i in 3:
					var at:=tip+Vector3(.257*sin(i*2.),.26*i,.288*cos(i*2.))
					ring(at.x,at.z,at.y-.146,.197,at.y+.115,.367,vary(PINE),CLOTH,8)
					ring(at.x,at.z,at.y+.115,.367,at.y+.342,.017,vary(PINE),CLOTH,8)
			for n in 2:
				for i in 3:
					var at:=Vector3(-.093,.334+n*.793+i*.112,.324-n*.051)
					rod(at,at+Vector3(.174,.063,0),.032,IVORY if mode>=16 or mode&(1<<n) else PINE,WOOD)
			if mode>=16:flag(.63,1.85,.16,.47,.601,IVORY if path==0 else ROSE)
		elif j==1:
			for i in 5:
				var x:=(i-2)*.235
				var a:=Vector3(x,.101,-.841)
				rod(a,a+Vector3(.114,.02,1.614),.124,vary(OAK),WOOD,7)
			for k:float in S:
				rod(Vector3(k*.68,0,0),Vector3(k*.64,1.47,-.114),.082,BEAM,WOOD,6,.037)
			if mode<3:rod(Vector3(-.72,.877,0),Vector3(.731,1.183,0),.078,OAK,WOOD,6)
			if mode>=16:lantern(.647,-.076,.013,.71)
		else:
			for k:float in S:
				for a:float in S:rod(Vector3(k*.353,.0,a*.437),Vector3(k*.11,.91,a*.361),.064,BEAM,WOOD,7)
			rod(Vector3(0,.92,-.677),Vector3(.0,.914,.681),.119,OAK,WOOD,8)
			for k:float in S:
				var tip:=Vector3(.01,1.217,k*.365)
				rod(Vector3(0,.92,k*.297),tip,.143,OAK,WOOD,7,.081)
				rod(tip,tip+Vector3(.21,.05,.0),.059,BRASS,METAL,6)
				if mode<3:rod(tip,tip+Vector3(k*.451,-.72,.03),.041,BRONZE,METAL,6)
			if mode>=3:flag(.0,1.351,.42,.86,.773,ROSE)
		return finish()
