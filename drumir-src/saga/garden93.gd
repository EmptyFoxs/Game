extends RefCounted

const ID:=93
const REGION:=32
const KEY:=372
const POT:=373
const SITES:=["garden93_bank","garden93_fence"]
const NAMES:=["Вымытая ямка у святилища","Проём в ограде"]
const FOUND:=["Ямку залило. Молодой корень нужно поднять на дренажную крошку.","У ограды сломана поперечина. Саженцы целы, но козы могут пройти к грядке."]
const AFTER:=["Саженец у подпорки","Заново сплетённая ограда"]
const REPORT:=["Умка посадила дерево на сухую крошку. На крайнем листе проступило клеймо Проклятого Дома.","Садовник починил ограду. На внутренней стороне калитки нашли клеймо Проклятого Дома."]
const POT_TITLE:="Пустой горшок"
const POT_AFTER:=["Политый дар","Проверенный корень"]
const POT_STORY:=["Под мягкой коркой появился росток. Паломник оставил чашу для тех, кому нечего принести.","Корень тянулся к дренажу. Умка сняла черепок, и вода стала уходить мимо молодых всходов."]

static func live(s)->bool:
	return s.current()==ID and s.active and not s.tracing and not s.oath and not s.receipt and not s.ready()

static func seen(s)->int:return s.witness.progress.get(KEY,0)&3

static func install(l):
	if l.region!=REGION or l.kind!="city" or not l.active:return
	var s=l.g.saga
	var signed:int=s.answers[ID] if s.answers.size()>ID else -1
	var taken:Array[Vector2]=[]
	for i in 2:
		var key:String=SITES[i]
		var stage:=int(bool(seen(s)&(1<<i))) if live(s) else (2 if signed==i else -1)
		var at:=Vector2.INF
		if l.sites.has(key):
			at=l.sites[key].pos
			if l.sites[key].stage==stage:
				taken.append(at)
				continue
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		if stage<0:continue
		if not at.is_finite():at=s.witness.Palms80.place(l,l.sites.landmark.pos,2*i,taken,SITES)
		taken.append(at)
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(at.x,0.,at.y)
		node.mesh=Art.new().build(i,stage)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		l.sites[key]={"key":key,"title":NAMES[i] if stage<2 else AFTER[i],"pos":at,"node":node,"stage":stage}

static func use(l,key:String)->bool:
	var i:=SITES.find(key)
	if i<0:return false
	var s=l.g.saga
	if l.sites[key].stage==2:
		l.g.note(REPORT[i],6.)
	elif live(s):
		s.witness.progress[KEY]=seen(s)|(1<<i)
		l.g.note(FOUND[i],5.)
		l.g.save_game()
		install(l)
	return true

static func survey(p,s,cmd:String):
	if cmd!="garden":return
	if seen(s)!=3:
		p.problem="Умка хочет сначала увидеть вымытую ямку и ограду."
	else:
		s.signal_event("landmark",REGION,"")
		p.decorate(s.g.locals)
		s.g.trail.speech.say(s.g.trail,"Садовник может оставить саженец или укрепить калитку. Решай, что сейчас нужнее.","Умка")
	s.g.hud.queue_redraw()

static func survey_hud(p,h,s,origin:Vector2):
	var m:=origin+Vector2(329,0)
	var r=s.reader
	var mask:=seen(s)
	r._fit(h,"Сад Йаванны",m.x,m.y+40,584,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Умка ждёт у входа. Пройди по саду, проверь мокрую землю и найди проём в ограде.",origin+Vector2(42,75),574,92)
	for i in 2:
		r._paragraph(h,FOUND[i] if mask&(1<<i) else NAMES[i]+" · ещё не осмотрено",origin+Vector2(42,179+72*i),572,68)
	p.button(h,m,"garden","Обсудить с Умкой",0,370,418,mask==3)
	r._fit(h,p.problem,m.x,m.y+427,579,h.GOLD,h.BODY,20)

static func needs_drain(s)->bool:
	return s.witness.history.get(s.witness.Fragment92.KEY,[18,"forge",0])[2]==1

static func tend(w,s,cmd:String):
	var state:int=w.progress.get(POT,0)&1
	w.notice=""
	if cmd=="soil":
		state=1
	elif cmd in ["water","drain"]:
		if state==0:w.notice="Сначала проверь корку над ростком."
		elif (cmd=="drain")==needs_drain(s):
			w.Night.close(w,s,int(needs_drain(s)))
			return
		else:w.notice="Росток пока не поднялся. Сверь, куда уходит влага."
	else:return
	w.progress[POT]=state
	s.g.save_game()
	s.g.hud.queue_redraw()

static func pot_hud(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var r=s.reader
	var seen_soil:bool=w.progress.get(POT,0)==1
	var clue:="Под коркой мокрая глина, сбоку дренаж закрыт черепком." if needs_drain(s) else "Под коркой сухо и виден росток. Сток открыт."
	r._fit(h,POT_TITLE,m.x,m.y+42,583,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Паломник оставил горшок у храмовой скамьи. Под сухой коркой мог остаться росток.",p+Vector2(42,72),575,101)
	r._paragraph(h,clue if seen_soil else "Корка цела. Что под ней, ещё не видно.",p+Vector2(42,181),573,85)
	w.button(h,m,"soil","Раздвинуть землю",0,285,405,seen_soil)
	w.button(h,m,"water","Полить",-146,365,273)
	w.button(h,m,"drain","Открыть сток",146,365,273)
	r._fit(h,w.notice,m.x,m.y+420,584,h.GOLD,h.BODY,20)

class Art extends "res://craft24/geometry.gd":
	func build(i:int,stage:int)->Mesh:
		rng.seed=930+i
		ashlar(Vector3(0.,.126,.0),Vector3(1.32,.25,1.08),.066,STONE_GREY,STONE)
		if i==1:
			for x:float in [-.56,.56]:rod(Vector3(x,.19,.10),Vector3(x,.96,.10),.057,BEAM,WOOD,9)
			for j in (4 if stage==2 else 2):
				var y:=.31+.15*j
				rod(Vector3(-.62,y,.12),Vector3(.62,y if stage==2 else y-.12,.10),.039,OAK,WOOD,8)
			if stage==2:jewel(.36,.59,.155,.088,BRASS,METAL)
		elif i==0 and stage<2:
			band(0.,0.,.263,.35,.022,Color("506470"),GLASS,16)
			for j in 6:stone(Vector3(cos(j*TAU/6.)*.44,.26,sin(j*TAU/6.)*.45),Vector3(.13,.15,.15),STONE_GREY,STONE,8,.02)
		else:
			var bed:=.37 if i==0 else .48
			if i==2:
				band(0.,0.,.28,.30,.26,Color("8c5543"),STONE,18)
				band(0.,0.,.49,.32,.073,Color("a17153"),STONE,18)
				band(0.,0.,.55,.28,.04,Color("635043"),STONE,16)
				if stage==1:ashlar(Vector3(.2,.541,.26),Vector3(.25,.04,.10),.02,STONE_GREY,STONE)
			for j in (3 if stage<0 else 6):
				var length:=.21+.072*j
				var angle:=j*TAU/6.+.40
				var origin:=Vector3(0.,bed,0.)
				var to:=origin+Vector3(cos(angle)*length*.36,length,sin(angle)*length*.36)
				rod(origin,to,.024,Color("60834a"),CLOTH,6)
				stone(to,Vector3(.08,.105,.051),Color("8ba151"),CLOTH,9,.01)
		return finish()
