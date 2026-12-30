extends "field48.gd"

# Keep the third survey independent of the field planner. The two gaps
# introduced by the old infill on this offset must stay covered, even if
# the total number of empty windows decreases.
func _verify_totals():
	super._verify_totals()
	verify(left_now.z<=37 and vacancies.z<=22,"retain Ultra coverage in both independent surveys")
	verify(lost48==0 and saved48>=40,"no newly bare windows on the independent Ultra lattice")
	verify(left_now.x<2234 and vacancies.x<1839,"medium coverage improves in both surveys")
	verify(left_now.y<134 and vacancies.y<104,"high coverage improves in both surveys")
	var square:=[]
	for x in [-1.,1.]:
		for z in [-1.,1.]:
			square.append(Transform3D(Basis.IDENTITY,Vector3(x,0.,z)))
	verify(recorder._covered(Vector3.ZERO,[square],[],0),"fixed neighbours protect all offsets")
	verify(not recorder._covered(Vector3.ZERO,[square],square,3),"a movable fourth neighbour cannot protect an offset")
