extends RefCounted

const ID:=150
const KEY:=600
const REGION:=20
const SITES:=["chrono150_runner","chrono150_dial","chrono150_record"]
const TITLES:=["Вчерашний гонец","Часы обратного хода","Летопись разведчиков"]
const AFTER:=[
	"Гонец свернул с обледенелой лестницы. На перилах осталась его красная лента. Разведчики увидели её и вернулись живыми.",
	"На полях летописи теперь стоят обе даты. Из пропущенного дня вернулись имена трёх разведчиков. Стража ждёт их у выхода."
]
const HINT:=[
	"В первом зале сними оттиск у гонца и совмести стрелки часов. Начни с любой стороны.",
	"Печать гонца у тебя. Поверни часы в зале назад до совпадения двух стрелок.",
	"Вчера и сегодня совпали. Найди гонца у ледяной лестницы и попроси у него письмо.",
	"Предупреди гонца у лестницы или сравни дату письма с летописью у тайника."
]
static func live(s)->bool:
	return s.active and s.current()==ID and not s.tracing and not s.oath and not s.scout and not s.receipt

static func in_room(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==REGION and l.level==0 and not l.vault and not l.annex

static func stage(s)->int:
	return int(s.witness.progress.get(KEY,0))&3

static func delay(s)->int:
	return int(s.witness.progress.get(KEY,0))>>2

static func order(s)->int:
	return s.witness.history.get(596,[33,"city",0])[2]

static func lag(s)->int:
	# A broken seal exposes a second half of the arc. Hot wax reveals one extra hour.
	return 1+2*order(s)+int(s.witness.history.get(597)==[33,"dungeon",1])

static func here(s)->bool:
	if not live(s) or s.ready() or stage(s)&2:return false
	var l=s.g.locals
	return in_room(l) and l.sites.has(SITES[1]) and l.near(SITES[1])

static func route(l)->String:
	if not in_room(l) or not l.sites.has_all(SITES):return ""
	var s=l.g.saga
	if not live(s) or s.ready():return ""
	return SITES[[order(s),1,0,order(s)*2][stage(s)]]

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"dungeon",-1])[2]
	if side<0 and (not live(s) or s.ready()):
		for k in SITES:
			if l.sites.has(k):
				l.sites[k].node.free()
				l.sites.erase(k)
		return
	var n:=stage(s) if side<0 else 3
	var turns:=delay(s) if side<0 else lag(s)
	var stamp:=n+4*turns+64*(side+1)
	var points:Array[Vector2]=[]
	if l.sites.has_all(SITES):
		if l.sites[SITES[0]].state==stamp:return
		for k in SITES:points.append(l.sites[k].pos)
	else:
		points=s.witness.Lock148.around(l,[l.data.start,l.sites.chest.pos,l.sites.secret.pos])
	if points.size()!=3:return
	for i in 3:
		var k:String=SITES[i]
		var model:MeshInstance3D
		if l.sites.has(k):model=l.sites[k].node
		else:
			model=MeshInstance3D.new()
			model.name=k
			model.material_override=l.hollows._material
			model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			model.position=Vector3(points[i].x,0.,points[i].y)
			l.root.add_child(model)
		model.mesh=Art.new().build(i,n,turns,side)
		var title:String=TITLES[i]
		if side==0 and i==0:title="Красная лента"
		if side==1 and i==2:title="Имена разведчиков"
		if side<0 and n==3 and i!=1:title="Предупредить гонца" if i==0 else "Сравнить даты"
		l.sites[k]={"key":k,"node":model,"pos":points[i],"title":title,"state":stamp,"side":side}

static func remember(l,bits:int,turns:int):
	var s=l.g.saga
	s.witness.progress[KEY]=bits|(turns<<2)
	install(l)
	l.g.note(HINT[bits],6.)
	l.g.trail.speech.say(l.g.trail,HINT[bits],"Хронос")
	l.g.save_game()

static func use(l,key:String):
	if not in_room(l) or key not in SITES or not l.near(key):return
	var s=l.g.saga
	if s.witness.history.has(KEY):
		l.g.note(AFTER[s.witness.history[KEY][2]],6.)
		return
	if not live(s) or s.ready():return
	var i:=SITES.find(key)
	var n:=stage(s)
	if i==0 and not n&1:
		remember(l,n|1,delay(s))
	elif i==1 and not n&2:
		s.witness.notice=""
		s.open()
	elif n==3 and i in [0,2]:
		var side:=int(i==2)
		s.witness.history[KEY]=[REGION,"dungeon",side]
		s.witness.progress.erase(KEY)
		s.signal_event("dungeon",REGION,"0")
		install(l)
		l.g.trail.speech.say(l.g.trail,AFTER[side],"Хронос")
		l.g.save_game()
		if s.ready():s.open()
	else:l.g.note(HINT[n],6.)

static func act(w,s,cmd:String):
	if not here(s):return
	var d:=delay(s)
	if cmd=="stop150":
		if d==lag(s):
			w.notice=""
			s.g.panel(s.return_page)
			remember(s.g.locals,stage(s)|2,d)
			return
		w.notice="Время расходится. Поверни золотую стрелку к синей."
	elif cmd in ["back150","ahead150"]:
		d=posmod(d+(1 if cmd=="back150" else -1),12)
		w.progress[KEY]=stage(s)|(d<<2)
		w.notice=""
		install(s.g.locals)
		s.g.save_game()
	else:return
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var c:=m+Vector2(0,197)
	var r=s.reader
	var d:=delay(s)
	var hour:=lag(s)
	r._fit(h,"Две полуночи",m.x,m.y+32,568,h.GOLD,h.TITLE,31)
	r._fit(h,"Верни часы ко времени, когда гонец написал письмо.",m.x,m.y+66,580,h.IVORY,h.BODY,20)
	h.draw_circle(c,108.,Color("15202b"))
	h.draw_arc(c,108.,0.,TAU,64,Color("bd914f"),4.)
	for j in 12:
		var u:=Vector2.UP.rotated(TAU*j/12.)
		h.draw_line(c+u*98.,c+u*(85. if j%3==0 else 92.),h.IVORY,3.)
		if j%3==0:r._fit(h,str(12 if j==0 else j),c.x+u.x*72.,c.y+u.y*72.+6,38,h.IVORY,h.BODY,18)
	var ice:=Vector2.UP.rotated(-TAU*hour/12.)
	var hand:=Vector2.UP.rotated(-TAU*d/12.)
	h.draw_line(c,c+ice*91.,Color("7bcff4"),12.)
	h.draw_line(c-hand*18.,c+hand*83.,h.GOLD,5.)
	h.draw_circle(c,10.,h.GOLD)
	w.button(h,m,"back150","На час назад",-142,348,267)
	w.button(h,m,"ahead150","На час вперёд",142,348,267)
	w.button(h,m,"stop150","Остановить время",0,425,358,d==hour)
	var msg:="Письмо · %02d:00     Часы · %02d:00"%[24-hour,(24-d)%24]
	r._fit(h,w.notice if w.notice!="" else msg,m.x,m.y+481,590,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	const ICE:=Color("76bfd6")
	const BLUE:=Color("324672")
	func build(i:int,n:int,d:int,side:int)->Mesh:
		rng.seed=1500+i
		match i:
			0:
				for j in 3:
					ashlar(Vector3(0.,.046+.081*j,.3-.3*j),Vector3(.55,.055,.16),.031,ICE if j==1 else STONE_GREY,STONE)
				for x:float in S:
					rod(Vector3(x*.49,.13,0),Vector3(x*.49,.81,0),.04,IRON,METAL,6)
					jewel(x*.49,.85,0,.073,BRASS)
				if side==0:
					stem([Vector3(.49,.78,0),Vector3(.36,.69,.05),Vector3(.46,.34,.14)],[.065,.057,.041],ROSE,CLOTH,6)
				else:
					for x:float in S:
						rod(Vector3(.135*x,.17,.02),Vector3(.109*x,.82,0),.086,BEAM,WOOD,7)
						rod(Vector3(.238*x,1.24,0),Vector3(.136*x,.99,.21),.081,BLUE,CLOTH,7)
					stem([U*.55,U*.95,U*1.25,U*1.35],[.33,.193,.279,.121],BLUE,CLOTH,12)
					band(0,0,.94,.21,.083,BRONZE,METAL,10)
					stone(U*1.48,Vector3(.192,.225,.197),BLUE,CLOTH,10)
					stone(Vector3(0,1.466,.114),Vector3(.124,.158,.087),SOOT,CLOTH,9)
					band(0,0,1.287,.234,.094,ROSE,CLOTH,10)
					if not n&1:
						box(0,1.025,.252,.287,.176,.033,IVORY,CLOTH)
						jewel(0,1.01,.281,.046,ROSE)
			1:
				band(0,0,.02,.52,.19,STONE_GREY,STONE,12)
				band(0,0,.18,.177,.64,BRONZE,METAL,9)
				var old:=start(U*.867)
				frame=frame.rotated_local(X,.627)
				band(0,0,-.11,.56,.1,BRASS,METAL,24)
				band(0,0,-.01,.502,.042,BLUE,TILE,24)
				for j in 12:
					var t:=polar(0,.052,0,.444,j*TAU/12.)
					rod(t*.88,t,.022,IVORY,METAL,5)
				rod(U*.08,polar(0,.08,0,.413,PI*1.5-d*TAU/12.),.033,BRASS,METAL,6)
				jewel(0,.087,0,.081,ICE if n&2 else ROSE)
				frame=old
			2:
				ashlar(U*.344,Vector3(.505,.344,.363),.064,STONE_GREY,STONE)
				box(0,.7,0,1.11,.088,.829,BRONZE,METAL)
				for x:float in S:
					box(.216*x,.797,0,.408,.092,.56,IVORY,CLOTH)
					for j in 4:box(.21*x,.847,-.185+j*.081,.267,.009,.024,IRON,TILE)
				if side==1:
					for j in 3:jewel(.136+.082*j,.88,.152,.047,ROSE)
		return finish()
