extends RefCounted

const Tales=preload("res://bonds20/tales.gd")
const UI=preload("res://bonds20/panel.gd")
const Mantle=preload("res://bonds20/mantle.gd")
const FOCUS=["Ближний","На замахе","Стрелок"]
const DETAILS=["Сначала атакует ближайшего к тебе врага.","В первую очередь атакует врага на замахе.","Сначала атакует стрелков, затем ближайшего врага."]
const TOTAL=7
var g
var ui=UI.new()
var mantle=Mantle.new()
var arc=preload("res://frontier/aid.gd").new()
var picked:=6
var route:=[-1,-1,-1,-1,-1,-1,-1]
var steps:=[0,0,0,0,0,0,0]
var charge:=[0,0,0,0,0,0,0]
var focus:=[1,1,1,1,1,1,1]
# A companion who has left remains in the roster. 1 = absent, 2 = will talk.
var away:=[0,0,0,0,0,0,0]
var page:="story"
var note:=""

func setup(game):g=game

func fresh():
	close()
	route.fill(-1)
	steps.fill(0)
	charge.fill(0)
	focus.fill(1)
	away.fill(0)
	picked=6
	note=""
	page="story"

func _load_int(cfg,key:String,i:int,limit:int,initial:=0)->int:
	var a=cfg.get_value("retinue",key,[])
	if a is Array and a.size()>i and a[i] is int and a[i]>=0 and a[i]<=limit:return a[i]
	return initial

func read_save(cfg):
	var m=g.retinue
	for i in TOTAL:
		if not m.owned(i):continue
		focus[i]=_load_int(cfg,"focus20",i,2,1)
		route[i]=_load_int(cfg,"oath20",i,1,-1)
		away[i]=_load_int(cfg,"away20",i,2)
		if away[i] and m.active==i:m.active=-1
		if route[i]<0:continue
		steps[i]=_load_int(cfg,"trial20",i,goal(i))
		if evolved(i):charge[i]=_load_int(cfg,"pulse20",i,interval(i)-1)

func write(cfg):
	var data:={"focus20":focus,"oath20":route,"away20":away,"trial20":steps,"pulse20":charge}
	for key in data:cfg.set_value("retinue",key,data[key].duplicate())

func open():
	if not g.has_save or g.hp<=0. or g.arena14.active or g.hunts14.active:return
	var m=g.retinue
	picked=m.active if m.active>=0 else (m.picked if m.owned(m.picked) or m.essence(m.picked) else 6)
	if g.page=="ret15":picked=m.picked
	elif m.active<0 and away.has(2):picked=away.find(2)
	elif m.active<0 and away.has(1):picked=away.find(1)
	_select(picked)
	g.panel("bonds20")

func _select(i:int):
	picked=i
	page="story"
	note=""
	ui.preview(self)

func close():ui.close()
func draw(h):ui.draw(self,h)
func summary()->String:
	var n:=0
	for i in TOTAL:n+=int(evolved(i))
	if away.has(2):return "Можно помириться"
	if away.has(1):return "Верни доверие"
	return "Эволюция   %d / 7"%n

func tale(i:int)->Dictionary:return Tales.TALES[i]
func path(i:int)->Array:return tale(i).paths[route[i]] if route[i]>=0 else []
func goal(i:int)->int:return path(i)[2] if route[i]>=0 else 0
func done(i:int)->bool:return route[i]>=0 and steps[i]>=goal(i)
func evolved(i:int)->bool:return done(i) and g.retinue.rank(i)>=2
func interval(i:int)->int:return 2 if route[i]==0 else 3
func can_join(i:int)->bool:return i>=0 and i<TOTAL and away[i]==0

func _commit(msg:String):
	note=msg
	g.save_game()
	g.hud.queue_redraw()

func _depart(i:int,reset:bool):
	var m=g.retinue
	if m.active==i:m._change(-1)
	away[i]=1
	charge[i]=0
	if reset:
		steps[i]=0
		route[i]=-1
	m.picked=i
	g.sound.play("chime")

func act(id:String)->bool:
	if not id.begins_with("bonds20:"):return false
	if g.page!="bonds20" or not g.has_save or g.hp<=0.:return true
	var m=g.retinue
	var i:=picked
	var suffix:=":"+str(i)
	note=""
	if id=="bonds20:prev" or id=="bonds20:next":
		_select(posmod(i+(-1 if id.ends_with("prev") else 1),TOTAL))
	elif id=="bonds20:retinue":
		m.command("ret15_open")
		if g.page=="ret15":m.picked=i
	elif id in ["bonds20:story","bonds20:orders","bonds20:stay"]:
		page="orders" if id=="bonds20:orders" else "story"
	elif m.owned(i):
		if away[i]>0:
			if id=="bonds20:mend"+suffix and away[i]==2:
				away[i]=0
				_select(i)
				_commit("Мир заключён. Позови спутника из лагеря, когда будешь готов.")
		elif page=="orders":
			for j in 3:
				if id=="bonds20:focus%d"%j+suffix:
					focus[i]=j
					_commit(DETAILS[j])
				elif id=="bonds20:order%d"%j+suffix:
					m.issue(i,j)
					note=m.note
		elif page=="break" and id=="bonds20:leave"+suffix and route[i]>=0:
			_depart(i,true)
			_select(i)
			_commit("Верни доверие. Уровень и снаряжение сохранены.")
		elif page=="story":
			if id=="bonds20:break"+suffix and route[i]>=0:page="break"
			elif route[i]<0 and id in ["bonds20:choose0"+suffix,"bonds20:choose1"+suffix]:
				route[i]=0 if id=="bonds20:choose0"+suffix else 1
				# Dens are permanent, including on an imported 0.19 hero.
				if i==m.BEAR and route[i]==0 and not m.trail.dens.is_empty():
					steps[i]=1
					if m.active==i and evolved(i):awaken(i)
				_select(i)
				_commit("Обещание дано. Путешествуйте вместе, чтобы выполнить его.")
	g.hud.queue_redraw()
	return true

func event(kind:String,detail:String):
	if kind=="gather" or kind=="boss":
		for j in TOTAL:
			if away[j]==1:
				away[j]=2
				g.note(g.retinue.label(j)+" ждёт разговора. Открой «Узы».",3.)
	var i:int=g.retinue.active
	if i<0 or g.retinue._hidden():return
	# A protector cannot overlook an attack on a civilian caravan.
	if kind=="caravan" and detail=="raid" and route[i]==0:
		_depart(i,false)
		# The caravan ledger writes its own notice after dispatch.
		g.floating.append({"p":g.xz(g.hero.position),"text":g.retinue.label(i)+" ушёл после налёта","life":2.8,"color":Mantle.TINT[1]})
		return
	if kind in ["gather","den","chest"]:progress(kind)

func progress(kind:String):
	var i:int=g.retinue.active
	if i<0 or route[i]<0 or done(i) or kind!=path(i)[1]:return
	steps[i]+=1
	if evolved(i):awaken(i)
	elif is_instance_valid(g.retinue.actor):
		g.floating.append({"p":g.xz(g.retinue.actor.position),"text":tale(i).title+"  %d/%d"%[steps[i],goal(i)],"life":1.5,"color":g.hud.GOLD})

func awaken(i:int):
	if is_instance_valid(g.retinue.actor):
		dress(g.retinue.actor,i)
		var p:Vector2=g.xz(g.retinue.actor.position)
		g.ring(p,1.75,Mantle.TINT[route[i]],.93)
		g.floating.append({"p":p,"text":path(i)[3],"life":2.35,"color":g.hud.HIGHLIGHT})
	g.sound.play("crystal")

func dress(actor,i:int):
	if evolved(i):mantle.dress(actor,i==6,route[i])

func priority(f:Dictionary)->int:
	match focus[g.retinue.active]:
		1:return int(f.wind>0.)
		2:return int(f.kind=="archer")
	return 0

func _pulse(i:int,branch:int,dest:Vector2)->bool:
	if not evolved(i) or route[i]!=branch:return false
	charge[i]+=1
	if charge[i]<interval(i):return false
	charge[i]=0
	var m=g.retinue
	var c:Color=Mantle.TINT[branch]
	arc.show(m.actor,m.actor.position+Vector3.UP,g.floor_pos(dest,1.),c,branch==0)
	g.ring(dest,.96,c,.46)
	g.floating.append({"p":dest+Vector2(0,-.55),"text":path(i)[3],"life":1.31,"color":c})
	# Both members of the optional hunting party respond to the same signal.
	var party=g.frontier.party
	for k in 2:
		if party.slots[k]>=0:party.locks[k]=maxf(0.,party.locks[k]-.8)
	return true

func _roar(center:Vector2):
	g.ring(center,3.,Color("ffd589"),.52)
	for f in g.foes:
		if not g.retinue._viable(f):continue
		var q:Vector2=g.xz(f.node.position)
		if q.distance_squared_to(center)>9. or not g.retinue.line(center,q,.04):continue
		g.motion.load_guard(f,.35)

func shield(amount:float)->int:
	var i:int=g.retinue.active
	var hero:Vector2=g.xz(g.hero.position)
	if not _pulse(i,0,hero):return 0
	match i:
		0:g.retinue.ward=maxf(0.,g.retinue.ward-1.4)
		1:g.mana=minf(g.max_mana,g.mana+9.)
		2:return roundi(amount*.20)
		3:g.cooldown[3]=maxf(0.,g.cooldown[3]-2.)
		4:_roar(hero)
		5:g.hp=minf(g.max_hp,g.hp+.06*g.max_hp)
		6:
			g.hp=minf(g.max_hp,g.hp+.04*g.max_hp)
			g.mana=minf(g.max_mana,g.mana+4.)
	return 0

# Extra guard pressure is applied AFTER the companion's actual damage.
# Otherwise the same hit consumes the breach intended for the player's combo.
func power(f:Dictionary,amount:float,distance:float)->float:
	var i:int=g.retinue.active
	if not _pulse(i,1,g.xz(f.node.position)):return amount
	match i:
		0,2,6:f.pact_impact=i
		1:return amount*(2. if distance>=4. else 1.35)
		3:
			g.cooldown[2]=maxf(0.,g.cooldown[2]-.8)
			return amount*2.
		4:return amount*(2.2 if f.hp<f.maximum*.5 else 1.4)
		5:
			g.mana=minf(g.max_mana,g.mana+6.)
			return amount*1.45
	return amount*1.6 if i==6 else amount

func landed(f:Dictionary,distance:float,wounded:bool):
	var effect:int=f.get("pact_impact",-1)
	f.erase("pact_impact")
	if effect==6:_roar(g.xz(f.node.position))
	if not f.dead:
		if effect==0:g.motion.load_guard(f,.55)
		if effect==2:
			if f.kind=="boss":g.motion.load_guard(f,.45)
			else:
				f.wind=0.
				f.stun=maxf(f.stun,.8)
	if distance>=4.:progress("long")
	if wounded:progress("wounded")
	var i:int=g.retinue.active
	if i>=0 and route[i]>=0 and path(i)[1]=="duel" and not done(i) and (f.get("pact_seen",0)&(1<<i))==0:
		f.pact_seen=f.get("pact_seen",0)|(1<<i)
		progress("duel")
