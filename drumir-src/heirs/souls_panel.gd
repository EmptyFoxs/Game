extends RefCounted

const MUTED=Color("b8c5ce")
const DARK=Color("0d131d")
const TEXT=Color("f5e3c6")
const SILK=Color("88e9cf")
const CUTS=["Без огранки","Грань I","Грань II","Грань III"]

func _box(h,box:Rect2,fill:Color,edge:Color):
	h.draw_colored_polygon(h.bevel(box,13),fill)
	h.rim(box,13,edge,edge.darkened(.34))

func _fit(h,label:String,p:Vector2,width:int,px:int,c:Color,title:=false,align:=.5):
	h.game.retinue.ui.fit(h,label,p,width,px,c,title,align)

# Draw each gem from its own silhouette. The selected facet is visible
# even in monochrome via the inner rim, title mark and raised setting.
func _crystal(h,p:Vector2,k:int,tint:Color,r:float):
	var outline:Array=[
		[Vector2(.55,-1),Vector2(.58,-.32),Vector2(.35,.34),Vector2(-.52,1),Vector2(-.28,.14),Vector2(-.51,-.38)],
		[Vector2(0,-1),Vector2(.78,-.58),Vector2(.65,.38),Vector2(0,1),Vector2(-.65,.38),Vector2(-.78,-.58)],
		[Vector2(0,-1),Vector2(.46,-.18),Vector2(.60,.33),Vector2(0,1),Vector2(-.60,.33),Vector2(-.46,-.18)]
	][k]
	var glint:=p+Vector2(-.10,-.32)*r
	var values:=[.25,.0,.56,.43,.15,.0]
	for i in 6:
		var a:Vector2=p+outline[i]*r
		var b:Vector2=p+outline[(i+1)%6]*r
		var c:=tint.lightened(.45) if i==5 else tint.darkened(values[i])
		h.draw_colored_polygon(PackedVector2Array([a,b,glint]),c)
		h.draw_line(a,b,tint.lightened(.62),1.3,true)
		h.draw_line(a,glint,Color(tint.lightened(.76),.65),1.,true)
	h.gem(glint,r*.16,Color("fffbea"))

func _companion(s,h,o:Vector2):
	var i:int=s.picked
	var m=s.g.retinue
	var link:int=s.links[i]
	var c:Color=s.TINT[link] if link>=0 else h.GOLD
	var active:bool=m.active==i
	_box(h,Rect2(o+Vector2(0,91),Vector2(404,490)),DARK,c.darkened(.47))
	var p:=o+Vector2(202,198)
	m.ui._emblem(h,p,c,i==m.BEAR)
	for d in [-1.,1.]:
		h.button("souls17:prev" if d<0 else "souls17:next","‹" if d<0 else "›",p+Vector2(d*145,0),77,false,72)
	_fit(h,m.label(i),p+Vector2(0,108),358,41,TEXT,true)
	var role:String="Красный медведь" if i==m.BEAR else m.TITLES[i]
	h.words("%s   ·   %d / 7"%[role,i+1],p+Vector2(0,151),20,MUTED)
	var status:="В отряде" if active else ("В лагере" if m.owned(i) else ("Ждёт у Эрика" if i==6 else ("Есть след" if m.essence(i) else "Нет следа")))
	h.words(status,p+Vector2(-169,199),21,c,h.BODY,0.)
	h.words("Уровень %d"%m.rank(i),p+Vector2(169,199),21,TEXT,h.BODY,1.)
	h.draw_line(p+Vector2(-161,234),p+Vector2(161,234),Color(c,.38),1.4)
	for j in 3:
		var spot:=p+Vector2((j-1)*45,234)
		h.gem(spot,14.,c if s.cuts[i]>j else Color("524d43"))
		h.gem(spot,11.,DARK)
		h.gem(spot,7.,c if s.cuts[i]>j else Color("524d43"))
	var now:String=CUTS[s.cuts[i]]
	if link>=0:now+="   ·   "+s.FACETS[link]
	h.words(now,p+Vector2(0,272),22,c)
	h.button("souls17:companions","Спутники" if m.owned(i) else "К призыву",p+Vector2(0,334),326,not m.owned(i),66)

func _cards(s,h,o:Vector2):
	for k in 3:
		var p:=o+Vector2(427+259*k,91)
		var box:=Rect2(p,Vector2(246,124))
		var picked:bool=k==s.view
		var light:Color=s.TINT[k]
		var c:Color=light if s.levels[k]>0 else MUTED
		_box(h,box,DARK.lerp(light,.15 if picked else .03),light if picked else c.darkened(.63))
		if picked:
			h.rim(box.grow(-6),11,Color(light,.42),Color(light,.29))
			h.gem(box.get_center()+Vector2(0,62),9.,light)
		_crystal(h,p+Vector2(48,62),k,c if s.levels[k] else c.darkened(.5),37.)
		_fit(h,s.FACETS[k],p+Vector2(154,39),151,34,TEXT,true)
		var tag:String="Ур. %d"%s.levels[k] if s.levels[k]>0 else "Не найден"
		_fit(h,tag,p+Vector2(154,82),149,21,c)
		h.zones["souls17:"+str(k)]=box

func _memory(s,h,o:Vector2,k:int,c:Color):
	var m=s.memory
	var mode:int=m.calls[k]
	_fit(h,"Память камня",o+Vector2(0,32),670,51,TEXT,true,0.)
	h.button("souls17:close_memory","К огранке",o+Vector2(1052,32),276,false,64)
	_box(h,Rect2(o+Vector2(0,91),Vector2(1192,224)),DARK.lerp(c,.07),c.darkened(.37))
	var center:=o+Vector2(112,203)
	for radius in [84.,74.]:
		h.draw_arc(center,radius,.18,TAU-.18,72,Color(c,.52),1.7,true)
	_crystal(h,center,k,c,57.)
	var title:String="Первая душа" if m.origin[k]>0 else "Последний известный след"
	_fit(h,"%s   ·   %s   ·   %s"%[s.FACETS[k],title,m.species(s,k)],o+Vector2(225,136),930,31,c,true,0.)
	var words:=("«"+str(m.scene(k))+"»").split(" ")
	var line:=""
	var y:=199
	for part in words:
		if h.BODY.get_string_size(line+" "+part,HORIZONTAL_ALIGNMENT_LEFT,-1,26).x>921:
			h.words(line,o+Vector2(225,y),26,TEXT,h.BODY,0.)
			y+=40
			line=""
		line+=(" " if line!="" else "")+part
	h.words(line,o+Vector2(225,y),26,TEXT,h.BODY,0.)
	_fit(h,m.capture_memory(k),o+Vector2(225,287),930,19,MUTED,false,0.)
	_fit(h,"Как ты обратишься к душе?",o+Vector2(0,361),541,32,TEXT,true,0.)
	_fit(h,"Каждое третье попадание спутника с этим камнем",o+Vector2(1192,361),632,21,MUTED,false,1.)
	var effects:=["Обычный отклик камня","Лечение 0,5% за грань","+8% урона за грань"]
	for j in 3:
		var spot:=o+Vector2(192+404*j,447)
		h.button(m.key(k,j),m.CALLS[j],spot,376,mode==j,84)
		_fit(h,effects[j],spot+Vector2(0,69),373,21,c if mode==j else MUTED)
		if j>0:
			var seen:int=m.progress(k,j)
			var path:String="Укрытие  ·  смягчает удар" if j==1 else "Охотничье эхо  ·  сбивает замах"
			var bond:String=path if seen==m.GROWTH else "Отклики  ·  %d / %d"%[seen,m.GROWTH]
			_fit(h,bond,spot+Vector2(0,103),373,18,MUTED)
	var reply:String=["Душа ждёт твоего слова.",m.HOME[k],m.LEAD[k]][mode]
	_fit(h,m.CALLS[mode]+"   ·   "+reply,o+Vector2(596,591),1170,25,h.GOLD)
	_fit(h,s.note if s.note!="" else "Зов можно сменить вне боя. Камень, пыль и огранка сохранятся.",o+Vector2(596,639),1176,21,TEXT if s.note!="" else MUTED)

func draw(s,h):
	var o:Vector2=((h.size-Vector2(1192,662))*.5).round()
	var k:int=s.view
	var i:int=s.picked
	var tier:int=s.cuts[i] if s.swapping() else mini(3,s.cuts[i]+1)
	var c:Color=s.TINT[k]
	h.grad(Rect2(Vector2.ZERO,h.size),DARK.lerp(c,.15),Color("07090d"),true)
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	if s.memory.opened:
		_memory(s,h,o,k,c)
		return
	h.words("Камни Душ",o+Vector2(0,31),51,h.IVORY,h.TITLE,0.)
	_fit(h,"Магическая пыль   × %d"%s.dust,o+Vector2(556,32),344,24,SILK)
	h.button("souls17:pin","В журнал",o+Vector2(865,32),202,false,64)
	h.button("heirs","Назад",o+Vector2(1090,32),198,false,64)
	_companion(s,h,o)
	_cards(s,h,o)
	_box(h,Rect2(o+Vector2(427,238),Vector2(764,343)),DARK,Color("62574a"))
	var p:=o+Vector2(452,276)
	var source:String=s.RANGES.SHORT.get(s.sources[k],"Главарь")
	if s.levels[k]==0:source=s.SAMPLES[k]+"   ·   "+s.g.wild.hub_name(s.ZONES[k])
	var caption:String=CUTS[tier]+"   ·   "+source
	if s.cuts[i]<3 and s.levels[k]>0 and not s.swapping():caption="Огранка   ·   "+caption
	_fit(h,caption,p,706,34,c,true,0.)
	var effect:String=[
		"Каждое третье попадание даёт ещё +%d%% урона."%(15+20*tier),
		"Щит примет ещё %d%% урона. Перерыв короче на %s с."%[4*tier,("%.1f"%(.2*tier)).replace(".",",")],
		"Третье попадание вернёт %d маны и %s%% здоровья."%[2*tier,("%.1f"%(.5*tier)).replace(".",",")]
	][k]
	var attack:="+%d%% к урону спутника"%s.bonus(k,tier)
	if k==1:attack+="   ·   Щит с приказом «Охраняй»"
	_fit(h,attack,p+Vector2(0,53),708,22,h.IVORY,false,0.)
	_fit(h,effect,p+Vector2(0,90),708,22,h.IVORY,false,0.)
	var path:int=s.g.paths.active()
	var echo:="Выбери специализацию для бонуса третьей грани."
	if path>=0:echo="III   ·   %s   ·   3-й удар   ·   %s"%[s.g.paths.title(),s.EXPLAIN[s.ECHO[path]]]
	_fit(h,echo,p+Vector2(0,134),708,20,h.GOLD,false,0.)
	h.draw_line(p+Vector2(0,168),p+Vector2(711,168),Color(c,.27),1.5)
	var reason:String=""
	if not s.g.retinue.owned(i):reason="Сначала призови спутника"
	elif s.levels[k]==0:reason="Нужен камень этого вида"
	elif s.cuts[i]==3 and not s.swapping():reason="Высшая грань открыта"
	elif s.g.retinue.rank(i)<s.required():reason="Спутник с %d-го уровня"%s.required()
	elif s.dust<s.price():reason="Не хватает пыли"
	var cost:String="Пыль   × %d"%s.price() if s.price()>0 else "Без затрат"
	if s.cuts[i]==3 and not s.swapping():cost="Выбери другую оправу"
	if s.swapping():cost+="   ·   Грани сохранятся"
	_fit(h,cost,p+Vector2(0,209),378,22,c,false,0.)
	if reason=="":reason="Уровень спутника подходит" if s.swapping() else "Спутник ур. %d или выше"%s.required()
	_fit(h,reason,p+Vector2(0,255),378,21,MUTED,false,0.)
	if s.available():
		h.button(s.apply_key(),"Сменить камень" if s.swapping() else "Огранить",p+Vector2(555,232),307,true,75)
	else:
		_box(h,Rect2(p+Vector2(401,195),Vector2(307,74)),Color("161c22"),Color("444344"))
		h.words("Недоступно" if s.cuts[i]<3 or s.swapping() else "Завершено",p+Vector2(555,232),22,MUTED)
	var tip:="У тебя остаётся сильнейший камень каждого вида. Переработка в пыль   %d / 4"%s.dry
	if s.levels[k]==0:tip="Победи существо за городом. Первый камень каждого вида достанется тебе сразу."
	if s.note!="":tip=s.note
	if s.levels[k]>0 and s.memory.origin[k]!=0:
		var mode:int=s.memory.calls[k]
		h.button("souls17:memory","Память   ·   "+s.memory.CALLS[mode],o+Vector2(202,629),402,false,65)
		if s.note=="":tip="Пыль   %d / 4   ·   Сильнейший камень хранит память прежней души."%s.dry
		_fit(h,tip,o+Vector2(809,630),753,21,h.IVORY if s.note!="" else MUTED)
	else:
		_fit(h,tip,o+Vector2(596,630),1186,21,h.IVORY if s.note!="" else MUTED)
