extends RefCounted

# A stroke earns one memory even if the blade passes through a crowd.
# Never persist replay frames, actor handles, pending counters or a ward.
const NAMES=["Отражение","Преследование","Заступничество","Созвучие"]
const NEED=[0,2,6,12]
const HUE=[Color("82ebec"),Color("ffb682"),Color("9fc4ff"),Color("e0a7ff")]
const DESC=[
	"Тень остаётся там, куда ты её призвал. Удары повторяются в том же ритме и направлении. Хорошо подходит для обороны узкого прохода.",
	"Перед каждым ударом Тень доворачивается к видимому врагу. Если клинок не достаёт до цели, она делает короткий выпад. За стеной цель не видит.",
	"Пока Тень в трёх шагах от тебя, она принимает на себя половину первого пропущенного удара. Между вами не должно быть преград.",
	"Попади в того же врага вслед за Тенью или позволь ей закончить связку. Если между ударами прошло до 1,4 с, второй наносит на 30% больше урона."]
const CLASS=["Рыцарь зеркала","Ловчий межи","Ткач сумерек"]
const TITLE=["Несокрушимый","Быстрее стрелы","Двуликий"]
const SKILL=["Звон щита","Расколотая стрела","Обмен местами"]
const DEED=["Парируй удар в последний миг","Уйди перекатом в момент удара","Попади Тенью по врагу"]
const EXTRA=["Добей раненого врага","Добей раненого врага","Повтори Тенью серию из трёх ударов"]
const REQUIRED=[4,4,8]
const TINT=[Color("ffc67e"),Color("9de1ba"),Color("c9afff")]
const STORY=[
	"«Бей по щиту, пока на том берегу не отзовутся». У моста зазвенели все щиты, даже брошенные в траву.",
	"«Ты слышишь свист раньше, чем видишь тетиву. Повернись на звук. Второй лучник всегда рядом».",
	"«В тот день я вышел из зеркала первым. До сих пор не уверен, кто из нас двоих держал меч»."]
const ABILITY=[
	"После точного парирования волна сбивает замах остальных врагов в радиусе 3,6 м и отбрасывает их. Боссы держат строй.",
	"После точного переката попади оружием за 2,2 с. Осколок поразит второго видимого врага в радиусе 4 м от цели на 45% силы удара.",
	"Призови Тень и нажми её кнопку ещё раз. Один раз за призыв вы поменяетесь местами, если путь свободен. Перезарядка призыва продолжится."]
var g
var counts:=[0,0,0]
var finish:=false
var trio:=false
var role:=-1
var style:=0
var ward:=false
var swapped:=false
var shot:=0.
var previous:=""
var pick:=0
var msg:=""
var echo_count:=0
var serial:=0

func setup(world):g=world
func reset():
	ward=false
	swapped=false
	shot=0.
	echo_count=0
	serial+=1

func fresh():
	counts=[0,0,0]
	finish=false
	trio=false
	role=-1
	style=0
	pick=0
	msg=""
	previous=""
	reset()

func read_save(cfg):
	fresh()
	for i in 3:
		var n=cfg.get_value("legacy20","deed"+str(i),0)
		if n is int:counts[i]=clampi(n,0,999999)
	finish=is_same(cfg.get_value("legacy20","finish",false),true)
	trio=is_same(cfg.get_value("legacy20","trio",false),true)
	var c=cfg.get_value("legacy20","role",-1)
	if c is int and c in range(3) and known(c):role=c
	var s=cfg.get_value("legacy20","style",0)
	if s is int and s in range(4) and counts[2]>=NEED[s]:style=s

func write(cfg):
	for i in 3:cfg.set_value("legacy20","deed"+str(i),counts[i])
	for key in ["finish","trio","role","style"]:cfg.set_value("legacy20",key,get(key))

func known(i:int)->bool:return counts[i]>=REQUIRED[i] and (trio if i==2 else finish)
func rank()->int:
	var n:=1
	for i in [2,6,12,24]:
		if counts[2]>=i:n+=1
	return n
func memory()->float:return 4. if rank()==5 and not g.arena14.active else 3.
func title()->String:return TITLE[role] if role>=0 else ""
func color()->Color:return HUE[style] if not g.arena14.active else HUE[0]
func enabled()->bool:return g.has_save and not g.arena14.active and g.hp>0.
func gain(i:int):
	if not enabled():return
	var locked:=not known(i)
	var level:=rank()
	counts[i]=mini(counts[i]+1,999999)
	if locked and known(i):announce(CLASS[i])
	elif i==2 and rank()!=level:
		announce("Тень  ·  "+(NAMES[rank()-1] if rank()<=4 else "Память на 4 секунды"))

func announce(s:String):
	g.note("Наследие  ·  "+s,3.)
	g.sound.play("chime")

func execute():
	if finish or not enabled():return
	finish=true
	for i in 2:
		if known(i):announce(CLASS[i])

func clear(a:Vector2,b:Vector2,r:=.05)->bool:
	return g.clear_path(a,b,r) and g.elements.props.obstruction(a,b,r)==null

func parry(source):
	gain(0)
	if role!=0 or not enabled():return
	var p:Vector2=g.xz(g.hero.position)
	g.ring(p,3.6,TINT[0],.48)
	for f in g.foes:
		if is_same(f,source) or f.dead or f.kind=="boss" or f.get("veiled",false):continue
		var b:Vector2=g.xz(f.node.position)
		if p.distance_squared_to(b)>12.96 or not clear(p,b):continue
		f.stun=maxf(f.stun,.67)
		f.wind=0.
		f.shove=p.direction_to(b)*5.9/sqrt(g.motion.mass(f))
		f.active=true
		g.sparks(b,TINT[0])

func evade():
	gain(1)
	if role==1 and enabled():shot=2.2

func begin():
	serial+=1
	echo_count=0
	swapped=false
	ward=style==2 and enabled()

func can_swap()->bool:
	return role==2 and enabled() and is_instance_valid(g.ghost) and not swapped

func swap():
	if not can_swap() or g.state not in ["idle","run","attack"] or g.action19.executing():return
	var a:Vector2=g.xz(g.hero.position)
	var b:Vector2=g.xz(g.ghost.position)
	if g.stable.is_mounted() or g.wild.sail() or a.distance_squared_to(b)>49. or not clear(a,b,.345) or (g.wild.active and not g.wild.data.land(b)):
		g.note("Для обмена нужен свободный путь до 7 м пешком")
		return
	for f in g.foes:
		if f.dead or f.get("veiled",false):continue
		var q:Vector2=g.xz(f.node.position)
		if b.distance_to(q)<g.body_radius(f.node)+.345:
			g.note("Место Тени занято")
			return
	# Both actors start a fresh blade sweep at their destination. Otherwise
	# interpolation across a swap would deal damage through the entire gap.
	swapped=true
	g.hero.position=g.floor_pos(b)
	g.ghost.position=g.floor_pos(a)
	if g.hero_hit.has("blade"):g.hero_hit.blade=PackedVector3Array()
	if not g.ghost_frames.is_empty() and g.ghost_frames.front().has("hit"):
		g.ghost_frames.front().hit.blade=PackedVector3Array()
	g.motion.stop()
	g.destination=null
	g.sparks(a,TINT[2])
	g.sparks(b,TINT[2])
	g.sound.play("echo")

func absorb(amount:float)->float:
	if not ward or not enabled() or not is_instance_valid(g.ghost) or amount<=0.:return amount
	var a:Vector2=g.xz(g.hero.position)
	var b:Vector2=g.xz(g.ghost.position)
	if a.distance_squared_to(b)>9. or not clear(a,b):return amount
	ward=false
	g.ring(a,1.65,HUE[2],.42)
	g.sparks(b,HUE[2])
	g.floating.append({"p":a,"text":"Заступничество","life":.83,"color":HUE[2]})
	return ceilf(amount*.5)

func focus(frame):
	if style!=1 or not enabled():return
	var p:Vector2=g.xz(g.ghost.position)
	var best:=8.8 if frame.cast else 2.85
	for f in g.foes:
		if f.dead or f.get("veiled",false):continue
		var q:Vector2=g.xz(f.node.position)
		var d:=p.distance_to(q)
		var dir:=p.direction_to(q)
		if d>=best or d<.08 or dir.dot(frame.face)<-.16 or not clear(p,q):continue
		best=d
		frame.target=q
	if frame.has("target"):
		frame.face=p.direction_to(frame.target)
		if not frame.cast:frame.reach=clampf(best-1.28,0.,.86)

func lunge(frame,t:float):
	if not frame.has("reach") or frame.reach<=0.:return
	var advance:float=frame.reach*smoothstep(.02,.30,t)
	var distance:float=advance-frame.get("advance",0.)
	frame.advance=advance
	if distance<=0.:return
	var a:Vector2=g.xz(g.ghost.position)
	var b:Vector2=a+frame.face*distance
	if not clear(a,b,.3) or (g.wild.active and not g.wild.data.land(b)):return
	g.ghost.position=g.floor_pos(b)

# Only entered from direct blade contact or a confirmed projectile collision.
# Secondary shards, execution damage and area reactions cannot recurse.
func strike(f,damage:float,is_echo:bool,ticket:Dictionary)->float:
	if not enabled() or f.dead or damage<=0.:return damage
	if is_echo and not ticket.get("memory20",false):
		ticket.memory20=true
		gain(2)
		if ticket.get("serial20",serial)==serial:
			echo_count+=1
			if echo_count>=3 and not trio:
				trio=true
				if known(2):announce(CLASS[2])
	if style==3:
		var now:float=g.elapsed
		if f.has("duet20") and f.duet20!=is_echo and now>=f.when20 and now-f.when20<=1.4:
			f.erase("duet20")
			damage*=1.3
			g.ring(g.xz(f.node.position),1.,HUE[3],.29)
		else:
			f.duet20=is_echo
			f.when20=now
	if not is_echo and role==1 and shot>0.:
		shot=0.
		var a:Vector2=g.xz(f.node.position)
		var target=null
		var best:=4.01
		for other in g.foes:
			if is_same(f,other) or other.dead or other.get("veiled",false):continue
			var b:Vector2=g.xz(other.node.position)
			var d:=a.distance_to(b)
			if d<=4. and d<best and clear(a,b):
				best=d
				target=other
		if target!=null:
			var dest:Vector2=g.xz(target.node.position)
			for i in 5:g.sparks(a.lerp(dest,.2*i),TINT[1])
			# The base hit, not the shard, consumes the dodge multiplier.
			var counter:float=g.counter_time
			g.counter_time=0.
			g.damage_foe(target,.45*damage,a.direction_to(dest))
			g.counter_time=counter
	return damage

# Shared, depth-tested world-space geometry. No per-frame node allocation.
func paint(brush,low:bool):
	if not is_instance_valid(g.ghost):return
	var p:Vector3=g.ghost.position
	var t:float=g.echo_time
	var tint:=color()
	var turns:=2 if low else 3
	var steps:=7 if low else 14
	for n in turns:
		var theta:=t*2.7+n*TAU/turns
		var point:=p+Vector3(cos(theta)*.59,.045,sin(theta)*.59)
		for j in steps:
			var u:=float(j+1)/steps
			var a:=theta+u*1.76
			var lift:=.04+.17*u*u+.035*sin(4.*a-3.*t)
			var next:=p+Vector3(.59*cos(a),lift,.59*sin(a))
			brush._ray(point,next,.044,.042,tint,sin(u*2.9)*.74)
			point=next
		brush._shard(point,Vector3.UP,.086,.036,tint,.86)
	if not enabled():return
	var end:Vector3=g.hero.position+Vector3.UP*.88
	if (style==2 and ward and end.distance_squared_to(p+Vector3.UP*.88)<=9. and clear(g.xz(p),g.xz(end))) or can_swap():
		var a:=p+Vector3.UP*.88
		var last:=a
		for i in 12:
			var u:=float(i+1)/12.
			var next:=a.lerp(end,u)+Vector3.UP*sin(u*PI)*(.34+.07*sin(8.*t+u*11.))
			brush._ray(last,next,.043,.043,TINT[2] if can_swap() else tint,.43+.28*cos(t*8.-u*8.))
			last=next
