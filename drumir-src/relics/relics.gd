extends RefCounted

# A soul belongs to this hero. It inhabits the weapon slot, so changing a
# workshop pattern or a city relic never consumes an item or loses progress.
const Motion=preload("res://relics/motion.gd")
const TOTAL:=[0,5,18,48]
const SEALS:=[0,0,1,3]
const FORMS:=["Клинок Тьмы","Посох Ненависти","Клинок Боли"]
const SOURCES:=["«Инферно» · «Долг»","«Инферно»","«Срыв»"]
const RARITY:=["Обычное","Необычное","Редкое","Эпическое","Легендарное"]
const ADJECTIVES:=["Обычный","Необычный","Редкий","Эпический","Легендарный"]
const HUE:=[Color("c6c6c6"),Color("93dfab"),Color("77cafd"),Color("d5a3ff"),Color("ffc26a")]
const REWARDS:=["После парирования есть 3 с на удар с +35% урона.","Третий заряженный выстрел возвращает 5 ед. маны.","Урон +18%, если у цели не более 50% здоровья."]
const GIFTS:=["Третий удар серии или сильный заряд наносит на 14% больше урона.","При здоровье ниже 40% получаешь на 15% меньше урона.","Каждая победа над врагом сокращает откат переката на 0,45 с."]
const LIMITS:={"style":2,"souls":48,"wakes":3,"active":1,"named":2}
var g
var art=preload("res://relics/awakening.gd").new()
var mirror=preload("res://workshop/fitting.gd").new()
var ui=preload("res://relics/screen.gd").new()
var style:=0
var souls:=0
var wakes:=0
var active:=0
var named:=0
var tab:=0
var preview:=false
var previous:=""
var msg:=""
var riposte:=0.
var ward:=0.
var embers:Array=[]

func setup(game):
	g=game
	g.arms20.setup(game)

func fresh():
	g.arms20.fresh()
	mirror.close()
	for key in LIMITS:set(key,0)
	previous=""
	tab=0
	msg=""
	preview=false
	enter()

func read_save(cfg:ConfigFile):
	fresh()
	for key in LIMITS:
		var v=cfg.get_value("relics",key,0)
		if v is int and v>=0 and v<=LIMITS[key]:set(key,v)
	if level()==0:active=0
	if level()<3:named=0
	g.arms20.read_save(cfg)

func write(cfg:ConfigFile):
	g.arms20.write(cfg)
	for key in LIMITS:cfg.set_value("relics",key,get(key))

func level()->int:
	for n in [3,2,1]:
		if souls>=TOTAL[n] and wakes>=SEALS[n]:return n
	return 0

func live()->int:return level() if active else 0

func name_of()->String:return g.arms20.EPITHET if g.arms20.eater() else FORMS[g.build.job]

func rarity(slot:int,id:int)->int:
	# Tier I/II/III already changes stats and appearance in the forge.
	# A bound soul raises the weapon's rarity without creating another item.
	var tier:int=g.gear.rank_of(id)
	if slot==0 and id==g.gear.worn[0] and live()>0:tier=maxi(tier,1+live())
	return tier

func label(slot:int,rank:int)->String:
	return RARITY[rank] if slot==0 else ADJECTIVES[rank]

func dress(body,clear:=false):
	art.wear(body,0 if clear else live(),named,0 if clear else g.arms20.form(),not clear and g.arms20.eater())

func enter():
	g.arms20.enter()
	embers.clear()
	riposte=0.
	ward=0.

func _credit(add:int,seals:int):
	if not g.has_save or g.arena14.active or g.hp<=0:return
	var before:=level()
	souls=mini(souls+add,48)
	wakes=mini(wakes+seals,3)
	var current:=level()
	if current==before:return
	if active:dress(g.hero)
	g.ring(g.xz(g.hero.position),2.3,HUE[current+1],.79)
	g.floating.append({"p":g.xz(g.hero.position),"text":"Мастерская · Живое оружие "+g.gear.RANKS[current],"life":1.6,"color":HUE[current+1]})

func event(kind:String,_region:int,_detail:String):
	if kind=="siege":_credit(0,1)

func fallen(f):
	if not g.has_save or g.hp<=0 or g.arena14.active or f.get("soul_claimed",false):return
	f.soul_claimed=true
	var boss:bool=f.kind=="boss"
	_credit(4 if boss else 1,int(boss))
	g.arms20.fallen(f)
	if _full(2):g.cooldown[2]=maxf(0.,g.cooldown[2]-.45)
	if live()>0:
		g.hp=minf(g.max_hp,g.hp+4.)
		g.mana=minf(g.max_mana,g.mana+3.)
		var tint:Color=art.FLARE[g.build.job]
		g.ring(g.xz(g.hero.position),.92,tint,.32)
		if embers.size()>=5:embers.pop_front()
		embers.append({"from":f.node.position+Vector3.UP*(1.5 if boss else .84),
			"age":0.,"side":1. if embers.size()%2==0 else -1.})

func step(dt:float):
	g.arms20.step(dt)
	riposte=maxf(0.,riposte-dt)
	ward=maxf(0.,ward-dt)
	for i in range(embers.size()-1,-1,-1):
		embers[i].age+=dt
		if embers[i].age>=.57:embers.remove_at(i)

func _full(n:int)->bool:
	for id in g.gear.worn:
		if not id or g.gear.line(id)!=n:return false
	return true

func begin(hit:Dictionary):
	hit.grip=style
	g.length_sec*=Motion.TIME[style]

func tempo(base:float,hit:Dictionary)->float:
	return base+Motion.PACE[hit.get("grip",0)]

func pose(unit,hit:Dictionary,chain:int,t:float,magic:bool,_echo:bool):
	Motion.apply(unit,hit.get("grip",0),chain,t,magic)

func _force(chain:int,echo:bool,grip:int)->float:
	var multiplier:float=Motion.POWER[grip]
	if chain==2 and _full(0):multiplier*=1.14
	if echo and live()==3 and named==2:multiplier*=1.25
	return multiplier

func blade(hit:Dictionary,f,chain:int,echo:bool,amount:float)->float:
	amount*=_force(chain,echo,hit.get("grip",0))
	amount=g.arms20.impact(f,amount,chain==2,echo,false)
	if live()<2:return amount
	if g.build.job==2 and f.hp*2.<=f.maximum:amount*=1.18
	if g.build.job==0 and not echo:
		if riposte>0.:
			hit.riposte=true
			riposte=0.
		if hit.get("riposte",false):amount*=1.35
	return amount

func bolt(amount:float,chain:int,echo:bool,weak:bool,grip:=-1)->float:
	if grip<0:grip=style
	if weak:return amount*Motion.POWER[grip]
	if not echo and live()>=2 and chain==2:
		g.mana=minf(g.max_mana,g.mana+5.)
		g.ring(g.xz(g.hero.position),1.15,art.FLARE[1],.38)
	return amount*_force(chain,echo,grip)

func guard(amount:float)->float:
	amount=g.arms20.guard(amount)
	if _full(1) and g.hp<.4*g.max_hp:amount*=.85
	if ward>0. and amount>0.:
		ward=0.
		g.ring(g.xz(g.hero.position),1.38,art.HALO[1],.47)
		amount*=.60
	return amount

func parry():
	if g.build.job==0 and live()>=2:riposte=3.
	if live()==3 and named==1:ward=5.

# Keep the transfer in world coordinates as the camera or the wielder moves.
# Sample the fading tail from the same curve at any display rate.
func _embers(h):
	var anchor:Vector3=g.hero.cast_origin()
	if g.camera.is_position_behind(anchor):return
	var tint:Color=art.FLARE[g.build.job]
	for mote in embers:
		var start:Vector3=mote.from
		if g.camera.is_position_behind(start):continue
		var axis:=start.direction_to(anchor).cross(Vector3.UP)*float(mote.side)*.43+Vector3.UP*1.26
		var t:float=mote.age/.57
		for j in range(7,-1,-1):
			var u:=t-j*.026
			if u<=0. or u>=.82:continue
			var k:=smoothstep(0.,.82,u)
			var pt:Vector2=g.camera.unproject_position(start.lerp(anchor,k)+sin(PI*k)*axis)
			if not h.in_play_area(pt):continue
			var fade:=(1.-j*.123)*minf(1.,(1.-t)*5.)
			h.draw_circle(pt,8.*fade,Color(tint,.23*fade),true,-1,true)
			h.gem(pt,4.8*fade,Color(tint.lerp(Color.WHITE,fade*.76),fade))

func hud(h):
	if not is_instance_valid(g.hero) or g.hp<=0:return
	g.arms20.hud(h)
	if not embers.is_empty():_embers(h)
	if ward<=0. and riposte<=0.:return
	# Timed sigils follow the hero's feet, clear of the action buttons.
	var center:Vector2=g.camera.unproject_position(g.hero.position+Vector3.UP*.07)
	for i in 2:
		var v:float=[ward/5.,riposte/3.][i]
		if v<=0.:continue
		var col:Color=art.HALO[i+1]
		var arc:=PackedVector2Array()
		for j in 33:
			var a:=float(j)/32.*TAU*v
			arc.append(center+Vector2(sin(a),cos(a)*.59)*(37.+6.*i))
		h.draw_polyline(arc,Color(h.INK,.77),5.,true)
		h.draw_polyline(arc,col,2.3,true)
		h.gem(arc[32],4.,col)

func close():
	mirror.close()

func _preview():
	if not is_instance_valid(mirror.view):return
	mirror.show_gear(g,g.gear._models,g.gear.worn)
	art.wear(mirror.doll,3 if preview else live(),named,g.arms20.form(),g.arms20.eater())
	mirror.doll._enamel()
	mirror.view.render_target_update_mode=SubViewport.UPDATE_ONCE

func back()->bool:
	if g.page!="rel15":return false
	close()
	g.panel(previous)
	if previous=="workshop":g.gear.open()
	return true

func _open():
	if not g.has_save or g.hp<=0 or g.page not in ["atlas15","workshop","bag","sheet","arms20"]:return
	previous=g.page
	if previous=="workshop":g.gear.close()
	g.panel("rel15")
	# Only the isolated fitting room needs a 3D draw behind this opaque panel.
	g.visible=false
	tab=0
	msg=""
	preview=false
	mirror.open(g)
	_preview()

func _update(text:String):
	msg=text
	preview=false
	enter()
	g.gear.apply()
	g.refresh_gear()
	g.save_game()
	_preview()

func _blocked()->bool:
	if g.state in ["attack","dodge","block","dead"] or is_instance_valid(g.ghost) or not g.bolts.is_empty():
		msg="Закончи приём и дождись возвращения Тени."
		return true
	if g.siege.active or g.arena14.active or g.hunts14.active or g.expedition.active or (g.locals.active and g.locals.danger()) or (g.wild.active and g.wild.danger()):
		msg="В бою нельзя менять оружие. Отойди от врагов."
		return true
	return false

func _outfit(line:int):
	var worn:Array=g.gear.worn.duplicate()
	var found:=0
	for slot in 4:
		var tier:int=g.gear.made[g.gear.design(slot,line)]
		if tier>0:
			worn[slot]=line*3+tier
			found+=1
	if found==0:
		msg="Сначала создай вещь в мастерской."
		return
	g.gear.worn=worn
	g.gear._stats=g.gear.bonuses(worn)
	_update("%s · надето %d из 4. Остальные вещи сохранены."%[g.gear.LINES[line],found])

func command(cmd:String)->bool:
	if cmd=="rel15_open":
		_open()
		return true
	if g.page!="rel15":return false
	msg=""
	match cmd:
		"rel15_back":
			return back()
		"rel15_workshop":
			close()
			if previous!="workshop":g.gear_return=previous
			g.panel("workshop")
			g.gear.open()
			return true
		"rel15_tab0","rel15_tab1","rel15_tab2":
			tab=int(cmd.right(1))
		"rel15_view":
			preview=not preview
			_preview()
		"rel15_left","rel15_right":
			mirror.angle=(mirror.angle+(1 if cmd=="rel15_right" else 7))%8
			_preview()
		"rel15_wake":
			if level()==0:msg="Одолей пять врагов, чтобы разбудить оружие."
			elif not _blocked():
				active=1-active
				_update(name_of()+" · "+("пробуждение" if active else "в покое"))
		"rel15_oath1","rel15_oath2":
			if level()<3:msg="Для клятвы нужно 48 душ и 3 печати."
			elif not _blocked():
				named=int(cmd.right(1))
				active=1
				_update("Клятва принята · "+["","Оберег","Отзвук"][named])
		"rel15_style0","rel15_style1","rel15_style2":
			if not _blocked():
				style=int(cmd.right(1))
				_update("Баланс оружия · "+Motion.NAMES[style].to_lower())
		"rel15_set0","rel15_set1","rel15_set2":
			if not _blocked():_outfit(int(cmd.right(1)))
	g.hud.queue_redraw()
	return true

func draw(h):ui.paint(h,self)
