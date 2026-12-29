extends RefCounted

# 008. Read the movement and mist together, then draw the pursuit outside
# the village's 22 m sanctuary. Both paths use the normal pack/save system.
const Figure=preload("res://portraits/figure.gd")
const STOPS=[Vector2(-14,-6),Vector2(-20,-20),Vector2(20,-20)]
const LABELS=["Лаит · у подножия","Западная засека","Восточный след"]
const TITLES=["Имя на ошейнике","Узел на следу"]
const LORE=[
	"Тузик вернулся прикрыть эльфа. Пока мы держали засеку, Лаит разглядел старое имя на ошейнике. «Я позову тебя так только один раз. Хочешь — обернись».",
	"Мы увели стаю за шкурой. Гнол долго смотрел вслед, потом сам выбрал дорогу назад. На пустом ошейнике Лаит завязал узел вместо поводка."
]
const LANES=["Камень","Ель","Ручей"]
var seen:=0
var found:=false
var side:=-1
var started:=false
var cleared:=false
var origin:=Vector2.ZERO

func reset():
	seen=0
	found=false
	side=-1
	started=false
	cleared=false
	origin=Vector2.ZERO

func write(cfg):
	cfg.set_value("saga","tuzik34",[seen,found,side,started,cleared,origin])

func read_save(s,cfg):
	if s.current()!=8 or not s.field.step or s.receipt or not s.field.bits&1:return
	var a=cfg.get_value("saga","tuzik34",[])
	if not a is Array or a.size()!=6 or not a[0] is int or a[0] not in range(8):return
	seen=a[0]
	found=seen==7 and is_same(a[1],true)
	if not found or not a[2] is int or a[2] not in [0,1] or s.decision not in [-1,a[2]]:return
	side=a[2]
	if not s.field.bits&(2<<side) or not is_same(a[3],true) or not a[5] is Vector2:return
	if a[5].distance_to(s.g.wild.center(1)+STOPS[side+1])>4.4 or not a[5].is_finite():return
	origin=a[5]
	started=true
	cleared=is_same(a[4],true)

func goal()->int:
	return 0 if side<0 or cleared else side+1

func lane(s)->int:
	return [2,0,1][s.traces.get(7,-1)+1]

func hint()->String:
	if cleared:return "Назад к Лаиту · отпусти поводок"
	if started:return "Разбей погоню · "+LABELS[side+1]
	if side>=0:return LABELS[side+1]+" · позови стаю"
	return "Лаит у Холма Гнолов · найди Тузика"

func pending(w)->bool:
	return started and not cleared and w.packs._ambushes.has(w.packs._quest_key(origin))

func killed(s):
	var w=s.g.wild
	if not w.active or not started or cleared or pending(w):return
	# An arbitrary kill, an unloaded enemy or an empty pack list cannot
	# substitute for defeating the final member of this particular group.
	var group:String=w.packs._quest_key(origin)
	for enemy in s.g.foes:
		if enemy.dead and enemy.clock==0. and enemy.has("pack") and enemy.pack.group==group:
			cleared=true
			s.g.save_game()
			s.g.note(hint(),4.)
			return

func act(s,j:int,key:String):
	var f=s.field
	var w=s.g.wild
	if j<0 or goal()!=j or not f.bits&(1<<j):return
	f.note=""
	if cleared:
		if key!="release" or s.decision not in [-1,side]:return
		s.trace_count=s.trace_needed()
		s.decision=side
		f.choice[8]=side
		f.reset()
		s._resolve()
		w.refresh()
		return
	if not found:
		if key not in ["at0","at1","at2"]:return
		var track:=int(key.right(1))
		if seen!=7:seen|=1<<track
		elif track==lane(s):found=true
		else:f.note="След не меняется. Этот лежит." if track==(lane(s)+1)%3 else "Пар выдаёт живого. Посмотри ещё раз."
	elif side<0:
		if key not in ["hold","mislead"]:return
		var pick:=int(key=="mislead")
		if s.decision not in [-1,pick]:return
		side=pick
		s.g.panel("")
		s.g.note(hint(),4.)
	elif key=="call" and not pending(w):
		var at:Vector2=w.objs[f.id(8,j)].pos
		if w.packs._ambushes.has(w.packs._quest_key(at)):
			f.note="Сначала отбейся от прежней погони."
			return
		origin=at
		started=true
		w.packs.ambush(origin,["worker","scout"] if side==0 else ["worker","archer"])
		s.g.panel("")
		s.g.note(hint(),4.)
	else:return
	w.refresh()
	s.g.save_game()

func draw(h,s,p:Vector2,j:int):
	var f=s.field
	var m:=p+Vector2(329,0)
	var r=s.reader
	var text:=hint()
	var here:bool=j>=0 and j==goal() and (f.bits&(1<<j))!=0
	r._fit(h,"Первый приказ" if found else "Новый поводырь",m.x,p.y+39,600,h.HIGHLIGHT,h.TITLE,30)
	if here and not found:
		text="Лаит  ·  Я не могу открыть глаза. Кто из троих бежит без дыхания? Проверь все следы." if seen!=7 else "Выбери, за кем идти. Кто прошёл по снегу, не оставив облачка пара?"
		for n in 3:
			var x:float=m.x+(n-1)*194
			var still:bool=n==(lane(s)+1)%3
			var mist:bool=n==(lane(s)+2)%3
			if seen&(1<<n):
				for k in (1 if still else 4):
					var at:=Vector2(x+(k-1.5)*24 if not still else x,m.y+188+(k%2)*12)
					h.draw_circle(at,7,h.GOLD)
					for t in 3:h.draw_circle(at+Vector2(8,t*6-6),2.4,h.GOLD)
				if mist:
					for t in 3:h.draw_arc(Vector2(x+48+t*8,m.y+173-t*3),9+t*2,-1.3,.9,9,Color("91dce3"),2.)
				r._fit(h,"Лежит" if still else "Бежит · пар" if mist else "Бежит · без пара",x,m.y+239,174,h.IVORY,h.BODY,20)
			h.button("saga_field_at"+str(n),LANES[n],Vector2(x,m.y+291),181,seen==7 or not seen&(1<<n),64)
	elif here and cleared:
		text="Лаит  ·  Его зовут по имени. Если ослаблю ремень, он уйдёт?\nГнол толкает руку эльфа носом и ждёт."
		h.button("saga_field_release","Разжать ладонь",m+Vector2(0,278),357,true,68)
	elif here and side<0:
		text="Лаит  ·  Я сказал «Тузик», и он ткнулся мне в колено. А там, за холмом, его уже зовут по-другому. Погоня близко."
		r._fit(h,"Запад · держать засеку. Восток · увести стрелка.",m.x,m.y+219,600,h.GOLD,h.BODY,21)
		for n in 2:
			if s.decision in [-1,n]:h.button("saga_field_"+["hold","mislead"][n],["Прикрыть Лаита","Ложный след"][n],m+Vector2((n-.5)*302,287),286,true,65)
	elif here and not pending(s.g.wild):
		text="За рогаткой есть проход. Лаит успеет уйти, если перехватишь двоих здесь." if side==0 else "Привяжи шкуру к ветке. Вскинешь её — стрелок и загонщик придут сюда."
		h.button("saga_field_call","Ударить в щит" if side==0 else "Поднять шкуру",m+Vector2(0,278),357,true,68)
	else:
		text+=".\n"+("Держись за чертой поселения. Когда падёт последний, вернись к эльфу." if started and not cleared else "Дойди до метки и осмотри её на месте.")
	r._paragraph(h,text,p+Vector2(34,65),590,101 if not found else 144)
	if f.note!="":r._fit(h,f.note,m.x,m.y+354,604,h.GOLD,h.BODY,19)
	h.button("saga_field_resume","К герою",m+Vector2(-202,416),171,false,64)
	if s.g.wild.active and not s.g.wild.danger():h.button("saga_field_map","К цели",m+Vector2(-18,416),168,true,64)
	if not started:h.button("saga_field_battle","Обычный путь",m+Vector2(192,416),224,false,64)

func visible(s,item:Dictionary,done:int):
	var j:int=item.mark
	var mode:=done+4 if done>=0 else 3 if cleared else 2 if started else int(found) if not j else int(side==j-1)
	if item.get("revision",-1)==mode:
		if j==0 and s.g.wild.pos().distance_squared_to(item.pos)<144.:
			var now:float=s.g.wild.travel_time
			var dt:=clampf(now-item.get("pulse",now),0.,.2)
			item.pulse=now
			if dt>0.:
				for actor in item.node.get_children():
					if actor is Figure:actor.animate(dt)
		return
	item.revision=mode
	var root:Node3D=item.node
	for child in root.get_children():child.free()
	var prop:=MeshInstance3D.new()
	prop.name="Trail"
	prop.mesh=Hunt.new().make(j,side if done<0 else done,done>=0)
	prop.material_override=s.g.wild.places._material
	root.add_child(prop)
	if j==0:
		for person in ["Лаит","Тузик"]:
			if person=="Тузик" and not found and done<0:continue
			var actor=Figure.new()
			root.add_child(actor)
			actor.make(person)
			actor.position.x=-.81 if person=="Лаит" else .86
			actor.rotation.y=1.23 if person=="Лаит" else (-1.33 if done!=1 else .75)
	item.title=TITLES[done] if done>=0 else LABELS[j]

class Hunt extends "res://wild/places/atelier.gd":
	func make(j:int,side:int,done:bool)->Mesh:
		rng.seed=34800+j
		if j==0:
			for n in 8:
				var p:=polar(0,.093,0,.445,TAU*n/8.)
				rod(p,p+Vector3.UP*.22,.067,IVORY,WOOD,6,.043)
				jewel(p.x,.351,p.z,.058,WATER_BLUE,LIGHT)
			band(0,0,.163,.198,.067,BRASS,METAL,12)
		else:
			for n:float in S:
				var a:=Vector3(n*.51,0,.25)
				rod(a,Vector3(n*.47,1.48,-.14),.093,BEAM,WOOD,7,.032)
				if j==1:rod(Vector3(n*.51,0,-.37),a+Vector3(0,1.156,-.29),.076,OAK,WOOD,6)
			rod(Vector3(-.647,1.28,-.104),Vector3(.647,1.28,-.104),.069,BEAM,WOOD,7)
			if j==2:flag(0,1.274,-.047,.922,.696,ROSE if side==1 else OAK)
			if j==1 or side==1:
				for n in 4:rod(Vector3(-.56,.91-n*.128,0),Vector3(.56,1.12-n*.105,0),.037,IVORY,CLOTH,6)
			if done and j==side+1:flag(.495,1.511,.01,.471,.664,WATER_BLUE)
		return finish()
