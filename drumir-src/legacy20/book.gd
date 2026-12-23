extends "res://legacy20/echo.gd"

const ART=preload("res://legacy20/stories.webp")
const UI=preload("res://wild/tales/panel.gd")
const PAGES=["bonds20","classes20","shadow20","arms20"]
const NAMES20=["Спутники","Скрытые классы","Тень","Оружие легенд"]
const LEADS=["У костра","По следам подвигов","Память ударов","В кузнице"]
const PALETTE=[Color("ffd398"),Color("ffb28e"),Color("92e0f6"),Color("e5c4ff")]
var ui=UI.new()

func handles(key:String)->bool:return key=="legacy20" or key in PAGES

func back():
	g.panel(previous if g.page=="legacy20" else "legacy20")

func command(cmd:String)->bool:
	if not (handles(cmd) or cmd.begins_with("legacy20:") or cmd.begins_with("arms20:") or cmd.begins_with("bonds20:")):return false
	if not enabled():return true
	if cmd=="legacy20":
		if not handles(g.page):previous=g.page
		msg=""
		g.panel("legacy20")
	elif cmd in PAGES:
		if not handles(g.page):previous=g.page
		msg=""
		if cmd=="bonds20":
			if g.hunts14.active:msg="Заверши охоту, чтобы позвать спутника."
			else:g.bonds20.open()
		else:
			pick=style if cmd=="shadow20" else maxi(0,role)
			g.panel(cmd)
	elif cmd=="legacy20:back" and handles(g.page):back()
	elif cmd.begins_with("arms20:") and g.page=="arms20":g.arms20.act(cmd)
	elif cmd.begins_with("bonds20:") and g.page=="bonds20":g.bonds20.act(cmd)
	elif g.page in ["classes20","shadow20"]:
		var shade:bool=g.page=="shadow20"
		var n:=4 if shade else 3
		msg=""
		if cmd in ["legacy20:0","legacy20:1","legacy20:2","legacy20:3"] and cmd.right(1).to_int()<n:
			pick=cmd.right(1).to_int()
		elif cmd=="legacy20:wear" and pick in range(n):
			if not g.folio.allowed() or g.siege.active or g.paths.swap_lock>0.:
				msg="Вернись в мирный город и выйди из боя."
			elif shade and counts[2]>=NEED[pick]:
				style=pick
				g.save_game()
				g.sound.play("rune")
			elif not shade and known(pick):
				role=-1 if role==pick else pick
				g.save_game()
				g.sound.play("rune")
	g.hud.zones.clear()
	g.hud.queue_redraw()
	return true

func draw(h):
	match g.page:
		"arms20":g.arms20.draw(h)
		"bonds20":g.bonds20.draw(h)
		"legacy20":home(h)
		"shadow20","classes20":detail(h,g.page=="shadow20")

func background(h,title_text:String,tag:String)->Vector2:
	var o:Vector2=((h.size-Vector2(1176,650))*.5).round()
	h.grad(Rect2(Vector2.ZERO,h.size),Color("192a30"),Color("0c0f17"),true)
	h.draw_texture_rect(h.leather,Rect2(Vector2.ZERO,h.size),true,Color(.74,.67,.53,.105))
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	h.words(title_text,o+Vector2(5,33),49,h.IVORY,h.TITLE,0.)
	ui._fit(h,tag,o.x+1170,o.y+36,570,h.GOLD,h.BODY,22,1.)
	ui._bar(h,o+Vector2(8,78),1160)
	return o

func picture(h,i:int,b:Rect2):
	var cell:Vector2=ART.get_size()*.5
	var cut:=Rect2(Vector2(i%2,i>>1)*cell,cell).grow(-2.)
	var extent:=b.size*minf(cut.size.x/b.size.x,cut.size.y/b.size.y)
	cut.position+=(cut.size-extent)*Vector2(.64,.27)
	cut.size=extent
	h.draw_texture_rect_region(ART,b,cut)
	h.draw_rect(b,Color(h.BRASS,.78),false,1.3,true)

func home(h):
	var o:=background(h,"Наследие героя",g.build.hero_name+"   ·   "+(title() if role>=0 else g.build.JOBS[g.build.job]))
	var unlocked:=0
	for k in 3:unlocked+=int(known(k))
	var summary:=[g.bonds20.summary(),CLASS[role] if role>=0 else "Открыто   %d из 3"%unlocked,"Ранг %d   ·   %s"%[rank(),NAMES[style]],g.arms20.brief()]
	for i in 4:
		var p:=o+Vector2(i%2*596,99+(i>>1)*237)
		var b:=Rect2(p,Vector2(580,221))
		var tint:Color=PALETTE[i]
		var hot:bool=not h.touch and b.has_point(h.hover)
		h.zones[PAGES[i]]=b
		picture(h,i,b)
		h.grad(b,Color("060d15fa"),Color("070e1300"))
		h.grad(b,Color("04060800"),Color("07090bbb"),true)
		h.rim(b.grow(2.),7,tint if hot else h.BRASS,Color(tint,.56 if hot else .26))
		h.gem(p+Vector2(34,40),6,tint)
		h.words(LEADS[i],p+Vector2(51,40),19,tint,h.BODY,0.)
		h.words(NAMES20[i],p+Vector2(27,102),40,h.IVORY,h.TITLE,0.)
		ui._fit(h,summary[i],p.x+28,p.y+182,488,tint,h.BODY,22,0.)
		h.words("›",p+Vector2(546,177),44,h.IVORY)
	h.button("legacy20:back","Назад",o+Vector2(119,619),236,false,61)
	ui._fit(h,msg if msg!="" else "Подвиги засчитываются в пути. Выбрать класс и тактику Тени можно в городе.",o.x+1172,o.y+620,888,h.IVORY,h.BODY,20,1.)

func detail(h,shade:bool):
	var i:=pick
	var tag:String="Ранг %d   ·   Попаданий  %d"%[rank(),counts[2]] if shade else ("Титул   ·   "+title() if role>=0 else "Выбери один из трёх путей")
	var o:=background(h,"Память Тени" if shade else "Скрытые классы",tag)
	var tint:Color=HUE[i] if shade else TINT[i]
	var equipped:bool=i==(style if shade else role)
	var ready:bool=counts[2]>=NEED[i] if shade else known(i)
	var n:=4 if shade else 3
	var width:=1192./n
	for k in n:
		var p:=o+Vector2(width*k,99)
		var b:=Rect2(p,Vector2(width-16.,72))
		var col:Color=HUE[k] if shade else TINT[k]
		h.zones["legacy20:"+str(k)]=b
		h.draw_colored_polygon(h.bevel(b,8),Color(col,.16 if i==k else .035))
		h.rim(b,8,col if i==k else h.BRASS,Color(col,.51 if i==k else .19))
		h.gem(p+Vector2(27,36),9,col)
		if k!=(style if shade else role):h.gem(p+Vector2(27,36),6,Color("101921"))
		ui._fit(h,NAMES[k] if shade else CLASS[k],b.get_center().x+10,p.y+36,b.size.x-56,col if i==k else h.IVORY,h.TITLE,30)
	var portrait:=Rect2(o+Vector2(0,198),Vector2(430,312))
	picture(h,2 if shade else 1,portrait)
	h.grad(portrait,Color("0a141c00"),Color("040810bb"),true)
	h.words(NAMES[i] if shade else TITLE[i],o+Vector2(23,471),34,tint,h.TITLE,0.)
	var a:=o+Vector2(467,216)
	h.words(("Приём   ·   "+NAMES[i]) if shade else SKILL[i],a,36,tint,h.TITLE,0.)
	ui._paragraph(h,DESC[i] if shade else ABILITY[i],a+Vector2(0,39),698,128)
	ui._bar(h,a+Vector2(4,178),699)
	if shade:
		var help:String="Атакуй и вызови Тень в течение %d с. Одно попадание за каждый повторённый удар. Промахи и тренировки на арене не считаются."%int(memory())
		ui._paragraph(h,help,a+Vector2(0,199),700,99)
		var goal:int=NEED[i] if not ready else 24
		var text:="До открытия приёма" if not ready else ("Память на 4 секунды" if counts[2]<24 else "Память развита до предела")
		h.words(text,o+Vector2(4,546),21,tint,h.BODY,0.)
		h.draw_rect(Rect2(o+Vector2(343,542),Vector2(615,9)),Color("344352"))
		h.draw_rect(Rect2(o+Vector2(343,542),Vector2(615*minf(1.,float(counts[2])/goal),9)),tint)
		h.words("%d / %d"%[mini(counts[2],goal),goal],o+Vector2(1170,546),22,h.IVORY,h.BODY,1.)
	else:
		for k in 2:
			var done:bool=(counts[i]>=REQUIRED[i]) if k==0 else (trio if i==2 else finish)
			var p:=a+Vector2(9,213+49*k)
			h.gem(p,8,tint if done else h.BRASS)
			if not done:h.gem(p,5,h.INK)
			ui._fit(h,DEED[i] if k==0 else EXTRA[i],p.x+21,p.y,536,h.IVORY,h.BODY,22,0.)
			h.words(("Готово" if done else "В пути") if k else "%d / %d"%[mini(counts[i],REQUIRED[i]),REQUIRED[i]],o+Vector2(1168,213+49*k+216),21,tint,h.BODY,1.)
		ui._fit(h,STORY[i],o.x+588,o.y+546,1176,tint,h.BODY,20)
	h.button("legacy20","Назад",o+Vector2(119,619),236,false,61)
	var hint:=msg
	if hint=="":hint="Выбрано" if equipped else ("Можно выбрать в городе" if ready else "Сначала выполни условия")
	ui._fit(h,hint,o.x+558,o.y+619,584,h.IVORY,h.BODY,20)
	if ready and not (shade and equipped):
		h.button("legacy20:wear","Снять титул" if equipped else ("Выбрать приём" if shade else "Принять титул"),o+Vector2(1021,619),309,true,62)
