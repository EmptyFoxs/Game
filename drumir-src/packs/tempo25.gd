extends RefCounted

const CAPACITY:=100.
const COST:=[0.,17.,29.]
const PARRY_WINDOW:=.18
const CLEAVE_BEGIN:=.605
const CLEAVE_END:=.77
var stamina:=CAPACITY
var rest:=0.

func reset():
	stamina=CAPACITY
	rest=0.

func spend(action:int)->bool:
	var amount:float=COST[action]
	if stamina<amount:return false
	stamina-=amount
	rest=.62
	return true

func absorb(impact:float)->bool:
	stamina=maxf(0.,stamina-clampf(impact*.54,5.,28.))
	rest=.7
	return stamina>0.

func advance(delta:float,can_rest:bool):
	var free:=maxf(0.,delta-rest)
	rest=maxf(0.,rest-delta)
	if can_rest:stamina=minf(CAPACITY,stamina+free*29.)

static func sample_span(old:float,next:float,begin:float,end:float)->Vector2:
	if next<begin or old>end or next<=old:return Vector2(-1.,-1.)
	var span:=next-old
	return Vector2(clampf((begin-old)/span,0.,1.),clampf((end-old)/span,0.,1.))
