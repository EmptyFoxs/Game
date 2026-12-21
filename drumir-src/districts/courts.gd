extends "res://districts/architecture.gd"

# The player looks down on an area roughly 23 x 13 m. Use the whole
# forecourt, keeping the ground plane walkable and the centre unobstructed.
# Every terrace, rail and pool is in the original single Piazza batch.
func _square():
	roadside=false
	var old:=frame
	match province:
		0:
			# Two fans of coloured stone and wet brush strokes on the apron.
			_floral()
			for j in 7:
				var angle:=(j-3)*.207
				var c:Color=[ROSE,FIRE,BRASS,Color("8db54b"),PINE,WATER_BLUE,Color("615498")][j]
				_ray(angle,2.67,5.31+.646*sin(j*2.5),.28,.048,c,c.lightened(.169),STONE)
				_medallion(polar(0,.052,0,4.688,angle),.171,c,STONE,8)
		1:
			# Archery range with bow-shaped firing marks, not a paved square.
			for s in S:
				var at:=start(Vector3(3.98*s,0,-.62),s*.373)
				for i in 11:
					_strip(0,(i-5)*.338,2.314+.184*cos(i),.321,.021,vary(OAK),WOOD)
				for i in 3:_arc(-.711,.711,2.48+i*.721,.107,.034,IVORY,12,STONE)
				frame=at
			_trail(0,1.21,5.816,12)
		2:
			_fracture()
			for j in 15:
				var a:=(j+.61)*TAU/15
				_ray(a,3.84,5.92+sin(j*2.32)*.388,.31,.058,IVORY,STONE_GREY,STONE)
		3:
			# Broken checker floor. Lost slabs expose the grass among the ruins.
			for i in 13:
				for j in 8:
					if rng.randf()<.32:continue
					var p:=start(Vector3((i-6)*.867,0,(j-3.5)*.867),rng.randf_range(-.06,.06))
					_strip(0,0,.833,.833,.022,vary(IVORY if (i+j)%2==0 else Color("795f5c")),STONE)
					frame=p
			for i in 7:_arc(.12+i*.948,.813+i*.948,3.228,.117,.033,BRASS,9,METAL)
		4:
			# A honeycomb of cut linden rounds between the hives.
			for j in 7:
				for i in 9:
					var x:=(i-4.)*1.264+.632*(j%2)
					var z:=(j-3.)*1.092
					if Vector2(x*.696,z).length()>4.059 or rng.randf()<.121:continue
					var p:=Vector3(x,.018,z)
					_medallion(p,.692,BEAM,WOOD,6)
					_medallion(p+Vector3.UP*.009,.617,vary(Color("d19642")),WOOD,6)
					if (i+j)%3==0:_medallion(p+Vector3.UP*.016,.414,IVORY,WOOD,6)
		5:
			# Open arena of red earth within a chalk oval and plank barrier.
			frame.basis=frame.basis.scaled_local(Vector3(1.432,1.,.904))
			_medallion(Vector3.UP*.015,3.984,Color("9e653d"),STONE,48)
			for j in 48:
				var a:=TAU*j/48.
				_slab(a,a+.123,3.961,4.494,.037,vary(BEAM),WOOD)
			for r in [2.361,3.663]:_border(r,.073,.039,IVORY,48,STONE)
			_strip(0,0,.095,7.377,.043,IVORY,STONE)
			for s in S:
				_strip(2.026*s,0,.115,2.918,.051,IVORY,STONE)
				for k in S:_strip(1.78*s,1.464*k,.601,.096,.053,IVORY,STONE)
		6:
			# Palisade bridge over a dark flooded ravine.
			_channel(-1.16,2.39,8.43,.71,Color("24594c"))
			_deck(0,-.311,9.899,2.831,.039)
			_deck(.781,2.864,1.913,3.562,.044)
			for s in S:_strip(s*4.16,-.311,.138,2.642,.059,BRONZE,METAL)
		7:
			_rugs()
			for s in S:
				var carpet:=start(Vector3(4.221*s,0,1.668),.187*s)
				_runner(0,0,2.19,2.47,Color("a4492b") if s<0. else Color("276272"))
				frame=carpet
		8:
			# Sawhorses in the middle of a dragged log trail.
			for j in 17:
				var p:=start(Vector3(sin(j*.79)*.217,0,(j-8)*.426),sin(j*1.67)*.093)
				_strip(0,0,3.12+.351*cos(j),.368,.017+j*.001,vary(OAK),WOOD)
				frame=p
			for s in S:
				for j in 9:
					var p:=polar(0,.053,0,1.81+j*.407,1.47*s+.091*sin(j))
					_medallion(p,.201+.031*sin(j),IVORY,WOOD,8)
		9:
			# Brine ponds edged by narrow white evaporation levees.
			for j in 3:
				for i in 4:
					var x:=(i-1.5)*3.03
					var z:=(j-1.)*2.881
					_strip(x,z,2.944,2.786,.015,IVORY,STONE)
					_strip(x,z,2.64,2.491,.026,Color("398f9a") if (i+j)%2 else Color("7bb9be"),WATER)
					for k in 7:
						var at:=Vector3(x-1.+.328*k,.037,z+1.026-.126*sin(k))
						_medallion(at,.224,IVORY,STONE,6)
			_deck(0,-.519,12.973,1.753,.041)
			_deck(0,0,1.712,9.516,.056)
		10:
			_terrace()
			for s in S:
				for j in 6:
					var x:float=(j-2.5)*1.53
					var z:float=s*(3.827+.232*cos(j))
					_strip(x,z,1.31,.667,.042,vary(Color("8b392a")),STONE)
					_strip(x,z,1.074,.389,.053,vary(Color("d69856")),STONE)
		11:
			# Exposed blue ice with branching fissures and wolf tracks.
			_pool(0,0,5.337,Color("65a9d1"),12)
			for i in 12:
				var a:=i*TAU/12.
				_ray(a,1.186,5.343,.13,.051,SNOW,Color("428bb2"),STONE)
				_ray(a+.061,2.388,4.536,.064,.053,SNOW,SNOW,STONE)
			_trail(.813,1.573,6.781,13)
		12:
			# Ore transfer turntable with three track exits.
			for i in 3:
				var old_track:=start(Vector3.ZERO,[.0,1.77,-1.338][i])
				for j in 11:_strip(0,1.84+j*.482,1.783,.215,.016,vary(BEAM),WOOD)
				for s in S:_strip(.556*s,4.238,.128,5.839,.024,IRON,METAL)
				frame=old_track
			_medallion(Vector3.UP*.039,2.468,IRON,METAL,32)
			for i in 24:_slab(i*TAU/24,i*TAU/24+.254,.976,2.211,.052,vary(OAK),WOOD)
			_border(2.284,.094,.054,BRASS,32)
		13:
			_channel(.171,2.926,8.64,1.288,Color("114275"))
			for i in 16:
				var z:=(i-7.5)*.814
				var x:=sin(z*1.288)*.753
				_diamond(x,z,.327,.569,.039,aura,GLASS)
			_deck(0,-.452,7.819,2.234,.051)
		14:
			# Wide ceremonial promenade, blue woven runner and gold sun.
			_strip(0,0,11.33,5.209,.016,IVORY,STONE)
			_runner(0,0,3.671,12.441,Color("15517a"))
			for s in S:
				for j in 8:
					_diamond(s*3.88,(j-3.5)*.631,.834,.304,.043,Color("326994"),STONE)
			for j in 20:_ray(j*TAU/20.,.866,2.976-(j%2)*.737,.187,.065,BRASS,IVORY)
		15:
			_sigil()
			for s in S:
				_arc(.462*s,2.773*s,4.31,.348,.048,SOOT,36,STONE)
				for j in 11:_medallion(polar(0,.061,0,4.465,s*(.461+.231*j)),.095,aura,GLASS,6)
		16:
			# Inlaid astrolabe, in three tilted orbits.
			_medallion(Vector3.UP*.018,4.141,Color("18344b"),STONE,48)
			for j in 3:
				var b:=start(Vector3.ZERO,.931*j)
				frame.basis=frame.basis.scaled_local(Vector3(1.,1.,.428))
				_border(5.073-.56*j,.081,.025+.004*j,BRASS,48)
				for k in 5:_medallion(polar(0,.048,0,5.073-.56*j,1.16*k+.81*j),.254,IVORY if k else aura,GLASS,8)
				frame=b
			for j in 12:_ray(j*TAU/12.,1.057,3.11,.11,.056,IVORY,BRASS)
		17:
			# Cracked cliff path with great ivory plumage.
			for i in 12:
				var a:=TAU*i/12.
				var b:=start(polar(0,0,0,3.486+.64*sin(i*2.71),a),a+.461)
				_diamond(0,0,.414,1.459,.031,IVORY,STONE)
				_strip(0,0,.056,2.918,.052,BEAM,WOOD)
				for j in 5:
					for s in S:_strip(.144*s,(j-2)*.269,.237,.038,.053,BRONZE,WOOD)
				frame=b
		18:
			_strip(0,0,9.963,3.041,.019,SOOT,STONE)
			_runner(0,0,2.975,11.546,Color("8f1c42"))
			for s in S:
				for j in 5:_diamond(s*(2.061+j*.589),0,.376,1.334,.055,BRASS if j%2 else ROSE,METAL)
		19:
			_fracture()
			for s in S:
				var b:=start(Vector3(2.081*s,0,2.213),s*.617)
				for j in 11:
					var v:=start(Vector3(0,0,(j-5)*.638))
					frame.basis=frame.basis.scaled_local(Vector3(.63 if j%2 else .91,1.,1.27))
					_border(.307,.118,.051+.005*(j%2),IRON if j%2 else BRONZE,10)
					frame=v
				frame=b
		20:
			_gearwork()
			_border(4.165,.173,.053,BRASS,60)
			for i in 60:
				var a:=i*TAU/60.
				_ray(a,4.339,5.079 if i%5==0 else 4.61,.098,.061,BRASS,IVORY)
		21:
			# Interleaving piers with water between their ends.
			_strip(0,0,12.11,7.44,.016,Color("1c6c79"),WATER)
			for j in 5:
				var x:=(j-2.)*2.61
				_deck(x,.361*sin(j),1.931 if j!=2 else 2.315,6.341+.859*cos(j*2.83),.022)
			_deck(0,-.411,12.27,1.471,.036)
		22:
			_gearwork()
			for s in S:
				var b:=start(Vector3(4.417*s,0,1.938))
				_border(1.568,.329,.042,BRONZE,24)
				for j in 14:
					var k:=start(Vector3.ZERO,j*TAU/14)
					_strip(0,2.016,.406,.321,.047,BRONZE,METAL)
					if j%2==0:_strip(0,.816,.123,1.593,.046,BRASS,METAL)
					frame=k
				frame=b
		23:
			for j in 10:
				var a:=j*TAU/10
				_ray(a,.424,5.023,.814,.031,WATER_BLUE,Color("6065b6"),STONE)
				_ray(a,.874,4.887,.123,.041,SNOW,aura,GLASS)
				_ray(a+.314,1.55,3.814,.312,.044,BRASS,IVORY)
		24:
			_pool(0,0,5.793,Color("246f79"),40)
			for j in 18:
				var p:=polar(0,.049,0,3.823+1.219*sin(j*2.73),TAU*j/18)
				_medallion(p,.417+.126*cos(j),PINE,STONE,8)
				if j%3:_medallion(p+Vector3.UP*.007,.146,Color("ffa7b9"),CLOTH,6)
			for j in 11:
				var z:=(j-5)*1.1
				_medallion(Vector3(.516*sin(z),.062+.004*(j%2),z),.742,IVORY,STONE,8)
			_deck(0,-.521,9.84,1.274,.074)
		25:
			_strip(0,0,9.493,6.27,.018,Color("32648a"),WATER)
			for j in 14:
				var x:=(j-6.5)*.719
				var p:=Vector3(x,.028+j*.0007,2.58+.663*sin(j*2.221))
				_medallion(p,.533,SNOW,STONE,6)
				_medallion(p+Vector3.FORWARD*4.949,.417,SNOW,STONE,5)
			_deck(0,0,2.451,8.231,.049)
			_deck(0,-.61,10.973,1.871,.056)
		26:
			# Furnace tracks over a bed of clinker.
			_strip(0,0,10.524,5.11,.019,SOOT,STONE)
			for j in 15:
				var x:=(j-7)*.665
				_strip(x,0,.239,4.199,.029,Color("be4216"),GLASS)
				for s in S:_strip(x,s*1.431,.353,.126,.036,IRON,METAL)
			_deck(0,0,2.201,7.47,.043)
			_deck(0,-.47,11.24,1.289,.057)
		27:
			for j in 4:
				var b:=start(Vector3.ZERO,j*PI*.5)
				_strip(0,2.917,5.726,.949,.026,IRON,METAL)
				for k in 17:_strip((k-8)*.326,2.917,.192,.852,.034,DARK,STONE)
				for s in S:_strip(2.821*s,4.617,.187,3.172,.036,BRONZE,METAL)
				frame=b
		28:
			_floral()
			_trail(-.42,1.357,6.51,14)
			_trail(1.838,3.284,6.984,11)
		29:
			# Petrified, concentric growth rings cut by a geode seam.
			for j in 12:
				var r:=1.411+j*.29
				_arc(.189,5.846,r,.258,.023,vary(BEAM if j%3 else Color("675a87")),37,STONE)
			for j in 9:_diamond(.087*sin(j),1.364+.414*j,.178,.231,.041,aura,GLASS)
		30:
			_pool(0,0,4.871,Color("da3009"),11)
			for j in 9:
				_slab(j*TAU/9+.016,(j+1)*TAU/9-.016,1.32,4.848,.042,vary(SOOT),STONE)
				_ray(j*TAU/9+.349,2.453,4.543,.163,.051,ROSE,FIRE,GLASS)
			_border(1.152,.193,.056,BRONZE,24)
		31:
			_runner(0,0,3.773,10.11,Color("83361c"))
			for s in S:
				var b:=start(Vector3(3.201*s,0,-.5),.069*s)
				_runner(0,0,2.349,4.968,Color("b57937"))
				frame=b
		32:
			_pool(0,0,5.437,Color("246344"),32)
			for j in 13:
				var a:=TAU*j/13.
				_ray(a,.821,5.21,.829,.051,Color("b85f88"),Color("f79198"),STONE)
				_ray(a,.933,4.526,.269,.059,IVORY,BRASS,STONE)
		33:
			_terrace()
			for s in S:
				for j in 4:
					_strip(s*3.664,(j-1.5)*1.393,2.464,1.276,.048,Color("246351"),STONE)
					_diamond(s*3.664,(j-1.5)*1.393,.884,.472,.057,BRASS,METAL)
		34:
			for i in 6:
				var a:=i*TAU/6.
				for j in 3:
					var r:=1.479+j*1.02
					_arc(a+.073+j*.103,a+.938+j*.103,r,.81,.028,SOOT,8,STONE)
					_arc(a+.131+j*.103,a+.891+j*.103,r+.594,.059,.039,aura,8,GLASS)
				_ray(a+.174,1.813,5.893,.141,.053,Color("7f56ab"),aura,GLASS)
		35:
			_strip(0,0,10.698,5.837,.023,IVORY,STONE)
			for s in S:
				_strip(0,s*2.65,10.436,.277,.031,BRONZE,METAL)
				for i in 12:
					_diamond((i-5.5)*.857,s*1.989,.336,.372,.047,Color("904632"),STONE)
			for i in 8:
				_ray(i*TAU/8.,.973,2.446,.516,.057,BRASS,BRONZE,METAL)
	frame=old

func _strip(x:float,z:float,w:float,d:float,y:float,c:Color,m:int):
	var p:=Vector3(x-.5*w,y,z-.5*d)
	var right:=Vector3.RIGHT*w
	var along:=Vector3.BACK*d
	face([p,p+along,p+along+right,p+right],c,m)

func _diamond(x:float,z:float,w:float,d:float,y:float,c:Color,m:int):
	var p:=Vector3(x,y,z)
	face([p+Vector3.LEFT*w,p+Vector3.BACK*d,p+Vector3.RIGHT*w,p+Vector3.FORWARD*d],c,m)

func _deck(x:float,z:float,w:float,d:float,y:float):
	var longwise:=w>d
	var size:=maxf(w,d)
	var n:=ceili(size/.341)
	for j in n:
		var offset:=size*((j+.5)/n-.5)
		var breadth:=size/n-.013
		var c:=vary(Color("946447"))
		if longwise:_strip(x+offset,z,breadth,d,y,c,WOOD)
		else:_strip(x,z+offset,w,breadth,y,c,WOOD)
	for s in S:
		if longwise:_strip(x,z+s*(d*.5-.107),w,.086,y+.005,BEAM,WOOD)
		else:_strip(x+s*(w*.5-.107),z,.086,d,y+.005,BEAM,WOOD)

func _arc(a:float,b:float,r:float,w:float,y:float,c:Color,n:int,m:int):
	for i in n:
		var u:=lerpf(a,b,float(i)/n)
		var v:=lerpf(a,b,(i+1.)/n)
		_slab(u,v,r,r+w,y,c,m)

func _pool(x:float,z:float,r:float,c:Color,n:int):
	_medallion(Vector3(x,.014,z),r+.224,wall,STONE,n)
	_medallion(Vector3(x,.026,z),r,c,WATER,n)

func _channel(x:float,w:float,length:float,frequency:float,c:Color):
	for i in 21:
		var z:=(i/21.-.5)*length
		var end:=z+length/21
		var p:=Vector3(x-w*.5+sin(z*frequency)*w*.243,.018,z)
		var q:=Vector3(x-w*.5+sin(end*frequency)*w*.243,.018,end)
		for s in S:
			var a:Vector3=p+Vector3.RIGHT*w*(.5+.5*s)
			var b:Vector3=q+Vector3.RIGHT*w*(.5+.5*s)
			_inlay([a,b,b+Vector3.RIGHT*s*.188,a+Vector3.RIGHT*s*.188],SOOT,STONE)
		_inlay([p,q,q+Vector3.RIGHT*w,p+Vector3.RIGHT*w],c,WATER)

func _runner(x:float,z:float,w:float,d:float,c:Color):
	_strip(x,z,w,d,.031,BEAM,WOOD)
	_strip(x,z,w-.079,d-.079,.038,c,CLOTH)
	for s in S:
		_strip(x+s*(w*.5-.158),z,.071,d,.047,BRASS,METAL)
		for i in 13:_diamond(x+s*(w*.5-.349),z+(i-6)*d/14.,.114,d/33.,.054,IVORY,STONE)

func _trail(a:float,r:float,end:float,count:int):
	for i in count:
		var p:=polar(0,.062,0,lerpf(r,end,i/float(count)),a+.058*sin(i*1.828))
		_medallion(p,.129,SOOT,STONE,7)
		for j in 3:
			var q:=polar(p.x,.065,p.z,.168,a+(j-1.)*.633)
			_medallion(q,.056,SOOT,STONE,5)
