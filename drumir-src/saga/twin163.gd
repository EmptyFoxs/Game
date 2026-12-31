extends RefCounted

# Horst lends a clay sleeve holding a glowing offcut. Count distance
# carried in town, never wall time, title-screen time or a scene change.
const KEY:=653
const LIMIT:=22
const SEALED:=23
const AFTER:=[
	"Глина сохранила жар. Ярослав закалил оба лезвия в один миг.",
	"На глине две черты. Клинок по ту сторону остыл позже."
]
var last:=Vector2.INF
var fraction:=0.

static func stage(s)->int:return s.witness.progress.get(KEY,0)
static func live(s)->bool:
	return s.active and s.current()==163 and s.tracing and not s.receipt and not s.ready() and not s.witness.history.has(KEY)

static func hint(s)->String:
	var n:=stage(s)
	if not n:return "Возьми у Хорста горячий обрезок в сырой глине."
	if n==SEALED:return "Глина запечатана у Стража Юй-ди. Неси образец Ярославу."
	if n==LIMIT:return "Кромка остыла. Сверь риски с Ярославом или вернись за горячей."
	return "До остывания ≈%d м. Иди к Ярославу или обожми глину у Стража Юй-ди."%(LIMIT-n)

static func route(s)->String:
	return "companion" if stage(s) else "merchant1"

func reset_stride(l):
	last=l._pos() if l.active and l.kind=="city" and l.region==10 else Vector2.INF
	fraction=0.

func issue(l)->String:
	var s=l.g.saga
	s.witness.progress[KEY]=1
	s.accounts.evidence[163]=1
	reset_stride(l)
	l.g.save_game()
	return "Держи за глину. До площади срежь путь или дай стали остыть. Я могу нагреть её снова."

func seal(l)->bool:
	var s=l.g.saga
	if l.region!=10 or l.kind!="city" or not live(s) or not l.near("landmark"):return false
	var n:=stage(s)
	if not n or n>=LIMIT:return false
	s.witness.progress[KEY]=SEALED
	l.g.note(hint(s),5.)
	l.g.save_game()
	return true

func tick(l):
	var s=l.g.saga
	# Hiding the trail in the book must not freeze a carried sample.
	if s.current()!=163 or s.receipt or s.trace_count or s.decision>=0:return
	var n:=stage(s)
	if not n or n>=LIMIT:return
	var p:Vector2=l._pos()
	if last.is_finite() and p.distance_to(last)<1.:fraction+=p.distance_to(last)
	last=p
	if fraction<1.:return
	fraction-=1.
	s.witness.progress[KEY]=n+1
	if n+1==LIMIT:
		l.g.note(hint(s),5.)
		l.g.save_game()

static func finish(l,cmd:String)->bool:
	var s=l.g.saga
	var n:=stage(s)
	if not live(s) or not n or (cmd=="private" and n==LIMIT):return false
	var side:=int(cmd=="read")
	s.witness.history[KEY]=[10,"city",side]
	s.witness.progress.erase(KEY)
	l.g.note(AFTER[side],6.)
	l.g.trail.speech.say(l.g.trail,AFTER[side],"Ярослав")
	return true
