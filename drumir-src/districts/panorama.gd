extends "res://districts/plazas.gd"

# Outer settlements are a silhouette, not full-detail facades. Their houses
# share one material and one mesh. Outer peaks stand beyond the waterline.
func _landscape():
	var sea:=afar in ["ships","basalt"] or biome in ["dock","ash","ice"]
	if sea:
		var col:=Color("188a95")
		if afar=="basalt":col=Color("da3308")
		elif biome=="ice":col=Color("64aabd")
		box(0,-.896,0,112,.17,112,col,WATER)
	else:
		var field:=PINE if afar in ["orchards","pines","tallwood"] else wall.darkened(.571)
		box(0,-.241,0,112,.427,112,field)
	for i in 36:
		var a:=i*TAU/36.
		var r:=rng.randf_range(31.,39.)/maxf(absf(sin(a)),absf(cos(a)))
		var p:=polar(0,0,0,r,a)
		var h:=rng.randf_range(4.09,12.41)
		var c:=vary(wall.darkened(.412))
		var radius:=rng.randf_range(4.431,8.35)
		match afar:
			"mesas":
				for j in 4:
					var f:=radius-j*.903
					ring(p.x,p.z,j*h*.237-.472,f,(j+1)*h*.237,f-.381,c.lightened(.066*j),STONE,7)
			"ships":
				ring(p.x,p.z,-1.174,radius,h*.27,1.467,c,STONE,7)
				ring(p.x,p.z,h*.27,1.49,h*.292,0.,PINE,STONE,7)
			"crystals","basalt","spines":
				ring(p.x,p.z,-1.,radius*.842,h,1.928,c,STONE,7)
				ring(p.x,p.z,h,1.928,h+1.131,0.,roof,STONE,7)
			_:
				ring(p.x,p.z,-1.,radius,h*.66,2.351,c,STONE,6)
				ring(p.x,p.z,h*.66,2.351,h,.037,SNOW if biome=="ice" else c.lightened(.062),STONE,6)
	for edge in 4:
		var old:=start(Vector3.ZERO,edge*PI*.5)
		for j in 9:
			var p:=Vector3(-19.811+j*4.953,0.,-rng.randf_range(24.772,28.165))
			var station:=start(p,rng.randf_range(-.271,.319))
			_border_piece(j)
			frame=station
		frame=old

func _border_piece(index:int):
	var h:=rng.randf_range(3.353,7.867)
	var c:=vary(roof)
	match afar:
		"orchards","pines","snow","tallwood":
			if afar=="tallwood":h*=1.491
			for i in 2:
				var pos:=Vector3(i*1.874-1.11,0.,i*.933)
				var old:=start(pos)
				var t:=h*(1. if i==0 else .701)
				rod(Vector3.DOWN,Vector3.UP*t*.716,.328,BEAM,WOOD,6,.193)
				var shade:=vary(PINE)
				if afar in ["pines","snow"]:
					for j in 3:
						var y:float=t*(.203+.224*j)
						var r:=1.736-j*.242
						ring(0,0,y,r,y+t*.439,.025,shade,STONE,7)
						if afar=="snow":ring(0,0,y+t*.046,r*.961,y+t*.451,.022,SNOW,STONE,7)
				else:
					for j in 3:
						var q:=polar(0,t*(.742+.069*j),0,1.423,j*2.39)
						var color:=shade if province!=24 else Color("c86585")
						rod(Vector3(0,t*.423,0),q,.145,BEAM)
						ring(q.x,q.z,q.y-1.436,.732,q.y,2.093,vary(color),STONE,6)
						ring(q.x,q.z,q.y,2.093,q.y+1.832,.578,vary(color),STONE,6)
						ring(q.x,q.z,q.y+1.832,.578,q.y+2.01,.0,shade,STONE,6)
				frame=old
		"arches":
			for s in S:band(s*1.824,0,0,.616,4.981,wall,STONE,7)
			box(0,5.627,0,4.99,1.263,1.423,c)
			for i in 8:
				var a:=PI*i/8.
				var b:=PI*(i+1)/8.
				rod(Vector3(cos(a)*1.674,3.682+sin(a)*1.517,0),Vector3(cos(b)*1.674,3.682+sin(b)*1.517,0),.511,wall,STONE,5)
		"ships":
			if index%3==0:
				band(0,0,-1.,.945,h+1.,wall,STONE,8)
				band(0,0,h,.708,.896,aura,GLASS,8)
				ring(0,0,h+.9,1.106,h+2.381,.021,roof,TILE,8)
			else:
				box(0,-.321,0,3.588,.952,1.194,BEAM,WOOD)
				rod(Vector3.ZERO,Vector3(0,h,0),.085,BEAM)
				face([Vector3(-1.937,1.,0),Vector3(.992,1.,0),Vector3(0,h-.232,.104)],IVORY if index%2 else cloth,CLOTH)
		"spires","ruins":
			var broken:=afar=="ruins" and index%2==0
			box(0,h*.5,0,3.413,h,3.267,wall)
			if not broken:ring(0,0,h,2.489,h+4.486,.031,c,TILE,6)
			for j in 3:box(-.916+.931*j,h-.965,1.652,.261,.917,.056,light,GLASS)
			if index%2:ring(1.452,1.445,h*.834,.882,h*1.437,.023,roof,TILE,6)
		"spines","crystals","basalt":
			for i in 3:
				var q:=Vector3(i-1.,0,0)
				var p:=q+Vector3((i-1.)*1.029,h*(.612+.328*i),.111)
				rod(q+Vector3.DOWN,p,1.274,c,STONE,6,.247)
				var r:=aura if afar=="crystals" else (IVORY if afar=="spines" else SOOT)
				rod(p,p+Vector3(i-1.,1.61,0),.39,r,GLASS if afar=="crystals" else STONE,5,.021)
		"mesas":
			ring(0,0,0,2.641,h,1.834,c,STONE,7)
			band(0,0,h,2.186,.585,wall,STONE,7)
