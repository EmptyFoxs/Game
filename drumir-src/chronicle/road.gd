extends RefCounted
# Each branch has a moving frontier. Reserve its footprints before generating
# trees, but create a model only for the currently visible step.
const CONTACT=[Vector2(6,15),Vector2(16,5),Vector2(10,-15),Vector2(-16,-9)]
const ENTRY=[Vector2(15,10),Vector2(15,-13),Vector2(-13,-14),Vector2(-14,11)]
const UNLOCK=[0,4,12,20]
const Journal=preload("res://chronicle/journal.gd")
const Story=preload("res://chronicle/story.gd")
var _owner:WeakRef
var t:
	get:return _owner.get_ref()
	set(value):_owner=weakref(value)
var views:=preload("res://chronicle/approach34.gd").new()
var agreed:=false
var ingress:=Vector2.INF

func unlocked(i:int)->bool:
	if i<0 or i>=4:return false
	var old:Dictionary=t.records.get(i,{})
	return i==t.route or t.progress(0)>=UNLOCK[i] or t.progress(i)>0 or old.get("agreed",false) or int(old.get("part",0))>0 or old.get("continue",false)

func next_route()->int:
	for j in range(1,4):
		var i:int=(t.route+j)%4
		if unlocked(i) and t.progress(i)<t.ENDS[i]-t.STARTS[i]:return i
	return t.route

func guard()->bool:return t.index==0 and not agreed
func key(n:int,brief:bool)->String:return ("witness" if brief else "passage")+str(n)
func anchors(i:int,c:Vector2,spec:Array,things:Array):
	if i>=12:return
	for j in 4:
		var n:=4*i+j
		for brief in [true,false]:
			if n==0 and brief:continue
			var off:Vector2=CONTACT[j] if brief else ENTRY[j]
			var role:String=Story.JOURNEYS[n].npc
			spec.append(off)
			things.append({"key":key(n,brief),"kind":"road18","idx":n,"brief":brief,
				"title":("Весть · "+Journal.NPC[role]) if brief else views.LANDMARKS[n],
				"model":role,"pos":c+off})

func marker()->String:
	if t.mines.active(t):return t.mines.room.marker()
	if t.copper.active(t):return t.copper.marker(t)
	if t.weigh.active(t):return t.weigh.marker(t)
	return t.rescue.KEYS[t.rescue.stage] if t.rescue.active(t) else key(t.index,not agreed)

func visible(item)->bool:
	var copper=t.copper
	copper.art.revisit(item,t)
	t.court.art.revisit(item,t)
	t.mines.mark(t,item)
	if t.mines.visible(t,item):return true
	if t.mines.active(t):return false
	if t.court.active(t) and item.key==t.court.TOLL:
		t.court.art.sync(item,t)
		return true
	t.court.art.restore(item)
	if t.court.active(t):return false
	if copper.active(t) and item.key==marker():
		copper.art.sync(item,t)
		return true
	copper.art.restore(item)
	if copper.active(t):return false
	var scale=t.weigh
	if scale.active(t) and item.key==marker():
		scale.scenery.sync(item,t,false)
		return true
	if scale.trace and t.index==2 and not agreed and item.key=="witness2":
		scale.scenery.sync(item,t,true)
		return true
	scale.scenery.restore(item)
	if scale.active(t):return false
	var tracking:bool=t.rescue.active(t)
	if tracking and item.key==marker():
		if not item.has("original34"):
			item.original34=item.title
			t.rescue.decorate(item,t)
		item.title=t.rescue.title()
		return true
	if item.has("original34"):t.rescue.restore(item)
	if tracking:return false
	return t.index<t.limit() and item.idx==t.index and item.brief!=agreed

func point():
	if t.index>=t.limit():return null
	var c:Vector2=t.g.wild.center(t.index/4)
	if guard():return c
	if t.mines.active(t):
		var id:=marker()
		return c+(CONTACT if id.begins_with("witness") else ENTRY)[int(id.trim_prefix("passage").trim_prefix("witness"))%4]
	if t.weigh.active(t) or t.copper.active(t):
		var id:=marker()
		return c+(CONTACT if id.begins_with("witness") else ENTRY)[int(id.right(1))]
	if t.rescue.active(t):
		var i:int=t.rescue.stage
		return c+([Vector2.ZERO,ENTRY[1],CONTACT[2],ENTRY[0],CONTACT[1],ENTRY[0]][i])
	return c+(ENTRY if agreed else CONTACT)[t.index%4]

func near()->bool:
	var g=t.g
	if t.index>=t.limit() or g.hp<=0:return false
	if guard():return g.in_city and g.xz(g.hero.position).distance_to(g.town.SPOTS.guard)<=1.92
	var w=g.wild
	var id:=marker()
	return w.active and w.objs.has(id) and visible(w.objs[id]) and w.pos().distance_to(point())<=w.DIST

func goal()->String:
	var g=t.g
	if t.index>=t.limit():return "Путь пройден"
	if t.resume_trail:return "Продолжить с привала"
	if g.locals.active:return "Доберись до выхода"
	if guard():return "Страж · Восточные ворота" if g.in_city else "Войди в Ясный город"
	if g.in_city:return "За Восточные ворота"
	if t.rescue.active(t):return t.rescue.title()
	if t.weigh.active(t):return t.weigh.title(t)
	if t.copper.active(t):return t.copper.title(t)
	if t.court.active(t):return t.court.title(t)
	if t.mines.active(t):return t.mines.room.title(t)
	if near():return label()
	return (views.LANDMARKS[t.index] if agreed else Journal.NPC[Story.JOURNEYS[t.index].npc])+" · "+g.wild.hub_name(t.index/4)

func label()->String:
	if t.parent_page=="title":return "К герою"
	if near():
		if t.rescue.active(t):return t.rescue.title()
		if t.weigh.active(t):return t.weigh.title(t)
		if t.copper.active(t):return t.copper.title(t)
		if t.court.active(t):return t.court.title(t)
		if t.mines.active(t):return t.mines.room.title(t)
		if not agreed:return "Принять поручение"
		return "Продолжить путь" if t.step>0 else views.LANDMARKS[t.index]
	if t.g.in_city:return "Идти к стражу" if guard() else "Идти к воротам"
	if t.g.locals.active:return "К выходу"
	return "Идти по следу"

func hint()->String:
	var g=t.g
	if t.index>=t.limit():return "История завершена. Остальные вести хранятся в летописи."
	if guard():return "Страж у восточных ворот Ясного города ищет того, кто спустится за завал. Поговори с ним лично."
	if t.rescue.active(t):return t.rescue.hint()
	if t.weigh.active(t):return t.weigh.hint(t)
	if t.copper.active(t):return t.copper.hint(t)
	if t.court.active(t):return t.court.hint()
	if t.mines.active(t):return t.mines.room.hint()
	var area:String=g.wild.hub_name(t.index/4)
	var who:String=Journal.NPC[Story.JOURNEYS[t.index].npc]
	if agreed:
		var place:String=views.LANDMARKS[t.index]
		if t.step>0:return place+". Продолжи с привала в районе "+area+"."
		return place+" · "+area+". Подойди и осмотрись. Можно сойти с дороги и вернуться позже."
	return who+" ждёт за стенами. Расспроси о месте встречи. Область — "+area+"."

func depart():
	var g=t.g
	var w=g.wild
	if t.parent_page=="title":
		g.panel("title")
		g.command("continue")
		if g.page=="" and (g.in_city or w.active or g.locals.active):g.command("trail_map")
		return
	if g.tracker._danger():
		g.panel("")
		g.note("Сначала оторвись от врагов")
		return
	g.tracker.pin=g.tracker.Pin.TRAIL
	if near():
		if t.rescue.active(t) or t.weigh.active(t) or t.copper.active(t) or t.court.active(t) or t.mines.active(t):return
		if agreed:
			ingress=w.pos()
			t.begin()
			return
		agreed=true
		g.sound.play("reply")
		if w.active:w.refresh()
		g.save_game()
		g.panel("")
		g.note(goal()+"  ·  Открой след слева",3.)
		return
	g.panel("")
	g.save_game()
	if g.in_city:g.town.visit("guard" if guard() else "gate")
	elif g.locals.active:
		var id:="exit" if g.locals.sites.has("exit") else "backdoor"
		if g.locals.sites.has(id):g.locals.walk(g.locals.sites[id].pos)
		g.note("Выйди на дорогу через ворота")
	elif w.active:
		w.navigate(point(),true)
		# Walking up to the landmark opens the dialogue. Crossing it always
		# requires a separate confirmation, even after a saved checkpoint.
		if not guard():w.auto_interact=marker()
		else:g.note("У ворот выбери «Ясный город»")

func leave():
	var g=t.g
	var w=g.wild
	var where:=ingress
	# A pre-0.18 checkpoint has no recorded world entrance.
	if not where.is_finite() or not w.inside(where):where=w.center(t.index/4)+ENTRY[t.index%4]
	t.resume_trail=false
	ingress=Vector2.INF
	g.gift=g.saved_gift
	w.enter(where,true)
	t.parent_page="field"
