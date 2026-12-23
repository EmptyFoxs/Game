extends "res://wild/tales/panel.gd"

# One entry per pattern AND tier. Upgrading never erases a lower tier.
# The hammer is a preview until the third strike. Spending, equipping and
# saving are one transaction, also when tempering the same piece again.
const TITLES=["Натиск","Оплот","Странник"]
const TONES=[Color("ffae73"),Color("8bcdf4"),Color("8ae0b9")]
const FEES=[8,28,68]
const LEVEL=[3,18,45]
const FIELD=[0,6,18]
const RECIPE=[["stone","bark","braid"],["ember","mail","wind"],["thunder","wall","sail"]]
const GROUND=[1,4,2,9,3,6,21]
const SLOT_COUNT=36
const Track=preload("res://journal/tracker.gd")
var cuts:=[]
var best:=[]
var practice:=[]
var order:=[]
var opened:=false
var inscribing:=false
var striking:=false
var choice:=0
var marks:=0
var hits:=0
var clock:=0.
var notice:=""

func _init():fresh()

func fresh():
	cuts.resize(SLOT_COUNT)
	best.resize(SLOT_COUNT)
	practice.resize(SLOT_COUNT)
	cuts.fill(-1)
	best.fill(false)
	practice.fill(0)
	order.clear()
	close()

func close():
	opened=false
	inscribing=false
	striking=false
	choice=0
	notice=""
	marks=0
	hits=0
	clock=0.

func write(cfg):
	for k in ["cuts","practice","best","order"]:cfg.set_value("forge17",k,get(k).duplicate())

func read_save(cfg,e):
	fresh()
	for key in ["cuts","best","practice"]:
		var a=cfg.get_value("forge17",key,[])
		if a is Array and a.size()==SLOT_COUNT:
			for i in SLOT_COUNT:
				if e.made[i/3]<i%3+1:continue
				if key=="cuts" and a[i] is int:cuts[i]=clampi(a[i],-1,2)
				if key=="best" and a[i] is bool and cuts[i]>=0:best[i]=a[i]
				if key=="practice" and a[i] is int:practice[i]=clampi(a[i],0,18)
	var plan=cfg.get_value("forge17","order",[])
	if plan is Array and plan.size()==4:
		for i in 4:
			if not plan[i] is int or plan[i]<0 or plan[i]>[3,2,3,2][i]:return
		if plan[2]>0:order=plan.duplicate()

func index(e)->int:return e.design(e.slot,e.pattern)*3+e.tier-1

func gain(e,kind:String,region:=-1,detail:=""):
	if kind=="boss" and detail=="dungeon":e.runes.victory(e,region)
	if kind not in ["kill","gather"]:return
	for s in 4:
		var id:int=e.worn[s]
		if id<=0 or e.rank_of(id)>=3:continue
		var j:int=e.design(s,e.line(id))*3+e.rank_of(id)-1
		practice[j]=mini(FIELD[e.rank_of(id)],practice[j]+1)

func bonus(t:int,cut:int,perfect:bool)->Array:
	match cut:
		0:return [t+int(perfect),0,0,0]
		1:return [0,ceili(t*.5),4*t+int(perfect)*4,0]
		2:return [0,0,2*t,t+1+int(perfect)]
	return [0,0,0,0]

func effect(t:int,cut:int,perfect:=false)->String:
	var a:=bonus(t,cut,perfect)
	match cut:
		0:return "+%d%% урона"%a[0]
		1:return "+%d%% защиты  ·  +%d здоровья"%[a[1],a[2]]
		2:return "+%d%% бега  ·  +%d здоровья"%[a[3],a[2]]
	return ""

func begin(e):
	close()
	opened=true
	choice=maxi(0,cuts[index(e)])
	if not order.is_empty() and order.slice(0,3)==[e.slot,e.pattern,e.tier]:choice=order[3]

func price(e,t:int,again:bool)->int:
	var sale:=.15 if e.g.guild17.learned[1] else 0.
	var estate=e.g.estate17
	if estate.rank(2)>0 and estate.here():sale+=estate.rank(2)*.05
	return ceili(FEES[t-1]*(.5 if again else 1.)*(1.-sale))

func raw(e,s:int,p:int,t:int,again:bool)->Dictionary:
	var ingredients:Array=e.PARTS[e.design(s,p)]
	if again:return {4:t,0:2*t}
	var recipe:={ingredients[0]:[5,10,18][t-1],ingredients[1]:([1,3,5] if p==2 else [3,6,10])[t-1]}
	if t>1:recipe[4]=[0,3,6][t-1]
	if t==3:recipe[5]=3
	return recipe

func _bill(e,s:int,p:int,t:int,kind:int)->Dictionary:
	var idx:int=e.design(s,p)*3+t-1
	var again:bool=e.made[e.design(s,p)]>=t
	var cost:=raw(e,s,p,t,again)
	var part:String=RECIPE[t-1][kind]
	var fee:=price(e,t,again)
	var g=e.g
	var fail:=""
	var area:=-1
	var need:=-1
	var field:int=practice[idx-1] if t>1 else 0
	if not again and e.made[e.design(s,p)]!=t-1:fail="Сначала изготовь предыдущую ступень."
	elif g.town.level()<LEVEL[t-1]:fail="Нужен уровень героя %d"%LEVEL[t-1]
	elif not again and field<FIELD[t-1]:
		fail="Надень %s и побеждай врагов или собирай сырьё   ·   %d / %d"%[e.item_name(s,p*3+t-1),field,FIELD[t-1]]
		area=[1,4,2,9][s]
	elif e.g.paths.swap_lock>0 or g.tracker._danger():fail="Заверши бой и подожди четыре секунды."
	elif g.town.data.silver<fee:fail="Нужно ещё %d серебра"%[fee-g.town.data.silver]
	else:
		for k in cost:
			if e.stock(k)<cost[k]:
				area=GROUND[k]
				need=k
				fail="Нужно ещё %d  ·  %s  ·  %s"%[cost[k]-e.stock(k),e.label(k),g.wild.hub_name(area)]
				break
		if fail=="" and g.crafting.stock(part)<1:fail="Нужна заготовка  ·  "+g.crafting.title(part)
	return {"fee":fee,"part":part,"cost":cost,"idx":idx,"again":again,"field":field,"fail":fail,"area":area,"need":need}

func bill(e)->Dictionary:return _bill(e,e.slot,e.pattern,e.tier,choice)

func objective(e)->Dictionary:
	if e.runes.marked>=0:return e.runes.objective(e)
	if order.is_empty():
		return {"title":"Кузница","goal":"Выбери чертёж","detail":"Открой мастерскую. Выбери предмет, ступень и закалку. Закрепи заказ, чтобы увидеть, где искать материал.","point":null,"allow":false}
	var item:=_bill(e,order[0],order[1],order[2],order[3])
	var g=e.g
	var dest=null
	var title:String=e.item_name(order[0],3*order[1]+order[2])
	var brief:String=item.fail
	if item.area>=0:
		dest=g.wild.center(item.area)+g.wild.START
		if item.need>=0:dest=g.guild17.deposit(item.area,item.need)
	var detail:String=brief
	if item.need>=0:brief="Добыть  ·  "+e.label(item.need)
	elif item.area>=0:brief="Полевой опыт   %d / %d"%[item.field,FIELD[order[2]-1]]
	if brief.is_empty():brief="Всё готово к ковке"
	return {"title":title,"goal":brief,"detail":("%s   ·   %s. Нужно %d серебра и «%s». "%[TITLES[order[3]],effect(order[2],order[3]),item.fee,g.crafting.title(item.part)])+detail,"point":dest}

func from_log(e):
	e.g.gear_return="tracker"
	e.g.panel("workshop")
	e.open()
	if e.runes.marked>=0:
		e.runes.open(e)
		return
	if order.is_empty():return
	e._select(order[0])
	e.pattern=order[1]
	e.tier=order[2]
	e._mirror.show_gear(e.g,e._models,e.preview())
	begin(e)

func move(dt:float):
	if opened and striking:clock+=dt

func cursor()->float:return .5-.5*cos(clock*2.4)
func center(e)->float:return [.26,.71,.46,.62,.35,.76][(index(e)+choice+hits*2)%6]
func width(e)->float:return [.145,.12,.10][e.tier-1]

func _commit(e):
	var b:=bill(e)
	striking=false
	if b.fail!="":
		notice=b.fail
		return
	var g=e.g
	var j:int=b.idx
	for k in b.cost:
		if k==e.PEARL:e.pearls-=b.cost[k]
		else:e.materials[k]-=b.cost[k]
	g.town.data.silver-=b.fee
	g.crafting._change(b.part,-1)
	if g.bag.belt==b.part and not g.crafting.stock(b.part):g.bag.belt=""
	cuts[j]=choice
	best[j]=marks==3 or best[j]
	if not b.again:
		e.made[e.design(e.slot,e.pattern)]=e.tier
		g.emit_event("craft",g.locals.area(),str(e.slot))
	if order.slice(0,3)==[e.slot,e.pattern,e.tier]:
		order.clear()
		if e.runes.marked<0 and g.tracker.pin==Track.Pin.FORGE17:g.tracker.pin=Track.Pin.AUTO
	e.notice=TITLES[choice]+"   ·   "+effect(e.tier,choice,best[j])+("   ·   Клеймо мастера" if best[j] else "")
	e._change(e.choice())
	g.sound.play("rune")
	close()

func command(e,cmd:String):
	if cmd=="gear_back":
		close()
		return
	if not opened:return
	if inscribing:
		e.runes.command(e,cmd)
		return
	if striking:
		if cmd=="gear_hit":
			if hits>=3:return
			if absf(cursor()-center(e))<=width(e):
				marks+=1
				e.g.sound.play("loot")
			else:e.g.sound.play("hit")
			hits+=1
			if hits==3:_commit(e)
		return
	notice=""
	match cmd:
		"gear_cut0","gear_cut1","gear_cut2":choice=int(cmd.right(1))
		"gear_part":e.g.crafting.open(RECIPE[e.tier-1][choice])
		"gear_order":
			e.runes.marked=-1
			order=[e.slot,e.pattern,e.tier,choice]
			var t=e.g.tracker
			e.close()
			t._select(Track.Pin.FORGE17)
			t._pin()
			t.open()
		"gear_start":
			var b:=bill(e)
			if b.fail!="":notice=b.fail
			elif b.again and cuts[b.idx]==choice and best[b.idx]:notice="Это клеймо уже идеально."
			else:
				striking=true
				marks=0
				hits=0
				clock=0.

func paint(h,e):
	if inscribing:
		e.runes.paint(h,e)
		return
	var g=e.g
	var o:Vector2=((h.size-Vector2(1176,654))*.5).round()
	var b:=bill(e)
	var tint:Color=TONES[choice]
	h.grad(Rect2(Vector2.ZERO,h.size),Color("22222a"),Color("0a1118"),true)
	h.draw_texture_rect(h.leather,Rect2(Vector2.ZERO,h.size),true,Color(.7,.56,.48,.16))
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	_fit(h,("Перековка   ·   " if b.again else "Кузница   ·   ")+e.item_name(e.slot,e.choice()),o.x+2,o.y+34,814,h.IVORY,h.TITLE,41,0.)
	_fit(h,"Ур. %d   ·   %d серебра"%[g.town.level(),g.town.data.silver],o.x+1174,o.y+36,345,h.GOLD,h.BODY,22,1.)
	for i in 3:
		var c:Color=TONES[i]
		var p:=o+Vector2(i*396,83)
		var r:=Rect2(p,Vector2(383,116))
		if not striking:h.zones["gear_cut"+str(i)]=r
		h.draw_colored_polygon(h.bevel(r,10),Color(c,.18 if i==choice else .035))
		h.rim(r,10,c if choice==i else h.BRASS,Color(c,.35))
		g.crafting.icon(h,RECIPE[e.tier-1][i],p+Vector2(46,57),33.)
		_fit(h,TITLES[i]+("   ◆" if cuts[b.idx]==i else ""),p.x+92,p.y+36,278,c,h.TITLE,31,0.)
		_fit(h,effect(e.tier,i,best[b.idx]),p.x+92,p.y+79,272,h.IVORY,h.BODY,20,0.)
	if striking:
		_heat(h,e,o,tint)
		return
	var x:=o+Vector2(3,246)
	_fit(h,"Сырьё и заготовка",x.x,x.y,490,tint,h.TITLE,33,0.)
	h.draw_line(o+Vector2(573,235),o+Vector2(573,485),h.BRASS,1.)
	var j:=0
	for k in b.cost:
		var p:=x+Vector2((j%2)*275,60+62*(j>>1))
		e._panel._resource(h,p+Vector2(20,0),k)
		_fit(h,e.label(k),p.x+49,p.y,122,h.IVORY,h.BODY,21,0.)
		_fit(h,"%d/%d"%[e.stock(k),b.cost[k]],p.x+255,p.y,83,MIST if e.stock(k)>=b.cost[k] else Color("ffa782"),h.BODY,21,1.)
		j+=1
	var have:int=g.crafting.stock(b.part)
	g.crafting.icon(h,b.part,x+Vector2(28,198),27)
	_fit(h,"%s   ·   %d/1"%[g.crafting.title(b.part),have],x.x+80,x.y+198,447,MIST if have else Color("ffa782"),h.BODY,24,0.)
	x=o+Vector2(614,246)
	_fit(h,"Условия ковки",x.x,x.y,524,tint,h.TITLE,33,0.)
	_fit(h,"Ур. %d    ·    %d серебра    ·    %s"%[LEVEL[e.tier-1],b.fee,TITLES[choice]],x.x,x.y+56,540,h.IVORY,h.BODY,22,0.)
	var work:="Предыдущая вещь не требуется"
	if b.again:work="Готовое клеймо можно заменить"
	elif e.tier>1:work="Полевой опыт   ·   %d / %d"%[b.field,FIELD[e.tier-1]]
	_fit(h,work,x.x,x.y+103,540,h.IVORY,h.BODY,21,0.)
	_paragraph(h,"Три точных удара дадут клеймо мастера. Промах не повредит вещи. Оплата после третьего удара.",x+Vector2(0,144),538,101)
	var hint:String=b.fail if b.fail!="" else "Всё готово. После закалки предмет будет надет."
	if notice!="":hint=notice
	_fit(h,hint,o.x+588,o.y+540,1165,tint,h.BODY,23)
	h.button("gear_back","Назад",o+Vector2(103,619),204,false,66)
	h.button("gear_order","В журнал",o+Vector2(345,619),242,false,66)
	h.button("gear_part","К заготовке",o+Vector2(622,619),274,false,66)
	h.button("gear_start","Начать ковку" if b.fail=="" else "Проверить условия",o+Vector2(980,619),390,b.fail=="",66)

func _heat(h,e,o:Vector2,c:Color):
	var left:=o+Vector2(92,351)
	var span:=992.
	var pos:=left+Vector2(cursor()*span,0)
	var aim:=left+Vector2(center(e)*span,0)
	h.words("Удар %d из 3     ·     Точно   %d"%[hits+1,marks],o+Vector2(588,261),36,c,h.TITLE)
	h.grad(Rect2(left-Vector2(0,17),Vector2(span,34)),Color("651f18"),Color("e7883b"))
	for i in 21:
		var p:=left+Vector2(span*i*.05,0)
		h.draw_line(p-Vector2(0,17),p-Vector2(0,8),h.GOLD,2.)
	var w:=width(e)*span
	h.draw_rect(Rect2(aim-Vector2(w,23),Vector2(w*2,46)),Color("69c3a1"))
	h.draw_line(pos-Vector2(0,41),pos+Vector2(0,41),h.IVORY,5.)
	h.gem(pos+Vector2(0,-42),10,h.IVORY)
	h.words("Нажми «Удар», когда бегунок окажется в зелёной зоне.",o+Vector2(588,438),23,h.IVORY)
	h.button("gear_hit","Удар",o+Vector2(588,531),490,true,91)
	h.button("gear_back","Отмена",o+Vector2(105,619),206,false,66)
	_fit(h,"При отмене материалы останутся у тебя.",o.x+1173,o.y+618,880,MIST,h.BODY,21,1.)
