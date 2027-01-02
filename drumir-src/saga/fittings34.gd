extends RefCounted

# An old, open grille and an already paid chest remain open. A book adds
# work beside them; neither a side entrance nor this work awards floor loot.
const Winch=preload("res://saga/winch159.gd")
const Burrow=preload("res://saga/burrow78.gd")
const PLACE="fit34_work"
const PASS="fit34_pass"
const MARK="fit34_mark"
const Ratchet131=preload("res://saga/ratchet131.gd")
const Echo130=preload("res://saga/echo130.gd")
const Wax149=preload("res://saga/wax149.gd")
const Pass143=preload("res://saga/pass143.gd")
const Nest=preload("res://saga/nest142.gd")
const Loom=preload("res://saga/loom140.gd")
const Quiver=preload("res://saga/quiver137.gd")
const Vein128=preload("res://saga/vein128.gd")
const Dome126=preload("res://saga/dome126.gd")
const Wall124=preload("res://saga/wall124.gd")
const Cask123=preload("res://saga/cask123.gd")
const Ink122=preload("res://saga/ink122.gd")
const Exit117=preload("res://saga/exit117.gd")
const Seal116=preload("res://saga/seal116.gd")
const Photo115=preload("res://saga/photo115.gd")
const Breach114=preload("res://saga/breach114.gd")
const Tuzik108=preload("res://saga/tuzik108.gd")
const Nerve106=preload("res://saga/nerve106.gd")
const Spiral104=preload("res://saga/spiral104.gd")
const Pipes104=preload("res://saga/pipes104.gd")
const Gates102=preload("res://saga/gates102.gd")
const Scouts101=preload("res://saga/scouts101.gd")
const Walls97=preload("res://saga/walls97.gd")
const Orcus95=preload("res://saga/orcus95.gd")
const Fragment92=preload("res://saga/fragment92.gd")
const Portico87=preload("res://saga/portico87.gd")
const Cradle83=preload("res://saga/cradle83.gd")
const Lathe74=preload("res://saga/lathe74.gd")
const Arena71=preload("res://saga/arena71.gd")
const Portal70=preload("res://saga/portal70.gd")
const Gate69=preload("res://saga/gate69.gd")
const Art=preload("res://saga/ironwork34.gd")
const ITEM={
	21:"Цепь Гончей",33:"Опора портала",36:"Сумка пленных",55:"Привод зверинца",61:"Нить Ллос",71:"Затвор арены",
	83:"Яйцо Короля",101:"Мышь под решёткой",104:"Медные трубки",114:"Выбитый затвор",116:"Запасная печать",
	122:"Свитки Грыма",123:"Кофейная бочка",131:"Сигнал Дроидов",142:"Рычаг купола",148:"Шкатулка дона",
	156:"Накладные звероловов",157:"Отвод воды",167:"Плита над бойцом",172:"Плащ Астры",184:"Жёлтый пропуск",
	187:"След уборщика",194:"Хрустальная створка",206:"Первая бирка",214:"Сосуд Веры",216:"Зажатая кирка",
	222:"Боковая дверца",228:"Доля Патриарха",229:"Распределитель",249:"Цветок Жизни",252:"Запасной накопитель",
	253:"Маятник Хроноса",264:"Вал Шкатулки"
}
enum {HOUND, FANG, TENSION, CURRENT, TAPS, THREAD, PRISM, PAPER, CUSHION, KEY}
# Work, evidence and route are local to one objective, not merely one region.
var work:={}
var archive:={}
var notice:=""
var where:=""
var visiting:=-1

func reset():
	where=""
	visiting=-1
	work.clear()
	archive.clear()
	notice=""

func write(cfg):
	cfg.set_value("saga","fittings34",work.duplicate(true))
	cfg.set_value("saga","iron34",archive.duplicate())

func read_save(cfg):
	reset()
	var pending=cfg.get_value("saga","fittings34",{})
	if pending is Dictionary:
		for k in pending:
			if not k is int or k<42 or k>539:continue
			var a=pending[k]
			if not a is Array or a.size()!=3 or not a.all(func(j):return j is int):continue
			if a[0] in range(4) and a[1] in range(16) and a[2] in range(4):work[k]=a.duplicate()
	var saved=cfg.get_value("saga","iron34",{})
	if saved is Dictionary:
		for k in saved:
			if k is int and k>=42 and k<540 and saved[k] is int and saved[k] in range(6):archive[k]=saved[k]

func enabled(s)->bool:
	if s.current() in [169,180,239,240,243,246,248,255,259,266] and s.tracing:return false
	if s.current() in [167,172,173,175,184,187,189,194,198,201,206,208,214,215,216,219,222,224,227,228,229,230,233,237,249,252,253,264,267] and not s.oath and not s.scout:return false
	if s.current() in [Winch.ID,161,162] and s.tracing:return false
	if s.current() in [148,156,157] and not s.tracing and not s.oath and not s.scout:return false
	if s.current() in [33,36,55,61] and s.field.playing(s):return false
	return s.active and not s.finished() and not s.receipt and s.current()>=21 and not s.ready() and s.goal()[0] in ["secret","chest"]

func key(s)->int:return 2*s.current()+int(s.tracing)
func cargo(s)->String:return s.lead(s.current())[1] if s.tracing else ITEM.get(s.current(),s.BOOK.CHAPTERS[s.current()][0])
func family(s)->int:
	var i:int=s.current()
	if i==21:return FANG if s.tracing else HOUND
	if s.tracing:
		if i in [59,66,140,189,215,239,266]:return THREAD
		if i in [69,102,128,152,169,227,248]:return CURRENT
		if i in [24,77,87,95,108,198]:return TAPS
		if i in [43,51,55,78,92,119,130,154,175,237,246,267]:return PRISM
		if i in [41,97,115,143,180,208,219,230]:return PAPER
		if i in [34,48,60,74,126,137,167,201,240]:return KEY
	else:
		if i in [61,187,253]:return THREAD
		if i in [114,157,229,249]:return CURRENT
		if i in [104,131,148,264]:return TAPS
		if i in [184,214]:return PRISM
		if i in [36,116,122,156,206,228]:return PAPER
	return TENSION if s.goal()[0]=="secret" else CUSHION

func same_floor(l)->bool:
	return l.active and l.kind=="dungeon" and not l.vault and not l.annex and l.level==0

func applies(s,l)->bool:
	return enabled(s) and same_floor(l) and l.region==s.goal()[1]

func bundle(s)->Array:
	var a:Array=work.get(key(s),[0,0,0])
	if key(s) in [Burrow.SCENT,Burrow.SHELL]:return a if Burrow.valid(a) else [a[0],0,0]
	var k:=family(s)
	var max_state:int=5 if key(s)==Cradle83.CORE else [2,3,7,7,3,2,5,3,3,3][k]
	if key(s)==Wax149.FIT:return a if Wax149.valid(a) else [a[0],0,0]
	if key(s)==Pass143.FIT:return [a[0],0,0] if a[1]>3 or a[2]>2 else a
	if key(s)==Nest.FIT:return [a[0],0,0] if a[1]>4 or a[2]>2 or (a[1]>0 and a[2]==0) else a
	if key(s)==Loom.FIT:return [a[0],0,0] if a[1]>4 or a[2]>1 else a
	return [a[0],0,0] if a[1]>max_state else a

# 0..2 = detour movement, 3 = brace installed. The other two fields
# carry puzzle state and selected tool, independently of the detour.
func access(s,l)->bool:
	return l.done(s.goal()[0]) or bundle(s)[0]==3

func route(l)->String:
	if not same_floor(l):return ""
	var s=l.g.saga
	if not applies(s,l) or not l.sites.has(PLACE):return ""
	var n:int=bundle(s)[0]
	if key(s)==Cradle83.CORE and Cradle83.carrying(self,s):return Cradle83.PORTER
	if key(s)==Portico87.GRILLE and access(s,l):
		var line:=Portico87.stage(s,bundle(s))
		if line:return Portico87.RIG[line-1]
	if n in [1,2]:return PASS
	if key(s) in [Burrow.SCENT,Burrow.SHELL] and access(s,l):return Burrow.route(self,s)
	return PLACE if access(s,l) else s.goal()[0]

func hint(s)->String:
	if key(s)==Portico87.GRILLE:
		var line:=Portico87.stage(s,bundle(s))
		if line:return Portico87.HAUL[line-1]
	if key(s)==Cradle83.CORE and Cradle83.carrying(self,s):return Cradle83.HAUL[Cradle83.carrying(self,s)-1]
	if key(s) in [Burrow.SCENT,Burrow.SHELL]:return Burrow.hint(self,s)
	var d:="рычаг" if s.goal()[0]=="secret" else "сундук"
	return "Первый ярус. Используй "+d+" или найди боковой лаз на плане. Затем осмотри «"+cargo(s)+"»."

func position_at(l,anchor:Vector2)->Vector2:
	var best:=-INF
	var point:=anchor
	for radius in [1.69,1.38,2.09,2.61,.99]:
		for j in 16:
			var p:Vector2=anchor+Vector2.RIGHT.rotated((j+3)*TAU/16.)*radius
			if not l.valid(p,.47) or not l.clear_path(p,anchor,.35):continue
			var d:float=radius*radius
			for k in l.sites:d=minf(d,p.distance_squared_to(l.sites[k].pos))
			for q in l.data.traps:d=minf(d,p.distance_squared_to(q)*.36)
			if d>best:
				point=p
				best=d
			if d>=2.64:return p
	return point

func drop(l,label:String):
	if not l.sites.has(label):return
	var old=l.sites[label]
	if is_instance_valid(old.node):old.node.free()
	l.sites.erase(label)

func place(l,label:String,title:String,at:Vector2,id:int,kind:int,result:int):
	var obj:MeshInstance3D=Hound.new() if kind==HOUND else MeshInstance3D.new()
	obj.name=label
	obj.position=Vector3(at.x,0.,at.y)
	if id in [Burrow.SCENT,Burrow.SHELL] and label!=PASS:
		var a:Array=work.get(id,[0,0,0])
		var visible_mark:bool=a[1] in [8,9,10] if label==PLACE else (a[1] in [9,10] if label!=Burrow.HIDE else (a[1]==10 if id==Burrow.SCENT else a[2]==1))
		obj.mesh=Burrow.Art.new().build_site(id,label,result/2 if label==MARK else 0 if visible_mark else -1)
	elif id in [Scouts101.CORE,Scouts101.BELLS] and label!=PASS:
		obj.mesh=Scouts101.Art.new().stand(id==Scouts101.BELLS,label==MARK)
	elif id==Ratchet131.FIT and label!=PASS:
		var code:int=l.g.saga.witness.history.get(Ratchet131.KEY,[13,"dungeon",-1])[2]
		obj.mesh=Ratchet131.Art.new().drive(code if label==MARK else -1)
	elif id==Echo130.FIT and label!=PASS:
		var watch:int=l.g.saga.witness.history.get(Echo130.WATCH,[13,"dungeon",-1])[2]
		obj.mesh=Echo130.Art.new().watch(watch if label==MARK else -1)
	elif id==Wax149.FIT and label!=PASS:
		var item149:Array=work.get(id,[0,0,0])
		if not Wax149.valid(item149):item149=[0,0,0]
		var mode149:int=l.g.saga.witness.history.get(Wax149.RECORD,[33,"dungeon",-1])[2] if label==MARK else -1
		obj.mesh=Wax149.Art.new().steps(mode149,item149[1],item149[2])
	elif id==Pass143.FIT and label!=PASS:
		var item143:Array=work.get(id,[0,0,0])
		var mode143:int=l.g.saga.witness.history.get(Pass143.RECORD,[33,"dungeon",-1])[2] if label==MARK else -1
		obj.mesh=Pass143.Art.new().press(mode143,Pass143.notch(l.g.saga,item143) if mode143<0 else 0,item143[2])
	elif id==Nest.FIT and label!=PASS:
		var result142:int=l.g.saga.witness.history.get(Nest.CORE,[18,"dungeon",-1])[2] if label==MARK else -1
		var state142:Array=work.get(id,[0,0,0])
		obj.mesh=Nest.Art.new().dome(result142,state142[1],state142[2])
	elif id==Loom.FIT and label!=PASS:
		var s=l.g.saga
		var outcome:int=s.witness.history.get(Loom.TRACE,[18,"dungeon",-1])[2] if label==MARK else -1
		var setting:Array=work.get(id,[0,0,0])
		obj.mesh=Loom.Art.new().balance(outcome,setting[1] if outcome<0 else Loom.load_units(s),setting[2] if outcome<0 else outcome)
	elif id==Quiver.FIT and label!=PASS:
		var mode137:int=l.g.saga.witness.history.get(Quiver.TRACE,[18,"dungeon",-1])[2]
		obj.mesh=Quiver.Art.new().quiver(mode137 if label==MARK else -1)
	elif id==Vein128.FIT and label!=PASS:
		var trace_mode:int=l.g.saga.witness.history.get(Vein128.TRACE,[13,"dungeon",-1])[2]
		obj.mesh=Vein128.Art.new().portal(trace_mode if label==MARK else -1)
	elif id==Dome126.FIT and label!=PASS:
		var shell_mode:int=l.g.saga.witness.history.get(Dome126.CELL,[31,"dungeon",-1])[2]
		obj.mesh=Dome126.Art.new().field_unit(true,shell_mode if label==MARK else -1)
	elif id==Wall124.FIT and label!=PASS:
		var ray:int=l.g.saga.witness.history.get(Wall124.LENS,[18,"dungeon",-1])[2]
		obj.mesh=Wall124.Art.new().reflector(ray if label==MARK else -1)
	elif id==Cask123.FIT and label!=PASS:
		obj.mesh=Cask123.Art.new().cask(label==MARK)
	elif id==Ink122.FIT and label!=PASS:
		obj.mesh=Ink122.Art.new().rack(int(label==MARK)-1)
	elif id==Exit117.FIT and label!=PASS:
		obj.mesh=Exit117.Art.new().door(Exit117.side(l.g.saga) if label==MARK else -1)
	elif id==Seal116.CASE and label!=PASS:
		obj.mesh=Seal116.Art.new().casket(int(l.g.saga.answers[116]) if label==MARK else -1)
	elif id==Photo115.LOCK and label!=PASS:
		var mode:int=l.g.saga.witness.history.get(Photo115.TRACE,[27,"dungeon",-1])[2]
		obj.mesh=Photo115.Art.new().hinge(mode if label==MARK else -1)
	elif id==Breach114.FIT and label!=PASS:
		var mode:int=l.g.saga.witness.history.get(Breach114.RECORD,[0,"dungeon",Breach114.side(l.g.saga)])[2]
		obj.mesh=Breach114.Art.new().gate(mode,label==MARK)
	elif id==Tuzik108.LATCH and label!=PASS:
		obj.mesh=Tuzik108.Art.new().signal_prop(Tuzik108.side(l.g.saga),label==MARK)
	elif id==Nerve106.MASK and label!=PASS:
		obj.mesh=Nerve106.Art.new().mask_frame(Nerve106.trace_hand(l.g.saga),label==MARK)
	elif id==Pipes104.CORE and label!=PASS:
		obj.mesh=Pipes104.Art.new().tubes(Pipes104.side(l.g.saga),label==MARK)
	elif id==Gates102.VALVE and label!=PASS:
		obj.mesh=Gates102.Art.new().valve(Gates102.choice(l.g.saga),label==MARK)
	elif id==Walls97.PLATE and label!=PASS:
		obj.mesh=Walls97.Art.new().plate(-1 if label==PLACE else result/2)
	elif id==Orcus95.LATCH and label!=PASS:
		obj.mesh=Orcus95.Art.new().build(-1 if label==PLACE else result/2)
	elif id==Fragment92.CORE and label!=PASS:
		obj.mesh=Fragment92.Art.new().bench(1,-1 if label==PLACE else result/2)
	elif id==Portico87.GRILLE and label!=PASS:
		if label in Portico87.RIG:obj.mesh=Portico87.Model.new().rig(label==Portico87.BLOCK,result==2)
		elif label==MARK:obj.mesh=Portico87.Model.new().beam(l.g.saga.traces.get(Portico87.ID,result/2),result>=4)
		else:obj.mesh=Portico87.Model.new().beam(-1)
	elif id==Cradle83.CORE and label!=PASS:
		var stage:=Cradle83.carrying(self,l.g.saga) if label!=MARK else 0
		if label==MARK:obj.mesh=Cradle83.Art.new().hoist(result>=2,false)
		elif label in [Cradle83.WINCH,Cradle83.PORTER]:obj.mesh=Cradle83.Art.new().hoist(label==Cradle83.WINCH,stage==2)
		else:obj.mesh=Cradle83.Art.new().build(false,Cradle83.support_type(l.g.saga),result,stage==0)
	elif id==Lathe74.SCREW and label!=PASS:
		obj.mesh=Lathe74.Art.new().build(-1 if label==PLACE else result/2,false)
	elif id==Arena71.ID and label!=PASS:
		obj.mesh=Arena71.Art.new().build(-1 if label==PLACE else int(not Arena71.lever(l.g.saga)))
	elif id==Portal70.SHIELD and label!=PASS:
		obj.mesh=Portal70.Art.new().build(2,0 if label==PLACE else 1+result/2)
	elif id==Gate69.SECOND_WAVE and label!=PASS:
		obj.mesh=Gate69.Art.new().build(5 if label==PLACE else 3+result/2)
	elif id==133 and label!=PASS and ((l.g.saga.field.step>0 and l.g.saga.current()==66) or l.g.saga.field.choice.has(66)):
		obj.mesh=l.g.saga.field.Agate.Art.new().shaft(result/2 if label==MARK else -1)
	elif id==103 and label!=PASS and (l.g.saga.field.step>0 and l.g.saga.current()==51 or l.g.saga.field.choice.has(51)):
		obj.mesh=l.g.saga.field.Assay.Art.new().core(result if label==MARK else -1)
	else:obj.mesh=Art.new().build(kind,result)
	obj.material_override=l.hollows._material
	obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if kind==HOUND:
		obj.loose=result==4
		obj.trust=l.g.saga.decision
	l.root.add_child(obj)
	l.sites[label]={"key":label,"title":title,"pos":at,"node":obj,"ticket":id,"result":result}

# Breathing belongs to the creature only. Never animate puzzle time, move
# the hero or depend on a player's reaction speed.
class Hound extends MeshInstance3D:
	var loose:=false
	var trust:=-1
	var elapsed:=0.
	func _process(dt:float):
		if not is_visible_in_tree():return
		elapsed=fmod(elapsed+dt,TAU*4)
		var breath:=sin(elapsed*(1.5 if loose else 3.))
		scale.y=1.+(.018 if loose else .042)*breath
		rotation.y=(.22 if trust==0 else -.18)+(.04 if loose else .13)*sin(elapsed*1.75)

func sign(s):
	for id in [s.current()*2,s.current()*2+1]:
		work.erase(id)
		if id%2==1:
			if s.decision<0:
				if id!=Wax149.FIT or not s.witness.history.has(Wax149.RECORD):archive.erase(id)
			elif archive.has(id):
				# 4/5 reserve the counterweight. The verdict lives in traces.
				if id==Portico87.GRILLE and archive[id]>=4:continue
				archive[id]=2*s.decision+(archive[id]%2)
		elif s.oath or s.scout>0:archive.erase(id)
	notice=""

func install(l):
	if not same_floor(l) or not is_instance_valid(l.root):return
	var s=l.g.saga
	var id:=-1
	for k in archive:
		if k>id and k<2*s.answers.size() and s.BOOK.CHAPTERS[k/2][3][1]==l.region:id=k
	if l.sites.has(MARK) and l.sites[MARK].ticket!=id:drop(l,MARK)
	if id>=0 and not l.sites.has(MARK):
		var result:int=archive[id]
		if id==43:result=archive.get(42,0)%2+2*s.traces.get(21,0)
		var canine:=id in [42,43] and archive.has(42)
		var title:="След Гончей" if canine else ("Знак обхода" if result%2 else "Метка улики")
		if id in [Burrow.SCENT,Burrow.SHELL]:title=["Лежанка Багиры","Кошачья тропа","Гнездо во мху","Белый обход"][2*int(id==Burrow.SHELL)+mini(result/2,1)]
		if id==Portico87.GRILLE:title="Засов с противовесом" if result>=4 else "Ручной засов"
		if id==Cradle83.CORE:title="Грузовой блок" if result>=2 else "Лямки носильщиков"
		if id==Ratchet131.FIT:title="Привод Дроидов"
		if id==Echo130.FIT:title="Часы под сводом"
		if id==Wax149.FIT:title="Восковые ступени"
		if id==Pass143.FIT:title="Оттиск жетона"
		if id==Nest.FIT:title="Пустое гнездо"
		if id==Loom.FIT:title="Коромысло у решётки"
		if id==Quiver.FIT:title="Узел лучника"
		if id==Vein128.FIT:title="Медная перегородка"
		if id==Dome126.FIT:title="Оболочка накопителя"
		if id==Wall124.FIT:title="Отражатель под парапетом"
		if id==Cask123.FIT:title="Кофейная бочка у лаза"
		if id==Ink122.FIT:title="Стол со свитками Грыма"
		if id==Exit117.FIT:title="Створка запасного выхода"
		if id==Seal116.CASE:title="Футляр после передачи печати"
		if id==Photo115.LOCK:title="Оттиск петли"
		if id==Breach114.FIT:title="Зарисовка аварийного затвора"
		place(l,MARK,title,position_at(l,l.data.start),id,-2 if canine else -1,result)
	# The hound must still be waiting on her slack chain when the hero
	# closes the book or reloads between the four release actions.
	if l.region==27 and s.active and s.current()==21 and not s.receipt and not s.tracing and s.ready() and archive.has(42):
		drop(l,PASS)
		if l.sites.has(PLACE) and l.sites[PLACE].ticket==42 and l.sites[PLACE].result==4:return
		drop(l,PLACE)
		place(l,PLACE,"Открыть клетку",position_at(l,l.sites.secret.pos),42,HOUND,4)
		return
	if l.region==Portico87.REGION and not (applies(s,l) and key(s)==Portico87.GRILLE):Portico87.clear(self,l)
	if l.region==13 and not (applies(s,l) and key(s)==Cradle83.CORE):
		for post in [Cradle83.PORTER,Cradle83.WINCH]:
			if l.target==post:l.stop()
			drop(l,post)
	if l.region==13 and not (applies(s,l) and key(s) in [Burrow.SCENT,Burrow.SHELL]):Burrow.clear_sites(self,l)
	if not applies(s,l):
		drop(l,PLACE)
		drop(l,PASS)
		return
	var k:=key(s)
	if l.sites.has(PLACE) and l.sites[PLACE].ticket==k and l.sites[PLACE].result==bundle(s)[0]:return
	drop(l,PLACE)
	drop(l,PASS)
	if l.region==13:Burrow.clear_sites(self,l)
	if k==Portico87.GRILLE:Portico87.clear(self,l)
	var origin:Vector2=l.sites[s.goal()[0]].pos
	var through:bool=s.goal()[0]=="secret"
	var other:Vector2=l.sites.chest2.pos if through else l.sites.secret.pos
	if origin.distance_to(other)<6.:other=l.data.start
	place(l,PLACE,cargo(s),position_at(l,origin),k,family(s),bundle(s)[0])
	if bundle(s)[0]!=3:
		place(l,PASS,"Боковой лаз",position_at(l,other),k,-3,bundle(s)[0])

	if k==Portico87.GRILLE:Portico87.tools(self,l)
	if k==Cradle83.CORE and not l.sites.has(Cradle83.PORTER):Cradle83.set_up(self,l)
	if k in [Burrow.SCENT,Burrow.SHELL]:Burrow.set_up(self,l,k)

func echo(s)->String:
	var chain:int=archive.get(42,-1)
	if chain<0:return ""
	var first:="Гончая сама вложила морду в ладони Лаита." if chain%2 else "Гончая сама шагнула к камню, когда Лаит отошёл."
	match s.traces.get(21,-1):
		0:return first+" Следы узников пересекли её след."
		1:return first+" Эрик вычеркнул железо Инферно из заказа."
	return first

func use(l,label:String):
	var s=l.g.saga
	if not l.sites.has(label) or not l.near(label):return
	if label==MARK:
		var entry=l.sites[label]
		var n:int=entry.ticket/2
		var text:String=s.BOOK.CHAPTERS[n][0]
		if entry.ticket==Cradle83.CORE:
			l.g.note(Cradle83.TRACKS[int(entry.result>=2)],5.)
			return
		if entry.ticket in [Burrow.SCENT,Burrow.SHELL] and s.traces.has(n):
			l.g.note(Burrow.REPORT[n-77][s.traces[n]],5.)
			return
		if entry.ticket==Ratchet131.FIT:
			l.g.note(Ratchet131.REPLY[s.witness.history.get(Ratchet131.KEY,[13,"dungeon",0])[2]],6.)
			return
		if entry.ticket==Echo130.FIT:
			l.g.note(Echo130.WATCH_AFTER[s.witness.history.get(Echo130.WATCH,[13,"dungeon",0])[2]],6.)
			return
		if entry.ticket==Wax149.FIT and s.witness.history.has(Wax149.RECORD):
			l.g.note(Wax149.MEMO[s.witness.history[Wax149.RECORD][2]],6.)
			return
		if entry.ticket==Pass143.FIT and s.witness.history.has(Pass143.RECORD):
			l.g.note(Pass143.MEMO[s.witness.history[Pass143.RECORD][2]],6.)
			return
		if entry.ticket==Nest.FIT and s.witness.history.has(Nest.CORE):
			l.g.note(Nest.EXIT[s.witness.history[Nest.CORE][2]],6.)
			return
		if entry.ticket==Loom.FIT:
			l.g.note(Loom.BELOW[s.witness.history.get(Loom.TRACE,[18,"dungeon",0])[2]],6.)
			return
		if entry.ticket==Quiver.FIT:
			l.g.note(Quiver.TRACE_AFTER[s.witness.history.get(Quiver.TRACE,[18,"dungeon",0])[2]],6.)
			return
		if entry.ticket==Vein128.FIT:
			l.g.note(Vein128.TRACE_AFTER[s.witness.history.get(Vein128.TRACE,[13,"dungeon",0])[2]],6.)
			return
		if entry.ticket==Dome126.FIT:
			l.g.note(Dome126.NOTE[s.witness.history.get(Dome126.CELL,[31,"dungeon",0])[2]],6.)
			return
		if entry.ticket==Wall124.FIT:
			l.g.note(Wall124.LENS_AFTER[s.witness.history.get(Wall124.LENS,[18,"dungeon",0])[2]],6.)
			return
		if entry.ticket==Cask123.FIT:
			l.g.note(Cask123.AFTER[s.witness.history.get(Cask123.RECORD,[18,"dungeon",0])[2]],6.)
			return
		if entry.ticket==Ink122.FIT:
			l.g.note(Ink122.REPORT[s.witness.history.get(Ink122.RECORD,[18,"dungeon",0])[2]],6.)
			return
		if entry.ticket==Exit117.FIT:
			l.g.note(Exit117.AFTER[Exit117.side(s)],6.)
			return
		if entry.ticket==Seal116.CASE and s.answers[116] in [0,1]:
			l.g.note(Seal116.ROUTE[s.answers[116]],6.)
			return
		if entry.ticket==Photo115.LOCK:
			var mode:int=s.witness.history.get(Photo115.TRACE,[27,"dungeon",0])[2]
			l.g.note(Photo115.TRACE_AFTER[mode],6.)
			return
		if entry.ticket==Breach114.FIT:
			var mode:int=s.witness.history.get(Breach114.RECORD,[0,"dungeon",0])[2]
			l.g.note(Breach114.AFTER[mode],6.)
			return
		if entry.ticket==Portico87.GRILLE:
			var prefix:=Portico87.TRACK if entry.result>=4 else ""
			l.g.note(prefix+s.lead(Portico87.ID)[3+s.traces.get(Portico87.ID,0)],6.)
			return
		if entry.ticket==Lathe74.SCREW:
			l.g.note(Lathe74.REPORT[entry.result/2],5.)
			return
		if entry.ticket==Arena71.ID:
			l.g.note(Arena71.MARK[int(not Arena71.lever(s))],5.)
			return
		if entry.ticket==Portal70.SHIELD and s.traces.has(70):
			l.g.note(Portal70.MARK[s.traces[70]],5.)
			return
		if entry.ticket==Gate69.SECOND_WAVE and s.traces.has(69):
			l.g.note(Gate69.DRAIN_REPORT[s.traces[69]],5.)
			return
		if n==66 and entry.ticket==133 and s.field.choice.has(66) and s.traces.has(66):
			l.g.note(s.field.Agate.BELOW[s.traces[66]],5.)
			return
		if n==21 and archive.has(42):text=echo(s)
		elif entry.ticket%2 and s.traces.has(n):text=s.lead(n)[1]+" · "+s.lead(n)[3+s.traces[n]]
		else:text+=" · "+("Распорка держит. Лаз оставили открытым." if entry.result%2 else "Прямой ход отмечен мелом.")
		l.g.note(text,5.)
		return
	if label==PLACE and l.sites[label].ticket==42 and l.sites[label].result==4:
		s.open()
		return
	if not applies(s,l) or l.sites[label].ticket!=key(s):return
	if key(s)==Portico87.GRILLE and label in Portico87.RIG:
		Portico87.haul(self,l,label)
		return
	if key(s)==Cradle83.CORE and (label in [Cradle83.PORTER,Cradle83.WINCH] or Cradle83.carrying(self,s)):
		Cradle83.use(self,l,label)
		return
	if key(s) in [Burrow.SCENT,Burrow.SHELL] and label!=PASS and (label!=PLACE or access(s,l)):
		Burrow.use(self,l,label)
		return
	if key(s)==Nest.FIT and label==PLACE and access(s,l):
		l.g.trail.speech.say(l.g.trail,Nest.VOICE,"Приблуда")
	where=label
	visiting=key(s)
	notice=""
	s.open()

func here(s)->bool:
	if not enabled(s) or visiting!=key(s) or where not in [PASS,PLACE]:return false
	var l=s.g.locals
	if key(s) in [Burrow.SCENT,Burrow.SHELL] and where==PLACE and access(s,l):return false
	return applies(s,l) and l.near(where) and l.sites[where].ticket==key(s) and not l.danger()

func aim(s)->int:return 2+posmod(key(s)+s.goal()[1],4)
func stripe(s,j:int)->int:return (key(s)+j*j+2*j+s.goal()[1])%3
func starts(s)->int:return (key(s)+1)%3

func finish(s,l,a:Array):
	archive[key(s)]=int(a[0]==3)
	if key(s)==Portico87.GRILLE and Portico87.stage(s,a)==2:archive[key(s)]+=4
	if key(s)==Cradle83.CORE and a[2]==2:archive[key(s)]+=2
	work.erase(key(s))
	where=""
	s.signal_event(s.goal()[0],l.region,s.detail())
	install(l)

func act(s,cmd:String):
	if not here(s) or s.g.page!="saga":return
	var a:=bundle(s)
	var l=s.g.locals
	var n:int=a[1]
	var success:=false
	notice=""
	if key(s) in [Scouts101.CORE,Scouts101.BELLS] and where==PLACE and access(s,l):
		Scouts101.control(self,s,a,cmd)
		return
	if key(s)==Ratchet131.FIT and where==PLACE and access(s,l):
		Ratchet131.adjust(self,s,a,cmd)
		return
	if key(s)==Echo130.FIT and where==PLACE and access(s,l):
		Echo130.clock(self,s,a,cmd)
		return
	if key(s)==Wax149.FIT and where==PLACE and access(s,l):
		Wax149.act(self,s,a,cmd)
		return
	if key(s)==Pass143.FIT and where==PLACE and access(s,l):
		Pass143.act(self,s,a,cmd)
		return
	if key(s)==Nest.FIT and where==PLACE and access(s,l):
		Nest.adjust(self,s,a,cmd)
		return
	if key(s)==Loom.FIT and where==PLACE and access(s,l):
		Loom.adjust(self,s,a,cmd)
		return
	if key(s)==Quiver.FIT and where==PLACE and access(s,l):
		Quiver.trace_work(self,s,a,cmd)
		return
	if key(s)==Vein128.FIT and where==PLACE and access(s,l):
		Vein128.trace_work(self,s,a,cmd)
		return
	if key(s)==Dome126.FIT and where==PLACE and access(s,l):
		Dome126.shell(self,s,a,cmd)
		return
	if key(s)==Wall124.FIT and where==PLACE and access(s,l):
		Wall124.lens(self,s,a,cmd)
		return
	if key(s)==Cask123.FIT and where==PLACE and access(s,l):
		Cask123.work(self,s,a,cmd)
		return
	if key(s)==Ink122.FIT and where==PLACE and access(s,l):
		Ink122.inspect(self,s,a,cmd)
		return
	if key(s)==Exit117.FIT and where==PLACE and access(s,l):
		Exit117.work(self,s,a,cmd)
		return
	if key(s)==Seal116.CASE and where==PLACE and access(s,l):
		Seal116.open_case(self,s,a,cmd)
		return
	if key(s)==Photo115.LOCK and where==PLACE and access(s,l):
		Photo115.align(self,s,a,cmd)
		return
	if key(s)==Breach114.FIT and where==PLACE and access(s,l):
		Breach114.operate(self,s,a,cmd)
		return
	if key(s)==Tuzik108.LATCH and where==PLACE and access(s,l):
		Tuzik108.fit(self,s,a,cmd)
		return
	if key(s)==Nerve106.MASK and where==PLACE and access(s,l):
		Nerve106.adjust(self,s,a,cmd)
		return
	if key(s)==Pipes104.CORE and where==PLACE and access(s,l):
		Pipes104.operate(self,s,a,cmd)
		return
	if key(s)==Gates102.VALVE and where==PLACE and access(s,l):
		Gates102.turn(self,s,a,cmd)
		return
	if key(s)==Walls97.PLATE and where==PLACE and access(s,l):
		Walls97.plate(self,s,a,cmd)
		return
	if key(s)==Orcus95.LATCH and where==PLACE and access(s,l):
		Orcus95.hook(self,s,a,cmd)
		return
	if key(s)==Fragment92.CORE and where==PLACE and access(s,l):
		Fragment92.core(self,s,a,cmd)
		return
	if key(s)==Portico87.GRILLE and where==PLACE and access(s,l):
		Portico87.fit(self,s,a,cmd)
		return
	if key(s)==Cradle83.CORE and where==PLACE and access(s,l):
		Cradle83.finish_fit(self,s,a,cmd)
		return
	if key(s)==Lathe74.SCREW and where==PLACE and access(s,l):
		Lathe74.under(self,s,a,cmd)
		return
	if key(s)==Arena71.ID and where==PLACE and access(s,l):
		Arena71.act(self,s,a,cmd)
		return
	if key(s)==Portal70.SHIELD and where==PLACE and access(s,l):
		Portal70.shift(self,s,a,cmd)
		return
	if key(s)==Gate69.SECOND_WAVE and where==PLACE and access(s,l):
		Gate69.work(self,s,a,cmd)
		return
	if key(s)==133 and (s.field.step>0 or s.field.choice.has(66)) and where==PLACE and access(s,l):
		s.field.agate.catch_coin(self,s,a,cmd)
		return
	if key(s)==103 and s.field.step>0 and where==PLACE and access(s,l):
		s.field.assay.split(self,s,a,cmd)
		return
	if cmd=="reset":
		if where==PASS:a[0]=0
		else:
			a[1]=0
			a[2]=0
	elif where==PASS:
		if cmd=="wedge" and a[0]==2:
			a[0]=3
			work[key(s)]=a
			where=""
			install(l)
			s.g.panel("")
			s.g.note("Лаз закреплён. Подойди к находке со стороны галереи.",3.)
			s.g.save_game()
			return
		if cmd in ["left","right"]:a[0]=posmod(a[0]+(1 if cmd=="right" else -1),3)
		else:notice="Плашка упрётся в камень. Совмести насечки."
	elif not access(s,l):
		if cmd in ["direct","detour"]:
			var k:String=PASS if cmd=="detour" else s.goal()[0]
			s.g.panel("")
			l._approach(k)
			return
	else:
		match family(s):
			HOUND:
				if cmd=="offer":
					a[2]|=1
					if s.decision==0:a[1]=1
				elif cmd=="ash" and s.decision==1:
					if n==1:a[2]|=2
					else:notice="Зола осыпается с горячего металла. Жди паузы."
				elif cmd=="pull" and a[2]&1 and n%3==2:
					if s.decision==1 and a[2]!=3:notice="Обожжёшь руки. В паузе засыпь клеймо золой."
					else:success=true
				elif cmd=="breathe":a[1]=(n+1)%3
				else:notice="Не тяни цепь на вдохе. Покажи ей пустую руку." if not a[2]&1 else "Цепь ещё натянута. Дождись выдоха."
			FANG:
				if cmd=="dust":a[2]=1
				elif cmd=="turn":a[1]=(n+1)%4
				elif cmd=="bite":
					success=n==3 and a[2]==1
					if not success:notice="В золе должен остаться след обоих клыков."
			TENSION:
				if cmd=="draw":a[1]=mini(n+2,7)
				elif cmd=="slip":a[1]=maxi(0,n-1)
				elif cmd=="stop":
					success=n==aim(s)
					if not success:notice="Слишком туго. Отпусти зубец." if n>aim(s) else "Упор ещё не держит."
			CURRENT:
				if cmd in ["0","1","2"]:a[1]=n^([3,6,4][int(cmd)])
				elif cmd=="flush":
					success=n==(aim(s)+1)
					if not success:notice="Струя уйдёт в трещину. Проверь все три окна."
			TAPS:
				if cmd in ["0","1","2"]:
					if int(cmd)==stripe(s,n):
						a[1]=n+1
						success=n==3
					else:
						a[1]=0
						notice="Ответ затих. Повтори рисунок сначала."
			THREAD:
				if cmd in ["0","1","2"]:
					if int(cmd)==posmod(starts(s)+2*n,3):
						a[1]=n+1
						success=n==2
					else:
						a[1]=0
						notice="Соседнее звено натянулось. Следи за витками."
			PRISM:
				if cmd=="rotate":a[1]=(n+1)%6
				elif cmd=="mirror":a[1]=5-n
				elif cmd=="focus":
					success=n==aim(s)
					if not success:notice="На подложке видно два отблеска вместо одного."
			PAPER:
				if cmd=="soot":a[1]=n|1
				elif cmd=="lamp":a[1]=n|2
				elif cmd in ["a","b","c"]:
					success=n==3 and int(cmd.unicode_at(0)-97)==starts(s)
					if not success:notice="Нужны и штрих, и просвет." if n!=3 else "Волокна на срезе не сходятся."
			CUSHION:
				if cmd=="pad":a[1]=n|1
				elif cmd=="tie" and n&1:a[1]=n|2
				elif cmd=="lift":success=n==3
				if not success and a[1]==n:notice="Сначала мягкая подкладка, потом стяжки."
			KEY:
				if cmd=="flip":a[1]=3-n
				elif cmd=="wind":a[1]=(n+1)%4
				elif cmd=="try":
					success=n==starts(s)+1
					if not success:notice="Зубец должен лечь в прорезь."
	if success:finish(s,l,a)
	else:
		work[key(s)]=a
		s.g.save_game()
	s.g.hud.queue_redraw()

const TURQUOISE=Color("71dfca")
const DIM=Color("4c5251")
const RUST=Color("e19066")
func btn(h,m:Vector2,i:int,count:int,id:String,text:String,y:=274):
	var step:=598./count
	h.button("saga_fit_"+id,text,m+Vector2((i-(count-1)*.5)*step,y),minf(484.,step-13),false,65)

func draw(h,s,p:Vector2):
	if key(s) in [Scouts101.CORE,Scouts101.BELLS] and where==PLACE and access(s,s.g.locals):
		Scouts101.draw(self,h,s,p,bundle(s))
		return
	if key(s)==Ratchet131.FIT and where==PLACE and access(s,s.g.locals):
		Ratchet131.draw(self,h,s,p,bundle(s))
		return
	if key(s)==Echo130.FIT and where==PLACE and access(s,s.g.locals):
		Echo130.draw_clock(self,h,s,p,bundle(s))
		return
	if key(s)==Wax149.FIT and where==PLACE and access(s,s.g.locals):
		Wax149.draw(self,h,s,p,bundle(s))
		return
	if key(s)==Pass143.FIT and where==PLACE and access(s,s.g.locals):
		Pass143.draw(self,h,s,p,bundle(s))
		return
	if key(s)==Nest.FIT and where==PLACE and access(s,s.g.locals):
		Nest.draw(self,h,s,p,bundle(s))
		return
	if key(s)==Loom.FIT and where==PLACE and access(s,s.g.locals):
		Loom.draw(self,h,s,p,bundle(s))
		return
	if key(s)==Quiver.FIT and where==PLACE and access(s,s.g.locals):
		Quiver.trace_draw(self,h,s,p,bundle(s))
		return
	if key(s)==Vein128.FIT and where==PLACE and access(s,s.g.locals):
		Vein128.trace_draw(self,h,s,p,bundle(s))
		return
	if key(s)==Dome126.FIT and where==PLACE and access(s,s.g.locals):
		Dome126.draw_shell(self,h,s,p,bundle(s))
		return
	if key(s)==Wall124.FIT and where==PLACE and access(s,s.g.locals):
		Wall124.draw_lens(self,h,s,p,bundle(s))
		return
	if key(s)==Cask123.FIT and where==PLACE and access(s,s.g.locals):
		Cask123.draw(self,h,s,p,bundle(s))
		return
	if key(s)==Ink122.FIT and where==PLACE and access(s,s.g.locals):
		Ink122.draw(self,h,s,p,bundle(s))
		return
	if key(s)==Exit117.FIT and where==PLACE and access(s,s.g.locals):
		Exit117.draw(self,h,s,p,bundle(s))
		return
	if key(s)==Seal116.CASE and where==PLACE and access(s,s.g.locals):
		Seal116.draw_case(self,h,s,p,bundle(s))
		return
	if key(s)==Photo115.LOCK and where==PLACE and access(s,s.g.locals):
		Photo115.draw_lock(self,h,s,p,bundle(s))
		return
	if key(s)==Breach114.FIT and where==PLACE and access(s,s.g.locals):
		Breach114.draw(self,h,s,p,bundle(s))
		return
	if key(s)==Tuzik108.LATCH and where==PLACE and access(s,s.g.locals):
		Tuzik108.draw(self,h,s,p,bundle(s))
		return
	if key(s)==Nerve106.MASK and where==PLACE and access(s,s.g.locals):
		Nerve106.draw(self,h,s,p,bundle(s))
		return
	if key(s)==Pipes104.CORE and where==PLACE and access(s,s.g.locals):
		Pipes104.draw(self,h,s,p,bundle(s))
		return
	if key(s)==Gates102.VALVE and where==PLACE and access(s,s.g.locals):
		Gates102.draw_valve(self,h,s,p,bundle(s))
		return
	if key(s)==Walls97.PLATE and where==PLACE and access(s,s.g.locals):
		Walls97.plate_draw(self,h,s,p,bundle(s))
		return
	if key(s)==Orcus95.LATCH and where==PLACE and access(s,s.g.locals):
		Orcus95.hook_draw(self,h,s,p,bundle(s))
		return
	if key(s)==Fragment92.CORE and where==PLACE and access(s,s.g.locals):
		Fragment92.core_hud(self,h,s,p,bundle(s))
		return
	if key(s)==Portico87.GRILLE and where==PLACE and access(s,s.g.locals):
		Portico87.fit_draw(self,h,s,p,bundle(s))
		return
	if key(s)==Cradle83.CORE and where==PLACE and access(s,s.g.locals):
		Cradle83.diagram(self,h,s,p,bundle(s))
		return
	if key(s)==Lathe74.SCREW and where==PLACE and access(s,s.g.locals):
		Lathe74.draw_screw(self,h,s,p,bundle(s))
		return
	if key(s)==Arena71.ID and where==PLACE and access(s,s.g.locals):
		Arena71.draw(self,h,s,p,bundle(s))
		return
	if key(s)==Portal70.SHIELD and where==PLACE and access(s,s.g.locals):
		Portal70.draw_shield(self,h,s,p,bundle(s))
		return
	if key(s)==Gate69.SECOND_WAVE and where==PLACE and access(s,s.g.locals):
		Gate69.draw_drain(self,h,s,p,bundle(s))
		return
	if key(s)==133 and (s.field.step>0 or s.field.choice.has(66)) and where==PLACE and access(s,s.g.locals):
		s.field.agate.draw_coin(self,h,s,p)
		return
	if key(s)==103 and s.field.step>0 and where==PLACE and access(s,s.g.locals):
		s.field.assay.draw_core(self,h,s,p)
		return
	var l=s.g.locals
	var r=s.reader
	var m:=p+Vector2(329,0)
	var a:=bundle(s)
	var n:int=a[1]
	var heading:=cargo(s)
	var desc:=""
	var status:=""
	var keys:=[]
	var restart:=true
	var full:=[]
	var icon:=m+Vector2.DOWN*190
	if where==PASS:
		heading="Боковой лаз"
		desc="По ту сторону кладки есть доступ к механизму. Смести скобу до золотой насечки и заклини боковой ход. Главную решётку это не откроет."
		for j in 3:
			var x:=icon+Vector2((j-1)*106,0)
			h.draw_rect(Rect2(x-Vector2(42,21),Vector2(84,42)),DIM)
			if j==2:h.draw_rect(Rect2(x-Vector2(42,21),Vector2(84,42)),h.GOLD,false,4.)
			if j==a[0]:h.gem(x,20,TURQUOISE)
		keys=[["left","Скобу влево"],["right","Скобу вправо"],["wedge","Заклинить"]]
	elif not access(s,l):
		var chest:bool=s.goal()[0]=="chest"
		desc="В ложном дне есть выдвижной ящик. К нему можно подобраться со стороны петель." if chest else "Боковая тяга скрыта за противовесом. До неё можно дотянуться через старый лаз."
		status="Прямой ход или обход через другую галерею?"
		keys=[["direct","Открыть сундук" if chest else "Поднять решётку"],["detour","Искать лаз"]]
		restart=false
	else:
		match family(s):
			HOUND:
				desc="Лаит    Она ждёт удара, когда видит руку. Дай ей обнюхать ладонь и на выдохе ослабь натяжение. Замок пока не трогай."
				if s.decision==0:desc="Из соседней камеры тянется рука. Покажи Гончей ладонь. С ещё одной парой рук можно дождаться выдоха сразу."
				if s.decision==1:desc="Покажи Гончей ладонь. В паузе перед выдохом присыпь клеймо Инферно золой. На выдохе ослабь цепь."
				status=["Вдох","Замерла","Выдох"][n%3]+("    ·    Коснулась ладони" if a[2]&1 else "    ·    Пятится")+("    ·    Зола" if a[2]&2 else "")
				if s.decision==1:full=["ash","Присыпать золой"]
				keys=[["offer","Раскрыть ладонь"],["breathe","Ждать"],["pull","Дать слабину"]]
			FANG:
				desc="На одном звене два углубления от клыков. Припороши золой и поверни излом вниз, чтобы снять слепок."
				status="Излом "+["вправо","вверх","влево","вниз"][n%4]+("    ·    Серый налёт" if a[2] else "    ·    Жар")
				keys=[["dust","Присыпать золой"],["turn","Повернуть"],["bite","Снять слепок"]]
			TENSION:
				desc="Подтягивай ворот по два зубца, отпускай по одному. Зажми скобу, когда штифт попадёт в золотой паз."
				for j in 8:
					var at:=icon+Vector2((j-3.5)*60,0)
					h.gem(at,18,TURQUOISE if j==n else DIM)
					if j==aim(s):h.draw_circle(at,24.,h.GOLD,false,3.,true)
				keys=[["draw","Натянуть"],["slip","Отпустить"],["stop","Зажать"]]
			CURRENT:
				desc="Первый клапан меняет окна I и II, второй — II и III. Последний меняет только III. Подай поток в отмеченные золотом окна."
				for j in 3:
					var at:=icon+Vector2((j-1)*139,0)
					h.draw_circle(at,21,TURQUOISE if n&(1<<j) else DIM)
					if (aim(s)+1)&(1<<j):h.draw_circle(at,27,h.GOLD,false,3.,true)
				keys=[["0","I"],["1","II"],["2","III"]]
				full=["flush","Пустить поток"]
			TAPS:
				desc="Тонкая пластина даёт короткий стук. Широкая гудит. Палец на струне оставляет паузу. Передай четыре сигнала по знакам на стене."
				for j in 4:
					var at:=icon+Vector2((j-1.5)*118,0)
					var width:float=[14.,63.,40.][stripe(s,j)]
					h.draw_rect(Rect2(at-Vector2(width*.5,11),Vector2(width,22)),TURQUOISE if j<n else h.GOLD,stripe(s,j)!=2,-1 if stripe(s,j)!=2 else 3)
				keys=[["0","Стук"],["1","Гул"],["2","Пауза"]]
			THREAD:
				desc="Распусти витки на вороте против часовой стрелки. Начни у красной пряжки и переходи к соседней петле."
				for j in 3:
					var at:=icon+Vector2.UP.rotated(j*TAU/3.)*41
					h.draw_circle(at,20.,TURQUOISE if posmod(starts(s)-j,3)<n else DIM)
					if j==starts(s):h.draw_circle(at,22.,RUST,false,3.,true)
					h.words(str(j+1),at,19,h.IVORY)
				keys=[["0","Петля 1"],["1","Петля 2"],["2","Петля 3"]]
			PRISM:
				desc="Поймай отблеск на золотую риску. Обод делает один шаг, зеркало переворачивает шкалу."
				for j in 6:
					var at:=icon+Vector2((j-2.5)*75,0)
					if j==aim(s):h.draw_circle(at,18.,h.GOLD,false,3.,true)
					h.gem(at,12,TURQUOISE if j==n else DIM)
				keys=[["rotate","Вращать"],["mirror","Отразить"],["focus","Свести луч"]]
			PAPER:
				desc="На старой описи остался край ярлыка. Прояви штрих графитом и посмотри лист на просвет. На каком обрывке совпадают оба знака?"
				var y:=starts(s)
				var line:=["/","—","\\"][y] as String
				status=("Штрих "+line if n&1 else "Штрих ?")+"    ·    "+("Знак "+str(1+(y+1)%3) if n&2 else "Знак ?")
				keys=[["soot","Графит"],["lamp","На просвет"]]
				var choices:=[line+"   "+str(1+(y+1)%3),line+"   "+str(1+y),["—","\\","/"][y]+"   "+str(1+(y+1)%3)]
				for j in 3:btn(h,m,j,3,["a","b","c"][j],choices[posmod(j-y,3)],351)
				restart=false
			CUSHION:
				desc="Замок пружинит. Доска над ним треснет, если поднимать без стяжки. Не затягивай ремни по хрупкой поверхности."
				if s.current()==83:desc="Внутри яйца шевелится наследник. Выстели ложе войлоком и закрепи ремни, прежде чем поднимать скорлупу."
				status=["Голые доски","Мягкое ложе","","Стяжка держит"][n%4]
				keys=[["pad","Подстелить"],["tie","Стянуть"],["lift","Приподнять"]]
			KEY:
				desc="Короткая бородка ключа попадает под один из четырёх зубцов. Переверни ключ или поверни на четверть."
				status="Зубец %d     ·     Прорезь %d"%[n+1,starts(s)+2]
				keys=[["flip","Перевернуть"],["wind","Повернуть"],["try","Вставить"]]
	r._fit(h,heading,m.x,m.y+42,586,h.HIGHLIGHT,h.TITLE,33)
	r._paragraph(h,desc,p+Vector2(42,71),574,82)
	if status!="":r._fit(h,status,m.x,m.y+192,585,TURQUOISE,h.BODY,23)
	for j in keys.size():btn(h,m,j,keys.size(),keys[j][0],keys[j][1])
	if restart:
		if full.is_empty():btn(h,m,0,1,"reset","Начать сначала",351)
		else:
			btn(h,m,0,2,"reset","Сначала",351)
			btn(h,m,1,2,full[0],full[1],351)
	r._fit(h,notice if notice!="" else "Можно уйти и продолжить здесь позже.",m.x,m.y+420,594,h.GOLD,h.BODY,21)
