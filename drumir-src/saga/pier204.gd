extends RefCounted

const ID:=204
const REGION:=7
const KEY:=816
const TRACE:=817
const STANDS:=["pier204_west","pier204_east","pier204_decoy"]
const SITES:=["pier204_planks","pier204_cradle","pier204_ship"]
const PLACES:=[Vector2(14.,296.),Vector2(20.,296.),Vector2(17.,302.)]
const AFTER:=[
	"Трап закреплён. Последняя семья поднялась на борт.",
	"Люлька на палубе. В ней раненый визард оставил посох."
]
const SIGNS:=[
	"Щиты прикрыли подход. Дозор уже закрепил ближний край трапа.",
	"Стрелки бьют по чучелу. У люльки хватит времени на захват."
]

# The defence is committed before either boarding method. A save in
# town restores the last cleat or brake, never a battle in progress.
static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=7) or (k==TRACE and n<=5))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready() and result(s,TRACE if s.tracing else KEY)<0
static func victory(s):
	if applies(s) and not s.tracing and not stage(s) and result(s,KEY)<0 and s.g.siege.won and s.g.siege.region==REGION and s.g.siege.defending:
		s.witness.progress[KEY]=1

static func hint(s)->String:
	if s.tracing:
		return ["За воротами к юго-востоку подними щиты или выстави чучело.",
			"Запад закрыт. Подними восточный щит.",
			"Восток закрыт. Подними западный щит.",
			"Оба щита на месте. Дай отмашку у соломенной мишени.",
			"Чучело на виду! Уйди за любой щит, пока летят стрелы.",
			"Стрелы в чучеле. Закрепи рядом плащ."][stage(s,TRACE)]
	return ["У Зены начни оборону. Удержи ворота и знамя.",
		"Уложи трап или посади раненого в подъёмную люльку.",
		"Левый канат натянут. Перейди к правому краю трапа.",
		"Правый канат натянут. Перейди к левому краю трапа.",
		"Путь открыт. Впусти семью на борт у ладьи.",
		"Когда крюк опустится до ручки люльки, зацепи её.",
		"Люлька подвешена. У борта ладьи прими трос.",
		"Трос у тебя. Отступи по золотой полосе от кормы и сними люльку."][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION:return ""
	if s.tracing or l.kind!="city":return "exit"
	if not stage(s):return "companion"
	return SITES[[0,0,0,0,2,1,2,2][stage(s)]]

static func target(w)->Vector2:
	return PLACES[[0,1,0,2,0,2][stage(w.g.saga,TRACE)]]

static func install(w,k=null,_c=null):
	if k==null:
		install_local(w)
		return
	for i in 3:
		w.spawn_site(k,{"key":STANDS[i],"kind":"pier204","title":"Подход к ладье","pos":PLACES[i],"job":i})

static func visible(s,_item:Dictionary)->bool:return (live(s) and s.tracing) or s.witness.history.has(TRACE)

static func create(w,it:Dictionary,node:Node3D):
	var shield:MeshInstance3D=w.g.saga.witness.Sand176.piece(w,node,"Barricade")
	if it.job==2:
		it.node_offset=Vector3(1.04,0.,-1.36)
		shield.position=it.node_offset
		it.arrow=w.g.saga.witness.Sand176.piece(w,node,"Volley")
		it.arrow.mesh=Art.new().volley()
		it.time=w.travel_time

static func refresh(s,it:Dictionary):
	var n:=stage(s,TRACE)
	var side:=result(s,TRACE)
	var mark:=n+10*(side+1)
	if it.get("mark",-1)==mark:return
	it.mark=mark
	var i:int=it.job
	it.node.get_node("Barricade").mesh=Art.new().shield(i,n,side)
	if i==2:
		it.title="Ложный дозор" if side==1 else ("Проход" if side==0 else ["Поднять чучело","Поднять чучело","Поднять чучело","Дать отмашку","В укрытие!","Закрепить плащ"][n])
		it.arrow.visible=n in [4,5] or side==1
		it.arrow.position=it.node_offset+Vector3(0.,1.35,0.)
		it.time=s.g.wild.travel_time
	else:
		it.title="За щитом" if side>=0 or n>=4 or n&(1<<i) else "Поднять щит"

static func tick(w,p):
	var s=w.g.saga
	if not live(s) or not s.tracing or stage(s,TRACE)!=4 or not w.objs.has(STANDS[2]):return
	var it:Dictionary=w.objs[STANDS[2]]
	var t:=fmod(w.travel_time-it.time,2.)
	it.arrow.position=it.node_offset+Vector3(0.,1.35,0.)+Vector3(0.,3.,5.)*maxf(0.,1.-t)
	if t>=1. and (p.distance_to(PLACES[0])<1.3 or p.distance_to(PLACES[1])<1.3):
		change(w.g,TRACE,5)

static func install_local(l):
	if not l.active or l.region!=REGION or l.kind!="city" or not l.sites.has("exit"):return
	var s=l.g.saga
	var n:=stage(s)
	var side:=result(s,KEY)
	# A switch at the pier must reserve the same moorings as a reload.
	# Remove the unused route before the oath chooses its berth.
	if side<0 and (not n or not s.active or not applies(s)):
		for key in SITES:
			if not l.sites.has(key):continue
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	for i in [2,0,1]:
		var key:String=SITES[i]
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,[4,0,5][i])
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.position=Vector3(p.x,0.,p.y)
			node.name=key
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p}
			if i:
				var part:=MeshInstance3D.new()
				part.mesh=Art.new().hoist(i)
				part.cast_shadow=node.cast_shadow
				part.material_override=node.material_override
				node.add_child(part)
				l.sites[key].part=part
			if i==2:
				var actor:Node3D=l.streets._actor("citizen",p,.24)
				actor.reparent(node)
				l.sites[key].actor=actor
		var it:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if it.get("mark",-1)==mark:continue
		it.mark=mark
		it.node.mesh=Art.new().pier(i,n,side)
		it.title=["Канаты трапа","В люльку","Ладья"][i]
		if i==0 and n in [2,3]:it.title="Правый край" if n==2 else "Левый край"
		if i==1:
			it.open=false
			it.phase=0.
			it.part.visible=n==5
			it.part.position=Vector3(0.,2.1,.39)
			if n==5:it.title="Ждать крюк"
		if i==2:
			it.actor.visible=n>0 or side==0
			it.actor.position=Vector3(-.56,.62 if side==0 else 0.,.08 if side==0 else .93)
			it.part.visible=n in [6,7] or side==1
			it.part.position=Vector3(.51,.7 if side==1 else 2.,0.)
			if n==4:it.title="На борт!"
			if n==6:it.title="Принять трос"
			if n==7:it.title="Тянуть к себе"
			if side>=0:it.title="Семья на борту" if not side else "Люлька на борту"

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.kind!="city" or l.g.hp<=0. or l.g.page!="":return
	var s=l.g.saga
	if not live(s) or s.tracing:return
	if stage(s)==5 and l.sites.has(SITES[1]):
		var it:Dictionary=l.sites[SITES[1]]
		it.phase=fmod(it.phase+dt,2.8)
		it.part.position.y=1.45+.65*cos(it.phase*TAU/2.8)
		it.open=it.part.position.y<(.99 if result(s,TRACE)!=1 else 1.27)
		it.title="Зацепить!" if it.open else "Ждать крюк"
	if stage(s)==7 and l.sites.has(SITES[2]):
		var it:Dictionary=l.sites[SITES[2]]
		var d:Vector2=l._pos()-it.pos
		it.part.position.y=2.-clampf(d.y,0.,1.28)*1.05 if absf(d.x)<.6 else 2.
		it.title="Снять люльку" if it.part.position.y<.98 else "Тянуть к себе"

static func change(g,k:int,n:int,side:=-1):
	var s=g.saga
	var line:String
	if side>=0:
		s.witness.progress.erase(k)
		s.witness.history[k]=[REGION,"city" if k==KEY else "field",side]
		line=(AFTER if k==KEY else SIGNS)[side]
		if k==KEY:s.signal_event("siege",REGION,"defend")
		else:s.signal_event("kill",REGION,"")
		g.trail.speech.say(g.trail,line,"Зена")
	else:
		s.witness.progress[k]=n
		line=hint(s)
	if k==KEY:install_local(g.locals)
	else:g.wild.refresh()
	g.note(line,6.)
	g.save_game()
	if side>=0 and s.ready():s.open()

static func use(w,it):
	if not w.active or w.g.hp<=0.:return
	var s=w.g.saga
	if it is String:
		if w.region!=REGION or w.kind!="city" or not w.near(it) or w.danger():return
		if result(s,KEY)>=0:
			w.g.note(AFTER[result(s,KEY)],5.)
			return
		if not live(s) or s.tracing or not stage(s):return
		var n:=stage(s)
		var j:=SITES.find(it)
		var item:Dictionary=w.sites[it]
		var d:Vector2=w._pos()-item.pos
		if j==0 and n in [1,2,3,5]:
			if absf(d.x)<.53:
				w.g.note("Зайди сбоку. У канатов две золотые скобы.",5.)
				return
			var cleat:=2 if d.x<0. else 3
			if n==cleat:w.g.note(hint(s),5.)
			elif n in [2,3] or result(s,TRACE)==0:change(w.g,KEY,4)
			else:change(w.g,KEY,cleat)
		elif j==1 and n in [1,2,3]:change(w.g,KEY,5)
		elif j==1 and n==5 and item.open:change(w.g,KEY,6)
		elif j==2 and n==4:change(w.g,KEY,0,0)
		elif j==2 and n==6:change(w.g,KEY,7)
		elif j==2 and n==7 and absf(d.x)<.6 and d.y>.98:change(w.g,KEY,0,1)
		else:w.g.note(hint(s),5.)
		return
	if w.pos().distance_to(it.pos)>w.DIST:return
	if result(s,TRACE)>=0:
		w.g.note(SIGNS[result(s,TRACE)],5.)
		return
	if not live(s) or not s.tracing:return
	var t:=stage(s,TRACE)
	if it.job<2 and t<3:change(w.g,TRACE,t|(1<<int(it.job)))
	elif it.job==2 and t==3:change(w.g,TRACE,0,0)
	elif it.job==2 and t==5:change(w.g,TRACE,0,1)
	elif it.job==2 and t<3:change(w.g,TRACE,4)
	else:w.g.note(hint(s),5.)

class Art extends "res://craft24/geometry.gd":
	func volley()->Mesh:
		for d:float in S:
			rod(Vector3(.21*d,0.,0.),Vector3(.21*d,.34,.61),.028,IVORY,WOOD)
			rod(Vector3(.21*d,.34,.61),Vector3(.21*d,.43,.76),.07,ROSE,CLOTH)
		return finish()
	func shield(i:int,n:int,side:int)->Mesh:
		if i<2:
			var raised:bool=side>=0 or n>=4 or (n&(1<<i))!=0
			for j in 6:box((j-2.5)*.3,.82 if raised else .1,0.,.29,1.64 if raised else .16,.16 if raised else 1.64,OAK,WOOD)
			for d:float in S:
				if raised:box(0.,.82+d*.52,.12,1.86,.09,.11,IRON,METAL)
				else:box(0.,.22,d*.52,1.86,.09,.11,IRON,METAL)
			jewel(0.,1.04 if raised else .22,.16,.22,BRASS,METAL)
		else:
			band(0.,0.,0.,.094,2.,BEAM,WOOD)
			if side==1 or n>=4:
				rod(-X*.83+U*1.43,X*.83+U*1.43,.09,OAK,WOOD)
				stone(U*1.17,Vector3(.45,.61,.33),ROSE if side==1 else BRASS,CLOTH,9)
				stone(U*1.87,Vector3.ONE*.27,IVORY,CLOTH,8)
			else:flag(.4,2.,0.,.8,.56,IVORY if side==0 else BRASS)
		return finish()
	func hoist(i:int)->Mesh:
		if i==1:
			rod(U*1.76,U*.22,.039,BEAM,WOOD)
			rod(U*.22,-U*.08,.068,BRASS,METAL)
			rod(-U*.08,X*.21,.063,BRASS,METAL)
			rod(X*.21,X*.25+U*.15,.054,BRASS,METAL)
		else:
			box(0.,0.,0.,.88,.12,.62,OAK,WOOD)
			for d:float in S:
				box(0.,.13,.29*d,.89,.23,.06,BRONZE,METAL)
				rod(X*.4*d,U*.7,.036,IVORY,CLOTH)
			stone(U*.21,Vector3(.38,.18,.27),ROSE,CLOTH,9)
		return finish()
	func pier(i:int,n:int,side:int)->Mesh:
		if i==0:
			for j in 7:box(0.,.15,.29*(j-3),1.4,.15,.27,OAK,WOOD)
			for d:float in S:
				band(.74*d,0.,0.,.114,.77,BRASS,METAL)
				if side==0 or n==4 or n==(2 if d<0 else 3):
					rod(Vector3(.74*d,.58,0.),Vector3(.82*d,.21,-1.2),.06,IVORY,CLOTH)
				else:jewel(1.09*d,.14,0.,.14,BRASS,LIGHT)
		elif i==1:
			for d:float in S:band(d*.82,0.,0.,.095,2.55,BEAM,WOOD)
			box(0.,2.5,0.,2.,.13,.18,OAK,WOOD)
			if n<6 and side<0:
				box(0.,.28,.39,1.34,.45,.69,OAK,WOOD)
				rod(X*-.58+Z*.39+U*.46,Z*.39+U*.78,.044,BRASS,METAL)
				rod(X*.58+Z*.39+U*.46,Z*.39+U*.78,.044,BRASS,METAL)
				if n==5:stone(U*.53+Z*.39,Vector3(.52,.19,.24),ROSE,CLOTH,8)
		else:
			stone(U*.34,Vector3(1.44,.45,.71),OAK,WOOD,12)
			box(0.,.58,0.,2.41,.13,1.19,BEAM,WOOD)
			band(-.91,0.,.62,.07,1.91,BEAM,WOOD)
			flag(-.4,2.52,0.,.97,.67,ROSE)
			for d:float in S:
				rod(X*1.25*d+U*.47,X*1.53*d+U*1.03,.14,BRASS,METAL,6,.052)
			if n==7:box(0.,.075,1.18,.17,.06,1.42,BRASS,LIGHT)
		return finish()
