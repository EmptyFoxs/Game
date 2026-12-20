extends RefCounted

# A character remembers both allocations. Only the selected branch is active.
const MAP=preload("res://drumir.png")
enum { BASTION, BREAKER, STORM, SHADE, BLOOD, DEMOLITION }
const NAMES=["Бастион","Крушитель","Грозовед","Теневик","Алый клинок","Подрывник"]
const ICON=[1,0,6,3,7,8]
const TINT=[Color("90dfec"),Color("ffb278"),Color("deb3ff"),Color("8febdf"),Color("ff9787"),Color("ffbd69")]
const BONUS=[
	["Парирование оглушает на 0,7 с в радиусе","2,8 м. Главари невосприимчивы."],
	["Третий удар меча отбрасывает обычных","врагов и оглушает на 0,8 с."],
	["Заряд посоха наносит 30% урона","врагам в 1,85 м от цели."],
	["Снаряды Тени при попадании","возвращают тебе 5 маны."],
	["Удар клинком вернёт 4 ед. здоровья,","если у врага осталось меньше половины."],
	["Каждое попадание клинком","сокращает откат пороха на 0,4 с."]
]
# Labels name the effect of one rank. The rank gems show how many are active.
const SKILLS=[
	[["Латы","−4% входящего урона"],["Отпор","+12 к урону контрудара"],["Второе дыхание","+4 здоровья при парировании"]],
	[["Рассечение","+12% урона третьего удара"],["Гроза великанов","+6% урона мечом по главарям"],["Темп","+4% к скорости ударов"]],
	[["Раскат","+0,35 м к радиусу разряда"],["Гром","+10% урона соседним целям"],["Источник","+1 маны в секунду"]],
	[["Зеркало","+18% урона снарядов Тени"],["Призыв","−0,2 с к откату Тени за попадание"],["Полночь","+2 маны за попадание Тени"]],
	[["Добивание","+10% урона по целям ниже 50% сил"],["Жажда","+2 к лечению клинком"],["Натиск","+4% к скорости ударов"]],
	[["Фитиль","Ещё −0,1 с к откату за удар"],["Селитра","+10% урона порохом"],["Контузия","+0,2 с оглушения от взрыва"]]
]
var g
var selected:=-1
var points:=[[0,0,0],[0,0,0]]

func fresh():
	selected=-1
	points=[[0,0,0],[0,0,0]]

func read_save(cfg:ConfigFile):
	fresh()
	if not cfg.has_section("talents") or int(cfg.get_value("talents","job",-1))!=g.build.job:return
	var choice:=int(cfg.get_value("talents","branch",-1))
	if choice==0 or choice==1:selected=choice
	for branch in 2:
		var rest:=budget()
		for i in 3:
			var rank:=clampi(int(cfg.get_value("talents","p%d%d"%[branch,i],0)),0,mini(3,rest))
			points[branch][i]=rank
			rest-=rank

func write(cfg:ConfigFile):
	cfg.set_value("talents","branch",selected)
	cfg.set_value("talents","job",g.build.job)
	for branch in 2:
		for i in 3:cfg.set_value("talents","p%d%d"%[branch,i],points[branch][i])

func active()->int:
	return -1 if selected<0 else g.build.job*2+selected

func title()->String:
	return NAMES[active()] if selected>=0 else "Без специализации"

func budget()->int:
	return clampi(g.town.level()-1,0,9)

func available()->int:
	if selected==-1:return budget()
	var v:Array=points[selected]
	return maxi(0,budget()-v[0]-v[1]-v[2])

func rank(i:int)->int:
	return points[selected][i] if selected!=-1 else 0

func command(cmd:String)->bool:
	if not cmd.begins_with("talent_") or cmd=="talent_back":return false
	if g.page!="talents":return true
	if cmd=="talent_path0" or cmd=="talent_path1":
		selected=int(cmd.right(1))
	elif selected<0:return true
	elif cmd=="talent_none":selected=-1
	elif cmd=="talent_reset":points[selected]=[0,0,0]
	elif cmd in ["talent_add0","talent_add1","talent_add2","talent_sub0","talent_sub1","talent_sub2"]:
		var i:=int(cmd.right(1))
		if cmd.begins_with("talent_add"):
			if available()==0 or rank(i)==3:return true
			points[selected][i]+=1
		else:
			if rank(i)==0:return true
			points[selected][i]-=1
	else:return false
	g.save_game()
	g.hud.queue_redraw()
	return true

func swing_speed()->float:
	if active() in [BREAKER,BLOOD]:return 1.+.04*rank(2)
	return 1.

func on_parry():
	if active()!=BASTION:return
	g.hp=minf(g.max_hp,g.hp+4*rank(2))
	var origin:Vector2=g.xz(g.hero.position)
	g.ring(origin,2.8,TINT[BASTION],.36)
	for f in g.foes:
		if f.dead or f.kind=="boss":continue
		var p:Vector2=g.xz(f.node.position)
		if origin.distance_to(p)<=2.8 and g.clear_path(origin,p):
			f.wind=0.
			f.stun=maxf(f.stun,.7)

func blade_damage(f,chain:int,echo:bool,damage:float)->float:
	if echo:return damage
	match active():
		BREAKER:
			if f.kind=="boss":damage*=1.+.06*rank(1)
			if chain==2:damage*=1.+.12*rank(0)
		BLOOD:
			if f.hp<f.maximum*.5:
				damage*=1.+.1*rank(0)
				if g.hp>0:g.hp=minf(g.max_hp,g.hp+4+rank(1)*2)
		DEMOLITION:
			g.powder_cd=maxf(0.,g.powder_cd-.4-.1*rank(0))
	return damage

func stagger(f,chain:int,echo:bool):
	if echo or f.dead or f.kind=="boss" or active()!=BREAKER or chain!=2:return
	f.wind=0.
	f.stun=maxf(f.stun,.8)
	f.shove*=1.65
	g.ring(g.xz(f.node.position),1.,TINT[BREAKER],.27)

func bolt_damage(damage:float,echo:bool)->float:
	return damage*(1.+.18*rank(0)) if echo and active()==SHADE else damage

func on_bolt(f,amount:float,echo:bool,weak:bool):
	if active()==SHADE:
		if echo:g.mana=minf(g.max_mana,g.mana+5+rank(2)*2)
		else:g.cooldown[3]=maxf(0.,g.cooldown[3]-.2*rank(1))
	if active()!=STORM or weak or echo:return
	var origin:Vector2=g.xz(f.node.position)
	var radius:=1.85+.35*rank(0)
	g.ring(origin,radius,TINT[STORM],.32)
	for other in g.foes:
		if other.dead or other.node==f.node:continue
		var p:Vector2=g.xz(other.node.position)
		if origin.distance_to(p)<=radius and g.clear_path(origin,p):
			g.damage_foe(other,amount*(.3+.1*rank(1)),origin.direction_to(p))

func powder_damage(amount:float)->float:
	return amount*(1.+.1*rank(1)) if active()==DEMOLITION else amount

func _text(h,s:String,pos:Vector2,size:int,color:Color,font,width:float,align:=.5):
	while size>15 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width:size-=1
	h.words(s,pos,size,color,font,align)

func _key(h,pos:Vector2,label:String,action:String,enabled:bool,tint:Color):
	var rect:=Rect2(pos-Vector2(29,29),Vector2(58,58))
	var edge:Color=tint if enabled else Color("626567")
	h.draw_colored_polygon(h.bevel(rect,9),Color(edge,.15 if enabled else .06))
	h.rim(rect,9,edge,Color(edge,.62))
	h.draw_line(pos-Vector2(10,0),pos+Vector2(10,0),edge,2.8,true)
	if label=="+":h.draw_line(pos-Vector2(0,10),pos+Vector2(0,10),edge,2.8,true)
	if enabled:h.zones[action]=rect.grow(3)

func _column(h,c:Vector2,w:float,branch:int):
	var id:int=2*g.build.job+branch
	var current:=branch==selected
	var tint:Color=TINT[id]
	var panel:=Rect2(c-Vector2(w*.5,234),Vector2(w,468))
	var left:=panel.position.x
	var right:=panel.end.x
	var edge:Color=tint if current else h.BRASS
	h.draw_colored_polygon(h.bevel(panel.grow(5),19),Color("040608c9"))
	h.draw_colored_polygon(h.bevel(panel,16),Color("0a141cf5"))
	h.draw_texture_rect(h.leather,panel.grow(-6),true,Color(1.,.8,.56,.05))
	h.grad(Rect2(panel.position+Vector2(9,8),Vector2(w-18,154)),Color(tint,.16 if current else .06),Color(tint,0),true)
	h.rim(panel,16,edge,Color(edge,.7))
	h.rim(panel.grow(-6),12,Color(edge,.5),Color(edge,.24))
	h.medallion(Vector2(left+66,c.y-165),39,ICON[id],tint)
	_text(h,NAMES[id],Vector2(left+125,c.y-192),38,tint,h.TITLE,w-320,0.)
	var button:=Vector2(right-101,c.y-186)
	if current:
		h.gem(button-Vector2(55,0),7,tint)
		h.words("Выбрано",button+Vector2(12,0),18,tint)
	else:
		h.button("talent_path"+str(branch),"Выбрать",button,153,false,56)
		h.zones["talent_path"+str(branch)]=Rect2(left+8,c.y-226,w-16,130)
	for i in 2:
		_text(h,BONUS[id][i],Vector2(left+125,c.y-146+25*i),20,h.IVORY,h.BODY,w-155,0.)
	h.draw_line(Vector2(left+28,c.y-88),Vector2(right-28,c.y-88),Color(edge,.55),1.5)
	var path_x:=left+37
	h.draw_line(Vector2(path_x,c.y-36),Vector2(path_x,c.y+164),Color(edge,.55),1.5)
	for i in 3:
		var y:=c.y-39+i*101
		var n:int=points[branch][i]
		var point:=Vector2(path_x,y)
		h.gem(point,11,edge)
		h.gem(point,8,h.INK)
		h.gem(point,5,tint if n>0 else h.BRASS)
		var data:Array=SKILLS[id][i]
		var x:=left+64
		_text(h,data[0],Vector2(x,y-15),26,h.IVORY,h.TITLE,w-355,0.)
		_text(h,data[1],Vector2(x,y+15),17,Color("d4d7d1"),h.BODY,w-241,0.)
		for j in 3:
			var spot:=Vector2(right-223+j*23,y-15)
			h.gem(spot,8,tint if j<n else Color("76674f"))
			if j>=n:h.gem(spot,6,h.INK)
		_key(h,Vector2(right-126,y),"−","talent_sub"+str(i),current and n>0,tint)
		_key(h,Vector2(right-54,y),"+","talent_add"+str(i),current and n<3 and available()>0,tint)
		if i<2:h.draw_line(Vector2(x,y+51),Vector2(right-32,y+51),Color(edge,.24))

func draw(h):
	var size:Vector2=h.size
	var c:Vector2=(size*.5).round()
	var tex:=MAP.get_size()
	var crop:=size/maxf(size.x/tex.x,size.y/tex.y)
	var screen:=Rect2(Vector2.ZERO,size)
	h.draw_texture_rect_region(MAP,screen,Rect2((tex-crop)*.5,crop))
	h.draw_rect(screen,Color("070f18cd"))
	h.draw_texture_rect(h.vignette,screen,false)
	var w:=minf(660.,(size.x-112.)*.5)
	var x:=c.x-w-13.
	h.words("Путь героя",Vector2(x,c.y-304),44,h.IVORY,h.TITLE,0)
	h.words("%s   ·   Ур. %d"%[g.build.JOBS[g.build.job],g.town.level()],Vector2(x+250,c.y-301),21,h.GOLD,h.BODY,0)
	var x_end:=c.x+w+13.
	h.words("Свободно очков   %d / %d"%[available(),budget()],Vector2(x_end,c.y-301),21,h.BLUE,h.BODY,1)
	_column(h,c+Vector2(-w*.5-13.,-24),w,0)
	_column(h,c+Vector2(w*.5+13.,-24),w,1)
	var tip:="Смена пути бесплатна. Бонусы указаны за один ранг."
	if budget()==0:tip="Первое очко развития даётся на втором уровне."
	elif selected==-1:tip="Выбери путь. Менять его можно бесплатно."
	_text(h,tip,Vector2(x,c.y+277),19,h.IVORY,h.BODY,w-49,0.)
	if selected>=0:
		h.button("talent_none","Без пути",Vector2(x_end-550,c.y+277),164,false,62)
		h.button("talent_reset","Вернуть очки",Vector2(x_end-345,c.y+277),212,false,62)
	h.button("talent_back","Назад",Vector2(x_end-110,c.y+277),208,true,62)
