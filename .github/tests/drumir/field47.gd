extends "field45.gd"

# Compare the same live chunks immediately before and after the last
# ordering pass. Keep the old survey intact and vary the observation
# point per chunk, independently of the placement sequence.
class Survey extends Snapshot:
	var prior:={}
	var undergrowth:=[]
	func _spread(visible:Dictionary,draw:Dictionary,fill:Array,s,cover,groups:Array):
		prior=visible.duplicate(true)
		undergrowth=fill.duplicate()
		super._spread(visible,draw,fill,s,cover,groups)

var probe47:=Survey.new()
var samples:=0
var vacancies:=Vector3i.ZERO
var previous:=Vector3i.ZERO

func _same_plants(a:Array,b:Array)->bool:
	if a.size()!=b.size():return false
	var seen:={}
	for t in a:seen[t]=seen.get(t,0)+1
	for t in b:
		if not seen.get(t,0):return false
		seen[t]-=1
	return true

func _measure(k:Vector2i,entry:Dictionary):
	super._measure(k,entry)
	if entry.draw.is_empty():return
	verify(_same_plants(probe47.undergrowth,entry.fill),"same supplemental plants "+str(k))
	for species in entry.draw:
		verify(_same_plants(probe47.prior[species],entry.draw[species]),"same plants "+str([k,species]))
	var rng:=RandomNumberGenerator.new()
	rng.seed=14717+193*k.x+k.y
	var shift:=Vector3(rng.randf_range(.01,3.19),0.,rng.randf_range(.01,3.19))
	var a:=_dots(probe47.prior,probe47.undergrowth,shift)
	var b:=_dots(entry.draw,entry.fill,shift)
	var data:Array=entry.key
	for z in range(1,15):
		for x in range(1,15):
			var p:=Vector2(x,z)*3.2-Vector2(22.4+shift.x,22.4+shift.z)
			if Road.distance(p,data[7],data[8],data[5])<9. or cause(p,entry)!="open":continue
			samples+=1
			var n:=z*16+x
			for q in 3:
				if not a[n]&(1<<q):previous[q]+=1
				if not b[n]&(1<<q):vacancies[q]+=1

func _verify_totals():
	super._verify_totals()
	print("FIELD47 per-chunk offsets ",samples," ",previous," -> ",vacancies)
	verify(samples>85000,"varied open ground")
	verify(vacancies.x*3<previous.x*2 and vacancies.y*3<previous.y*2 and vacancies.z==previous.z,"at least a third fewer gaps, full tier intact")
	verify(left_now.x*3<3934*2 and left_now.y*3<374*2 and left_now.z<=90,"DEV45 independent survey")

func run():
	probe=probe47
	await super.run()
