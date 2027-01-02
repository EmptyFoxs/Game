extends "res://wild/tales/panel.gd"

const JADE=Color("78e1d3")
const GOLD=Color("f6ca7d")
const DARK=Color("09141bea")
const ASH=Color("9ab7bf")
var belfry=preload("res://belfry29/panel.gd").new()
var _notice_text:=""
var _notice_box:=Rect2()
var _notice_lines:Array=[]
var _notice_px:=20

# Reserve the middle of the HUD between the journal and the guide. A
# six-second reply should only need wrapping once, even during movement.
func _notice(h,text:String)->Rect2:
	var width:=minf(680.,h.size.x-716.)
	if text!=_notice_text or width!=_notice_box.size.x:
		_notice_text=text
		_notice_px=20
		_notice_lines=_lines(text,h.BODY,width-28.,_notice_px)
		while _notice_lines.size()>3 and _notice_px>16:
			_notice_px-=1
			_notice_lines=_lines(text,h.BODY,width-28.,_notice_px)
		if _notice_lines.size()>3:
			_notice_lines.resize(3)
			_notice_lines[2]+="…"
	var spacing:=_notice_px+5.
	_notice_box=Rect2((h.size.x-width)*.5,101.,width,13.+spacing*_notice_lines.size())
	h.draw_colored_polygon(h.bevel(_notice_box,8),DARK)
	h.rim(_notice_box,8,h.IVORY.darkened(.25),h.IVORY.darkened(.6))
	for i in _notice_lines.size():
		var p:=Vector2(_notice_box.get_center().x,_notice_box.position.y+6.5+(i+.5)*spacing)
		h.game.wild.atlas._fit(h,_notice_lines[i],p,width-28.,_notice_px,h.IVORY)
	return _notice_box

func _tag(h,id:String,txt:String,p:Vector2,width:float,col:Color):
	var box:=Rect2(p-Vector2(width*.5,19),Vector2(width,38))
	h.draw_colored_polygon(h.bevel(box,8),DARK)
	h.rim(box,8,col.darkened(.25),col.darkened(.6))
	h.game.wild.atlas._fit(h,txt,p,width-15,18,col)
	if not id.is_empty():h.zones[id]=box
func shortcuts(l,h):
	var g=l.g
	var s:Vector2=h.size
	if g.in_city:
		h.button("quarter","Кварталы города",Vector2(s.x-153,269),250,g.tracker.quarter(),55)
		h.button("council","Совет кланов",Vector2(s.x-153,335),250,false,55)
		return
	h.button("stable_open","Транспорт",Vector2(s.x-96,207),154,false,55)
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
		h.button("guide_open","План этажа" if l.hostile() or l.kind=="belfry" else "Путеводитель",Vector2(s.x-131,139),212,false,56)
		g.tracker.card(h,176.)
	var fighting:bool=l.danger()
	var heading:String=l.data.title
	var nearby:Dictionary={}
	for f in g.foes:
		if ((not l.vault and l.kind!="belfry") or fighting) and not f.dead and f.active and (nearby.is_empty() or f.kind=="boss"):nearby=f
	if not nearby.is_empty():heading=nearby.title
	var duel:bool=l.kind=="dungeon" and not nearby.is_empty() and nearby.kind=="boss" and fighting
	if duel:heading=l.hollows.guardian.heading(heading if l.vault else l.Bestiary.DENS[l.region][0])
	var notice_box:=Rect2()
	if l.kind=="belfry":
		belfry.banner(h,l,nearby)
	else:
		var banner:=Rect2(mid-236,18,472,73)
		h.draw_colored_polygon(h.bevel(banner,11),DARK)
		h.rim(banner,11,h.BRASS,Color("483823"))
		atlas._fit(h,heading,Vector2(mid,45),441,30,h.IVORY,true)
		if nearby.is_empty():
			if l.vault or l.annex:
				h.zones["vault_step"]=banner
				h.words("›",banner.end-Vector2(22,34),33,GOLD)
			var subheading:String=l.vault_goal() if l.vault or l.annex else (l.hollows.name_of(l.region) if l.hostile() else l.w.hub_name(l.region))
			if l.vault or l.annex:subheading+="  ·  маршрут"
			if l.kind=="memory":subheading="Книжная прогулка  ·  осмотрено %d из 3"%g.folio.count_at(l.level)
			if l.data.get("mode",0):subheading=l.Plan.MODES[l.data.mode]+"  ·  "+subheading
			atlas._fit(h,subheading,Vector2(mid,73),430,17,GOLD)
		else:h.bar(Vector2(mid-169,68),338,float(nearby.hp)/nearby.maximum)
		var warning:bool=duel and l.hollows.guardian.hud(l,h,nearby,mid)
		if not warning and g.notice_time>0 and g.notice!=l.data.title:notice_box=_notice(h,g.notice)
	var a:Vector2=g.camera.unproject_position(g.hero.position)
	for point in l.trail:
		var b:Vector2=g.camera.unproject_position(g.floor_pos(point,.1))
		h.draw_dashed_line(a,b,Color("f0da94af"),2.8,9)
		a=b
	if l.annex and l.chamber.beat>=0:
		var pct:float=1.-fmod(l.chamber.pulse,4.)/4.
		h.draw_rect(Rect2(mid-197,88,394*pct,4),JADE)
	var nearest:String=l.nearest()
	var occupied:Array=[]
	var other:=""
	var at:=Vector2(mid,s.y-(66 if h.touch or not l.hostile() else 154))
	# The optional hatch and the adjacent chest share an interaction radius.
	# Reserve two fixed controls even if a floating caption would fall offscreen.
	if nearest!="" and not fighting and l.kind in ["dungeon","belfry"] and not l.annex:
		if l.kind=="dungeon" and l.usable("draft") and l.near("draft"):
			var second:String="chest2" if nearest=="draft" else "draft"
			if l.usable(second) and l.near(second):other=second
		occupied.append(Rect2(at-Vector2(196,104 if other!="" or l.sealed(nearest) else 36),Vector2(392,140 if other!="" or l.sealed(nearest) else 72)))
	if not fighting and l.kind=="dungeon" and l.chamber.snares:
		l.chamber.snares.hud(l,h,at,occupied)
	for k in l.sites:
		var entry:Dictionary=l.sites[k]
		if k==nearest or k==other:continue
		if l.kind=="city" and (k.begins_with("citizen") or k.begins_with("guard")) and l._pos().distance_squared_to(entry.pos)>24.:continue
		if not (l.usable(k) or l.sealed(k)) or l._pos().distance_squared_to(entry.pos)>144.:continue
		var point:Vector3=g.floor_pos(entry.pos,2.4 if entry.has("node") else 1.58)
		if l.vault and not l.annex and k=="relic" and l.hollows._profile>0:point.y=2.77
		if not g.camera.is_position_in_frustum(point):continue
		var p:Vector2=g.camera.unproject_position(point)
		var caption:String=("Закрыто  ·  " if l.sealed(k) else "")+entry.title
		var width:float=h.BODY.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+32.
		var rect:=Rect2(p-Vector2(width*.5,20),Vector2(width,40))
		if p.y<156 and l.kind in l.ROOMS and k==l.kind:
			p.y=170.
			rect.position.y=150.
		if p.y<156 or p.y>s.y-157 or rect.position.x<8 or rect.end.x>s.x-8:continue
		if notice_box.grow(4).intersects(rect):
			rect.position.y=notice_box.end.y+5.
			p.y=rect.get_center().y
		if l.hostile() and rect.end.x>s.x-456 and rect.end.y>216:continue
		if l.kind=="belfry" and rect.position.y<164:continue
		if rect.position.x<355 and p.y<302 or rect.end.x>s.x-261 and p.y<320:continue
		if p.y>s.y-317 and (rect.position.x<239 or (l.hostile() and rect.end.x>s.x-433)):continue
		var blocked:=false
		for taken:Rect2 in occupied:
			if taken.grow(3).intersects(rect):blocked=true
		if blocked:continue
		_tag(h,"walk:"+k,caption,p,width,ASH if l.sealed(k) else (JADE if entry.has("node") or k=="portal" else GOLD))
		occupied.append(rect)
	if nearest!="":
		var action:String=belfry.action(l,nearest) if l.kind=="belfry" else l.sites[nearest].title
		if fighting:
			if l.kind in ["dungeon","belfry"]:_tag(h,"",action+"  ·  идёт бой",at,337,ASH)
			return
		if l.sealed(nearest):
			var what:String={"secret":"Рычаг","chest2":"Вторая руна","relic":"Реликвия"}[nearest]
			_tag(h,"",what+"  ·  "+l.vault_goal(),at-Vector2(0,66),390,GOLD)
			action=l.direction()
		if other!="":
			h.button("walk:"+other,l.sites[other].title,at-Vector2(0,76),300,false,56)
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
				if not l.vault and not l.annex and not l.danger():actions.append(["guide_replay","Новый спуск"])
			elif l.kind=="city":actions.append(["guide_world","В открытый мир"])
			actions.append_array([["guide_saga","Книжная сага"],["guide_log","Путевой журнал"]])
			if l.kind=="dungeon" and l.chamber.snares and l.chamber.snares.offer(l):
				actions.append(["guide_snare34","К краю ловушки"])
	if l.guide in ["world","sites"] and l.g.residents.brief()!="":actions.push_front(["guide_personal","Личное поручение"])
	return actions
func _floor(l,h,box:Rect2,actions:Array):
	var scale:float=box.size.x/maxf(l.nav.bounds.size.x,l.nav.bounds.size.y)
	var origin:Vector2=box.get_center()-l.nav.bounds.get_center()*scale
	h.draw_rect(Rect2(origin+l.nav.bounds.position*scale,l.nav.bounds.size*scale),Color("466365"))
	for rect:Rect2 in l.nav.walls:
		var block:=Rect2(origin+rect.position*scale,rect.size*scale).intersection(box)
		if block.has_area():h.draw_rect(block,Color("13252b"))
	if l.kind=="dungeon" and l.chamber.snares:l.chamber.snares.map(l,h,origin,scale)
	for f in l.g.foes:
		if not f.dead:h.gem(origin+l.g.xz(f.node.position)*scale,5,Color("f67954"))
	for i in actions.size():
		if not actions[i][0].begins_with("guide_walk:"):continue
		var key:String=actions[i][0].substr(11)
		var position:Vector2=origin+l.sites[key].pos*scale
		# Hatches, the hermit and repeat expedition tools can share a hall.
		# Offset colliding numbers and keep a line to the true tile.
		if key=="draft" or key.begins_with("crystal194_") or key.begins_with("promise194_") or key.begins_with("raft195_") or key.begins_with("pass199_") or key.begins_with("pier204_") or key.begins_with("spirit205_") or key.begins_with("oath204_") or key.begins_with("seraph207_") or key.begins_with("vow210_") or key.begins_with("vow212_") or key.begins_with("vessel214_") or key.begins_with("eyes215_") or key.begins_with("evac238_") or key.begins_with("last239_") or key.begins_with("vow239_") or key.begins_with("cage240_") or key.begins_with("bear241_") or key.begins_with("bead242_") or key.begins_with("vow245_") or key.begins_with("ruby246_") or key.begins_with("vow246_") or key.begins_with("gear247_") or key.begins_with("hunters248_") or key.begins_with("fairy249_") or key.begins_with("bloom250_") or key.begins_with("pendulum253_") or key.begins_with("vow253_") or key.begins_with("letter260_") or key.begins_with("tanya261_") or key.begins_with("palm262_") or key.begins_with("ash263_") or key.begins_with("gear264_") or key.begins_with("key265_") or key.begins_with("net266_") or key.begins_with("nut267_") or key.begins_with("line268_") or key.begins_with("window269_") or key.begins_with("cord269_") or key.begins_with("coin259_") or key.begins_with("map256_") or key.begins_with("shard257_") or key.begins_with("bread258_") or key.begins_with("braces255_") or key.begins_with("wall254_") or key.begins_with("spark252_") or key.begins_with("collection251_") or key.begins_with("shad243_") or key.begins_with("debt244_") or key.begins_with("letter245_") or key.begins_with("bench235_") or key.begins_with("saw236_") or key.begins_with("reserve237_") or key.begins_with("kids232_") or key.begins_with("hour233_") or key.begins_with("lash234_") or key.begins_with("power229_") or key.begins_with("sign230_") or key.begins_with("rat231_") or key.begins_with("ore226_") or key.begins_with("vein227_") or key.begins_with("tribute228_") or key.begins_with("vow228_") or key.begins_with("lana223_") or key.begins_with("deal224_") or key.begins_with("petition225_") or key.begins_with("jean221_") or key.begins_with("door222_") or key.begins_with("vow222_") or key.begins_with("ticket219_") or key.begins_with("vow220_") or key.begins_with("table220_") or key.begins_with("pick216_") or key.begins_with("luck217_") or key.begins_with("dia218_") or key.begins_with("bowl212_") or key.begins_with("hearth213_") or key.begins_with("names210_") or key.begins_with("drawing211_") or key.begins_with("thread209_") or key.begins_with("ember208_") or key.begins_with("soul206_") or key.begins_with("tail203_") or key.begins_with("murash202_") or key.begins_with("wing201_") or key.begins_with("gate200_") or key.begins_with("order198_") or key.begins_with("family197_") or key.begins_with("voice196_") or key.begins_with("trail192_") or key.begins_with("lait193_") or key.begins_with("chain189_") or key.begins_with("ribbon190_") or key.begins_with("wagon191_") or key.begins_with("snow186_") or key.begins_with("hound187_") or key.begins_with("unicorn188_") or key.begins_with("cart183_") or key.begins_with("pass184_") or key.begins_with("refuge185_") or key.begins_with("frame180_") or key.begins_with("durin181_") or key.begins_with("debt182_") or key.begins_with("nata177_") or key.begins_with("ray178_") or key.begins_with("call179_") or key.begins_with("star174_") or key.begins_with("crew175_") or key.begins_with("dispatch171_") or key.begins_with("cloak172_") or key.begins_with("rescue173_") or key.begins_with("strand170_") or key.begins_with("kitchen168_") or key.begins_with("bell169_") or key.begins_with("shoring167_") or key.begins_with("ward164_") or key.begins_with("hearth165_") or key.begins_with("choir166_") or key.begins_with("leash162_") or key.begins_with("glass163_") or key.begins_with("grym34_") or key.begins_with("r34_") or key.begins_with("cup34_") or key.begins_with("fit34_") or key.begins_with("ruata34_") or key.begins_with("chair34_") or key.begins_with("older34_") or key.begins_with("lilim34_") or key.begins_with("ribbon34_") or key=="cats34_gate" or key.begins_with("drop34_") or key.begins_with("claw34_") or key.begins_with("wardrobe34_") or key.begins_with("lun34_") or key.begins_with("lena54_") or key.begins_with("loom59_") or key.begins_with("heart55_") or key.begins_with("needle61_") or key.begins_with("blade62_") or key.begins_with("sap65_") or key.begins_with("wing56_") or key.begins_with("silk60_") or key.begins_with("satchel63_") or key.begins_with("agate66_") or key.begins_with("mak34_") or key.begins_with("dome34_") or key in ["watch16_coffer","clasp34_seam","witness34",l.g.saga.witness.Mirror75.PASSAGE]:
			var here:=position
			for j in 33:
				var probe:=here if j==0 else here+Vector2.UP.rotated(TAU*(j-1)/16.)*(44. if j<=16 else 70.)
				if not box.grow(-17).has_point(probe):continue
				var clear:=true
				for name in h.zones:
					if name.ends_with("@") and h.zones[name].intersects(Rect2(probe-Vector2.ONE*18,Vector2.ONE*36)):
						clear=false
						break
				if clear:
					position=probe
					break
			if position!=here:h.draw_line(position,here,JADE,1.6,true)
		var next:bool=(l.vault and not l.annex and key==l.objective()) or key=="draft" or key.begins_with("gem")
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
	if l.guide=="companion" and l.g.saga.accounts.nearby(l):
		l.g.saga.accounts.draw(l,h)
		return
	var c:Vector2=h.size*.5
	var g=l.g
	var retreat:bool=l.guide=="retreat"
	var speaker:bool=l.guide=="companion"
	var briefing:bool=speaker and l.siege_briefing()
	var heading:String="Оставить поле боя?" if retreat else l.sites[l.guide].title
	var location:String=l.w.hub_name(l.region)
	var text:="Битва закончится поражением. Потери гарнизона и повреждения замка сохранятся. Если падёт оборона, область перейдёт под власть противника."
	if not retreat:
		text=g.castbook.description(l.visitor) if speaker else l.sites[l.guide].get("say","")
	var quest:bool=not retreat and g.saga.active and not g.saga.receipt and g.saga.ready() and g.saga.goal()[1]==l.region and g.saga.goal()[0]==("meet" if speaker else "landmark")
	if l.guide=="landmark" and g.saga.plaza.here(g.saga):quest=true
	if briefing and g.saga.current()==17 and g.saga.field.playing(g.saga):text="Клоп  ·  У стены двигай таран. Хочешь, сброшу засов изнутри? Дай знак до пролома. Победи коменданта и удержи круг у знамени. После штурма найди меня в замке."
	elif briefing and g.saga.current()==56 and g.saga.field.playing(g.saga):text=g.saga.field.wing.brief(g.saga)
	elif briefing and g.saga.current()==151:text="На щит уйдёт 50 секунд, на смену — 60. До вспышки осталось 90. У тележки есть один блок. Он сэкономит 20 секунд на ближайшем приказе. Время на дорогу не считаем."
	elif briefing:text=g.saga.instructions()+" Если готов, выступаем вместе."
	elif quest and g.saga.tracing:text=g.saga.lead(g.saga.current())[2].replace("{имя}",g.build.hero_name)
	elif quest and speaker:text=g.saga.BOOK.CHAPTERS[g.saga.current()][2].replace("{имя}",g.build.hero_name)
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
		if briefing:h.button("guide_siege","К приказам" if g.saga.current()==151 else "К обороне" if g.saga.detail()=="defend" else "На штурм",c+Vector2(290,262),267,true,68)
		else:h.button("guide_saga","Открыть главу" if quest else "Книжная сага",c+Vector2(290,262),267,quest,68)

func draw(l,h):
	if l.active and l.kind=="dungeon" and l.guide=="snare34" and l.chamber.snares:
		l.chamber.snares.draw(l,h)
		return
	if l.kind=="belfry" and l.active:
		if l.guide=="bell29":belfry.draw(h,l)
		else:belfry.plan(h,l)
		return
	if l.annex and l.guide in ["lockbox","picking","hinges","chronos"]:
		_chamber(l,h)
		return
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
	if plan and l.annex:info=l.chamber.goal(l)+"   ·   Можно вернуться через обратный проход"
	if plan and not l.annex and l.kind=="dungeon" and not l.data.get("mode",0) and not l.usable("draft") and not l.chamber.cleared(l):
		if l.chamber.clock:info=l.vault_goal()+"   ·   После рычага откроется Сердце Хроноса"
		elif not l.vault:info="Открой сундук и прислушайся к сквозняку"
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
		h.button(a[0],prefix+a[1],Vector2(left+gap*(j%2),c.y+142 if l.guide=="restart" else c.y-146+floori(j/2.)*66),gap-16,plan and ((l.vault and not l.annex and a[0]=="guide_walk:"+l.objective()) or a[0]=="guide_walk:draft" or a[0].begins_with("guide_walk:gem")),54)
	h.button("guide_back","Назад",c+Vector2(0,268),288,true)
	if l.sheet>0:h.button("guide_prev","‹  Ранее",c+Vector2(-300,268),224)
	if l.sheet<pages-1:h.button("guide_next","Далее  ›",c+Vector2(300,268),224)

func _chamber(l,h):
	var c:Vector2=h.size*.5
	var room=l.chamber
	var lock:bool=l.guide=="lockbox"
	var pick:bool=l.guide=="picking"
	var clock:bool=l.guide=="chronos"
	var border:=Rect2(c-Vector2(493,306),Vector2(986,612))
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("04090da6"))
	h.draw_colored_polygon(h.bevel(border,24),Color("09151bf8"))
	h.rim(border,24,GOLD,h.BRASS)
	h.linework(c-Vector2(0,201),830)
	var text:String={"lockbox":"Тайник Клопа","picking":"Секрет замка","hinges":"Сорвать петли","chronos":"Сердце Хроноса"}[l.guide]
	h.words(text,c-Vector2(0,250),43,h.IVORY,h.TITLE)
	if clock:
		_fit(h,"Три удара сердца   ·   По четыре секунды на каждую нишу",c.x,c.y-161,887,GOLD,h.BODY,26)
		for j in 3:
			var x:float=c.x+260*(j-1)
			var lit:bool=l.done("gem"+str(j))
			h.draw_circle(Vector2(x,c.y-78),44.,Color("143e46") if lit else Color("132931"))
			h.draw_circle(Vector2(x,c.y-78),44.,JADE if lit else h.BRASS,false,2,true)
			h.gem(Vector2(x,c.y-78),25.,JADE if lit else GOLD)
			h.words(str(j+1),Vector2(x,c.y-78),23,Color("09141b"))
			h.words("Собрано" if lit else room.ZONES[j].capitalize(),Vector2(x,c.y-2),22,JADE if lit else h.IVORY)
		_paragraph(h,"Беги к сияющему кристаллу или нажми цель вверху. Шипы ускоряются. Обходи их сбоку или делай перекат. Собранные кристаллы останутся у тебя. Можно повторить попытку или уйти.",c+Vector2(-422,42),845,126)
		h.button("chronos_begin","Начать испытание",c+Vector2(193,226),377,true,67)
	elif lock:
		_fit(h,"За двойным дном спрятаны серебро, кристалл и местный ресурс.",c.x,c.y-150,883,h.IVORY,h.BODY,25)
		var scroll:String="Начертить и прочесть за 1 эссенцию  ·  Есть %d"%l.g.gear.materials[5] if l.marks.has("klop/scroll") else "Первый свиток в подарок. Он сгорит при чтении."
		var lines:=["Удержи три штифта. Число попыток не ограничено.",scroll,"Три удара вызовут двух сторожей. Победи их."]
		for j in 3:
			var y:float=c.y-74+j*84
			h.button(["cache_pick","cache_scroll","cache_force"][j],["Отмычка","Свиток","Сбить петли"][j],Vector2(c.x-288,y),269,j==0,63)
			_fit(h,lines[j],c.x-126,y,575,ASH if j==1 and not room.has_scroll(l) else h.IVORY,h.BODY,22,0.)
		_fit(h,room.hint if room.hint!="" else "Способ вскрытия не влияет на содержимое.",c.x,c.y+161,830,JADE,h.BODY,21)
	else:
		var k:Vector2=c+Vector2(-226,0)
		var amount:int=room.pins if pick else room.blows
		h.draw_circle(k,141.,Color("061015"))
		h.draw_circle(k,143.,h.BRASS,false,3.,true)
		for j in 48:
			var axis:=Vector2.UP.rotated(TAU*j/48.)
			h.draw_line(k+axis*133,k+axis*(115 if j%4==0 else 125),h.BRASS,2.,true)
		if pick:
			var target:float=-PI*.5+TAU*room.center(l)
			var reach:float=TAU*room.margin()
			h.draw_arc(k,108,target-reach,target+reach,48,JADE,17.,true)
			room.visible_hand=room.hands()
			var axis:=Vector2.UP.rotated(TAU*room.visible_hand)
			h.draw_line(k-axis*27,k+axis*120,GOLD,6.,true)
			h.gem(k+axis*104,11.,h.IVORY)
			h.gem(k,17.,GOLD)
		else:
			for i in 3:
				var p:=k+Vector2(-75,56*(i-1))
				h.draw_rect(Rect2(p,Vector2(150,28)),h.BRASS)
				for d in [18,132]:h.draw_circle(p+Vector2(d,14),7,Color("19262b"))
				if i<amount:h.draw_line(p+Vector2(51,38),p+Vector2(99,-10),Color("ff8462"),8.,true)
		_fit(h,("Штифты" if pick else "Удары")+"   ·   %d / 3"%amount,c.x+171,c.y-109,453,JADE,h.TITLE,35)
		_paragraph(h,"Нажми «Зажать», когда стрелка в бирюзовом секторе. С каждым щелчком он сужается." if pick else "Третий удар поднимет тревогу. Одолей двух сторожей и забери добычу из сундука.",c+Vector2(-40,-55),449,134)
		_fit(h,room.hint,c.x+176,c.y+122,445,GOLD,h.BODY,21)
		h.button("cache_hit","Зажать" if pick else "Ударить",c+Vector2(193,226),358,true,67)
	h.button("guide_back","Назад",c+Vector2(0 if lock else -190,226),268,false,67)
