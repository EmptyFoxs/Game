extends RefCounted

# Permanent state uses the parent floor's marks. Temporary timing is discarded
# on reload, so a suspended attempt never expires while the game is closed.
const Art=preload("res://delves/annex.gd")
const Tools=preload("res://delves/stamps34.gd")
const Egress=preload("res://delves/egress34.gd")
var press
var reprise
var reliquary
var snares
var completed_gate:=false
const WINDOWS=4.0
const ZONES=["левая ниша","дальняя ниша","правая ниша"]
var clock:=false
var elapsed:=0.
var pulse:=-1.
var beat:=-1
var last_hit:=-1
var latch:MeshInstance3D
var gems:Array=[]
var teeth:Array=[]
var lock_epoch:=0
var hand_start:=0.
var visible_hand:=-1.
var pins:=0
var blows:=0
var hint:=""

func admitted(l)->bool:
	return l.done("secret") if clock else l.done("chest") or l.done("chest2")

func count(l)->int:
	return int(l.done("gem0"))+int(l.done("gem1"))+int(l.done("gem2"))

func cleared(l)->bool:
	return count(l)==3 if clock else l.done("cache_paid")

func open_site(l,key:String)->bool:
	match key:
		"draft":return admitted(l) and not cleared(l)
		"backdoor":return true
		"heart":return pulse<0. and not cleared(l)
		"lock":return not cleared(l)
		"pressWest","pressEast":return l.annex and pulse<0. and not cleared(l) and not l.done("broken") and not l.done(key)
		_:return beat>=0 and key=="gem"+str(beat) and not l.done(key)

func _threshold(l)->Vector2:
	# Search the edge of the existing chamber. A visible approach lane is
	# mandatory, even when a meadow or a rough natural wall surrounds it.
	var origin:Vector2=l.sites["secret" if clock else "chest2"].pos
	var best:=origin
	var score:=-INF
	var offset:float=(l.region*11+l.level*5+l.data.layout)*.45
	for r in [3.5,2.8,2.2,1.6]:
		for i in 16:
			var axis:=Vector2.RIGHT.rotated(i*TAU/16.+offset)
			var at:Vector2=(origin+axis*r).snapped(Vector2(.5,.5))
			if not l.clear_path(origin,at,.41):continue
			var dist:float=at.distance_to(origin)
			for s in l.sites.values():dist=minf(dist,at.distance_to(s.pos))
			for q in l.data.traps:dist=minf(dist,at.distance_to(q))
			if dist>score:
				best=at
				score=dist
		if score>=2.7:break
	return best

func place(l):
	clock=l.vault and l.region==20
	if not l.annex:
		Egress.label(l)
		if l.level==0:
			completed_gate=Egress.conquered(l,l.region,l.vault)
			var emblem:=Egress.new().emblem(l.region,l.vault,completed_gate)
			l.hollows.threshold=Egress.fix(l.root,emblem,l.hollows._material,l.g.detail_quality(),0.)
			l.hollows.threshold.position=l.g.floor_pos(l.sites.exit.pos-Vector2(0,1.04))
		var at:=_threshold(l)
		l.sites["draft"]={"key":"draft","title":"Сердце Хроноса" if clock else "Сквозняк","pos":at}
		latch=l.hollows._mesh(l.root,Art.new().hatch(),"Лаз")
		latch.position=l.g.floor_pos(at)
		latch.visible=open_site(l,"draft")
		if l.data.mode!=2 and not l.data.traps.is_empty():
			snares=preload("res://delves/snares34.gd").new()
			snares.fit(l)
		if not l.vault and l.data.mode>0:
			reprise=preload("res://delves/reprise34.gd").new()
			reprise.place(l)
		if l.vault:
			reliquary=preload("res://delves/reliquary34.gd").new()
			reliquary.place(l)
			l.hollows.reliquary=reliquary
		return
	if clock:
		latch=l.hollows._mesh(l.root,Art.new().heart(),"Пульс")
		latch.position=Vector3(0,1.44,0)
		var shard:=Art.new().shard()
		var spikes:=Art.new().teeth()
		for i in 3:
			var gem:MeshInstance3D=l.hollows._mesh(l.root,shard,"Капля"+str(i))
			gem.position=l.g.floor_pos(Vector2(Art.NICHES[i]),1.59)
			gem.hide()
			gems.append(gem)
			var trap:MeshInstance3D=l.hollows._mesh(l.root,spikes,"Зубцы"+str(i))
			trap.position=l.g.floor_pos(Art.RAILS[i],-.72)
			trap.rotation.y=PI*(i-1)*.5
			teeth.append(trap)
		if count(l)>0:l.sites.heart.title="Повторить испытание"
	else:
		latch=l.hollows._mesh(l.root,Art.new().lid(),"Тайник")
		latch.position=l.g.floor_pos(l.sites.lock.pos,.63)+Vector3(.0,.0,-.36).rotated(Vector3.UP,.49)
		latch.rotation.y=.49
		if cleared(l):latch.rotation.x=-1.85
		elif l.done("broken"):_guards(l)
		elif l.done("pressWest") and l.done("pressEast"):l.sites.lock.title="Поднять крышку"

	press=Tools.new()
	press.fit(l)

func first_stamp(l)->int:
	return (l.region+l.level+l.data.layout)%2

func _press(l,key:String):
	if not l.near(key):return
	var side:=Art.CONTROLS.find(key)
	if not clock and side!=first_stamp(l) and not l.done(Art.CONTROLS[first_stamp(l)]):
		l.g.note("На скобе одна насечка. Сначала "+("жук" if side==1 else "ключ")+" с другой стороны.",3.5)
		return
	l._mark(key)
	press.move(l,side)
	var text:="Левые зубцы застопорены" if side==0 else "Правые зубцы застопорены"
	if not clock:
		text="Ключ оттиснут. Найди жука." if side==1 else "Жук оттиснут. Найди ключ."
		if l.done(Art.CONTROLS[1-side]):
			text="Засов отведён. Подними крышку тайника."
			l.sites.lock.title="Поднять крышку"
	l.g.note(text,3.)
	l.g.sound.play("rune")
	l.g.save_game()

func reveal(l):
	if latch.visible or not open_site(l,"draft"):return
	latch.show()
	l.g.ring(l.sites.draft.pos,1.45,Art.ICE,.86)
	# Preserve the loot receipt, even when the first chest reveals the hatch.
	var discovery:String="Решётка поднята  ·  На плане появилось Сердце Хроноса" if clock else l.g.notice+"  ·  «Сквозняк» на плане"
	l.g.note(discovery,3.6)

func _guards(l):
	for i in 2:
		var k:="watch"+str(i)
		if l.done(k):continue
		l._enemy(k,Vector2((i*2-1)*2.,-1.),"guard")
		var f:Dictionary=l.g.foes.back()
		f.title="Сторож тайника"
		f.active=true
	l.sites.lock.title="Забрать добычу"

func _prize(l):
	if cleared(l):return
	l._mark("cache_paid")
	l.hollows.open_lid(latch,true)
	var coin:int=18+3*l.level
	var stock:=[0,0,0,0,1,0]
	stock[l.w.resources(l.region)[0]]+=1
	l.g.panel("")
	l.g.sound.play("loot")
	l.g.sparks(l.sites.lock.pos,Art.BRIGHT)
	l.w.gain(0,coin,stock)
	l.g.note("Тайник  ·  +%d серебра, кристалл и местный ресурс"%coin,3.6)

func use(l,key:String):
	if not open_site(l,key):return
	var g=l.g
	match key:
		"draft":l.enter(l.region,"dungeon",l.level,"",false,l.vault,true)
		"backdoor":l.enter(l.region,"dungeon",l.level,"draft",false,l.vault)
		"pressWest","pressEast":_press(l,key)
		"lock":
			if l.done("broken"):
				if l.done("watch0") and l.done("watch1"):_prize(l)
				else:g.note("Одолей двух сторожей")
			elif l.done("pressWest") and l.done("pressEast"):_prize(l)
			else:
				pins=0
				blows=0
				hint=""
				l._menu("lockbox")
		"heart":l._menu("chronos")
		_:_collect(l)

func hands()->float:
	return fposmod(hand_start+float(Time.get_ticks_msec()-lock_epoch)*.001*(.38+.043*pins),1.)
func center(l)->float:
	return fposmod(.28+.271*pins+.081*l.region+.046*l.level,1.)
func margin()->float:return .094-.014*pins
func _pick(l,pos:float):
	var d:=absf(wrapf(pos-center(l)+.5,0.,1.)-.5)
	if d>margin():
		hint="Мимо. Удержанные штифты остались на месте."
		return
	# Accelerate from the displayed angle, without jumping after a long wait.
	hand_start=pos
	lock_epoch=Time.get_ticks_msec()
	pins+=1
	if pins==3:
		_prize(l)
		return
	hint="Штифт встал на место"
	l.g.sound.play("rune")

func has_scroll(l)->bool:
	return not l.marks.has("klop/scroll") or l.g.gear.materials[5]>=1

func command(l,cmd:String):
	var g=l.g
	if not l.active or not l.annex or g.page!="district":return
	if cmd=="chronos_begin":
		if l.guide!="chronos" or not clock or not l.near("heart") or not open_site(l,"heart"):return
		g.panel("")
		pulse=0.
		beat=-1
		last_hit=-1
		_beat(l,0)
		return
	if l.guide not in ["lockbox","picking","hinges"] or clock or not l.near("lock") or l.danger() or cleared(l) or l.done("broken"):return
	if l.guide=="lockbox":
		match cmd:
			"cache_pick":
				hint=""
				visible_hand=-1.
				hand_start=0.
				lock_epoch=Time.get_ticks_msec()
				l._menu("picking")
			"cache_scroll":
				if not has_scroll(l):
					hint="Для нового свитка нужна одна эссенция"
					return
				if l.marks.has("klop/scroll"):g.gear.materials[5]-=1
				else:l.marks["klop/scroll"]=true
				_prize(l)
			"cache_force":
				hint=""
				l._menu("hinges")
	elif cmd=="cache_hit":
		if l.guide=="picking":
			# Sample the rendered angle. Input may arrive after the display
			# was presented, especially on a slower mobile device.
			if visible_hand>=0.:
				_pick(l,visible_hand)
				visible_hand=-1.
		else:
			blows+=1
			g.sound.play("parry")
			if blows==3:
				l._mark("broken")
				g.panel("")
				_guards(l)
				g.grace=.55
				g.ring(l.sites.lock.pos,2.2,Art.RUBY,.55)
				g.note("Грохот разбудил двух сторожей!",2.8)
				g.save_game()

func _beat(l,i:int):
	beat=i
	for j in 3:gems[j].visible=(j==i and not l.done("gem"+str(j)))
	if i<0:
		l.sites.heart.title="Повторить испытание"
		return
	if l.target.begins_with("gem"):l.stop()
	l.g.sound.play("rune")
	l.g.ring(Vector2.ZERO,3.42,Art.RUBY,.55)
	if gems[i].visible:l.g.ring(Vector2(Art.NICHES[i]),1.43,Art.ICE,.68)

func _collect(l):
	if beat<0:return
	var key:="gem"+str(beat)
	if l.done(key) or not l.near(key,1.48):return
	l._mark(key)
	gems[beat].hide()
	if l.target==key:l.stop()
	l.g.sparks(Vector2(Art.NICHES[beat]),Art.ICE)
	l.g.sound.play("loot")
	l.g.gear.materials[4]+=1
	if count(l)==3:
		l.g.gear.add_pearl(1)
		l.g.note("Сердце стихло  ·  Кристаллы 3/3, жемчуг +1",3.)
		_finish(l)
	else:l.g.note("Кристалл +1  ·  %d/3"%count(l),1.)
	l.g.save_game()

func _finish(l):
	pulse=-1.
	_beat(l,-1)
	for trap in teeth:trap.position.y=-.72
	if l.target.begins_with("gem"):l.stop()
	if not cleared(l):l.g.note("Собрано %d из 3. Попробуй снова у сердца"%count(l),3.4)

func tick(l,dt:float,p:Vector2):
	elapsed+=dt
	if not l.annex:
		if l.level==0 and not completed_gate and l.done("relic" if l.vault else "boss") and Egress.conquered(l,l.region,l.vault):
			completed_gate=true
			l.hollows.threshold.mesh=Egress.new().emblem(l.region,l.vault,true)
		if snares:snares.tick(l,dt)
		if reprise:reprise.tick(l,dt,p)
		if reliquary:reliquary.tick(l,dt)
		if latch.visible and p.distance_squared_to(l.sites.draft.pos)<70. and fmod(elapsed,1.35)<dt:
			l.g.ring(l.sites.draft.pos,.99,Art.ICE,.85)
		return
	press.advance(l,dt)
	if not clock:return
	latch.rotation.y=elapsed*.66
	latch.rotation.z=.26*sin(elapsed*1.35)
	latch.scale=Vector3.ONE*(1.+.19*pow(maxf(.0,cos(elapsed*4.)),7.))
	if pulse<0:return
	pulse+=dt
	var n:=floori(pulse/WINDOWS)
	if n>=3:
		_finish(l)
		return
	if beat!=n:_beat(l,n)
	var lap:=fmod(pulse,WINDOWS)
	gems[n].position.y=1.59+.12*sin(elapsed*3.)
	gems[n].rotation.y=elapsed*2.4
	# Two, three, then four trap pulses. Lift the tips before the strike,
	# leave an open lane on either side and respect an active dodge.
	var cycle:float=lap*(2+n)/WINDOWS
	var phase:=fmod(cycle,1.)
	var seq:=10*n+floori(cycle)
	for i in 3:
		var t:MeshInstance3D=teeth[i]
		if i!=1 and l.done(Art.CONTROLS[0 if i==0 else 1]):
			t.position.y=-.72
			continue
		t.position.y=-.71 if phase<.36 else (-.51 if phase<.64 else .07 if phase<.85 else -.52)
		if phase<.64 or phase>=.85 or last_hit==seq:continue
		var d:Vector2=(p-Art.RAILS[i]).rotated(PI*(i-1)*.5)
		if absf(d.x)>1.57 or absf(d.y)>.64:continue
		last_hit=seq
		if l.g.state=="dodge":continue
		if l.g.hp<=l.g.max_hp*.14:
			_finish(l)
			l.g.note("Сердце отпустило тебя. Кристаллы сохранены.",3.)
			return
		var key:String=l.target
		l.g.take_hit(l.g.max_hp*.06,null,true)
		if l.g.hp<=0:return
		if l.target=="" and (key=="backdoor" or key=="gem"+str(n)):
			l.walk(l.sites[key].pos,key)
	if open_site(l,"gem"+str(n)):_collect(l)

func goal(l)->String:
	if cleared(l):return "Добыча у тебя  ·  Обратно"
	if not clock:
		if l.done("broken"):return "Забери добычу" if l.done("watch0") and l.done("watch1") else "Сторожа  ·  %d/2"%(int(l.done("watch0"))+int(l.done("watch1")))
		if l.done("pressWest") and l.done("pressEast"):return "Отведён засов  ·  Подними крышку"
		if l.done("pressWest"):return "Осталась печать ключа"
		if l.done("pressEast"):return "Осталась печать жука"
		return "Замок или печати  ·  "+("жук, ключ" if first_stamp(l)==0 else "ключ, жук")
	if beat<0:return "Коснись сердца  ·  Кристаллы %d/3"%count(l)
	var title:String=ZONES[beat] if gems[beat].visible else "уже собрано"
	return "Удар %d/3  ·  %s  ·  %.1f с"%[beat+1,title,WINDOWS-fmod(pulse,WINDOWS)]

func lead(l):
	if l.danger():return
	if cleared(l):l._approach("backdoor")
	elif not clock:l._approach("lock")
	elif beat<0:l._approach("heart")
	elif gems[beat].visible:l._approach("gem"+str(beat))
	elif beat<2:l.g.note("Дальше — "+ZONES[beat+1],.85)
