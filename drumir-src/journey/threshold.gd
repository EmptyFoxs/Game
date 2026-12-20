extends "res://wild/places/atelier.gd"
# A separate arch west of the town. Its three keystones also appear in the atlas.
func build(i:int)->ArrayMesh:
	rng.seed=287+i
	var paint=preload("res://wild/places/models.gd").HERALDRY[i%12]
	var stone:=Color(paint[0]).darkened(.36)
	var body:=Color(paint[1]).darkened(.28)
	var light:=Color(paint[3]).lerp(Color("62f7d0"),.63)
	for step in 4:
		box(0,.045*step,.64-.28*step,2.65-.12*step,.11,.41,vary(stone))
	for signum in [-1.,1.]:
		var x:float=signum*.96
		box(x,.26,0,.59,.5,.78,stone)
		for j in 4:box(x,.69+.41*j,0,.45,.397,.59,vary(body))
		for j in 3:box(x,.48+.83*j,0,.58,.1,.68,BRASS,METAL)
		box(x,1.28,.31,.073,1.22,.06,light,LIGHT)
		lantern(x,.57,.44,.63)
	var prev:=Vector3(-.97,2.08,0)
	for n in range(1,13):
		var a:=PI*n/12.
		var q:=Vector3(-.97*cos(a),2.08+sin(a)*(.86+.11*(i%4)),0.)
		rod(prev,q,.26,vary(stone),STONE,6)
		rod(prev+Vector3(0,0,.255),q+Vector3(0,0,.255),.035,light,LIGHT,5)
		if n in [4,6,8]:jewel(q.x,q.y,.32,.16 if n==6 else .113,light,LIGHT)
		prev=q
	box(0,1.25,-.22,1.61,2.18,.07,DARK)
	for j in 7:
		var x:float=(j-3)*.205
		box(x,1.42,-.16,.187,2.49-x*x,.08,body.darkened(.45))
		box(x,1.27,.04,.019,1.82-x*x,.03,light,LIGHT)
	jewel(0,1.39,.14,.29,BRASS,METAL)
	jewel(0,1.39,.26,.218,light,LIGHT)
	return finish()
