extends RefCounted
## A watchman has repurposed one of the three signal windows. A short or
## long pulse is stored as a digit so a half-sent reply survives a save.
const FIRES=["pine","ash","oak"]
const SIGNS=["112","211","121","212","122","221"]
const POSTS=["Левое окно","Среднее окно","Правое окно"]

static func near(t,key:String)->bool:
	var id:="t_"+key
	if not t.w.active or t.w.sail() or t.g.hp<=0 or not t.w.objs.has(id):return false
	var site:Dictionary=t.w.objs[id]
	return t.active(id) and is_instance_valid(site.node) and site.node.is_visible_in_tree() and t.w.pos().distance_to(t.point(key))<=t.w.DIST

static func watching(t)->bool:
	return t.facts.get("smoke_watch",false)==true

static func window(t)->int:
	# A rescued boy or a recovered ledger supplies a different witness.
	return 0 if t.facts.has("boy") else (2 if t.facts.has("proof") else 1)

static func code(t)->String:
	return SIGNS[window(t)+(3 if t.facts.has("kept") else 0)]

static func slit(t)->int:
	var aperture=t.facts.get("smoke_slit",1)
	return aperture if aperture is int and aperture>=0 and aperture<3 else 1

static func reply(t)->String:
	var v=t.facts.get("smoke_reply","")
	if v is String and v.length()<=3 and v.replace("1","").replace("2","").is_empty():return v
	return ""

static func journal(t)->String:
	match t.facts.get("smoke_choice",""):
		"children":return "Дозор вывел детей. Их свист успокоит вожака."
		"wagon":return "Обоз дошёл. Возчики поделились рудой."
	return ""

static func text(t)->String:
	match t.here:
		"pine":
			var clue:String=["Савва вспомнил детей у левого окна.","Маленькие следы ведут к среднему окну.","В тетради писец обвёл правое окно."][window(t)]
			return clue+"\n\nПроверь заслонку. Дети подают три вспышки."
		"ash":
			return "Повтори сигнал. Узкая полоса означает короткую вспышку, широкая — длинную.\n\nЛишний знак можно стереть."
		"oak":
			return "С башни передали высоту колокольни. Внизу сгущается дым. До темноты дозор успеет пройти только одной дорогой.\n\nЗа школой ждут дети. У мельницы вязнет обоз с рудой. Куда послать дозор?"
	return ""

static func choices(t)->Array:
	match t.here:
		"pine":
			var opts:=[]
			if slit(t)>0:opts.append(["left34","Сдвинуть влево",""])
			if slit(t)<2:opts.append(["right34","Сдвинуть вправо",""])
			opts.append(["mark34","Запомнить отклик","Нужны три вспышки"])
			return opts
		"ash":
			var s:=reply(t)
			var opts:=[]
			if s.length()<3:
				opts.append(["short34","Короткая",""])
				opts.append(["long34","Длинная",""])
			if not s.is_empty():opts.append(["undo34","Убрать последнюю",""])
			if s.length()==3:opts.append(["send34","Передать дозору",""])
			return opts
		"oak":
			return [["children","К школе","Выучишь свист для вожака"],["wagon","К мельнице","Обоз отдаст 4 меры руды"]]
	return []

static func use(t,id:String):
	if id!=t._key():
		t.g.note("Здесь уже ответили" if FIRES.find(id)+1<t.steps[0] else t.land_brief(),2.6)
		return
	t._open(id)

static func choose(t,id:String):
	if t.here!=t._key() or not watching(t):
		t.back()
		return
	t.hint=""
	match id:
		"left34","right34":
			t.facts["smoke_slit"]=slit(t)+(1 if id=="right34" else -1)
		"mark34":
			if slit(t)!=window(t):
				t.hint="Это сторож. У него лишь две вспышки."
				t.g.hud.queue_redraw()
				return
			t.g.ring(t.point("pine"),2.,Color("efb458"),.65)
			t._part(0,2,175,[0,1,0,0,0,0],"Отклик записан. Иди к ясеню")
			return
		"short34","long34","undo34":
			var old:=reply(t)
			t.facts["smoke_reply"]=old.left(-1) if id=="undo34" else old+("1" if id=="short34" else "2")
		"send34":
			if reply(t)!=code(t):
				t.hint="Дозор молчит. Сравни полосы сверху и снизу."
				t.g.hud.queue_redraw()
				return
			t.g.ring(t.point("ash"),2.,Color("97e9d4"),.65)
			t._part(0,3,175,[0,1,0,0,0,0],"Дозор готов. Укажи дорогу у дуба")
			return
		"children","wagon":
			t.facts["smoke_choice"]=id
			t.g.ring(t.point("oak"),2.,Color("ffc266"),.7)
			var loot:=[0,1,0,0,0,0] if id=="children" else [4,1,0,0,0,0]
			t._part(0,4,175,loot,"Дети в безопасности. Ты выучил свист" if id=="children" else "Обоз на дороге. Руда ×4")
			return
	t.g.sound.play("rune")
	t._stamp()
	t.g.hud.zones.clear()
	t.g.hud.queue_redraw()

# The standard panel leaves a gap between the body and the chapter label.
# Show shape, position and duration together. No timing or audio required.
static func draw(h,t):
	var width:=minf(1410.,h.size.x-88.)
	var cw:=width*.57-84.
	var p:Vector2=h.size*.5+Vector2(-width*.5+42.,88.)
	var first:bool=t.here=="pine"
	for i in 2:
		var pos:=p+Vector2(0.,i*55.)
		var label:String=POSTS[slit(t)] if first else ("От детей" if i==0 else "Твой ответ")
		if first and i==1:label="Вспышки"
		var s:String=code(t) if not first or slit(t)==window(t) else "21"
		if not first and i==1:s=reply(t)
		var x:=cw*.43
		var cell:=(cw-x)/3.
		t.panel._fit(h,label,pos.x,pos.y,x-10.,h.IVORY,h.BODY,21,0.)
		for j in 3:
			var at:=pos+Vector2(x+cell*(j+.5),0.)
			var frame:=Rect2(at-Vector2(cell*.45,16.),Vector2(cell*.9,32.))
			h.draw_rect(frame,Color("071015"))
			if first and i==0:
				h.draw_rect(frame,Color("d5b277") if j==slit(t) else Color("415457"),false,2.)
				if j==slit(t):h.gem(at,9.,Color("ffe6ab"))
			elif j<s.length():
				var half:=cell*(.16 if s[j]=="1" else .37)
				h.draw_rect(Rect2(at-Vector2(half,8.),Vector2(half*2.,16.)),Color("ffd087") if i==0 or first else Color("89dcce"))
