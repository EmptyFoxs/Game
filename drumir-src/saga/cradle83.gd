extends RefCounted

const ID:=83
const CORE:=166
const FORGE:=333
const TITLE:="Люлька Дурина"
const AFTER:=["Глухой кожух","Подъёмное смотровое окно"]
const REPORT:=[
	"Дурин укрыл яйцо войлоком. Глухой кожух задерживает удары и холод, но осмотр возможен только на остановке.",
	"Дурин оставил сменную планку над окном. На стоянке её можно приподнять и проверить скорлупу, не вынимая яйцо."
]

static func support_type(s)->int:
	return s.witness.history.get(s.witness.Clutch78.KEY,[13,"dungeon",0])[2]

static func support(s)->String:
	return "Снизу войлок, уложенный Лаитом у кладки." if support_type(s)==0 else "Снизу деревянная рама караула. Войлок нужен между рамой и скорлупой."

static func finish_fit(f,s,a:Array,command:String):
	if command=="pad":
		a[1]|=1
		f.notice="Войлок под скорлупой. Осталось закрепить основание."
	elif command in ["felt","frame"] and a[1]&1:
		a[1]=1|((int(command=="frame")+1)<<1)
		f.notice="Ложе держится." if int(command=="frame")==support_type(s) else "Ложе качнулось. Проверь, на чём гномы вынесли кладку."
	elif command=="lift" and a[1]==(1|((support_type(s)+1)<<1)):
		f.finish(s,s.g.locals,a)
		return
	else:
		f.notice="Сначала подложи войлок и закрепи подходящее основание."
	f.work[CORE]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func diagram(f,h,s,p:Vector2,a:Array):
	var m:=p+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Яйцо Короля",m.x,m.y+40,588,h.GOLD,h.TITLE,32)
	r._paragraph(h,"Подложи мягкий слой и проверь ремни на том основании, на котором гномы вынесли кладку.",p+Vector2(44,77),570,96)
	r._paragraph(h,support(s),p+Vector2(44,176),570,69)
	f.btn(h,m,0,3,"pad","Подложить войлок")
	f.btn(h,m,1,3,"felt","Стянуть ложе")
	f.btn(h,m,2,3,"frame","Закрепить раму")
	f.btn(h,m,0,1,"lift","Поднять яйцо",358)
	r._fit(h,f.notice,m.x,m.y+425,587,h.GOLD,h.BODY,20)

static func rivet(w,s,cmd:String):
	var state:int=w.progress.get(FORGE,0)&7
	w.notice=""
	if cmd=="hinge":
		state|=1
	elif cmd in ["shield","window"] and state&1:
		state=3|(int(cmd=="window")<<2)
	elif cmd=="rivet" and state&2:
		w.Night.close(w,s,int(bool(state&4)))
		return
	else:
		w.notice="Откинь петлю. Тогда лист сядет на край люльки."
	w.progress[FORGE]=state
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var r=s.reader
	var state:int=w.progress.get(FORGE,0)&7
	r._fit(h,TITLE,m.x,m.y+42,590,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Дурин оставил два свинцовых листа. Сплошной защищает от холода. Решётчатый можно открыть и осмотреть скорлупу.",p+Vector2(44,78),570,98)
	r._fit(h,["Петля закрыта","Петля открыта","","Сплошной лист на петле","","","","Окно на петле"][state],m.x,m.y+196,582,h.IVORY,h.BODY,24)
	w.button(h,m,"hinge","Откинуть петлю",-151,260,263,bool(state&1))
	w.button(h,m,"rivet","Заклепать",151,260,263,bool(state&2))
	w.button(h,m,"shield","Глухой лист",-151,349,263,state==3)
	w.button(h,m,"window","Смотровое окно",151,349,263,state==7)
	r._fit(h,w.notice,m.x,m.y+426,586,h.GOLD,h.BODY,19)

class Art extends "res://craft24/geometry.gd":
	func build(forge:bool,variant:int,state:int)->Mesh:
		rng.seed=833
		var y:=.94 if forge else .34
		for x:float in [-.68,.68]:
			for z:float in [-.35,.35]:box(x,y*.5,z,.128,y,.104,BEAM,WOOD)
		for z:float in [-.35,.35]:box(0,y,z,1.48,.121,.11,OAK,WOOD)
		stone(Vector3(0,y+.083,0),Vector3(.60,.116,.39),Color("6e6d55") if variant!=1 else Color("736552"),CLOTH,12,.024)
		for x:float in [-.5,.5]:rod(Vector3(x,y+.037,-.36),Vector3(x,y+.037,.36),.041,BRASS,METAL,10)
		if not forge:
			stone(Vector3(0,y+.295,.005),Vector3(.29,.347,.281),Color("cebe94"),STONE,14,.029)
			for i in 3:
				rod(Vector3(-.074+i*.074,y+.53,.192),Vector3(-.072+i*.076,y+.586+.027*(i%2),.16),.012,Color("b28d50"),STONE,7)
		if forge and variant!=1:
			ashlar(Vector3(0,y+.207,.016),Vector3(.456,.12,.31),.074,Color("78838a"),METAL)
		if variant==1 or (not forge and state>=0):
			for x:float in [-.33,.33]:rod(Vector3(x,y+.061,-.35),Vector3(x,y+.42,-.33),.035,BRONZE,METAL,8)
			for z:float in [-.34,.34]:box(0,y+.436,z,.84,.069,.081,IRON,METAL)
		if forge and variant==1:flag(.41,y+.62,.01,.29,.38,Color("678989"))
		return finish()
