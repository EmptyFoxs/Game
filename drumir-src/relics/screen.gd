extends "res://domain/panel.gd"

const TAB:=["Пробуждение","Баланс","Комплекты"]
const BALANCE:=[
	"Ровный замах и привычный шаг. Третий удар или полный заряд в серии наносит больше урона.",
	"Короткий замах для частых атак на ходу. С посохом мана убывает быстрее.",
	"Широкий замах с переносом веса. Сильнее каждый удар, но тяжелее уходить в сторону."]
const TALE:=["В «Долге» мастер вновь и вновь совершенствует Клинок Тьмы.",
	"В «Инферно» душа демона заключена в посохе с выдвижным лезвием.",
	"В «Срыве» Клинок Боли замечают у главы «Отверженных»."]
const HAND:=[Color("edcf96"),Color("8fe3d9"),Color("ff986c")]
const FEED:=["С каждого врага получаешь душу. За главаря дают четыре души и печать.",
	"Оружие влияет на шаг только во время удара. Время указано для первого удара.",
	"Наденешь лучшие созданные вещи комплекта. Остальные ячейки не меняются."]

func _tab(h,cmd:String,label:String,b:Rect2,tint:Color,on:bool):
	h.zones[cmd]=b
	h.draw_colored_polygon(h.bevel(b,8),INSET.lerp(tint,.19 if on else .055))
	h.rim(b,8,tint if on else tint.darkened(.56),tint.darkened(.26 if on else .73))
	_fit(h,label,b.get_center().x,b.get_center().y-1,b.size.x-22,tint if on else h.IVORY,h.BODY,22)
	if on:h.draw_line(Vector2(b.position.x+33,b.end.y-4),Vector2(b.end.x-33,b.end.y-4),tint,2.,true)

func paint(h,r):
	var o:Vector2=((h.size-Vector2(1216,676))*.5).round()
	var c:Color=r.art.FLARE[r.g.build.job]
	h.grad(Rect2(Vector2.ZERO,h.size),Color("14232d").lerp(c,.047),Color("090d13"),true)
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	h.words("Живое оружие",o+Vector2(4,36),48,h.IVORY,h.TITLE,0.)
	for i in 3:_tab(h,"rel15_tab%d"%i,TAB[i],Rect2(o+Vector2(432+i*264,6),Vector2(255,58)),h.GOLD,i==r.tab)
	_mirror(h,r,o+Vector2(0,85),c)
	var p:=o+Vector2(432,85)
	match r.tab:
		0:_wake(h,r,p)
		1:_balance(h,r,p)
		2:_sets(h,r,p)
	var hint:String=r.msg if r.msg!="" else FEED[r.tab]
	if r.preview and r.tab==0 and r.msg=="":hint=TALE[r.g.build.job]
	_fit(h,hint,o.x+5,o.y+639,779,JADE if r.msg!="" else PALE,h.BODY,20,0.)
	h.button("rel15_workshop","Мастерская",o+Vector2(909,639),215,false,59)
	h.button("rel15_back","Назад",o+Vector2(1126,639),174,false,59)

func _mirror(h,r,p:Vector2,c:Color):
	var b:=Rect2(p,Vector2(412,494))
	_box(h,b,c.darkened(.26))
	var d:=p+Vector2(206,228)
	for j in range(12,0,-1):
		h.draw_circle(d,j*14.,Color(c,.021),true,-1,true)
	for size in [128,142,166]:
		h.draw_arc(d,size,0,TAU,90,Color(c,.22),1.2,true)
	for i in 24:
		var v:=Vector2.UP.rotated(TAU*i/24.)
		h.draw_line(d+v*139,d+v*(154 if i%3 else 166),Color(c,.43),1.3,true)
		if i%3==0:h.gem(d+v*166,4,c)
	if r.mirror.texture():h.draw_texture_rect(r.mirror.texture(),Rect2(p+Vector2(69,44),Vector2(274,350)),false)
	var rank:int=4 if r.preview else r.rarity(0,r.g.gear.worn[0])
	var caption:String=r.name_of() if r.live() or r.preview else r.g.gear.WEAPON[r.g.build.job]
	_fit(h,caption,p.x+206,p.y+32,364,r.HUE[rank],h.TITLE,32)
	var rarity:String=r.RARITY[rank]+" оружие"
	if r.preview:rarity="Облик легенды"
	h.words(rarity,p+Vector2(206,397),19,r.HUE[rank])
	_tab(h,"rel15_left","‹",Rect2(p+Vector2(18,422),Vector2(70,55)),c,false)
	_tab(h,"rel15_view","На герое" if r.preview else "Облик легенды",Rect2(p+Vector2(98,422),Vector2(216,55)),c,r.preview)
	_tab(h,"rel15_right","›",Rect2(p+Vector2(324,422),Vector2(70,55)),c,false)

func _wake(h,r,p:Vector2):
	_box(h,Rect2(p,Vector2(784,494)),h.GOLD)
	var col:Color=r.art.FLARE[r.g.build.job]
	_fit(h,"Путь оружия" if r.preview or r.live()>0 else r.name_of(),p.x+24,p.y+40,402,h.IVORY,h.TITLE,36,0.)
	_fit(h,"По мотивам "+r.SOURCES[r.g.build.job],p.x+760,p.y+41,355,PALE,h.BODY,18,1.)
	var n:int=r.level()
	var progress:="Души   %d / 48        Печати   %d / 3"%[r.souls,r.wakes]
	h.words(progress,p+Vector2(25,93),22,col,h.BODY,0.)
	var status:String="Оружие спит" if not r.active else ("Ступень "+r.g.gear.RANKS[n])
	if n==3 and r.active:status=["Выбери клятву","Клятва · Оберег","Клятва · Отзвук"][r.named]
	_fit(h,status,p.x+757,p.y+93,332,h.GOLD,h.BODY,20,1.)
	h.draw_rect(Rect2(p+Vector2(27,119),Vector2(725,5)),BACK)
	if r.souls:h.draw_rect(Rect2(p+Vector2(27,119),Vector2(725*r.souls/48.,5)),col)
	for i in 3:
		var u:=p+Vector2(27+725*r.TOTAL[i+1]/48.,121)
		h.gem(u,8,col if n>i else h.BRASS)
	var notes:=["Каждый павший враг даёт 4 ед. здоровья и 3 ед. маны.",r.REWARDS[r.g.build.job],"Выбери клятву. Её можно сменить вне боя."]
	for i in 3:
		var y:=162+i*54
		var tone:Color=r.HUE[i+2] if n>i else DULL
		h.gem(p+Vector2(32,y),7,tone)
		if n<=i:h.gem(p+Vector2(32,y),5,INSET)
		var goal:String=["5 душ","18 душ · 1 печать","48 душ · 3 печати"][i]
		_fit(h,goal,p.x+51,p.y+y,166,tone,h.BODY,19,0.)
		var lines:=_lines(notes[i],h.BODY,524,19)
		for k in lines.size():h.words(lines[k],p+Vector2(235,y+23*k-(lines.size()-1)*11.5),19,h.IVORY,h.BODY,0.)
	for i in 2:
		var x:=p+Vector2(25+i*374,309)
		_tab(h,"rel15_oath%d"%(i+1),["Оберег","Отзвук"][i],Rect2(x,Vector2(360,53)),r.art.HALO[i+1] if n==3 else DULL,r.named==i+1 and r.active)
		var benefit:String=["Парирование · −40% к 1 удару за 5 с","Тень бьёт на 25% сильнее"][i]
		_fit(h,benefit,x.x+180,x.y+76,358,PALE,h.BODY,18)
	_fit(h,"Печати дают за главарей и победы в осадах.",p.x+27,p.y+446,415,JADE,h.BODY,18,0.)
	h.button("rel15_wake","Усыпить" if r.active else "Пробудить",p+Vector2(604,446),305,not r.active and n>0,58)

func _balance(h,r,p:Vector2):
	var job:int=r.g.build.job
	var base:float=[.46,.54,.43][job]/(r.g.build.attack_speed()*r.g.paths.swing_speed())
	for i in 3:
		var x:=p+Vector2(0,i*169)
		var b:=Rect2(x,Vector2(784,156))
		var on:bool=r.style==i
		var hue:Color=HAND[i]
		h.zones["rel15_style%d"%i]=b
		_box(h,b,hue if on else hue.darkened(.53))
		if on:h.draw_colored_polygon(h.bevel(b.grow(-6),6),Color(hue,.071))
		_fit(h,r.Motion.NAMES[i],x.x+24,x.y+32,232,hue,h.TITLE,32,0.)
		var speed:float=[.36,.53,.53][job]+r.Motion.PACE[i]
		var stats:="%.2f с    ·    урон  %d%%    ·    шаг  %d%%"%[base*r.Motion.TIME[i],roundi(100*r.Motion.POWER[i]),roundi(100.*speed)]
		_fit(h,stats.replace(".",","),x.x+756,x.y+32,500,PALE,h.BODY,21,1.)
		var lines:=_lines(BALANCE[i],h.BODY,550,20)
		for j in lines.size():h.words(lines[j],x+Vector2(25,81+j*26),20,h.IVORY,h.BODY,0.)
		_fit(h,"Выбрано" if on else "Выбрать  ›",x.x+676,x.y+96,168,hue if on else h.GOLD,h.BODY,23)

func _sets(h,r,p:Vector2):
	var e=r.g.gear
	var counts:Array=e.pairs(e.worn)
	for i in 3:
		var x:=p+Vector2(0,i*169)
		var c:Color=e._panel.LINES[i]
		_box(h,Rect2(x,Vector2(784,156)),c if counts[i]>=2 else c.darkened(.38))
		h.words(e.LINES[i]+"   ·   %d/4"%counts[i],x+Vector2(23,30),29,c,h.TITLE,0.)
		var bonus:String=["урон","защита","бег"][i]
		if i==2:bonus+="  ·  лодка +10/20%"
		_fit(h,"2 / 4 вещи   ·   +2 / 4%   "+bonus,x.x+758,x.y+30,509,PALE,h.BODY,19,1.)
		for j in 4:
			var w:=x+Vector2(39+j*49,89)
			var tier:int=e.made[e.design(j,i)]
			var equipped:bool=e.worn[j]>0 and e.line(e.worn[j])==i
			if equipped:tier=e.rank_of(e.worn[j])
			var tint:Color=r.HUE[tier] if tier else DULL.darkened(.45)
			e._panel._symbol(h,w,j,tint,.86,r.g.build.job)
			h.gem(w+Vector2.DOWN*32,6,c if equipped else h.BRASS)
			if not equipped:h.gem(w+Vector2.DOWN*32,4,INSET)
		var txt:String="4 вещи · "+r.GIFTS[i]
		var rows:=_lines(txt,h.BODY,343,18)
		for j in rows.size():h.words(rows[j],x+Vector2(232,94+22*j-11*(rows.size()-1)),18,c if counts[i]==4 else h.IVORY,h.BODY,0.)
		h.button("rel15_set%d"%i,"Надеть",x+Vector2(679,94),157,false,56)
