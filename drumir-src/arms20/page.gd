extends "res://domain/panel.gd"

const RED20:=Color("ffb274")
const BLUE20:=Color("89def5")
const TALES:=[
	["В рукояти дребезжит медная пуговица. Под ней две буквы. Такие же вырезаны на воротах сожжённой заставы.",
	"Сотник узнал пуговицу. В ту ночь мальчишка у ворот снял её с мундира, чтобы заклинить засов и выпустить жителей.",
	["«Ты нашёл его, {имя}». У беглого стража обожжены ладони. Он учит тебя бить туда, где металл уже пошёл трещинами.",
	"«Ты нашёл его, {имя}». У беглого стража обожжены ладони. Он показывает, как принять на гарду удар за того, кто за спиной."]],
	["Под стеклом посоха ходит горячая искра. Стоит поднести её к уху, и кто-то шёпотом просит закрыть заслонку.",
	"В архиве литейной нашлась бирка. Взрыв запер мастера в горниле. Последним заклятием он отправил наружу свой голос.",
	["«Ещё раз, {имя}». Два коротких удара, один сильный. Стекло лопается. Искра вылетает наружу и греет тебе ладонь.",
	"«Тише, {имя}». Закрываешь заслонку и ждёшь. Вместе с жаром уходит страх. В ладони остаётся холодный круг стекла."]],
	["Из-под оплётки выступает конец синей нити. На другом конце мелким почерком вышито время поединка. Место вырвано.",
	"Старый распорядитель узнал почерк. Вызов писала его дочь. Соперник не пришёл, а на рассвете исчезла целая рота.",
	["«Наш черёд, {имя}». У брода ты видишь девушку с синей нитью. За первым следом на стали она показывает второй. Дальше клинок идёт сам.",
	"«Наш черёд, {имя}». У брода ты видишь девушку с синей нитью. Она вяжет петлю вокруг гарды. В неё-то и угодит чужой клинок."]]]
const BOON:=[
	["Обычный враг оглушён на 0,62 с.","После защиты есть 3 с на ответный удар с +35% урона."],
	["При срабатывании вернётся 6 маны.","При срабатывании вернётся 8 маны."],
	["Откат Тени сократится на 0,65 с.","Перекат снова готов."]]

func _story(a)->String:
	var n:int=a.g.build.job
	var s:String
	match a.chapter:
		0,1:s=TALES[n][a.chapter]
		2:s=TALES[n][2][a.selection-1]
		_:s="На сотой зарубке оружие шепчет твоё имя. Теперь при встрече с нежитью малахитовая пасть размыкается сама."
	return s.replace("{имя}",a.g.build.hero_name)

func _short(h,text:String,p:Vector2,w:float,rows:int,px:int,tint:Color):
	var lines:=_lines(text,h.BODY,w,px)
	while lines.size()>rows and px>16:
		px-=1
		lines=_lines(text,h.BODY,w,px)
	for j in lines.size():_fit(h,lines[j],p.x,p.y+j*(px+5),w,tint,h.BODY,px,0.)

func _study(h,a,o:Vector2,tint:Color):
	_box(h,Rect2(o,Vector2(390,467)),tint.darkened(.24))
	var x:=o+Vector2(195,216)
	for i in range(10,0,-1):h.draw_circle(x,i*16.,Color(tint,.017),true,-1,true)
	for r in [123,147,153]:h.draw_arc(x,r,0.,TAU,104,Color(tint,.22),1.,true)
	for i in 48:
		var v:=Vector2.from_angle(TAU*i/48.)
		h.draw_line(x+v*153,x+v*(166 if i%4==0 else 158),Color(tint,.49),1.,true)
		if i%12==0:h.gem(x+v*172,5,tint)
	_fit(h,a.title(a.selection),x.x,o.y+30,361,tint,h.TITLE,31)
	if a.study.texture():h.draw_texture_rect(a.study.texture(),Rect2(x-Vector2(173,169),Vector2(346,338)),false)
	for side in [-1,1]:
		var btn:=Rect2(x+Vector2(side*146-32,173),Vector2(64,58))
		h.zones["arms20:left" if side<0 else "arms20:right"]=btn
		_box(h,btn,tint)
		h.words("‹" if side<0 else "›",btn.get_center()-Vector2(0,3),34,tint)
	_fit(h,"Облик III ступени",x.x,o.y+415,210,PALE,h.BODY,20)

func _choice(h,a,o:Vector2,n:int):
	var tier:int=maxi(1,a.g.relics.level())
	var lit:bool=a.selection==n
	var tint:=RED20 if n==1 else BLUE20
	var b:=Rect2(o,Vector2(394,199))
	h.zones["arms20:"+str(n)]=b
	_box(h,b,tint if lit else tint.darkened(.53))
	if lit:h.draw_colored_polygon(h.bevel(b.grow(-6),6),Color(tint,.07))
	h.gem(o+Vector2(27,30),10,tint)
	if not lit:h.gem(o+Vector2(27,30),7,INSET)
	_fit(h,a.title(n),o.x+47,o.y+29,239,tint,h.TITLE,27,0.)
	if a.route==n:_fit(h,"Надет" if a.g.relics.active else "Спит",o.x+377,o.y+29,81,JADE,h.BODY,18,1.)
	var s:String="Дважды попади по цели. Заверши серию за 2,4 с, чтобы нанести ей на %d%% больше урона."%a.POWER[tier] if n==1 else "Попади третьим ударом серии. За 3 с заслон поглотит %d%% урона следующего удара."%a.BLOCK[tier]
	_short(h,s,o+Vector2(20,67),355,3,19,h.IVORY)
	_short(h,"II  ·  "+BOON[a.g.build.job][n-1],o+Vector2(20,149),355,2,18,tint if tier>=2 else DULL)

func paint(h,a):
	var o:Vector2=((h.size-Vector2(1216,676))*.5).round()
	var r=a.g.relics
	var tint:Color=r.art.tint(a.selection,a.eater())
	var screen:=Rect2(Vector2.ZERO,h.size)
	h.grad(screen,Color("152330").lerp(tint,.044),Color("080f16"),true)
	h.draw_texture_rect(h.leather,screen,true,Color(.7,.56,.48,.13))
	h.draw_texture_rect(h.vignette,screen,false)
	_fit(h,"Легендарное оружие",o.x+3,o.y+35,493,h.IVORY,h.TITLE,46,0.)
	var level:String="Спит" if r.level()==0 else "Ступень "+a.g.gear.RANKS[r.level()]
	_fit(h,"%s   ·   %s   ·   %d/48 душ   ·   %d/3 печати"%[r.FORMS[a.g.build.job],level,r.souls,r.wakes],o.x+1212,o.y+35,698,h.GOLD,h.BODY,22,1.)
	_bar(h,o+Vector2(5,72),1206)
	_study(h,a,o+Vector2(0,91),tint)
	var p:=o+Vector2(407,91)
	_box(h,Rect2(p,Vector2(809,131)),h.GOLD)
	_fit(h,["Находка","Свидетель","Развязка","Сотая зарубка"][a.chapter],p.x+21,p.y+26,544,h.GOLD,h.TITLE,29,0.)
	var pages:Array=a.chapters()
	if pages.size()>1:
		h.zones["arms20:story"]=Rect2(p+Vector2(557,2),Vector2(248,53))
		_fit(h,"Запись  %d / %d    ›"%[pages.find(a.chapter)+1,pages.size()],p.x+782,p.y+26,227,JADE,h.BODY,20,1.)
	_short(h,_story(a),p+Vector2(21,62),765,3,19,h.IVORY)
	_choice(h,a,p+Vector2(0,143),1)
	_choice(h,a,p+Vector2(415,143),2)
	p+=Vector2.DOWN*354
	_box(h,Rect2(p,Vector2(809,113)),JADE)
	_fit(h,a.EPITHET,p.x+22,p.y+27,460,JADE,h.TITLE,28,0.)
	_fit(h,"Нежить   %d / 100"%a.slain,p.x+785,p.y+27,257,JADE,h.BODY,21,1.)
	h.draw_rect(Rect2(p+Vector2(22,51),Vector2(759,4)),BACK)
	if a.slain:h.draw_rect(Rect2(p+Vector2(22,51),Vector2(759*a.slain/100.,4)),JADE)
	var caption:="Сотая победа даст +15% урона по нежити и новый облик. Охоться на сборщиков душ и костяных стражей у Костяной крепости."
	if a.eater():caption="Обычные удары и заряженные выстрелы наносят на 15% больше урона сборщикам душ и костяным стражам."
	_short(h,caption,p+Vector2(22,74),765,2,18,h.IVORY)
	var hint:String=a.notice
	if hint=="":
		if r.level()==0:hint="Собери 5 душ, чтобы выбрать знак. Одолей врага и получи душу, за главаря дают четыре и печать."
		elif r.level()==1:hint="Для II ступени нужны 18 душ и печать за главаря или победу в осаде. Знак можно менять вне боя."
		elif r.level()==2:hint="Для III ступени нужны 48 душ и 3 печати. Слабый выстрел не запускает знак."
		else:hint="Знаки можно менять вне боя. Клятва и руны сохранятся. Тень и слабые выстрелы знак не запускают."
	_fit(h,hint,o.x+608,o.y+586,1204,JADE if a.notice!="" else PALE,h.BODY,21)
	h.button("legacy20","Назад",o+Vector2(105,643),206,false,58)
	h.button("arms20:forge","Живое оружие",o+Vector2(362,643),263,false,58)
	var equipped:bool=a.selection==a.route and r.active!=0
	if a.route>0:h.button("arms20:clear","Снять знак",o+Vector2(655,643),256,false,58)
	if equipped:_fit(h,"На оружии  ·  "+a.title(a.route),o.x+1014,o.y+643,398,tint,h.BODY,22)
	else:h.button("arms20:bind","Принять знак" if r.level() else "Условия пробуждения",o+Vector2(1014,643),398,r.level()>0,58)
