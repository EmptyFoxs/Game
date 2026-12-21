extends "res://domain/panel.gd"

const Book=preload("res://journey/sources.gd")
const Wards=preload("res://districts/wards.gd")
const Shops=preload("res://market/shops.gd")
const Tales=preload("res://districts/chronicle.gd")
const ROWS=6
var g
var index:=0
var areas:=false
var previous:=""
var pin:=-1

func walking()->bool:return g.locals.active and g.locals.kind=="memory"
func allowed()->bool:return g.in_city or (g.locals.active and g.locals.kind in ["memory","city"])
func _ink(i:int,n:int)->String:return "folio/%d/%d"%[i,n]
func count_at(i:int)->int:
	var count:=0
	for n in 3:
		if g.locals.marks.has(_ink(i,n)):count+=1
	return count
func _total()->int:return Book.AREAS.size() if areas else Book.WALKS.size()
func _title(i:int)->String:return g.wild.hub_name(i) if areas else Book.WALKS[i].name
func open():
	previous=g.page
	areas=false
	pin=-1
	if walking():index=g.locals.level
	else:index=0
	g.panel("folio")
func back():
	pin=-1
	g.panel(previous)

# A memory is a peaceful detour. It never discovers an overland destination
# or triggers a quest for the district on which the artwork was based.
func _depart():
	if areas or not allowed():return
	var l=g.locals
	if not walking():
		l.marks["folio/start"]=g.in_city
		l.marks["folio/door"]=l._pos()
	if walking() and l.level==index:g.panel("")
	else:l.enter(l.area(),"memory",index)

func _return():
	if not walking():return
	var l=g.locals
	if l.marks.get("folio/start",false):
		l.saved=false
		g.town.go_home()
	else:
		l._capture()
		l.last=l.marks.get("folio/door",Vector2.ZERO)
		l.enter(l.region,"city",0,"",true)

func _next():
	var l=g.locals
	for n in 3:
		if not l.marks.has(_ink(l.level,n)):
			l._approach("seal"+str(n))
			return
	open()
	index=(index+1)%Book.WALKS.size()

func interact(key:String):
	var l=g.locals
	if key=="exit":_return()
	elif key.begins_with("seal"):
		open()
		pin=int(key.right(1))
		l.marks[_ink(index,pin)]=true
		g.save_game()
	elif l.sites.has(key):g.note(l.sites[key].say,4.)

func command(cmd:String):
	if cmd=="folio_open" and (g.page=="adventure" or (g.page=="" and walking())):
		open()
		return
	if g.page=="" and walking():
		if cmd=="folio_next":_next()
		elif cmd=="folio_exit":_return()
		return
	if g.page!="folio":return
	pin=-1
	match cmd:
		"folio_back":back()
		"folio_go":_depart()
		"folio_areas","folio_walks":
			areas=cmd=="folio_areas"
			index=g.locals.area() if areas else (g.locals.level if walking() else 0)
		"folio_prev":index=((int(index/ROWS)-1+ceili(_total()/float(ROWS)))%ceili(_total()/float(ROWS)))*ROWS
		"folio_more":
			index=(int(index/ROWS)+1)*ROWS
			if index>=_total():index=0
		"folio_follow":
			if walking():
				g.panel("")
				_next()
		_:
			if cmd.begins_with("folio_pick_"):index=clampi(int(cmd.trim_prefix("folio_pick_")),0,_total()-1)

func paint(h):
	var o:Vector2=((h.size-Vector2(1216,676))*.5).round()
	h.grad(Rect2(Vector2.ZERO,h.size),Color("102530fe"),Color("09121bfe"),true)
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	h.words("Города из книг",o+Vector2(8,37),48,h.IVORY,h.TITLE,0.)
	h.button("folio_walks","Прогулки  ·  %d"%Book.WALKS.size(),o+Vector2(624,39),276,not areas,58)
	h.button("folio_areas","Области  ·  %d"%Book.AREAS.size(),o+Vector2(918,39),276,areas,58)
	h.button("folio_back","Назад",o+Vector2(1141,39),147,false,58)
	var first:=int(index/ROWS)*ROWS
	var completed:=0
	for i in Book.WALKS.size():completed+=int(count_at(i)==3)
	for i in range(first,mini(first+ROWS,_total())):
		var b:=Rect2(o+Vector2(4,103+(i-first)*81),Vector2(486,71))
		var c:Color=JADE if i==index else Color("7299a8")
		_box(h,b,c)
		if i==index:h.draw_rect(b.grow(-6),Color(JADE,.11))
		h.zones["folio_pick_"+str(i)]=b
		var y:=b.get_center().y
		_fit(h,"%02d"%(i+1),b.position.x+32,y,39,c,h.BODY,19)
		_fit(h,_title(i),b.position.x+61,y,406 if areas else 358,c if i==index else h.IVORY,h.BODY,24,0.)
		if not areas:
			for j in 3:h.draw_circle(Vector2(b.end.x-51+j*16,y),5.,h.GOLD if g.locals.marks.has(_ink(i,j)) else Color("426070"))
	h.button("folio_prev","‹",o+Vector2(68,631),124,false,59)
	h.button("folio_more","›",o+Vector2(428,631),124,false,59)
	h.words("%d  /  %d"%[int(index/ROWS)+1,ceili(_total()/float(ROWS))],o+Vector2(248,631),25,h.IVORY)
	var note:Dictionary=Book.AREAS[index] if areas else Book.WALKS[index]
	_box(h,Rect2(o+Vector2(515,104),Vector2(700,473)),Color("d4ae6a"))
	var p:=o+Vector2(545,140)
	_fit(h,_title(index),p.x,p.y,639,h.IVORY,h.TITLE,40,0.)
	_fit(h,note.source,p.x,p.y+47,639,h.GOLD,h.BODY,22,0.)
	_paragraph(h,note.fact,p+Vector2(0,75),635,147)
	h.draw_line(p+Vector2(0,229),p+Vector2(636,229),Color("5c6967"),1.6)
	var label:String
	var detail:String
	if areas:
		label="В игре  ·  "+Wards.LIST[index][0]
		detail="Ориентир — «%s». Здесь работает %s. Местный товар — «%s»."%[Tales.PLACES[index][0],Shops.nameplate(index),Shops.LIST[index][4]]
	elif pin>=0:
		label=note.poi[pin]+"  ·  %d/3"%count_at(index)
		detail=note.notes[pin]
	else:
		label="В игре  ·  осмотрено %d из 3"%count_at(index)
		detail=note.design
	_fit(h,label,p.x,p.y+264,638,JADE,h.BODY,24,0.)
	_paragraph(h,detail,p+Vector2(0,291),635,127)
	if areas:_fit(h,"Записи о мире  ·  "+note.kind,p.x+309,o.y+631,665,h.GOLD,h.BODY,24)
	elif not allowed():_fit(h,"Начни прогулку с площади или из городского квартала",p.x+309,o.y+631,674,h.GOLD,h.BODY,22)
	else:
		var same:bool=walking() and g.locals.level==index
		if index==2:h.button("vet_open","Турнир",o+Vector2(666,631),260,true,61)
		else:_fit(h,"Пройдено  %d / %d"%[completed,Book.WALKS.size()],p.x-20,o.y+631,286,h.GOLD,h.BODY,22,0.)
		if same:h.button("folio_follow","К отметке" if count_at(index)<3 else "Следующее место",o+Vector2(1024,631),372,true,61)
		else:h.button("folio_go","Начать прогулку",o+Vector2(1024,631),372,true,61)
