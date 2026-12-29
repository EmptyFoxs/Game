extends RefCounted
const Menu=preload("res://saga/watch16.gd")
const STOPS:=[Vector2(-13,12),Vector2(-15,-10),Vector2(14,12),Vector2(9,-14)]
const LABELS:=["Оковы матери","Звонкие рёбра","Сеть перевозчиков","Слепок гнезда"]
const TITLES:=["Ответ матери","Знак перевозчика"]
const LORE:=["Оковы молчат. Костяная мать услышала свой зов. На площади Лаит раздал свистки, выточенные из обломков рёбер.","Путы сняты без шума. Лаит оставил у столба узел с меткой перевозчиков. В зверинец ещё ведёт тропа."]
const NOTES:=["Низкий","Средний","Высокий"]
var method:=-1
var value:=0
var ready:=false
var cut:=false

func reset():
	method=-1
	value=0
	ready=false
	cut=false

func write(cfg):
	cfg.set_value("saga","nest37",[method,value,ready,cut])

func read_save(s,cfg):
	if s.current()!=37 or s.receipt or s.field.step==0 or (s.field.bits&1)==0:return
	var data=cfg.get_value("saga","nest37",[])
	if data is Array and data.size()==4 and data[0] is int and data[0] in [0,1] and data[1] is int and data[1] in range(8) and data[2] is bool and data[3] is bool:
		method=data[0]
		value=clampi(data[1],0,3) if method==0 else data[1]
		ready=(value==3 if method==0 else data[2] and value==0)
		cut=data[3]

func begin(s):
	if s.g.wild.active:s.g.wild.refresh()
	s.g.note(hint(s),3.)

func echo(s)->String:return LORE[s.field.choice[37]]
func goal()->int:return 3 if ready else method+1

func near(s)->bool:
	var j:=goal()
	return s.field.nearby(s)==j and (s.field.bits&(1<<j))!=0

func hint(_s)->String:
	return ["Оковы к западу от дороги","Рёбра на северо-западе","Сети на юго-востоке","Гнездо у северной башни"][goal()]

func sequence(s)->Array:
	if s.answers[36]==0:return [2,1,0] if s.traces.get(36)==1 else [0,1,2]
	return [1,0,2] if s.traces.get(36)==1 else [2,0,1]

func opening(s)->int:return (3 if s.answers[36]==0 else 5)^int(s.traces.get(36)==1)

func visible(s,item:Dictionary,done:int)->bool:
	var j:int=item.mark
	if done<0 and j!=goal():return false
	if done>=0 and j not in [0,done+1,3]:return false
	var tone:=done if done>=0 else method
	var stamp:=hash([j,tone,done,value if done<0 else 0])
	if item.get("revision",-1)==stamp:return true
	item.revision=stamp
	item.title=TITLES[done] if done>=0 else LABELS[j]
	var root:Node3D=item.node
	var node=root.get_node_or_null("Relic")
	if not node:
		node=MeshInstance3D.new()
		node.name="Relic"
		root.add_child(node)
		node.material_override=s.g.wild.places._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.mesh=Art.new().build(j,tone,value if done<0 else 0)
	return true

func say(s)->String:
	match goal():
		0:return "Лаит   ·   Пленные назвали ту, что прикована. Это мать. Петь, как её дети, или снять путы, не разбудив?" if s.answers[36]==0 else "Лаит   ·   На печати с ящика знак зверинца. Можем снять путы или дать матери услышать детёнышей."
		1:return "Лаит   ·   Один звук на ребро. Повтори зов в том порядке, как дети стучали из клетки. Попробуй, даже если здесь тихо."
		2:return "Лаит   ·   Подними все три петли. Первый узел меняет I и III, второй I и II, последний только III."
	return "Лаит   ·   Кладка на самой высокой башне. Южная ниже западной, северная выше западной. Куда идти?"

func act(s,k:String):
	var f=s.field
	if k=="map":
		f.briar.preview(s)
		return
	if k=="battle":
		f.reset()
		s._locate()
		if s.g.wild.active:s.g.wild.refresh()
		s.g.save_game()
		return
	if not near(s) or s.g.wild.danger():return
	f.note=""
	match goal():
		0:
			if k not in ["song","net"]:return
			method=int(k=="net")
			value=opening(s) if method==1 else 0
		1:
			if k not in ["0","1","2"]:return
			if int(k)==sequence(s)[value]:
				value+=1
				if not s.g.muted:s.g.sound.play("chime")
			else:
				value=int(s.decision==0)
				f.note="Лаит повторил первый звук за тебя." if value else "Мать вздрогнула. Начни снова."
			ready=value==3
		2:
			if k in ["0","1","2"]:value^=[5,3,4][int(k)]
			if k=="cut" and not cut and s.decision==1 and value:
				value&=value-1
				cut=true
			if k=="lift":
				if value:f.note="Ещё держит петля. Подтяни узел."
				else:ready=true
		3:
			if k=="north":
				f.choice[37]=method
				f.reset()
				s.plaza.stages.erase(37)
				s._resolve()
				s.g.wild.refresh()
				return
			f.note="След тянется выше западной."
	s.g.wild.refresh()
	s.g.save_game()

func draw(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var text:="Мёртвые земли. Четыре звена цепи. Прикоснись к оковам возле дороги, чтобы найти след ауры."
	if not near(s):
		if method>=0:text="Иди по цепи к следующей отметке. Старый след на площади останется доступен, если выберешь обычный путь."
	elif s.g.wild.danger():text="Сначала оторвись от преследователей."
	else:
		text=say(s)
		match goal():
			0:
				Menu.button(h,m,"song","Ответить матери",-149,282)
				Menu.button(h,m,"net","Распутать сеть",149,282)
			1:
				var keys:=sequence(s)
				s.reader._fit(h,"%s  /  %s  /  %s    ·    %d/3"%[NOTES[keys[0]],NOTES[keys[1]],NOTES[keys[2]],value],m.x,m.y+209,584,s.reader.JADE,h.BODY,24)
				for n in 3:Menu.button(h,m,str(n),NOTES[n],(n-1)*193,186)
			2:
				for n in 3:Menu.button(h,m,str(n),["I","II","III"][n]+("  вниз" if value&(1<<n) else "  вверх"),(n-1)*193,186,211,bool(value&(1<<n)))
				if not cut and s.decision==1:Menu.button(h,m,"cut","Срезать петлю",-148,283,288)
				Menu.button(h,m,"lift","Снять сеть",148,278,288)
			3:
				for n in 3:Menu.button(h,m,["west","north","south"][n],["Западная","Северная","Южная"][n],(n-1)*193,186)
	s.reader._fit(h,hint(s),m.x,m.y+37,584,h.HIGHLIGHT,h.TITLE,30)
	s.reader._paragraph(h,text,p+Vector2(36,64),586,111)
	if s.field.note!="":s.reader._fit(h,s.field.note,m.x,m.y+365,575,h.GOLD,h.BODY,20)
	Menu.button(h,m,"resume","К герою",-204,177,411,false)
	if s.g.wild.active and not s.g.wild.danger():Menu.button(h,m,"map","К цели",-19,165,411)
	Menu.button(h,m,"battle","Обычный путь",187,213,411,false)

class Art extends "res://wild/places/atelier.gd":
	func arc(a:Vector3,b:Vector3,c:Vector3,tone:Color):
		var prev:=a
		for n in 11:
			var t:float=(n+1)/11.
			var at:=a.lerp(b,t).lerp(b.lerp(c,t),t)
			rod(prev,at,.115*(1.1-t),tone,STONE,7,.115*(1.-t))
			prev=at
	func build(j:int,way:int,n:int)->Mesh:
		rng.seed=1037+j
		var shade:=WATER_BLUE if way==0 else FIRE
		band(0,0,.0,.86,.07,STONE_GREY,STONE,16)
		if j==0:
			band(0,0,.16,.47,.5,IRON,METAL,14)
			band(0,0,.55,.5,.11,BRASS,METAL,14)
			for d in S:
				var x:float=.24*d
				arc(Vector3(x,.45,0),Vector3(d*1.47,1.97,-.47),Vector3(x,2.13,-.41),IVORY)
				jewel(x,.78,.19,.16,shade,GLASS)
			for k in 6:band(-1.34+k*.48,.63,.05,.18,.10,BRONZE,METAL,9)
		elif j==1:
			for i in 3:
				var x:float=-.65+i*.65
				for d in S:arc(Vector3(x,.19,0),Vector3(x,1.28+.59*i,d*1.03),Vector3(x,1.35+.42*i,d*.21),IVORY)
				jewel(x,.32,.08,.138,shade if i<n else BRASS,METAL)
		elif j==2:
			for d in S:rod(Vector3(.96*d,0,0),Vector3(.96*d,1.89,0),.071,OAK,WOOD,7)
			rod(Vector3(-1.18,1.74,0),Vector3(1.18,1.74,0),.078,OAK,WOOD,7)
			for i in 3:
				var x:float=(i-1)*.54
				var y:=.39 if n&(1<<i) else 1.1
				for d in S:rod(Vector3(x+.24*d,1.74,0),Vector3(x,y,.16),.041,BRONZE,METAL,6)
				jewel(x,y,.16,.157,FIRE if y<1. else WATER_BLUE,LIGHT)
		else:
			for k in 16:
				var a:=Vector2.from_angle(k*TAU/16.)
				var b:=Vector2.from_angle((k+5)*TAU/16.)
				rod(Vector3(a.x,.2+.03*k,a.y),Vector3(b.x,.2+.03*k,b.y),.091,BEAM,WOOD,6)
			for k in 3:
				var a:=Vector2.from_angle(k*TAU/3.)*.32
				jewel(a.x,.62,a.y,.275,shade,GLASS)
		return finish()
