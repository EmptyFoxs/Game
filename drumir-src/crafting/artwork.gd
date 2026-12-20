extends RefCounted

const BLACK=Color("111215")
const IVORY=Color("fff1c8")
const BRASS=Color("c89c59")

func _poly(h,p:Vector2,r:float,points:Array,ink:Color):
	var verts:=PackedVector2Array()
	for i in range(0,points.size(),2):
		verts.append(p+Vector2(points[i],points[i+1])*r*.01)
	h.draw_colored_polygon(verts,ink)

func draw(h,p:Vector2,r:float,group:int,index:int,c:Color):
	h.draw_circle(p,r,BLACK)
	h.draw_circle(p,r*.91,c.darkened(.78))
	h.draw_circle(p,r*.96,c.darkened(.25),false,maxf(1.,r*.05),true)
	var light:=c.lightened(.42)
	var deep:=c.darkened(.38)
	match group:
		0:
			_poly(h,p,r,[-19,-55,19,-55,19,-24,47,5,50,35,29,59,-29,59,-50,35,-47,5,-19,-24],light)
			_poly(h,p,r,[-43,9,42,1,44,31,26,52,-26,52,-44,31],c)
			_poly(h,p,r,[23,5,41,3,44,31,26,52,-16,52,15,37],deep)
			_poly(h,p,r,[-23,-68,23,-68,23,-53,-23,-53],BRASS)
			h.draw_circle(p+Vector2(-.24,.15)*r,r*.09,IVORY)
		1:
			if index<3:
				_poly(h,p,r,[-30,15,29,-54,61,-63,54,-31,-12,33],light)
				_poly(h,p,r,[-22,24,61,-63,54,-31,-12,33],c)
				_poly(h,p,r,[-28,14,-12,31,-47,66,-61,53],BRASS)
				_poly(h,p,r,[-56,1,-46,-9,10,47,0,57],IVORY)
			else:
				_poly(h,p,r,[-57,-43,0,-66,57,-43,49,22,0,70,-49,22],light)
				_poly(h,p,r,[-48,-37,0,-55,48,-37,40,18,0,58,-40,18],c)
				_poly(h,p,r,[0,-55,48,-37,40,18,0,58],deep)
				h.gem(p,r*.18,IVORY)
		2:
			_poly(h,p,r,[-57,35,-48,-12,-12,-43,57,-62,43,17,14,43,-17,50],c)
			_poly(h,p,r,[-57,35,57,-62,43,17,14,43,-17,50],deep)
			h.draw_line(p+Vector2(-.63,.57)*r,p+Vector2(.42,-.43)*r,IVORY,r*.09,true)
			for i in 2:
				var at:=p+Vector2(-.22+.25*i,.18-.225*i)*r
				h.draw_line(at,at+Vector2(.28,.03)*r,light,r*.05,true)
		3:
			for n in 4:
				var unit:=Vector2.UP.rotated(n*PI/2+index*.17)
				_poly(h,p,r,[0,0,unit.orthogonal().x*18,unit.orthogonal().y*18,unit.x*72,unit.y*72],light)
				_poly(h,p,r,[0,0,-unit.orthogonal().x*18,-unit.orthogonal().y*18,unit.x*72,unit.y*72],c)
			h.gem(p,r*.2,IVORY)
		4:
			_poly(h,p,r,[-58,53,24,-47,39,-32,-39,65],BRASS)
			_poly(h,p,r,[-25,-49,0,-73,65,-10,42,18],light)
			_poly(h,p,r,[-25,-49,42,18,33,30,-35,-38],deep)
			_poly(h,p,r,[0,-57,16,-66,51,-30,42,-15],c)
		_:
			_poly(h,p,r,[-57,-23,0,-63,57,-23,47,33,0,64,-50,29],light)
			_poly(h,p,r,[-57,-23,0,3,0,64,-50,29],c)
			_poly(h,p,r,[57,-23,0,3,0,64,47,33],deep)
			_poly(h,p,r,[-34,-41,-21,-50,30,-19,27,42,16,52,16,-12],BRASS)
