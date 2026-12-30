extends RefCounted

# Umka marks two real positions rather than asking for kills anywhere in
# the region. The player can still pick the ordinary hunt or temple scout.
const ID:=70
const HUB:=7
const KEY:=280
const SHIELD:=141
const MARK:=["Войлок пошёл под раненого. На стене висит пустой щит.","Подпоры держат щит у пролома. Портальщики проходят вдоль стены."]
const SITES:=["portal70_stretcher","portal70_signal"]
const TITLES:=["Носилки у купола","Сигнальная стойка"]
const AFTER:=["Безопасный проход","Табличка ложных сигналов"]
const RESULT:=["Умка перенесла раненых за стену. Следующий отряд идёт по меткам к выходу.","Умка сверила сигналы с донесением. На стойке оставлено предупреждение о ложном отбое."]
const PLAN:=["Умка: поднимай ножной упор после того, как замкнёшь ремни. Между плитой и стеной есть проход для носилок.","Умка: по донесению длинный знак стоит после короткого. Поверни табличку, пока черта не окажется под точкой."]

static func has_plan(s)->bool:
	return s.active and s.current()==ID and not s.receipt and not s.tracing and not s.oath and s.scout==0

static func site(s)->int:
	var l=s.g.locals
	if not l.active or l.region!=HUB or l.kind!="city":return -1
	for i in 2:
		if l.near(SITES[i],1.9):return i
	return -1

static func here(s)->bool:
	return has_plan(s) and not s.ready() and site(s)>=0

static func remove(l,i:int):
	var key:String=SITES[i]
	if not l.sites.has(key):return
	l.sites[key].node.queue_free()
	l.sites.erase(key)

static func install(l):
	if l.region!=HUB or l.kind!="city":return
	var s=l.g.saga
	var chosen:int=s.witness.history[KEY][2] if s.witness.history.has(KEY) else -1
	for i in 2:
		var clear_work:bool=(has_plan(s) and not s.ready()) and chosen<0
		if not clear_work and chosen!=i:
			remove(l,i)
			continue
		var state:int=3 if chosen==i else value(s,i)
		var key:String=SITES[i]
		if l.sites.has(key) and l.sites[key].state==state:continue
		var point:Vector2=l.sites[key].pos if l.sites.has(key) else s.plaza.Landing.station(l,1-i)
		if not point.is_finite():continue
		remove(l,i)
		var prop:=MeshInstance3D.new()
		prop.name=key+str(state)
		prop.mesh=Art.new().build(i,state)
		prop.material_override=l.streets._material._material
		prop.position=Vector3(point.x,0,point.y)
		prop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(prop)
		l.sites[key]={"key":key,"title":AFTER[i] if state==3 else TITLES[i],"pos":point,"node":prop,"state":state}

static func value(s,i:int)->int:return (s.witness.progress.get(KEY,0)>>(i*2))&3

static func use(l,key:String)->bool:
	if key not in SITES:return false
	var s=l.g.saga
	if l.sites[key].state==3:
		l.g.note(RESULT[SITES.find(key)],5.)
	elif here(s):
		s.open()
		l.g.trail.speech.say(l.g.trail,PLAN[SITES.find(key)],"Умка")
	return true

static func act(s,cmd:String):
	if not here(s):return
	var i:=site(s)
	var old:=value(s,i)
	var next:=old
	var w=s.witness
	w.notice=""
	if i==0:
		if cmd=="strap":next=maxi(old,1)
		elif cmd=="lever" and old>=1:next=2
		elif cmd=="lever":w.notice="Сначала затяни ремни. Носилки могут соскользнуть."
	else:
		if cmd=="turn":next=(old+1)%3
	if cmd=="lead":
		if old==2:
			w.history[KEY]=[HUB,"city",i]
			w.progress.erase(KEY)
			s.g.note(RESULT[i],4.)
		else:w.notice="Носилки ещё не готовы." if i==0 else "Сверь точку и черту на стойке."
	if not w.history.has(KEY):
		w.progress[KEY]=(w.progress.get(KEY,0)&~(3<<(2*i)))|(next<<(2*i))
	install(s.g.locals)
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(h,s,p:Vector2):
	var i:=site(s)
	var n:=value(s,i)
	var m:=p+Vector2(329,0)
	s.reader._fit(h,TITLES[i],m.x,m.y+44,590,h.GOLD,h.TITLE,31)
	s.reader._paragraph(h,PLAN[i],p+Vector2(42,88),574,102)
	if i==0:
		s.reader._fit(h,["Ремни свободны","Ремни затянуты","Ремни и упор держат"][n],m.x,m.y+214,550,h.IVORY,h.BODY,27)
		s.plaza.button(h,m,"portal_strap","Затянуть ремни",-141,285,270.,n==1)
		s.plaza.button(h,m,"portal_lever","Поднять упор",141,285,270.,n==2)
	else:
		s.reader._fit(h,["Черта · Точка","Черта / Точка","Точка · Черта"][n],m.x,m.y+214,550,h.IVORY,h.BODY,27)
		s.plaza.button(h,m,"portal_turn","Повернуть табличку",0,285,370.)
	s.plaza.button(h,m,"portal_lead","Провести раненых" if i==0 else "Предупредить караул",0,370,411.,n==2)
	s.reader._fit(h,s.witness.notice,m.x,m.y+430,590,h.GOLD,h.BODY,19)

static func shift(board,s,a:Array,cmd:String):
	if cmd=="reset":a[1]=0
	elif cmd=="cover":a[1]|=1
	elif cmd=="pin" and a[1]&1:a[1]|=2
	elif cmd=="pull" and a[1]==3:
		board.finish(s,s.g.locals,a)
		s.g.save_game()
		return
	else:board.notice="Подложи мокрую ткань и зафиксируй щит, иначе войлок порвётся."
	board.work[SHIELD]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw_shield(board,h,s,p:Vector2,a:Array):
	var m:=p+Vector2(329,0)
	s.reader._fit(h,"Подкладка щита",m.x,m.y+42,586,h.HIGHLIGHT,h.TITLE,33)
	s.reader._paragraph(h,"Щит зажат под плитой. Тлеющий войлок нельзя тянуть за сухой край. Накрой угол мокрой тканью и прижми плечом, чтобы снять подкладку целиком.",p+Vector2(42,71),574,94)
	s.reader._fit(h,["Войлок тлеет","Угол накрыт","Щит не сдвинется"][int(bool(a[1]))+int(a[1]==3)],m.x,m.y+211,550,h.IVORY,h.BODY,25)
	board.btn(h,m,0,3,"cover","Накрыть угол")
	board.btn(h,m,1,3,"pin","Прижать щит")
	board.btn(h,m,2,3,"pull","Вынуть войлок")
	s.reader._fit(h,board.notice,m.x,m.y+418,590,h.GOLD,h.BODY,21)

class Art extends "res://wild/places/atelier.gd":
	func build(i:int,state:int)->Mesh:
		rng.seed=700+i
		if i==0:
			for x:float in [-.46,.46]:
				rod(Vector3(x,.5,-1.02),Vector3(x,.53,1.02),.041,OAK,WOOD)
				for z:float in [-.61,.58]:
					rod(Vector3(x*.66,.0,z+.29),Vector3(x,.52,z),.065,BEAM,WOOD)
			box(0,.491,0,.85,.085,1.38,PINE,CLOTH)
			for z:float in [-.35,.38]:
				box(0,.55,z,.83,.041,.104,ROSE if state==0 else BEAM,CLOTH)
			if state>=2:box(0,.722,-.64,.8,.173,.21,IVORY,CLOTH)
		elif i==2:
			for j in 4:box((j-1.5)*.21,.165+j*.085,.02,.19,.18,.96,OAK,WOOD)
			rod(Vector3(-.46,.36,.29),Vector3(.48,.49,.29),.045,IRON,METAL,7)
			jewel(0,.485,.17,.13,BRASS)
			if state!=1:box(.01,.291,-.27,.72,.053,.245,ROSE if state==0 else PINE,CLOTH)
		else:
			for x:float in [-.54,.54]:box(x,.82,0,.109,1.64,.164,BEAM,WOOD)
			box(0,1.27,0,1.22,.57,.08,OAK,WOOD)
			var dot:=Vector3(.24,1.26,.067) if state==0 else Vector3(0,1.43,.067)
			var top:=Vector3(-.29,1.44,.055) if state==0 else Vector3(.17 if state==1 else .25,1.12,.055)
			var low:=Vector3(-.29,1.08,.055) if state==0 else Vector3(-.26,1.12 if state>=2 else 1.29,.055)
			rod(low,top,.035,WATER_BLUE,METAL)
			jewel(dot.x,dot.y,dot.z,.081,BRASS)
			if state==3:flag(-.38,.93,0,.78,.59,WATER_BLUE)
		return finish()
