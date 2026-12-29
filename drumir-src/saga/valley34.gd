extends RefCounted

# Both lead sheets are retained when the reader changes the tracked goal.
const Menu=preload("res://saga/watch16.gd")
const Figure=preload("res://portraits/figure.gd")
const SIGHTS=[Vector2(-16,8),Vector2(3,16),Vector2(15,-7)]
const POSTS=[Vector2(7,-15),Vector2(-11,-12),Vector2(-17,-3)]
const RUN=[Vector2(-1.44,.46),Vector2(-1.26,2.35),Vector2(.94,2.38)]
const TITLES={40:["Спуск к ручью","Тропа для носилок"],41:["Срубленный заслон","Поднятый заслон"]}
const LORE={40:["В ручье остыла кровь на перьях. Зена оставила на камне кружку. Первая вода тем, кто шёл последним.","Пуха сбила настил над осыпью. Теперь вдвоём можно вынести раненого, не касаясь края."],41:["Вжик распилила поваленные стволы на распорки. Зарубку на одном она вытерла рукавом.","По верхнему блоку ещё ходит верёвка. Вжик подпирает локтем бревно, пока мимо идут носильщики."]}
var sheet:=false
var fixed:=0
var needle:=0
var route:=-1
var armed:=false
var progress:=0

func reset():
	sheet=false
	fixed=0
	needle=0
	route=-1
	armed=false
	progress=0

func write(cfg):
	cfg.set_value("saga","pass34",[sheet,fixed,needle,route,armed,progress])

func read_save(s,cfg):
	if s.current() not in [40,41] or not s.field.step:return
	var a=cfg.get_value("saga","pass34",[])
	if not a is Array or a.size()!=6 or not a[0] is bool or not a[4] is bool:return
	for j in [1,2,3,5]:
		if not a[j] is int:return
	if s.current()==40:
		sheet=a[0] and s.field.bits&4!=0
		if sheet:
			fixed=a[1]&s.field.bits&3
			needle=posmod(a[2],6)
	elif a[3] in [0,1] and s.field.bits&1:
		route=a[3]
		armed=a[4] and s.field.bits&(2<<route)!=0
		if armed:progress=clampi(a[5],0,3)

func last(s)->String:
	return ("Пуха подбила клеть щепой с заслона." if s.field.choice[41]==0 else "Блок Бомбы привязан к клети.")+(" В списке теперь чужие имена." if s.traces.get(41)==1 else " Списка у Пухи нет." if not s.traces.has(41) else "Воск с прядью сгорел.")

func begin(s):
	if s.g.wild.active:s.g.wild.refresh()
	s.g.note(hint(s),4.)

func goal(s)->int:
	if s.current()==41:return 0 if progress==3 or route<0 else route+1
	if not sheet or fixed==3:return 2
	return 1 if fixed&1 else 0

func aim(s,j:int)->int:
	return (2+3*j+int(s.field.choice.get(39)==1)+int(s.traces.get(39)==0))%6

func notch(s)->Vector2:
	return Vector2.RIGHT if s.field.choice.get(40,0)==0 else Vector2.DOWN

func target(s)->Vector2:
	var w=s.g.wild
	var j:=goal(s)
	var i:int=s.current()
	var origin:Vector2=w.objs.get(s.field.id(i,j),{}).get("pos",w.center(6)+s.field.MARKS[i][j])
	if i==41 and j>0 and armed:
		if route==1:return origin+RUN[progress]
		return origin+notch(s)*1.04
	return origin

func hint(s)->String:
	if s.current()==40:
		if not sheet:return "У Зены  ·  взять полевой лист"
		if fixed==3:return "Покажи Зене обе засечки"
		return "Наведи трубы  ·  запад и юг" if fixed==0 else ("Осталась южная труба" if fixed==1 else "Осталась западная труба")
	if progress==3:return "Вернись к Вжик за распорками"
	if route<0:return "Найди Вжик у завала"
	if not armed:return "Заведи клин у столба" if route==0 else "Возьми трос у ворота"
	if route==0:return "Ударь по красной зарубке " + ("на востоке" if notch(s).x>0 else "к югу")
	return "Пешком вдоль троса  ·  скоба %d/3"%(progress+1)

func _leave(s):
	s.g.panel("")
	s.g.wild.refresh()
	s.g.save_game()
	s.g.note(hint(s),4.)

func _finish(s,mode:int):
	if s.g.wild.danger():
		s.field.note="Сначала оторвись от погони."
		return
	s.field.choice[s.current()]=mode
	s.field.reset()
	s._resolve()
	s.g.wild.refresh()
	s.g.sound.play("rune")

func act(s,key:String):
	var f=s.field
	if key=="map":
		f.briar.preview(s)
		return
	if key=="battle":
		f.reset()
		if s.g.wild.active:s.g.wild.refresh()
		s.g.save_game()
		return
	var j:int=f.nearby(s)
	if j<0 or not f.bits&(1<<j):return
	f.note=""
	if s.current()==40:
		if j==2:
			if key=="sheet" and not sheet:
				sheet=true
				_leave(s)
			elif fixed==3 and key in ["water","carry"]:_finish(s,int(key=="carry"))
		elif sheet and not fixed&(1<<j):
			if key=="turn":
				needle=(needle+1)%6
				s.g.wild.refresh()
				s.g.save_game()
			elif key=="fix":
				if needle!=aim(s,j):
					f.note="Зубец ещё не совпал со следом пера."
					return
				fixed|=1<<j
				_leave(s)
	elif j==0:
		if progress==3:
			if key=="check":_finish(s,route)
		elif key in ["fall","haul"]:
			var selected:=int(key=="haul")
			if route!=selected:
				route=selected
				armed=false
				progress=0
			_leave(s)
	elif key=="grip" and j==route+1 and not armed:
		armed=true
		_leave(s)

func tick(s,dt:float):
	var g=s.g
	var w=g.wild
	if dt<=0. or g.hp<=0 or w.sail():return
	var site:Dictionary=w.objs.get(s.field.id(s.current(),2 if s.current()==40 else 0),{})
	if not site.is_empty() and site.node.visible and w.pos().distance_squared_to(site.pos)<196.:
		var actor=site.node.get_node_or_null("Scout")
		if actor:actor.animate(dt)
	if not armed or progress==3 or g.stable.is_mounted() or not w.objs.has(s.field.id(41,1+route)):return
	var p:=target(s)
	if route==0:
		if w.pos().distance_squared_to(p)>81. or not s.field.draw27._strike(g,p,dt):return
		if g.build.job!=1:g.hero_hit.judged27=true
		g.sparks(p,Color("ffc975"))
		progress=3
	else:
		if w.pos().distance_squared_to(p)>.49 or g.state!="run":return
		g.ring(p,.57,Color("8becc3"),.31)
		progress+=1
	w.refresh()
	g.note(hint(s),4.)
	g.save_game()

func draw(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var f=s.field
	var j:int=f.nearby(s)
	var line:=""
	var height:=142
	if j<0 or not f.bits&(1<<j):
		line="У южной трубы нашли перо. Когтей в нём нет, зато пахнет смолой. Зена ждёт у палатки восточнее ворот." if s.current()==40 else "У Вжик порвался ремень. Убрать завал можно топором или тросом. У каждого способа свой подход."
	elif s.current()==40:
		if not sheet:
			line="Зена  ·  Пуху уже хоронили дважды. А она до сих пор считает нас на каждой стоянке. Возьми лист. На двух трубах совмести стрелку с прорезью."
			if j==2:Menu.button(h,m,"sheet","Взять лист",0,258)
			else:line="У этой трубы нет отметок высоты. Попроси лист у Зены."
		elif fixed==3 and j==2:
			line="Зена  ·  Пуха не пропала. Понесла воду тем, кто отстал. Я послала бы за ней всех, но кто тогда вынесет раненых?"
			Menu.button(h,m,"water","Отметить ручей",-144,270)
			Menu.button(h,m,"carry","Настелить тропу",144,270)
		elif j==2 or fixed&(1<<j):line="Эти координаты у тебя. На второй трубе свой зубец. Как снимешь обе засечки, принеси лист Зене."
		else:
			height=65
			line="Золотая риска на листе должна пройти через отверстие в ободе."
			var center:=m+Vector2(0,191)
			h.draw_circle(center,48.,Color("546977"),false,6.,true)
			for n in 6:h.draw_circle(center+Vector2.from_angle(n*TAU/6.)*48.,10.,h.IVORY if aim(s,j)==n else Color("52645f"))
			h.draw_line(center,center+Vector2.from_angle(needle*TAU/6.)*51.,h.GOLD,7.,true)
			Menu.button(h,m,"turn","Повернуть",-137,246,296)
			Menu.button(h,m,"fix","Засечь",137,246,296)
	elif j==0:
		if progress==3:
			line="Вжик  ·  Вон Пуха. Ведёт своих, а сама хромает. За пазухой обломок когтя. Дай ей минуту. Я скажу, будто мы тебя ждали."
			Menu.button(h,m,"check","Принять смену",0,288)
		else:
			line=("Вжик  ·  К воде дорога есть. " if s.field.choice.get(40)==0 else "Вжик  ·  На настиле уже трое. ")+"Срубим упор и заберём дерево в шахту или поднимем завал и сохраним брёвна? Сменишь способ — начнём сначала."
			Menu.button(h,m,"fall","Срубить упор",-146,266)
			Menu.button(h,m,"haul","Взять на блок",146,266)
	elif j==route+1:
		line="Встань у столба. Веди кнопку атаки к красному клину и отпусти. Сработает и заклинание." if route==0 else "Пешком тяни канат вдоль золотых колец. Сначала ближняя скоба, потом две за поворотом."
		if not armed:Menu.button(h,m,"grip","Вставить клин" if route==0 else "Тянуть канат",0,271)
	else:line="Сначала выбери, что делать с завалом. Вжик у кучи брёвен."
	s.reader._fit(h,hint(s),m.x,p.y+36,599,h.HIGHLIGHT,h.TITLE,27)
	s.reader._paragraph(h,line,p+Vector2(34,65),590,height)
	if f.note!="":s.reader._fit(h,f.note,m.x,p.y+356,600,h.GOLD,h.BODY,18)
	Menu.button(h,m,"resume","К герою",-194,175,421,false)
	if s.g.wild.active and not s.g.wild.danger():Menu.button(h,m,"map","К цели",0,175,421)
	if not sheet and route<0:Menu.button(h,m,"battle","Другой путь",194,188,421,false)

func visible(s,item:Dictionary,done:int)->bool:
	var i:int=item.chapter
	var j:int=item.mark
	var parent:Node3D=item.node
	var state:=hash([done,fixed,needle,route,armed,progress,notch(s)])
	if item.get("revision")==state:return true
	item.revision=state
	var view=parent.get_node_or_null("Pass")
	if not view:
		view=MeshInstance3D.new()
		view.name="Pass"
		view.material_override=s.g.wild.places._material
		parent.add_child(view)
	var rig=parent.get_node_or_null("Scout")
	if done>=0:
		if rig:rig.free()
		item.title=TITLES[i][done]
	else:
		item.title=s.field.WORDS[i][j]
		if not rig and ((i==40 and j==2) or (i==41 and j==0)):
			rig=Figure.new()
			parent.add_child(rig)
			rig.make("Зена" if i==40 else "Вжик")
			rig.name="Scout"
			rig.position=Vector3(1.14,0,.42)
			rig.rotation.y=-1.87
	var art:=Art.new()
	if i==40:
		view.mesh=art.scope(j,needle if not fixed&(1<<j) else aim(s,j),done,fixed)
	else:
		view.mesh=art.wall(j,done,notch(s),route if armed else -1,progress)
	return true

class Art extends "res://wild/places/atelier.gd":
	func scope(j:int,a:int,done:int,locks:int)->Mesh:
		rng.seed=34040+j
		if done==1:
			for n in 7:
				box(0,.066,(n-3)*.26,1.09+rng.randf_range(.0,.14),.13,.245,vary(OAK),WOOD)
			for q:float in S:box(q*.43,.159,0,.079,.095,1.9,BEAM,WOOD)
		elif done==0:
			band(0,0,.13,.56,.26,STONE_GREY,STONE,15)
			band(0,0,.25,.47,.078,WATER_BLUE,WATER,15)
			band(.45,.14,.352,.103,.183,BRONZE,METAL,9)
			band(.45,.14,.45,.081,.014,SOOT,METAL,9)
		elif j==2:
			for q:float in S:
				for r:float in S:box(q*.51,.36,r*.31,.093,.72,.093,BEAM,WOOD)
			box(0,.74,0,1.26,.097,.82,OAK,WOOD)
			box(0,.8,0,1.02,.02,.68,IVORY,CLOTH)
			for n in 2:
				if locks&(1<<n):rod(Vector3(-.45,.83,.23-n*.46),Vector3(.38,.83,0),.023,ROSE,CLOTH,6)
		else:
			for n in 3:
				rod(polar(0,.01,0,.46,n*TAU/3.),Vector3.UP*1.12,.065,BEAM,WOOD,6)
			band(0,0,1.12,.18,.165,BRASS,METAL)
			var direction:=Vector3(cos(a*TAU/6.),.13,sin(a*TAU/6.))
			var at:=Vector3.UP*1.31
			rod(at-direction*.41,at+direction*.62,.089,IRON,METAL,10,.169)
			rod(at+direction*.54,at+direction*.63,.183,BRASS,METAL,10)
			rod(at+direction*.64,at+direction*.66,.145,WATER_BLUE if not locks&(1<<j) else PINE,GLASS,10)
		if done>=0:
			rod(Vector3(-.71,0,0),Vector3(-.67,1.81,0),.06,BEAM,WOOD,8)
			flag(-.67,1.77,0,.43,.72,WATER_BLUE if not done else IVORY)
		return finish()

	func wall(j:int,done:int,d:Vector2,mode:int,step:int)->Mesh:
		rng.seed=34041+j
		if j==0:
			for q:float in S:box(q*.84,.86,0,.154,1.72,.2,BEAM,WOOD)
			for n in 4:
				var h:=.175+.264*n if done<0 else .13 if done==0 else 1.51+.21*n
				var z:=(n-1.5)*.277 if done==0 else 0.
				var span:=.57 if done==0 else .96
				rod(Vector3(-span,h,z),Vector3(span,h,z),.136,vary(OAK),WOOD,9)
				for q:float in S:rod(Vector3(q*.44,h,z),Vector3(q*.5,h,z),.144,BRONZE,METAL,9)
			if done==1:flag(-.61,1.61,0,.37,.83,IVORY)
		elif j==1:
			var p:=Vector3(d.x,0,d.y)*1.04
			var down:=done==0 or (mode==0 and step==3)
			rod(p,p+(Vector3(.86,.21,-.61) if down else Vector3.UP*1.57),.135,OAK,WOOD,9)
			if not down:
				for n in 3:band(p.x,p.z,.77+.14*n,.157,.09,ROSE if mode==0 else BRONZE,METAL,9)
				jewel(p.x,.91,p.z,.181,FIRE)
		else:
			for r:float in S:box(r*.43,.429,0,.113,.89,.145,OAK,WOOD)
			rod(Vector3(-.71,.8,0),Vector3(.71,.8,0),.193,BEAM,WOOD,10)
			for n in 7:
				var x:=-.34+n*.1
				rod(Vector3(x,.8,0),Vector3(x+.086,.8,0),.206,IVORY,CLOTH,10)
			if mode==1 or done==1:
				var prev:=Vector3(0,.72,0)
				for n in 3:
					var pt:=Vector3(RUN[n].x,.079,RUN[n].y)
					rod(prev,pt,.039,IVORY,CLOTH,6)
					for k in 12:
						rod(pt+polar(0,0,0,.288,k*TAU/12.),pt+polar(0,0,0,.288,(k+1)*TAU/12.),.052,PINE if n<step or done==1 else FIRE,METAL,5)
					prev=pt
		return finish()
