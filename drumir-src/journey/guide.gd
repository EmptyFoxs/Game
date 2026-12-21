extends "res://wild/tales/panel.gd"

const JADE=Color("78e1d3")
const GOLD=Color("f6ca7d")
const DARK=Color("09141bea")
const ASH=Color("9ab7bf")
func _tag(h,id:String,txt:String,p:Vector2,width:float,col:Color):
	var box:=Rect2(p-Vector2(width*.5,19),Vector2(width,38))
	h.draw_colored_polygon(h.bevel(box,8),DARK)
	h.rim(box,8,col.darkened(.25),col.darkened(.6))
	h.game.wild.atlas._fit(h,txt,p,width-15,18,col)
	if not id.is_empty():h.zones[id]=box
func shortcuts(l,h):
	var g=l.g
	var s:Vector2=h.size
	var saga:String=g.saga.short_goal()
	if g.in_city:
		h.button("saga_open","Книжная сага",Vector2(148,269),223,false,55)
		h.button("quarter","Кварталы города",Vector2(s.x-153,269),250,false,55)
		h.button("council","Совет кланов",Vector2(s.x-153,335),250,false,55)
		if saga!="":_tag(h,"saga_open_hint",saga,Vector2(172,392),273,JADE)
		return
	h.button("guide_open","Путеводитель",Vector2(132,207),218,false,55)
	h.button("stable_open","Транспорт",Vector2(s.x-96,207),154,false,55)
	if saga!="":_tag(h,"saga_open",saga,Vector2(169,263),292,JADE)
	elif g.life.brief()!="":_tag(h,"order_open",g.life.brief(),Vector2(169,263),292,JADE)
func hud(l,h):
	var g=l.g
	var s:Vector2=h.size
	var atlas=l.w.atlas
	var mid:=s.x*.5
	h.grad(Rect2(0,0,s.x,168),Color("060d16c7"),Color("05091000"),true)
	atlas._stats(h,l.region)
	h.menu_icon("pause",Vector2(s.x-57,51))
	h.menu_icon("sound",Vector2(s.x-130,51))
	if l.kind=="memory":
		h.button("folio_open","Города из книг",Vector2(s.x-156,139),265,false,56)
		h.button("folio_exit","Обратно",Vector2(134,169),210,false,54)
		h.button("folio_next","К отметке" if g.folio.count_at(l.level)<3 else "Дальше",Vector2(134,238),210,true,54)
	else:
		h.button("guide_open","План этажа" if l.hostile() else "Путеводитель",Vector2(s.x-131,139),212,false,56)
		var saga:String=g.saga.short_goal()
		_tag(h,"saga_open",saga if saga!="" else "Книжная сага",Vector2(168,195),290,JADE)
		var order:String=g.life.brief()
		_tag(h,"order_open",order if order!="" else "Путевой журнал",Vector2(168,244),290,GOLD)
	var fighting:bool=l.danger()
	var heading:String=l.data.title
	var nearby:Dictionary={}
	for f in g.foes:
		if (not l.vault or fighting) and not f.dead and f.active and (nearby.is_empty() or f.kind=="boss"):nearby=f
	if not nearby.is_empty():heading=nearby.title
	var banner:=Rect2(mid-236,18,472,73)
	h.draw_colored_polygon(h.bevel(banner,11),DARK)
	h.rim(banner,11,h.BRASS,Color("483823"))
	atlas._fit(h,heading,Vector2(mid,45),441,30,h.IVORY,true)
	if nearby.is_empty():
		if l.vault:
			h.zones["vault_step"]=banner
			h.words("›",banner.end-Vector2(22,34),33,GOLD)
		var subheading:String=l.vault_goal() if l.vault else (l.hollows.name_of(l.region) if l.hostile() else l.w.hub_name(l.region))
		if l.vault:subheading+="  ·  маршрут"
		if l.kind=="memory":subheading="Книжная прогулка  ·  осмотрено %d из 3"%g.folio.count_at(l.level)
		if l.data.get("mode",0):subheading=l.Plan.MODES[l.data.mode]+"  ·  "+subheading
		atlas._fit(h,subheading,Vector2(mid,73),430,17,GOLD)
	else:h.bar(Vector2(mid-169,68),338,float(nearby.hp)/nearby.maximum)
	if g.notice_time>0 and g.notice!=l.data.title:_tag(h,"",g.notice,Vector2(mid,123),542,h.IVORY)
	var a:Vector2=g.camera.unproject_position(g.hero.position)
	for point in l.trail:
		var b:Vector2=g.camera.unproject_position(g.floor_pos(point,.1))
		h.draw_dashed_line(a,b,Color("f0da94af"),2.8,9)
		a=b
	var nearest:String=l.nearest()
	var occupied:Array=[]
	for k in l.sites:
		var entry:Dictionary=l.sites[k]
		if k==nearest:continue
		if l.kind=="city" and (k.begins_with("citizen") or k.begins_with("guard")) and l._pos().distance_squared_to(entry.pos)>24.:continue
		if not (l.usable(k) or l.sealed(k)) or l._pos().distance_squared_to(entry.pos)>144.:continue
		var point:Vector3=g.floor_pos(entry.pos,2.4 if entry.has("node") else 1.58)
		if not g.camera.is_position_in_frustum(point):continue
		var p:Vector2=g.camera.unproject_position(point)
		var caption:String=("Закрыто  ·  " if l.sealed(k) else "")+entry.title
		var width:float=h.BODY.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+32.
		var rect:=Rect2(p-Vector2(width*.5,20),Vector2(width,40))
		if p.y<156 and l.kind in l.ROOMS and k==l.kind:
			p.y=170.
			rect.position.y=150.
		if p.y<156 or p.y>s.y-157 or rect.position.x<8 or rect.end.x>s.x-8:continue
		if rect.position.x<325 and p.y<289 or rect.end.x>s.x-261 and p.y<320:continue
		if p.y>s.y-317 and (rect.position.x<239 or (l.hostile() and rect.end.x>s.x-433)):continue
		var blocked:=false
		for taken:Rect2 in occupied:
			if taken.grow(3).intersects(rect):blocked=true
		if blocked:continue
		_tag(h,"walk:"+k,caption,p,width,ASH if l.sealed(k) else (JADE if entry.has("node") or k=="portal" else GOLD))
		occupied.append(rect)
	if nearest!="":
		var at:=Vector2(mid,s.y-(66 if h.touch or not l.hostile() else 154))
		var action:String=l.sites[nearest].title
		if fighting:
			if l.kind=="dungeon":_tag(h,"",action+"  ·  идёт бой",at,337,ASH)
			return
		if l.sealed(nearest):
			var what:String={"secret":"Рычаг","chest2":"Вторая руна","relic":"Реликвия"}[nearest]
			_tag(h,"",what+"  ·  "+l.vault_goal(),at-Vector2(0,66),390,GOLD)
			action=l.direction()
		h.button("nearby",action,at,349,true,70)
func _actions(l)->Array:
	var actions:=[]
	match l.guide:
		"portals":
			for i in l.w.count():
				if i!=l.region and l.w.visited(i):actions.append(["portal:"+str(i),l.w.hub_name(i)])
		"restart":actions=[["guide_reset","Начать новый спуск"]]
		"world":
			actions=[["guide_gate","К городским воротам"],["guide_vault","Большой зал · 1 этаж"],["guide_cave","Обычный спуск"],["guide_saga","Книжная сага"],["guide_log","Путевой журнал"],["guide_stable","Транспорт"],["guide_gear","Снаряжение"],["guide_council","Совет кланов"],["guide_heroes","Герои книг"]]
		_:
			if l.kind=="city":actions.append(["guide_vault","Большой зал · 1 этаж"])
			if not l.hostile():actions.append_array([["guide_council","Совет кланов"],["guide_heroes","Герои книг"]])
			for k in l.sites:
				if l.usable(k) or l.sealed(k) or (k=="boss" and not l.done(k) and (not l.vault or not l._locked(k))):
					var label:String=l.sites[k].title
					if l.sealed(k):label={"chest2":"Руна II","secret":"Рычаг","relic":"Реликвия"}[k]+" · закрыто"
					actions.append(["guide_walk:"+k,label])
			if l.hostile():
				if not l.vault and not l.danger():actions.append(["guide_replay","Новый спуск"])
			elif l.kind=="city":actions.append(["guide_world","В открытый мир"])
			actions.append_array([["guide_saga","Книжная сага"],["guide_log","Путевой журнал"]])
	if l.guide in ["world","sites"] and l.g.residents.brief()!="":actions.push_front(["guide_personal","Личное поручение"])
	return actions
func _floor(l,h,box:Rect2,actions:Array):
	var scale:float=box.size.x/maxf(l.nav.bounds.size.x,l.nav.bounds.size.y)
	var origin:Vector2=box.get_center()-l.nav.bounds.get_center()*scale
	h.draw_rect(Rect2(origin+l.nav.bounds.position*scale,l.nav.bounds.size*scale),Color("466365"))
	for rect:Rect2 in l.nav.walls:
		var block:=Rect2(origin+rect.position*scale,rect.size*scale).intersection(box)
		if block.has_area():h.draw_rect(block,Color("13252b"))
	for f in l.g.foes:
		if not f.dead:h.gem(origin+l.g.xz(f.node.position)*scale,5,Color("f67954"))
	for i in actions.size():
		if not actions[i][0].begins_with("guide_walk:"):continue
		var key:String=actions[i][0].substr(11)
		var position:Vector2=origin+l.sites[key].pos*scale
		var next:bool=l.vault and key==l.objective()
		var color:Color=ASH if l.sealed(key) else (JADE if next else GOLD)
		if next:h.draw_circle(position,18.,JADE,false,2.,true)
		h.draw_circle(position,14.,DARK)
		h.draw_circle(position,14.,color,false,1.3,true)
		h.words(str(i+1),position,16,color)
		h.zones[actions[i][0]+"@"]=Rect2(position-Vector2.ONE*17,Vector2.ONE*34)
	var hero:Vector2=origin+l._pos()*scale
	h.draw_circle(hero,9.,DARK)
	h.gem(hero,8.,JADE)
func _meeting(l,h):
	var c:Vector2=h.size*.5
	var g=l.g
	var retreat:bool=l.guide=="retreat"
	var speaker:bool=l.guide=="companion"
	var heading:String="Оставить поле боя?" if retreat else l.sites[l.guide].title
	var location:String=l.w.hub_name(l.region)
	var text:="Битва закончится поражением. Потери гарнизона и повреждения замка сохранятся. Если падёт оборона, область перейдёт под власть противника."
	if not retreat:
		text=g.castbook.description(l.visitor) if speaker else l.sites[l.guide].get("say","")
	var quest:bool=not retreat and g.saga.active and not g.saga.receipt and g.saga.ready() and g.saga.goal()[1]==l.region and g.saga.goal()[0]==("meet" if speaker else "landmark")
	if quest and speaker:text=g.saga.BOOK.CHAPTERS[g.saga.current()][2].replace("{имя}",g.build.hero_name)
	var box:=Rect2(c+Vector2(-476,-75),Vector2(952,405))
	h.grad(Rect2(Vector2.ZERO,h.size),Color("06101625"),Color("0610169b"),true)
	h.draw_colored_polygon(h.bevel(box,19),Color("09141bf9"))
	h.rim(box,19,GOLD,h.BRASS)
	h.words(location,c+Vector2(0,-39),19,JADE)
	_fit(h,heading,c.x,c.y+5,870,GOLD,h.TITLE,41)
	_bar(h,c+Vector2(-424,41),848)
	_paragraph(h,text,c+Vector2(-415,70),830,144)
	h.button("guide_back","Продолжить бой" if retreat else "К игре",c+Vector2(-290,262),256,retreat,68)
	if retreat:h.button("guide_retreat","Отступить",c+Vector2(290,262),265,false,68)
	else:
		if speaker:h.button("guide_heroes","Облик героя",c+Vector2(0,262),260,false,68)
		h.button("guide_saga","Открыть главу" if quest else "Книжная сага",c+Vector2(290,262),267,quest,68)

func draw(l,h):
	if l.guide in ["companion","landmark","retreat"]:
		_meeting(l,h)
		return
	var c:Vector2=h.size*.5
	var actions:=_actions(l)
	var pages:=maxi(1,ceili(actions.size()/12.))
	l.sheet=clampi(l.sheet,0,pages-1)
	var plan:bool=l.guide=="sites"
	var fighting:bool=l.danger()
	var heading:String=l.data.title if plan else {"portals":"Городские порталы","restart":"Новый спуск","world":l.w.hub_name(l.area())}.get(l.guide,"Путеводитель")
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("04090dcd"))
	var b:=Rect2(c-Vector2(594,329),Vector2(1188,658))
	h.draw_colored_polygon(h.bevel(b,24),DARK)
	h.rim(b,24,h.GOLD,h.BRASS)
	h.linework(c-Vector2(0,240),1000)
	h.words(heading,c-Vector2(0,283),44,h.IVORY,h.TITLE)
	var info:="Выбери место. Герой подойдёт сам."
	if l.guide=="world":info="В каждой области два входа. Большой зал занимает один этаж."
	if l.guide=="portals":info="Для открытия портала побывай в другом поселении" if actions.is_empty() else "Выбери одно из открытых поселений"
	if plan and l.data.get("mode",0):info=l.Plan.MODES[l.data.mode]+"  ·  "+l.Plan.RULES[l.data.mode]
	if plan and l.vault:info=l.vault_goal()+"   ·   Нажми на закрытый объект, чтобы найти нужную цель"
	if l.guide=="restart":
		info="На всех этажах изменятся проходы и отряды. Содержимое сундуков и ловушки восстановятся."
		h.words("Следующий спуск  ·  "+l.Plan.MODES[l.next_rule()],c-Vector2(0,42),38,GOLD,h.TITLE)
		_paragraph(h,l.Plan.RULES[l.next_rule()],c+Vector2(-380,8),760.,94.)
	_fit(h,info,c.x,c.y-211,1105,ASH,h.BODY,20)
	if plan:_floor(l,h,Rect2(c+Vector2(-538,-171),Vector2(388,388)),actions)
	var left:=c.x+(58. if plan else (0. if actions.size()==1 else -192.))
	var gap:=317. if plan else 385.
	for j in 12:
		var i:int=l.sheet*12+j
		if i>=actions.size():break
		var a:Array=actions[i]
		var prefix:=str(i+1)+"   " if a[0].begins_with("guide_walk:") else ""
		h.button(a[0],prefix+a[1],Vector2(left+gap*(j%2),c.y+142 if l.guide=="restart" else c.y-146+floori(j/2.)*66),gap-16,plan and l.vault and a[0]=="guide_walk:"+l.objective(),54)
	h.button("guide_back","Назад",c+Vector2(0,268),288,true)
	if l.sheet>0:h.button("guide_prev","‹  Ранее",c+Vector2(-300,268),224)
	if l.sheet<pages-1:h.button("guide_next","Далее  ›",c+Vector2(300,268),224)
