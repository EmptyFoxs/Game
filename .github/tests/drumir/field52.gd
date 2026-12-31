extends "field50.gd"

# Compare all grid positions to a direct enumeration of the complete
# windows containing that root. The outermost three windows are partial.
func _reference(p:Vector2,col:int,row:int,taken:PackedInt64Array)->float:
	var total:=0.
	for j in range(maxi(3,row),mini(60,row+4)):
		for k in range(maxi(3,col),mini(60,col+4)):
			if not taken[j]&(1<<k):
				total+=1./(.25+p.distance_squared_to(Vector2(k,j)*.8-Vector2.ONE*24.8))
	return total

func _verify_totals():
	super._verify_totals()
	var taken:=PackedInt64Array()
	taken.resize(63)
	var rng:=RandomNumberGenerator.new()
	rng.seed=5252
	for j in taken.size():
		taken[j]=(rng.randi()<<30)|rng.randi()
	for z in 60:
		for x in 60:
			var p:=Vector2(x+.2,z+.7)*.8-Vector2.ONE*24.
			verify(recorder._gap_score(p,x,z,taken)==_reference(p,x,z,taken),"complete windows only")
	verify(left_now.x<=1544 and vacancies.x<=1388,"preserve both medium surveys")
	verify(left_now.y<=101 and vacancies.y<=89,"preserve both high surveys")
	verify(bare_after.x<=3097 and bare_after.y<=417 and bare_after.z<=128,"preserve dry grass")
	print("FIELD52 checked 3600 scores, including edges")
