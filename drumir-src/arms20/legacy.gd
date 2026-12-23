extends RefCounted

# The legend belongs to this hero's weapon slot, just like its soul. It
# survives a pattern change. The existing sets, runes and oath stay intact.
const TITLES:=[["Огненное перо","Свод заставы"],["Зев горнила","Орбита"],["Крыло сокола","Серебряная петля"]]
const EPITHET:="Пожиратель мёртвых"
const NEED:=100
const POWER:=[0,20,30,40]
const BLOCK:=[0,15,22,30]
const MARK_TIME:=2.4
const BARRIER_TIME:=3.
var g
var study=preload("res://arms20/study.gd").new()
var ui=preload("res://arms20/page.gd").new()
var route:=0
var slain:=0
var selection:=0
var chapter:=0
var notice:=""
var barrier:=0.
var marks:={}
var flash:=0.

func setup(game):g=game

func fresh():
	close()
	route=0
	slain=0
	enter()

func write(cfg:ConfigFile):
	cfg.set_value("relics","inscription20",route)
	cfg.set_value("relics","undead20",slain)

func read_save(cfg:ConfigFile):
	var count=cfg.get_value("relics","undead20",0)
	var path=cfg.get_value("relics","inscription20",0)
	slain=count if count is int and count>=0 and count<=NEED else 0
	route=path if path is int and path in [1,2] and g.relics.level()>0 else 0

func enter():
	marks.clear()
	barrier=0.
	flash=0.

func eater()->bool:return slain==NEED
func title(n:int)->String:return TITLES[g.build.job][n-1]
func form()->int:return 1 if route==0 and eater() else route
func chapters()->Array:
	# A hunter can reach 100 without ever earning a seal. Unlocking the
	# epithet should not skip the stories for the second and third ranks.
	var pages:=range(maxi(1,g.relics.level()))
	if eater():pages.append(3)
	return pages

func brief()->String:
	if eater():return EPITHET
	if route>0:return "%s · %d/100"%[title(route),slain]
	return "Выбери знак" if g.relics.level()>0 else "Души · %d/5"%g.relics.souls

# Keys are stable combat roles, never translated titles or whole biomes.
# A random animal near the fortress is not a skeleton. The native guard
# and the dungeon guards there share the same rig and the same ancestry.
func undead(f:Dictionary)->bool:
	var pack:Dictionary=f.get("pack",{})
	var role:String=pack.get("role",f.get("role",f.get("hunt",{}).get("role","")))
	if role=="shade":return true
	if role!="guard":return false
	if not pack.is_empty():return pack.get("region",-1)==2 and pack.get("native",false)
	return f.has("local_key") and g.locals.active and g.locals.kind=="dungeon" and g.locals.region==2

# Called after the existing once-per-corpse and arena gates in relics.fallen.
func fallen(f:Dictionary):
	if f.has("node") and is_instance_valid(f.node):marks.erase(f.node.get_instance_id())
	if eater() or not undead(f):return
	slain+=1
	if eater():
		g.relics.dress(g.hero)
		g.ring(g.xz(g.hero.position),2.6,Color("79ffce"),.94)
		g.sound.play("rune")
		g.floating.append({"p":g.xz(g.hero.position),"text":EPITHET,"life":2.1,"color":Color("9effdf")})
		g.note(EPITHET+"  ·  +15% урона по нежити",4.4)
	elif slain==1 or slain%10==0 or slain==99:
		g.floating.append({"p":g.xz(g.hero.position),"text":"Нежить  ·  %d/100"%slain,"life":1.25,"color":Color("9effdf")})

func step(dt:float):
	barrier=maxf(0.,barrier-dt)
	flash=maxf(0.,flash-dt)
	if marks.is_empty():return
	for id in marks.keys():
		var m:Dictionary=marks[id]
		m.left-=dt
		if m.left<=0. or not is_instance_valid(m.node):marks.erase(id)

func _boon(f:Dictionary):
	if g.build.job==0:
		if f.kind!="boss":f.stun=maxf(f.stun,.62)
	elif g.build.job==1:g.mana=minf(g.max_mana,g.mana+6.)
	else:g.cooldown[3]=maxf(0.,g.cooldown[3]-.65)

# The game calls this only after a real sword contact or a bolt intercept.
# Expiry follows game time, including hit stop. A victim owns its own marks.
func impact(f:Dictionary,amount:float,heavy:bool,echo:bool,weak:bool)->float:
	if echo or weak or amount<=0. or not g.has_save or g.hp<=0. or g.arena14.active:return amount
	if eater() and undead(f):amount*=1.15
	if route==0 or g.relics.live()==0 or not is_instance_valid(f.get("node")):return amount
	var tier:int=g.relics.live()
	var id:int=f.node.get_instance_id()
	if route==1:
		if not heavy:
			var hits:int=mini(2,marks.get(id,{}).get("hits",0)+1)
			marks[id]={"node":f.node,"hits":hits,"left":MARK_TIME}
		elif marks.has(id) and marks[id].hits==2:
			marks.erase(id)
			if tier>=2:_boon(f)
			var p:Vector2=g.xz(f.node.position)
			g.ring(p,1.3,Color("ff8c4c"),.45)
			g.sparks(p,Color("ffcd75"))
			flash=.35
			amount*=1.+POWER[tier]*.01
	elif heavy:
		# A broad blow may meet several foes in the same frame. The ward
		# is renewed, never stacked, and does not discharge on a parry.
		if barrier<=0.:g.ring(g.xz(g.hero.position),1.,Color("8cf0ff"),.33)
		barrier=BARRIER_TIME
	return amount

func guard(amount:float)->float:
	if amount<=0. or barrier<=0. or route!=2 or g.arena14.active:return amount
	barrier=0.
	var tier:int=g.relics.live()
	if tier<=0:return amount
	if tier>=2:
		match g.build.job:
			0:g.relics.riposte=3.
			1:g.mana=minf(g.max_mana,g.mana+8.)
			2:g.cooldown[2]=0.
	g.ring(g.xz(g.hero.position),1.42,Color("8cf0ff"),.35)
	flash=.35
	return amount*(1.-BLOCK[tier]*.01)

func hud(h):
	if g.camera.is_position_behind(g.hero.position):return
	for m in marks.values():
		if not is_instance_valid(m.node) or g.camera.is_position_behind(m.node.position):continue
		var point:Vector2=g.camera.unproject_position(m.node.position+Vector3.UP*2.30).round()+Vector2(45,0)
		if not h.in_play_area(point):continue
		for i in m.hits:
			var at:Vector2=point+Vector2.RIGHT*11*i
			h.gem(at,7,h.INK)
			h.gem(at,5,Color("ffb55f") if m.hits==2 else Color("ff8357"))
		h.draw_arc(point,9,-PI*.5,TAU*m.left/MARK_TIME-PI*.5,24,Color("ffe7af"),1.4,true)
	if barrier<=0. and flash<=0.:return
	var pt:Vector2=g.camera.unproject_position(g.hero.position+Vector3.UP*.95)
	if not h.in_play_area(pt):return
	if barrier>0.:
		var col:=Color("8aedff")
		for side in [-1,1]:
			var angle:=0. if side==1 else PI
			var width:=.98*barrier/BARRIER_TIME
			h.draw_arc(pt,33,angle-width,angle+width,24,Color(h.INK,.78),5.,true)
			h.draw_arc(pt,33,angle-width,angle+width,24,col,2.4,true)
			h.gem(pt+Vector2.RIGHT*33*side,5,col)
	if flash>0.:
		var tint:=Color("ffad65") if route==1 else Color("a5faff")
		var t:=1.-flash/.35
		for j in 8:
			var v:=Vector2.from_angle(j*PI*.25+.28*t)
			h.draw_line(pt+v*(19.+t*42.),pt+v*(29.+t*42.),Color(tint,1.-t),2.,true)

func close():
	study.close()
	selection=0
	chapter=0
	notice=""

func draw(h):
	if selection==0:
		selection=maxi(1,route)
		chapter=chapters().back()
		study.show(self)
	ui.paint(h,self)

func _equip(n:int):
	var r=g.relics
	if not g.has_save or g.hp<=0.:return
	if r.level()==0:
		notice="Собери пять душ. За каждого павшего врага дают одну."
		return
	if r._blocked():
		notice=r.msg
		return
	if g.paths.swap_lock>0.:
		notice="Подожди четыре секунды после боя."
		return
	if n==0 and route==0:return
	route=n
	if route!=0:r.active=1
	r.enter()
	g.gear.apply()
	g.save_game()
	g.sound.play("rune")
	notice="Знак снят. Клятва и руны сохранены." if route==0 else "Знак на оружии  ·  "+title(route)

func act(cmd:String)->bool:
	if g.page!="arms20" or not cmd.begins_with("arms20:"):return false
	notice=""
	match cmd:
		"arms20:1","arms20:2":
			selection=int(cmd.right(1))
			study.show(self)
		"arms20:left","arms20:right":
			study.yaw=posmod(study.yaw+(1 if cmd.ends_with("right") else -1),8)
			study.show(self)
		"arms20:story":
			var pages:=chapters()
			chapter=pages[(pages.find(chapter)+1)%pages.size()]
		"arms20:bind":
			if selection in [1,2]:_equip(selection)
		"arms20:clear":_equip(0)
		"arms20:forge":g.relics._open()
	g.hud.queue_redraw()
	return true
