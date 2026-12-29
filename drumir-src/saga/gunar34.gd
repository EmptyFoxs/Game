extends RefCounted

# Gunar's stall, the cellar partition and the apprentice's home. Reuse
# ordinary rooms, doorways and walking distances, including on resume.
const SITES={
	"market":["gunar34_counter","Лавка Гунара",Vector2(3.05,3.51),Vector3(3.93,.01,2.94)],
	"cellar":["gunar34_gate","Складская дверь",Vector2(1.68,2.44),Vector3(2.49,.01,2.63)],
	"house":["gunar34_heir","Сирота ученика",Vector2(2.21,1.43),Vector3(3.07,.01,1.86)]
}
const TITLES=["Место за столом","Двойное клеймо"]
const LORE=[
	"Девочка узнала скол. «Отец всегда начинал резец с этой стороны». Гунар поставил у прилавка ещё одну чашку. Эрик ждёт вестей о пропавшем обозе.",
	"Знак подошёл к двери. С внутренней стороны выбито ещё одно клеймо. Гунар запер склад и отдал Эрику новую зацепку о пропавшем обозе."
]
const OBJECTS=["Кружка","Монета","Тесак","Свеча"]
const SOLUTION=[2,3,0,1]
var order:=[0,1,2,3]
var proof:=false
var side:=-1
var caught:=false
var note:=""

func reset():
	order=[0,1,2,3]
	proof=false
	side=-1
	caught=false
	note=""

func write(cfg):
	cfg.set_value("saga","gunar34",[order.duplicate(),proof,side,caught])

func read_save(s,cfg):
	if s.current()!=9 or not s.field.step or s.receipt:return
	var a=cfg.get_value("saga","gunar34",[])
	if not a is Array or a.size()!=4 or not a[0] is Array or a[0].size()!=4:return
	for i in 4:
		if not a[0][i] is int or a[0].count(i)!=1:return
	order=a[0].duplicate()
	proof=order==SOLUTION and is_same(a[1],true)
	if not proof or not a[2] is int or a[2] not in [0,1] or s.decision not in [-1,a[2]]:return
	side=a[2]
	caught=side==1 and is_same(a[3],true)

func task()->String:
	if not proof or caught:return "market"
	return "house" if side==0 else "cellar"

func hint()->String:
	if caught:return "Рынок · верни Гунару слепок"
	if not proof:return "Рынок · лавка Гунара"
	if side==0:return "Дом · отдай знак дочери ученика"
	return "Подвал · "+("сними слепок" if side==1 else "проверь второе дно")

func route(l)->String:
	if l.g.in_city:return "quarter"
	if l.w.active:return "door"
	if l.kind=="siege":return "battle"
	if l.annex:return "backdoor"
	if l.region!=0:return "exit"
	if l.kind=="city":return task()
	return SITES[task()][0] if task()==l.kind else "exit"

func here(s)->bool:
	var l=s.g.locals
	return l.active and l.region==0 and task()==l.kind and l.near(SITES[task()][0])

func install(l):
	if not l.active or l.region!=0 or not SITES.has(l.kind):return
	var s=l.g.saga
	var done:int=s.field.choice.get(9,-1)
	var current:bool=s.current()==9 and s.field.playing(s)
	var row:Array=SITES[l.kind]
	var key:String=row[0]
	var old:Node=l.root.get_node_or_null(key)
	if old:old.free()
	l.sites.erase(key)
	if done<0 and (not current or task()!=l.kind):return
	if done==1 and l.kind=="house":return
	var obj:=MeshInstance3D.new()
	obj.name=key
	obj.mesh=Stall.new().build(l.kind,done,caught)
	obj.material_override=l.streets._material._material
	obj.position=row[3]
	l.root.add_child(obj)
	l.sites[key]={"key":key,"title":row[1] if done<0 else TITLES[done],"pos":row[2]}
	if l.kind=="market":
		var actor=l.g.castbook.spawn(obj,"Гунар",Vector2(.01,-2.1))
		actor.rotation.y=-.56
	elif l.kind=="house":
		var guest=Heir.new()
		obj.add_child(guest)
		guest.make("Heir")
		l.g.castbook.live.append(guest)
		guest.position=Vector3(.29,0.,1.57)
		guest.rotation.y=-2.12

func use(l,key:String):
	if not SITES.has(l.kind) or key!=SITES[l.kind][0] or not l.near(key):return
	var s=l.g.saga
	if s.field.choice.has(9):
		l.g.note(LORE[s.field.choice[9]],5.)
		return
	if s.current()!=9 or not s.field.playing(s) or not here(s):return
	note=""
	s.open()

func _finish(s):
	if side not in [0,1] or s.decision not in [-1,side]:return
	s.trace_count=s.trace_needed()
	s.decision=side
	s.field.choice[9]=side
	s.field.reset()
	s._resolve()
	install(s.g.locals)

func _move(s):
	s.g.panel("")
	s.g.note(hint(),4.)
	install(s.g.locals)

func engraving(s)->String:
	return ["stones","letters","knot"][s.field.choice.get(8,-1)+1]

func act(s,key:String):
	var l=s.g.locals
	if key=="lead":
		if l.active and l.sites.has(route(l)):
			s.g.panel("")
			l._approach(route(l))
		return
	if not here(s):return
	note=""
	if not proof:
		if key in ["swap0","swap1","swap2"]:
			var i:=int(key.right(1))
			var prior:int=order[i]
			order[i]=order[i+1]
			order[i+1]=prior
		elif key=="show":
			if order!=SOLUTION:note="Гунар  ·  Тесак нужен мне слева. Попробуй ещё."
			else:
				proof=true
				_move(s)
		else:return
	elif side<0:
		if key not in ["orphan","lock"]:return
		var pick:=int(key=="lock")
		if s.decision not in [-1,pick]:return
		side=pick
		if side==0:_move(s)
	elif side==0:
		if key!="give":return
		_finish(s)
		return
	elif not caught:
		if key not in ["letters","knot","stones"]:return
		if key!=engraving(s):note="Знак не сел в паз. Сверь гравировку на кружке."
		else:
			caught=true
			_move(s)
	else:
		if key!="return":return
		_finish(s)
		return
	s.g.save_game()

func _object(h,at:Vector2,id:int):
	var steel:=Color("a0c3c6")
	match id:
		0:
			h.draw_arc(at+Vector2(13,1),12,-1.73,1.73,15,h.GOLD,5.,true)
			h.draw_rect(Rect2(at-Vector2(15,17),Vector2(30,36)),Color("996038"))
			for y in [-13,12]:h.draw_line(at+Vector2(-16,y),at+Vector2(16,y),h.GOLD,4.,true)
		1:
			h.draw_circle(at,20,h.GOLD)
			h.draw_circle(at,15,Color("57351f"),false,3.)
			h.gem(at,8,h.BRASS)
		2:
			h.draw_line(at+Vector2(-33,-10),at+Vector2(-5,-10),h.BRASS,8.,true)
			h.draw_colored_polygon(PackedVector2Array([at+Vector2(-6,-15),at+Vector2(26,-15),at+Vector2(23,9),at+Vector2(13,15),at+Vector2(-6,13)]),steel)
			h.draw_circle(at+Vector2(17,-7),3,Color("36332d"))
		3:
			h.draw_rect(Rect2(at+Vector2(-8,-8),Vector2(16,28)),h.IVORY)
			h.draw_line(at+Vector2(-17,20),at+Vector2(17,20),h.BRASS,5.)
			h.gem(at-Vector2(0,20),10,Color("ff9140"))

func draw(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var r=s.reader
	var l=s.g.locals
	var text:=""
	var height:=124.
	r._fit(h,hint(),m.x,p.y+36,609,h.HIGHLIGHT,h.TITLE,30)
	if not here(s):
		text="Гунар ждёт у правого прилавка. На нём вырезаны три Камня Душ." if not proof else "Снова наполни кружку. Из-под донца сочится вода. Две половинки знака звенят о край."
		if side==0:text="Дочь ученика ждёт дома. Ей обещали работу, но без половинки знака больше не пускают к прилавку."
		elif caught:text="Гунар просил вернуться. Теперь можно показать ему оттиск с внутренней стороны двери."
		elif side==1:text="Проверь замочную скважину на перегородке в погребе."
		if l.active and l.sites.has(route(l)):h.button("saga_field_lead","Идти · "+l.sites[route(l)].title,m+Vector2(0,264),516,true,68)
		elif l.w.active and not l.w.danger():h.button("saga_field_map","Показать на карте",m+Vector2(0,264),390,true,68)
	elif not proof:
		text="Гунар  ·  Монета на правом краю. Кружка справа от свечи, тесак слева. Меняй соседние предметы."
		height=86.
		for j in 4:
			var x:float=m.x+(j-1.5)*141.
			_object(h,Vector2(x,m.y+178),order[j])
			r._fit(h,OBJECTS[order[j]],x,m.y+216,121,h.IVORY,h.BODY,19)
		for j in 3:h.button("saga_field_swap"+str(j),["1 ↔ 2","2 ↔ 3","3 ↔ 4"][j],m+Vector2((j-1)*141,266),128,false,61)
		h.button("saga_field_show","Показать знак",m+Vector2(0,334),355,true,61)
	elif side<0:
		text="У складской двери ты снимаешь второе дно. Одна половинка знака откроет склад, другая даёт право на ремесло. Кто получит целую пару?"
		if s.decision!=1:h.button("saga_field_orphan","Отнести дочери ученика",m+Vector2(0,239),510,true,66)
		if s.decision!=0:h.button("saga_field_lock","Проверить дверь склада",m+Vector2(0,316),510,false,66)
	elif side==0:
		text="Девочка  ·  Я знала, что он не продаст мой знак. Пока Гунар молчал, я выучилась ставить отцовское клеймо. Хочешь, покажу?"
		h.button("saga_field_give","Отдать половинки",m+Vector2(0,264),456,true,68)
	elif not caught:
		var clue:String={"letters":"имя с ошейника","knot":"петля с ошейника","stones":"три Камня Душ"}[engraving(s)]
		text="На дне кружки — "+clue+". Наложи знак на подходящую выемку и сними слепок."
		for n in 3:h.button("saga_field_"+["letters","knot","stones"][n],["Буквы","Узел","Камни"][n],m+Vector2((n-1)*195,267),180,true,65)
	else:
		text="Гунар  ·  Под моим клеймом другая рука. Эрик говорил, что видел такой знак на телеге. Я думал, она сгорела вместе с учеником."
		h.button("saga_field_return","Передать слепок",m+Vector2(0,264),449,true,68)
	r._paragraph(h,text,p+Vector2(33,61),592,height)
	if note!="":r._fit(h,note,m.x,m.y+(376 if not proof else 352),600,h.GOLD,h.BODY,18)
	h.button("saga_field_resume","К герою",m+Vector2(-141,420),302,true,63)
	h.button("saga_field_battle","Обычный путь",m+Vector2(169,420),252,false,63)

class Heir extends "res://portraits/figure.gd":
	func make(key:String):
		name=key
		who="Дочь ученика"
		body=Node3D.new()
		body.name="Body"
		add_child(body)
		var kit:=Wardrobe.new()
		kit.select("Алёнка")
		kit.who=who
		kit.suit="courier"
		kit.crown="band"
		kit.main="scroll"
		kit.cloth=Color("28675b")
		kit.mane=Color("59332a")
		Tailor.new().dress(self,kit)
		animate(0.)
		set_process(false)

class Stall extends "res://wild/places/atelier.gd":
	func _cup(x:float):
		ring(x,0,1.04,.132,1.392,.166,BRONZE,METAL,13)
		for y in [1.08,1.34]:band(x,0,y,.171,.029,BRASS,METAL,13)
		band(x,0,1.372,.141,.009,DARK,METAL,13)
		for n in 5:
			var a:=PI*n/5.
			var b:=PI*(n+1)/5.
			rod(Vector3(x+.14+sin(a)*.11,1.222+cos(a)*.104,0),Vector3(x+.14+sin(b)*.11,1.222+cos(b)*.104,0),.022,BRASS,METAL,6)
	func build(room:String,done:int,caught:bool)->Mesh:
		rng.seed=34009
		if room=="market":
			for x:float in S:box(x*.855,.505,0,.119,1.01,.131,BEAM,WOOD)
			box(0,.979,0,1.962,.124,.402,OAK,WOOD)
			for i in 3:jewel((i-1)*.24,.965,.235,.109,[ROSE,WATER_BLUE,BRASS][i],LIGHT)
			_cup(.08)
			if done==0:_cup(.633)
			else:
				band(.609,0,1.073,.064,.302,IVORY,CLOTH,9)
				jewel(.609,1.445,0,.075,FIRE,LIGHT)
			rod(Vector3(-.892,1.092,0),Vector3(-.548,1.092,0),.053,BEAM,WOOD,7)
			box(-.397,1.106,0,.311,.072,.285,SNOW,METAL)
			if caught or done==1:box(-.384,1.165,0,.23,.029,.194,ROSE,CLOTH)
		elif room=="cellar":
			for n in 7:box(0,.944,(n-3)*.204,.122,1.862,.191,vary(OAK),WOOD)
			for y in [.19,1.48]:box(-.093,y,0,.058,.108,1.508,IRON,METAL)
			rod(Vector3(-.089,.211,-.598),Vector3(-.089,1.448,.588),.076,BEAM,WOOD,6)
			for i in (2 if done==1 else 1):jewel(-.185,.927,.281-i*.559,.149,BRASS,METAL)
		else:
			box(0,1.064,0,.469,.063,.413,IVORY,CLOTH)
			for n in 2:jewel((n-.5)*.139,1.127,0,.086,BRASS if done==0 else IRON)
		return finish()
