extends RefCounted

# A live encounter, outside the menu system. The node belongs to the streamed
# world, so keep its key only and resolve it again before committing rewards.
const Tools=preload("res://harvest/tools.gd")
const ACTIONS:=["Ударить","Рубить","Срезать","Срезать","Расколоть","Извлечь"]
const GEAR:=["Кирка","Топор","Нож","Серп","Молоток","Жезл"]
const STAGES:=[3,2,3,2,4,4]
const JADE:=Color("59e6c0")
const ALERT:=Color("ff9e83")
const GOLD:=Color("ffde8c")
var tools:=Tools.new()
var w
var g
var stone:=0
var key:=""
var item:=0
var stage:=0
var rounds:=0
var center:=0.
var width:=0.
var rate:=0.
var phase:=0.
var time:=0.
var limit:=0.
var recovery:=0.
var failed:=0
var perfect:=0
var final:=false
var assay:=false
var feedback:=""
var tone:=JADE
var skill:=[0,0,0,0,0,0]
var rng:=RandomNumberGenerator.new()

func active()->bool:return key!=""
func fresh():
	clear()
	skill.fill(0)
	stone=0
func write(cfg):
	cfg.set_value("explore","stone",stone)
	for i in 6:cfg.set_value("explore","skill%d"%i,skill[i])
func read_save(cfg):
	fresh()
	var blocks=cfg.get_value("explore","stone",0)
	if blocks is int:stone=clampi(blocks,0,99999)
	for i in 6:
		var num=cfg.get_value("explore","skill%d"%i,0)
		if num is int:skill[i]=clampi(num,0,120)
func rank()->int:return int(skill[item]>=4)+int(skill[item]>=12)+int(skill[item]>=30)+1
func cursor()->float:return 1.-absf(fposmod(phase,2.)-1.)
func clear():
	if active():tools.clear()
	key=""
	final=false
	assay=false
func cancel(text:=""):
	if not active():return
	var complete:=final
	clear()
	if text!="" and not complete:g.note(text,1.65)
func _next():
	var last:=center
	center=rng.randf_range(.31,.72) if stage==0 and failed==0 else (rng.randf_range(.23,.41) if last>=.5 else rng.randf_range(.59,.77))
	phase=0. if center>.5 else 1.
	rate=(.71+.055*stage+.045*rounds)*rng.randf_range(.94,1.06)
	if key.begins_with("starter"):rate=.67
func begin(site:Dictionary):
	if active() or not w.active or w.sail() or g.hp<=0. or g.state not in ["idle","run"]:return
	if w.pos().distance_to(site.pos)>1.58:
		w.navigate(site.pos)
		w.auto_interact=site.key
		return
	if not w.clear(w.pos(),site.pos,.075):
		g.note("Подойди к находке с другой стороны")
		return
	g.hud.release_all()
	g.motion.reset()
	g.stable.cooldown=1.1
	g.state="idle"
	var dir:Vector2=w.pos().direction_to(site.pos)
	if not dir.is_zero_approx():
		g.face=dir
		g.aim(g.hero,dir)
	key=site.key
	item=site.slot
	assay=item==0 and w.region(site.pos)==12 and g.saga.current()==51 and g.saga.field.playing(g.saga) and g.saga.field.assay.accepts(key)
	rounds=2 if key.begins_with("starter") else STAGES[item]
	width=(.173 if key.begins_with("starter") else .155-.017*(rounds-2))+.008*(rank()-1)+.001*mini(15,w.trade.points[2])
	stage=0
	failed=0
	perfect=0
	final=false
	time=0.
	limit=5.+rounds*2.65
	recovery=.24
	feedback=""
	_next()
	tools.begin(g,site)
	g.notice_time=0.
	g.hud.queue_redraw()

func live()->bool:
	if not w.active or g.hp<=0. or w.sail() or not w.objs.has(key):return false
	var s:Dictionary=w.objs[key]
	return w.available(s) and w.pos().distance_squared_to(s.pos)<3.61 and s.slot==item

func tick(dt:float):
	if not active():return
	if not final and (not live() or g.move_dir.length_squared()>.01 or g.state not in ["idle","run"]):
		cancel("Сбор прерван")
		return
	g.stable.cooldown=1.
	tools.tick(dt)
	time+=dt
	recovery=maxf(0.,recovery-dt)
	if final:
		if recovery<=0.:clear()
	elif assay:
		# Erik steadies a chisel against the shoulder of the mark. Normal ore,
		# no perfect strike bonus and no expiry while the player stands still.
		if recovery<=0. and absf(cursor()-center)>width*.67:
			phase=move_toward(phase,center,dt*rate)
	elif time>limit:cancel("Время вышло. Начни сбор заново.")
	elif recovery<=0.:phase+=dt*rate

func hit():
	if not active() or final or recovery>0. or g.page!="":return
	if not live():
		cancel()
		return
	var s:Dictionary=w.objs[key]
	var gap:=absf(cursor()-center)
	var good:=gap<=width
	if assay and not good:return
	var exact:=not assay and gap<=width*.38
	tools.strike(good,exact)
	recovery=.34
	if not good:
		failed+=1
		tone=ALERT
		feedback="Промах"
		g.sound.play("hit")
		if failed>=2:
			final=true
			recovery=.56
			feedback="Место истощено на 20 с"
			w.depleted[key]=w.travel_time+20.
			w.refresh()
			g.save_game()
			return
	else:
		stage+=1
		perfect+=int(exact)
		feedback="Точно!" if exact else "Есть!"
		tone=GOLD if exact else JADE
		g.sound.play("loot" if exact else "step")
		if stage==rounds:
			final=true
			recovery=.48
			var old:=rank()
			var extra:=int(perfect==rounds and failed==0)
			var count:=1+int(item<4)+extra+int(w.trade.gather_bonus())+int(g.crafting.harvest_bonus())
			skill[item]=mini(120,skill[item]+1+extra)
			w.depleted[key]=w.travel_time+w.RESPAWN[item]
			g.gear.materials[item]+=count
			var rock:=0
			if item==0:
				rock=3 if w.region(s.pos) in [7,10] else 1
				stone=mini(99999,stone+rock)
			g.emit_event("gather",w.region(s.pos),str(item))
			w.gain(6+item*2+perfect,0,[])
			g.sound.play("loot")
			g.ring(s.pos,.91,GOLD if extra else JADE,.54)
			feedback="+%d   %s"%[count,w.data.LABELS[item]]+("   Камень +%d"%rock if rock else "")
			var detail:="   ·   %s, ранг %d"%[GEAR[item],rank()] if rank()>old else ("   ·   Точный сбор +1" if extra else "")
			g.note("%s   ·   В сумке %d%s"%[feedback,g.gear.materials[item],detail],2.8)
			w.refresh()
			return
	_next()

func draw(h):
	var c:=Vector2(h.size.x*.5,h.size.y-118)
	var bg:=Rect2(c-Vector2(456,93),Vector2(912,191))
	h.draw_colored_polygon(h.bevel(bg,17),Color("09171cf7"))
	h.rim(bg,17,Color("a88251"),Color("654e3b"))
	h.rim(bg.grow(-6.),11,Color("655537"),Color("362e26"))
	var left:=c-Vector2(417,48)
	w.trade.skin._resource(h,left+Vector2(11,1),item)
	h.words(w.data.LABELS[item]+"   ·   "+GEAR[item]+"  "+str(rank()),left+Vector2(48,0),25,h.IVORY,h.TITLE,0.)
	for i in rounds:
		var q:=c+Vector2(-88+i*28,-49)
		h.gem(q,10,GOLD if i<stage else Color("566262"))
		if i>=stage:h.gem(q,7,Color("162023"))
	var remain:=maxi(0,ceili(limit-time))
	h.words("Упор Эрика" if assay else "Ошибки  %d / 2    ·    %d с"%[failed,remain],c+Vector2(124,-49),19,JADE if assay else ALERT if failed>0 or remain<=3 else h.IVORY)
	var label:=feedback if recovery>0. and feedback!="" else "Попади в бирюзовую зону. Все удары в центр дают +1."
	if assay and (recovery<=0. or feedback==""):label="Кирка на упоре. Ударь." if absf(cursor()-center)<=width*.67 else "Дождись упора в бирюзовой полосе."
	h.words(label,c+Vector2(-93,54),21,tone if recovery>0. and feedback!="" else h.IVORY)
	var rail:=Rect2(c+Vector2(-415,-8),Vector2(640,25))
	h.draw_rect(rail.grow(4),Color("040c12"))
	h.grad(rail,Color("344a56"),Color("192b34"),true)
	for i in 21:
		var q:=rail.position+Vector2(rail.size.x*i/20.,1)
		h.draw_line(q,q+Vector2.DOWN*(10 if i%5==0 else 5),Color("859591"),1.)
	var x:=rail.position.x+center*rail.size.x
	var r:=width*rail.size.x
	h.draw_rect(Rect2(Vector2(x-r,rail.position.y),Vector2(2*r,25)),Color("2eae91"))
	h.draw_rect(Rect2(Vector2(x-.38*r,rail.position.y),Vector2(.76*r,25)),Color("e8b44e"))
	h.draw_rect(rail,Color("8e9c93"),false,1.6)
	var needle:=rail.position+Vector2(rail.size.x*cursor(),-6)
	h.draw_line(needle,needle+Vector2.DOWN*38.,h.INK,8.)
	h.draw_line(needle,needle+Vector2.DOWN*38.,Color.WHITE,4.)
	h.gem(needle,8,h.IVORY)
	h.button("harvest_back","Уйти",c+Vector2(342,-48),164,false,49)
	h.button("harvest_hit",ACTIONS[item] if h.touch else ACTIONS[item]+"  [E]",c+Vector2(342,29),180,true,79)
	h.zones.harvest_rail=rail.grow(20)
