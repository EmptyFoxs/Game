extends "res://districts/panorama.gd"

const FOLIAGE=7 # Soft two-sided vegetation finish in district.gdshader

# The guilds' emblems are working structures, seen first above the road
# and again on the city's bastions. The origin is the centre of a plinth.
func _crest(origin:Vector3,size:float,yaw:=0.):
	var before:=start(origin,yaw,size)
	match province:
		0:
			for s in S:
				rod(Vector3(-s*.76,0,0),Vector3(s*.21,2.16,0),.073,BEAM)
			box(0,1.21,0,1.39,1.21,.13,IVORY)
			_medal(Vector3(0,1.21,.09),.42,cloth,CLOTH)
		1:
			jewel(0,.57,0,.58,IVORY,STONE)
			for s in S:
				var b:=Vector3(.18*s,.53,0)
				for j in 3:
					var q:=b+Vector3((.59-.18*j)*s,.39,.06)
					rod(b,q,.17-.033*j,IVORY,STONE,6,.117-.031*j)
					rod(q,q+Vector3(-.1*s,.56,.08),.086,IVORY,STONE,5,0.)
					b=q
		2:_monument("skull")
		3:
			for s in S:
				ring(.61*s,0,0,.34,1.81+s*.47,.27,IVORY,STONE,8)
				band(.61*s,0,1.81+s*.47,.407,.241,wall)
			rod(Vector3(.94,2.48,0),Vector3(-.91,1.53,0),.288,IVORY,STONE)
			for j in 4:_spray(Vector3(.71,2.48-j*.371,.33),.714*j,PINE)
		4,5,24,32:_bloom()
		6,25:
			for s in S:
				rod(Vector3(s*.67,0,0),Vector3(s*.45,1.93,0),.124,BEAM)
			box(0,1.853,0,1.47,.182,.42,BEAM,WOOD)
			ring(0,0,1.94,.941,2.62,0.,SNOW if province==25 else roof,TILE,5)
			rod(Vector3.UP*1.91,Vector3.UP*.47,.054,IRON,METAL)
			if province==25:
				ring(0,0,.734,.571,1.442,.246,BRASS,METAL,9)
				band(0,0,.611,.587,.14,BRONZE,METAL)
				jewel(0,.492,0,.188,BRASS)
			else:
				jewel(0,1.063,0,.517,aura,GLASS)
				for j in 5:
					var q:=polar(0,.341,0,.423,TAU*j/5)
					rod(q,Vector3.UP*1.81,.044,IRON,METAL)
		7:
			# Badgir air scoops standing over the caravanserai.
			box(0,.56,0,1.38,1.13,1.38,Color("e8a662"))
			box(0,1.71,0,1.18,1.35,1.18,BEAM,WOOD)
			for i in 4:
				var old:=start(Vector3.ZERO,i*PI*.5)
				for j in 3:box(-.61+.417*j,1.74,.629,.183,1.34,.21,IVORY)
				frame=old
			for h in [1.13,2.413]:box(0,h,0,1.56,.181,1.56,wall)
			ring(0,0,2.5,.987,2.88,0.,cloth,TILE,4,PI*.25)
		8:
			for i in 5:
				var h:=2.38-absf(i-2.)*.532
				band((i-2.)*.406,0,0,.234,h,OAK,WOOD,6)
				ring((i-2.)*.406,0,h,.234,h+.417,0.,IVORY,WOOD,6)
			_wheel(Vector3(0,.93,.244),.64)
		9,21:
			rod(Vector3.ZERO,Vector3.UP*3.31,.081,BEAM)
			if province==9:
				for s in S:
					face([Vector3(.07*s,.23,0),Vector3(1.164*s,.63,0),Vector3(.07*s,2.775,0)],IVORY,CLOTH)
			else:
				for j in 3:
					var y:=.552+.796*j
					var w:=1.189-.189*j
					rod(Vector3(-w,y+.65,0),Vector3(w,y+.65,0),.042,OAK)
					face([Vector3(-w,y+.65,0),Vector3(-w+.12,y,.36),Vector3(w-.12,y,.36),Vector3(w,y+.65,0)],IVORY if j==1 else cloth,CLOTH)
			flag(.44,3.271,0,.884,.38,cloth)
		10,26:
			for j in (3 if province==26 else 2):
				var x:=(j-1.)*.788
				var h:=2.613-absf(j-1.)*.864
				ring(x,0,0,.484,h,.259,wall,STONE,7)
				band(x,0,h,.321,.17,BRONZE,METAL,7)
				band(x,0,h+.171,.238,.04,FIRE,LIGHT,7)
				if province==26:ring(x,0,h+.188,.202,h+.776,0.,FIRE,GLASS,6)
		11,13,23,34:
			var count:=5 if province==11 else (7 if province==13 else 3)
			for i in count:
				var t:=i*2./(count-1)-1.
				var h:=3.231-absf(t)*1.313
				var p:=Vector3(t*.793,h*.68,sin(i*2.7)*.32)
				var tint:=SNOW if province==11 else (roof if province==34 else aura)
				rod(Vector3(t*.64,0,0),p,.206,tint,STONE,5,.305)
				rod(p,p+Vector3(t*.41,h*.324,0),.305,tint,GLASS if province!=34 else STONE,5,0.)
			if province==23:_halo(Vector3(0,1.387,.622),1.118)
			if province==34:
				for j in 3:jewel((j-1.)*.56,3.91-absf(j-1.)*.54,0,.313,aura,GLASS)
		12,22:
			for s in S:
				rod(Vector3(s*.856,0,0),Vector3(-s*.421,2.13,0),.137,BEAM)
			box(0,2.191,0,1.67,.21,.51,BRONZE,METAL)
			_wheel(Vector3(0,1.271,.414),.684)
			if province==22:
				_wheel(Vector3(.81,2.159,.412),.439)
				_wheel(Vector3(-.93,2.307,.422),.611)
			else:flag(0,2.139,-.167,1.21,1.932,cloth)
		14,18,33:
			for i in (3 if province==33 else 1):
				var y:=i*1.151
				var w:=(1.233 if province==33 else 1.)-i*.208
				band(0,0,y,w*.62,.8,wall,STONE,8)
				band(0,0,y+.72,w,.143,BRASS,METAL,8)
				ring(0,0,y+.862,w,y+1.48,w*.492,roof,TILE,8)
				ring(0,0,y+1.48,w*.492,y+1.976,0.,BRASS,METAL,8)
			if province==18:
				rod(Vector3.UP*1.71,Vector3.UP*3.02,.087,BRASS,METAL)
				rod(Vector3(-.44,2.46,0),Vector3(.44,2.46,0),.081,BRASS,METAL)
		15,30:
			for s in S:
				var p:=Vector3(1.03*s,1.432,0)
				rod(Vector3.ZERO,p,.413,SOOT,STONE,6,.254)
				rod(p,Vector3(.651*s,2.79,.15),.254,SOOT,STONE,6,0.)
			if province==15:
				_halo(Vector3(0,1.66,0),.78)
				jewel(0,1.66,0,.38,aura,GLASS)
			else:
				for j in 4:ring(0,0,.39+j*.51,.51-j*.082,1.82+j*.51,0.,aura,GLASS,6)
		16:
			for j in 3:
				var old:=start(Vector3.ZERO,j*PI/3)
				_halo(Vector3.UP*1.32,1.326)
				frame=old
			jewel(0,1.32,0,.569,aura,GLASS)
		17:
			band(0,0,0,.341,1.422,SOOT)
			for j in 4:ring(0,0,1.164+.177*j,.55+.116*j,1.38+.177*j,.751+.116*j,BEAM,WOOD,7,j*.49)
			for s in S:jewel(s*.314,1.89,0,.444,IVORY,STONE)
		19,27:
			for j in 9:
				var p:=polar(0,0,0,.684,TAU*j/9)
				rod(p,p+Vector3.UP*2.352,.071,IRON,METAL)
			for y in [.176,1.929]:ring(0,0,y,.738,y+.147,.738,BRONZE,METAL,9)
			if province==19:_monument("skull")
			else:ring(0,0,2.277,.91,3.046,0.,IRON,METAL,9)
		20:
			for j in 2:
				var y:=j*2.22
				band(0,0,y,.833,.156,BRASS,METAL,8)
				ring(0,0,y+.078,.721,1.16,.08,aura,GLASS,8)
			for s in S:rod(Vector3(.758*s,0,0),Vector3(.758*s,2.31,0),.063,BRONZE,METAL)
		28,29,35:_monument({28:"cat",29:"stone_tree",35:"statue"}[province])
		31:
			for j in 3:
				var x:=(j-1.)*.714
				var y:=3.017-absf(x)
				rod(Vector3(x,0,0),Vector3(x,y,0),.064,BEAM)
				flag(x,y-.173,.084,.646,1.812,cloth if j!=1 else IVORY)
				jewel(x,y,0,.119,BRASS)
	frame=before

func _halo(p:Vector3,r:float):
	for j in 16:
		var a:=TAU*j/16
		var b:=TAU*(j+1)/16
		rod(p+Vector3(cos(a),sin(a),0)*r,p+Vector3(cos(b),sin(b),0)*r,.063,BRASS,METAL)

func _bloom():
	var c:Color={4:Color("a6bb47"),5:PINE,24:Color("ed89ae"),32:Color("78ba47")}[province]
	var count:int={4:4,5:6,24:7,32:9}[province]
	rod(Vector3.ZERO,Vector3.UP*1.81,.264,BEAM,WOOD,6,.167)
	for j in count:
		var p:=polar(0,1.78+.437*sin(j*2.79),0,.712,j*TAU/count)
		rod(Vector3.UP*.654,p,.108,BEAM)
		ring(p.x,p.z,p.y-.371,.28,p.y+.091,.796,vary(c),FOLIAGE,6)
		ring(p.x,p.z,p.y+.091,.796,p.y+.714,0.,c.lightened(.134),FOLIAGE,6)
		jewel(p.x*1.749,p.y,p.z*1.749,.15,IVORY,CLOTH)
		if province==32 or province==24:
			rod(p,p-Vector3.UP*.966,.032,PINE)
			jewel(p.x,p.y-.982,p.z,.103,aura,GLASS)

# Planting within existing lamp or pedestal footprints. Above 2.4 metres
# the canopy may cross the road, the tree trunks themselves never do.
func _oasis(origin:Vector3,size:float,yaw:=0.):
	var before:=start(origin,yaw,size)
	var bend:=Vector3(.125,2.531,.12)
	var crown:=Vector3(.841,4.488,.19)
	rod(Vector3.DOWN*.17,bend,.204,BEAM,WOOD,7,.168)
	rod(bend,crown,.168,OAK,WOOD,7,.126)
	for j in 12:
		var a:=j*2.39996
		var high:=j%2==0
		var span:=2.121 if high else 2.48
		var q:=crown+Vector3(sin(a)*span,.233 if high else -1.198,cos(a)*span)
		var left:=Vector3(cos(a),0,-sin(a))*.359
		var color:=vary(Color("91b142") if high else Color("548343"))
		for k in 6:
			var t:=k/6.
			var u:=(k+1.)/6.
			var m:=crown.lerp(q,t)+Vector3.UP*(4.*t*(1.-t))
			var n:=crown.lerp(q,u)+Vector3.UP*(4.*u*(1.-u))
			for s in S:
				var start_edge:Vector3=m+left*s*sin(PI*t)-Vector3.UP*(.172*sin(PI*t))
				var tip:Vector3=n+left*s*sin(PI*u)-Vector3.UP*(.21*sin(PI*u))
				var c:=color if s>0. else color.darkened(.19)
				if k==0:face([m,n,tip],c,FOLIAGE)
				elif k==5:face([m,n,start_edge],c,FOLIAGE)
				else:face([m,n,tip,start_edge],c,FOLIAGE)
	for j in 4:jewel(crown.x+sin(j*1.571)*.221,crown.y-.193,crown.z+cos(j*1.571)*.221,.191,Color("ba761c"))
	frame=before

func _blackwood(origin:Vector3,size:float,yaw:float,leafy:bool):
	var before:=start(origin,yaw,size)
	var bark:=Color("241b31")
	var knee:=Vector3(.19,2.662,.11)
	var peak:=Vector3(-.437,5.887,.69)
	rod(Vector3.DOWN*.44,knee,.353,bark,WOOD,6,.231)
	rod(knee,peak,.234,bark,WOOD,6,.063)
	rod(peak,peak+Vector3(.334,.898,-.066),.068,bark,WOOD,5,0.)
	for i in 6:
		var from:=knee.lerp(peak,i*.148)
		var a:=i*2.39
		var elbow:=from+Vector3(sin(a),.361,cos(a))*(1.513-.135*i)
		var tip:=elbow+Vector3(sin(a+.63)*.746,1.39,cos(a+.63)*.746)
		rod(from,elbow,.15,bark,WOOD,5,.092)
		rod(elbow,tip,.093,bark,WOOD,5,.014)
		if leafy:
			var c:=vary(Color("17283a"))
			ring(elbow.x,elbow.z,elbow.y-.39,1.008,elbow.y+1.786,.091,c,FOLIAGE,7)
			ring(elbow.x,elbow.z,elbow.y+.31,.81,elbow.y+2.381,0.,c.lightened(.057),FOLIAGE,7)
			for j in 7:
				var a0:float=j*TAU/7
				var a1:float=(j+1)*TAU/7
				var lower:=elbow-Vector3.UP*.39
				var q:=lower+Vector3(sin(a0),0,cos(a0))
				var r:=lower+Vector3(sin(a1),0,cos(a1))
				var point:=lower+Vector3(sin(a0+.45)*1.31,-.491-.261*sin(3.71*j),cos(a0+.45)*1.31)
				face([r,q,point],c,FOLIAGE)
		else:
			rod(elbow.lerp(tip,.536),tip+Vector3(.632,.104,.067),.05,bark,WOOD,4,0.)
			rod(elbow,elbow-Vector3.UP*.614,.024,SOOT)
			jewel(elbow.x,elbow.y-.711,elbow.z,.107,aura,GLASS)
	if leafy:ring(peak.x,peak.z,peak.y-.687,1.13,peak.y+2.378,0.,Color("233144"),FOLIAGE,7)
	frame=before

func _road_posts():
	for s in S:
		var p:=Vector3(-4.282,0,2.132) if s<0. else Vector3(4.277,0,-2.184)
		if province==7:
			_oasis(p,1.15,s*1.73)
		elif province==15:
			_blackwood(p,.891,s*1.66,s>0.)
		else:
			rod(p,p+Vector3.UP*2.85,.176,BEAM,WOOD,6)
			band(p.x,p.z,2.78,.627,.182,BRONZE,METAL,8)
			_crest(p+Vector3.UP*2.95,.712,-s*.557)
