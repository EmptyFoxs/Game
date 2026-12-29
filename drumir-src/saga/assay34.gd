extends RefCounted

# 051. A proof is an offcut from a real individual deposit. The rest of
# the ore remains in the pack, even if a report is abandoned or rewritten.
const Menu=preload("res://saga/watch16.gd")
const Figure=preload("res://portraits/figure.gd")
const STOPS=[Vector2(4.,14.)]
const LABELS=["Эрик · пробирный стол"]
const TITLES=["Доля по чистому металлу","Две целые пробы"]
const LORE=[
	"Эрик высыпал дроблёную породу на сито. «Медь с полоза! Куда он её возит?» Артели заплатили за металл. Для казначейства целых улик уже нет.",
	"Эрик запечатал оба скола для казначея. Шахтёры ждут расчёта, зато на корке сохранился знак мастера. Таким же клеймом отмечена волокуша у замка."]
const BRASS=Color("eabc7a")
const WATER=Color("77d6d1")
const PAPER=Color("e6dabc")
const INK=Color("14232a")
const PEARL=Color("edf9ff")
const CRUST=Color("875238")
const PLATES=["Ковка","Дробилка"]
const TRAYS=[Vector2(-194,263),Vector2(194,263),Vector2(0,212)]
const SHELF=[Vector2(-194,157),Vector2(194,157)]
var method:=-1
var samples:Array=[]
var measured:=0
var seats:=[-1,-1]
var slider:=4
var centre:=Vector2.ZERO
var next_key:=""

func reset():
	method=-1
	samples=[]
	measured=0
	seats=[-1,-1]
	slider=4
	centre=Vector2.ZERO
	next_key=""

func write(cfg):
	cfg.set_value("saga","assay34",[method,samples.duplicate(),measured,seats.duplicate(),slider])

func read_save(s,cfg):
	reset()
	if s.current()!=51 or s.receipt or not s.field.step or not s.field.bits&1:return
	var a=cfg.get_value("saga","assay34",[])
	if not a is Array or a.size()!=5 or not a[0] is int or a[0] not in [0,1]:return
	if not a[1] is Array or a[1].size()>2:return
	for key in a[1]:
		if not key is String or not key.begins_with("r") or key.length()>24 or a[1].count(key)>1:return
		var pair:=String(key).trim_prefix("r").split("_")
		if pair.size()!=2 or not pair[0].is_valid_int() or not pair[1].is_valid_int():return
	method=a[0]
	samples=a[1].duplicate()
	if samples.size()!=2:return
	if not a[2] is int or a[2] not in range(4) or not a[4] is int or a[4] not in range(1,8):return
	measured=a[2]
	slider=a[4]
	if not a[3] is Array or a[3].size()!=2:return
	for j in 2:
		var slot=a[3][j]
		if not slot is int or slot not in range(3) or slot in seats:continue
		if slot==2 or measured&(1<<j):seats[j]=slot

func begin(s):
	if s.g.wild.active:s.g.wild.refresh()
	s.g.note(hint(),4.)

func route(l)->String:
	if l.g.in_city:return "gate"
	if l.w.active:return "forest34"
	if l.kind=="siege":return "battle"
	if l.annex:return "backdoor"
	return "exit"

func accepts(key:String)->bool:
	return method>=0 and samples.size()<2 and key not in samples

func _ore(w,x:Dictionary)->bool:
	return x.get("slot",-1)==0 and accepts(x.key) and w.region(x.pos)==12 and w.available(x)

func target(s)->Vector2:
	var w=s.g.wild
	var table:Vector2=w.objs.get(s.field.id(51,0),{}).get("pos",w.center(12)+STOPS[0])
	if not w.active or method<0 or samples.size()>=2 or w.region(w.pos())!=12:return table
	if w.objs.has(next_key) and _ore(w,w.objs[next_key]):return w.objs[next_key].pos
	next_key=""
	var best:=INF
	for x in w.objs.values():
		if not _ore(w,x) or not w.valid(x.pos,.39):continue
		var d:float=x.pos.distance_squared_to(w.pos())
		if d<best:
			next_key=x.key
			best=d
	return table if next_key=="" else w.objs[next_key].pos

func harvest(s,extra:String):
	var w=s.g.wild
	var a=w.harvest
	if extra!="0" or not w.active or not a.active() or not a.final or a.stage!=a.rounds or a.item!=0:return
	if not accepts(a.key) or not w.objs.has(a.key) or not w.depleted.has(a.key):return
	var vein:Dictionary=w.objs[a.key]
	if vein.get("slot")!=0 or w.region(vein.pos)!=12 or w.pos().distance_squared_to(vein.pos)>=3.61:return
	samples.append(a.key)
	next_key=""
	s.field.note=""

func hint()->String:
	if method<0:return "Эрик · южная дорога"
	if samples.size()<2:return "Эльдорадо · жилы  %d / 2"%samples.size()
	return "Эрик · промывка" if method==0 else "Эрик · весы"

func line(s)->String:
	if method<0:
		var memory:="Трогал их ногтем, как тот дракончик." if s.answers[50]==0 else "Две жилы, как два разных сердца. Слышишь?"
		return memory+" Отмыть металл и расплатиться с артелью сегодня? Сколы придётся раздробить. Или взвесить насухо и оставить казначею улики? Рабочим придётся ждать."
	if samples.size()<2:return "Двух проб из одной жилы мало. Нам нужны две разные жилы."
	return "Взвесь их, только не откалывай края." if method==1 else "Масса одинаковая. Какой камень займёт меньше места?"

func echo(s)->String:
	var word:="Дурин подаёт руку Эрику. Рабочие принесли чистый металл." if s.field.choice[51]==0 else "Дурин заметил печать казначея на сколе. За воротами артель ждёт расчёта."
	if s.traces.get(51)==0:return word+" Третья проба пошла в счёт доли."
	if s.traces.get(51)==1:return word+" Две жилы сходятся у печи."
	return word

func near(s)->bool:
	if s.current()!=51 or not s.field.playing(s) or not s.field.bits&1 or s.g.hp<=0:return false
	return s.field.nearby(s)==0 and not s.g.wild.danger()

func _ready_board(s)->bool:
	return s.g.page=="saga" and s.view=="chapter" and near(s) and samples.size()==2 and method>=0

func rich(s)->int:
	# The iron seam retains the hatchling's mark from 050. With no older
	# report, fall back to the actual order of the two recovered ores.
	if s.traces.get(50)==1:return 1
	if s.traces.get(50)==0:return 0
	return int(samples[0]>samples[1])

func amount(s,j:int)->int:
	# Wet assay: both weigh six. Dry assay: both occupy two measures.
	return (2 if j==rich(s) else 4) if method==0 else (6 if j==rich(s) else 3)

func _at(j:int)->Vector2:
	var offset:Vector2=SHELF[j] if seats[j]<0 else TRAYS[seats[j]]+Vector2(0,10 if seats[j]!=2 else 0)
	return centre+offset

func _pick(p:Vector2)->int:
	for j in 2:
		if Rect2(_at(j)-Vector2(83,42),Vector2(166,84)).has_point(p):return j
	return -1

func grab(s,p:Vector2)->bool:
	return _ready_board(s) and centre!=Vector2.ZERO and _pick(p)>=0

func release(s,p:Vector2,delta:Vector2):
	if not grab(s,p) or delta.length()<21.:return
	var j:=_pick(p)
	for k in 3:
		if Rect2(centre+TRAYS[k]-Vector2(94,56),Vector2(188,112)).has_point(p+delta):
			_put(s,j,k)
			return
	if (p+delta).distance_to(centre+SHELF[j])<83.:_put(s,j,-1)

func _put(s,j:int,slot:int):
	s.field.note=""
	if slot in [0,1] and not measured&(1<<j):
		s.field.note="Сначала положи эту пробу в середину."
		return
	if slot==seats[j]:return
	var other:=1-j
	if slot>=0 and seats[other]==slot:seats[other]=-1
	seats[j]=slot
	if slot==2:
		if method==0:measured|=1<<j
		else:slider=4
	_update(s)

func _update(s):
	s.g.save_game()
	s.g.hud.queue_redraw()

func act(s,key:String):
	if key=="map":
		s.field.briar.preview(s)
		return
	if key=="battle" and method<0:
		s.field.reset()
		s.g.wild.refresh()
		s._locate()
		_update(s)
		return
	if not near(s):return
	s.field.note=""
	if method<0:
		if key not in ["wash","weigh"]:return
		method=int(key=="weigh")
		s.g.panel("")
		s.g.wild.refresh()
		s.g.note(hint(),4.)
		_update(s)
		return
	if not _ready_board(s):return
	if key=="submit":
		if measured!=3 or seats.find(-1)>=0 or seats.find(2)>=0:
			s.field.note="Сравни оба скола и разложи их по ящикам."
			return
		if seats[rich(s)]!=0:
			s.field.note="В ковке пустая порода. Сравни пробы ещё раз."
			return
		s.field.choice[51]=method
		s.field.reset()
		s._resolve()
		s.g.wild.refresh()
		return
	if key=="again":
		seats=[-1,-1]
		_update(s)
		return
	var j:=seats.find(2)
	if method!=1 or j<0 or key not in ["minus","plus"]:return
	slider=clampi(slider+(1 if key=="plus" else -1),1,7)
	if slider==amount(s,j):measured|=1<<j
	_update(s)

func _tile(h,at:Vector2,j:int,s):
	var block:=Rect2(at-Vector2(78,32),Vector2(156,64))
	h.draw_colored_polygon(h.bevel(block,10),CRUST if j==0 else Color("335368"))
	h.rim(block,10,BRASS,Color("503128"))
	h.gem(at-Vector2(49,0),17,PEARL if measured&(1<<j) else BRASS)
	var text:String=["I","II"][j]
	if measured&(1<<j):text+="  ·  %d "%amount(s,j)+("мл" if method==0 else "г")
	else:text+="  ·  ?"
	h.words(text,at+Vector2(16,1),22,PEARL)

func _board(h,s):
	var m:=centre
	var wet:=method==0
	var j:=seats.find(2)
	var header:="Мензурка  ·  сколы по 6 г" if wet else "Весы  ·  сколы по 2 мл"
	var hint_text:="Перетащи скол в воду. В ковку тот, что вытеснит меньше воды." if wet else "Перетащи скол на весы. Уравновесь их. В ковку более тяжёлый."
	s.reader._fit(h,header,m.x,m.y+29,603,h.HIGHLIGHT,h.TITLE,28)
	s.reader._paragraph(h,hint_text,m+Vector2(-293,50),586,57)
	for i in 2:
		var p:Vector2=m+TRAYS[i]
		var r:=Rect2(p-Vector2(86,51),Vector2(172,102))
		h.draw_rect(r,INK)
		h.draw_rect(r,BRASS,false,2.)
		h.words(PLATES[i],p-Vector2(0,36),19,BRASS)
	var a:Vector2=m+TRAYS[2]
	var box:=Rect2(a-Vector2(91,91),Vector2(182,182))
	h.draw_rect(box,INK)
	h.draw_rect(box,WATER,false,2.)
	if wet:
		var height:=37.+(amount(s,j)*21. if j>=0 else 0.)
		h.draw_rect(Rect2(a+Vector2(-87,88-height),Vector2(174,height)),Color("286776"))
		for k in 5:
			var y:=a.y+51-k*21
			h.draw_line(Vector2(a.x-87,y),Vector2(a.x-73,y),PAPER,2.)
		h.words("Вода",a-Vector2(0,66),21,WATER)
		h.words("Погрузи" if j<0 else "+%d мл"%amount(s,j),a+Vector2(0,61),21,PAPER)
	else:
		var tilt:=0. if j<0 else clampf((amount(s,j)-slider)*.09,-.21,.21)
		var dx:=Vector2(66,0).rotated(-tilt)
		var pivot:=a-Vector2(0,59)
		h.draw_line(pivot-Vector2(0,12),pivot+Vector2(0,15),PAPER,5.)
		h.draw_line(pivot-dx,pivot+dx,BRASS,5.)
		h.draw_circle(pivot-dx,7,WATER)
		h.draw_circle(pivot+dx,6,BRASS)
		h.words("Образец" if j<0 else ("Ровно" if tilt==0 else "Тяжелее" if tilt>0 else "Легче"),a+Vector2(0,48),20,PEARL)
		h.words("Гиря  %d г"%slider,a+Vector2(0,73),19,BRASS)
	var moving:=-1
	var touch=s.plaza
	if touch.working==51:moving=_pick(touch.start)
	for n in 2:
		if n!=moving:_tile(h,_at(n),n,s)
	if moving>=0:_tile(h,_at(moving)+touch.arrow,moving,s)
	if not wet and j>=0:
		Menu.button(h,m,"minus","− 1 г",-188,160,350)
		Menu.button(h,m,"plus","+ 1 г",188,160,350)
	if not wet and j>=0:s.reader._fit(h,"Положи в ящик" if measured&(1<<j) else "Подбери гирю",m.x,m.y+351,188,h.GOLD,h.BODY,20)
	elif s.field.note!="":s.reader._fit(h,s.field.note,m.x,m.y+348,585,h.GOLD,h.BODY,19)
	elif j<0 or wet:s.reader._fit(h,"Разложи сколы по ящикам. Их можно переложить.",m.x,m.y+350,590,h.GOLD,h.BODY,19)
	Menu.button(h,m,"again","На стол",0,154,418,false)
	Menu.button(h,m,"submit","Сдать пробы",202,195,418)

func draw(h,s,p:Vector2):
	centre=p+Vector2(329,0)
	var m:=centre
	if _ready_board(s):
		_board(h,s)
	else:
		s.reader._fit(h,hint(),m.x,m.y+39,596,h.HIGHLIGHT,h.TITLE,28)
		var text:=line(s) if near(s) else "Подойди к Эрику у южной дороги Эльдорадо. В его руках весы и две пустые чашки."
		if method>=0 and samples.size()<2:text="Две разные золотые жилы у Рудников. Дождись, пока кирка встанет на упор, и ударь. В любой момент можно вернуться к Эрику."
		if method>=0 and samples.size()==2:text="Два скола у тебя. Вернись к Эрику на южную дорогу у рудников."
		s.reader._paragraph(h,text,p+Vector2(35,70),588,150)
		if method<0:
			if near(s):
				Menu.button(h,m,"wash","Промыть",-153,282)
				Menu.button(h,m,"weigh","Сохранить сколы",153,282)
			Menu.button(h,m,"battle","Обычный путь",193,208,418,false)
		if s.g.wild.active and not s.g.wild.danger():Menu.button(h,m,"map","К цели",0,162,418)
		if s.decision==0:s.reader._fit(h,"Доля артели закреплена в старой штольне.",m.x,m.y+349,585,WATER,h.BODY,20)
		elif s.decision==1:s.reader._fit(h,"Две жилы сходятся за стеной.",m.x,m.y+349,585,WATER,h.BODY,20)
	Menu.button(h,m,"resume","К герою",-197,182,418,false)

# A separate specimen, not a third resource. Preserve the real first-floor
# chest and bypass receipts and never reopen either for a chapter reward.
func notch(s)->int:return 1+int(s.answers[50]==1)
func split(f,s,a:Array,key:String):
	var k:=notch(s)
	match key:
		"left","right":
			a[1]=clampi(a[1]+(1 if key=="right" else -1),0,3)
		"cut":
			if a[1]!=k:f.notice="Лезвие соскользнёт. Найди пересечение двух жил."
			else:
				f.finish(s,s.g.locals,a)
				s.g.save_game()
				return
		"reset":a[1]=0
		_:return
	f.work[103]=a
	_update(s)

func draw_core(f,h,s,p:Vector2):
	var k:=notch(s)
	var n:int=f.bundle(s)[1]
	var m:=p+Vector2(329,0)
	s.reader._fit(h,"Третья проба · клин",m.x,m.y+38,590,h.HIGHLIGHT,h.TITLE,30)
	s.reader._paragraph(h,"Подвинь клин к пересечению белой жилки и медного шва. Здесь скол отойдёт, не повредив клеймо.",p+Vector2(31,67),595,92)
	var slab:=m+Vector2(0,242)
	h.draw_colored_polygon(h.bevel(Rect2(slab-Vector2(240,62),Vector2(480,124)),13),Color("3f4a50"))
	var cx:=(2*k-3)*55
	for j in 4:
		var q:=slab+Vector2((2*j-3)*55,0)
		h.draw_line(q+Vector2(0,-60),q+Vector2(0,60),Color("2d3337"),2.)
		if n==j:h.draw_colored_polygon([q-Vector2(18,78),q+Vector2(18,-78),q-Vector2(0,18)],BRASS)
	h.draw_line(slab+Vector2(-227,(-227-cx)*.16),slab+Vector2(227,(227-cx)*.16),Color("c78050"),6.,true)
	h.draw_line(slab+Vector2(-227,(227+cx)*.18),slab+Vector2(227,(-227+cx)*.18),PEARL,4.,true)
	f.btn(h,m,0,3,"left","Левее",354)
	f.btn(h,m,1,3,"cut","Сколоть",354)
	f.btn(h,m,2,3,"right","Правее",354)
	s.reader._fit(h,f.notice,m.x,m.y+420,585,h.GOLD,h.BODY,20)

func visible(s,item:Dictionary,done:int)->bool:
	var proof:int=s.traces.get(51,-1) if done>=0 else s.decision
	var mark:=hash([done,method,samples.size(),proof])
	if item.get("revision")==mark:return true
	item.revision=mark
	item.title=TITLES[done] if done>=0 else LABELS[0]
	var root:Node3D=item.node
	var part=root.get_node_or_null("Assay")
	if not part:
		part=MeshInstance3D.new()
		part.name="Assay"
		part.material_override=s.g.wild.places._material
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(part)
	var man=root.get_node_or_null("Cast_Эрик")
	if not man:
		man=Figure.new()
		root.add_child(man)
		man.make("Эрик")
		man.name="Cast_Эрик"
		man.position=Vector3(-.94,0.,-.47)
		man.rotation.y=.55
	part.mesh=Art.new().bench(done if done>=0 else method,2 if done>=0 else samples.size(),proof)
	return true

func tick(s,dt:float):
	var w=s.g.wild
	var table:Dictionary=w.objs.get(s.field.id(51,0),{})
	if table.is_empty() or not table.node.visible or w.pos().distance_squared_to(table.pos)>=196.:return
	var man=table.node.get_node_or_null("Cast_Эрик")
	if man:man.animate(dt)

class Art extends "res://craft24/geometry.gd":
	const COPPER:=Color("cd7a48")
	const COAL:=Color("343c47")
	const ORE:=Color("f3c66b")

	func bench(way:int,stock:int,trace:int)->Mesh:
		rng.seed=514
		for v in S:
			for e in S:
				rod(Vector3(e*.77,-.18,v*.45),Vector3(e*.67,.88,v*.36),.082,BEAM,WOOD,6)
			box(.67*v,.52,0.,.14,.127,.904,BRONZE,METAL)
		for j in 4:box(0.,.84,j*.278-.417,1.81,.127,.264,OAK,WOOD)
		if way==0:
			band(.32,.11,.91,.23,.43,WATER_BLUE,WATER,12)
			ring(.32,.11,.91,.24,1.49,.279,IRON,GLASS,12)
			band(.32,.11,1.48,.279,.04,BRASS,METAL,12)
			for i in 4:box(.32,1.03+i*.109,.369,.087,.017,.025,IVORY,METAL)
			rod(Vector3(-.36,.92,-.24),Vector3(-.19,1.39,-.289),.059,BEAM,WOOD,6)
			rod(Vector3(-.395,1.24,-.27),Vector3(.014,1.13,-.27),.101,IRON,METAL,8)
		else:
			var fulcrum:=Vector3(0.,1.655,-.122)
			rod(fulcrum-U*.752,fulcrum,.055,BRONZE,METAL,8)
			jewel(0.,1.706,-.122,.098,ORE,METAL)
			rod(fulcrum-X*.647,fulcrum+X*.647,.048,BRASS,METAL,7)
			for v in S:
				var peak:Vector3=fulcrum+X*.565*v
				for u in S:rod(peak,peak+X*u*.179-U*.386,.014,BRASS,METAL,5)
				ring(peak.x,peak.z,1.202,.087,1.278,.219,BRONZE,METAL,11)
				band(peak.x,peak.z,1.26,.224,.023,BRASS,METAL,11)
		for i in stock:
			var x:=.246*i-.598
			stone(Vector3(x,.992,.342),Vector3(.123,.084,.127),COPPER if i==0 else COAL,STONE,7,.153)
			jewel(x,1.054,.361,.051,ORE,METAL)
		if trace==0:
			for j in 3:band(.748,.26,.914+j*.033,.103,.031,BRASS,METAL,11)
		if trace==1:
			box(.402,.928,-.396,.718,.036,.219,IVORY,CLOTH)
			for v in S:rod(Vector3(.4+v*.31,.958,-.56),Vector3(.4+v*.31,.958,-.227),.048,IVORY,CLOTH,7)
		return finish()

	func core(result:int)->Mesh:
		rng.seed=5103
		stone(Vector3(0.,.4,0.),Vector3(.648,.61,.463),COAL,STONE,11,.066)
		var middle:=Vector3(-.047,.552,.452)
		for v in S:
			rod(middle,middle+Vector3(v*.428,v*.216,-.11),.046,COPPER,METAL,6)
			rod(middle,middle+Vector3(v*.273,-v*.288,-.082),.029,IVORY,STONE,6)
		if result<0:
			rod(middle+U*.583,middle,.089,IRON,METAL,6,.017)
			jewel(middle.x,1.157,middle.z,.084,ORE,METAL)
		elif result>=2:
			for v in S:rod(Vector3(0.,1.,0.),Vector3(.437*v,1.348,0.),.063,BRASS,METAL,6)
		else:
			for j in 3:band(0.,0.,.973+.064*j,.153,.055,BRASS,METAL,11)
		return finish()
