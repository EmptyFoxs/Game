extends "res://districts/architecture.gd"

# Indoor rooms and the streamed settlements use the same construction
# vocabulary, but only a walled district calls these large-scale builders.
func _square():
	roadside=false
	super._square()

# Each ten metre segment sits within the existing boundary. Its buttress
# is on the far side so even the narrow streets retain their full width.
func _fence():
	if province in [0,2]:
		super._fence()
		return
	var h:=2.62
	match province:
		1,8,17:
			h=2.81
			for j in 21:
				var x:=(j-10.)*.476
				var y:=1.721+.426*sin(j*.62)+rng.randf_range(.031,.311)
				rod(Vector3(x,-.162,0),Vector3(x,y,0),.247,vary(BEAM),WOOD,6)
				ring(x,0,y,.247,y+.537,0.,OAK,WOOD,6)
			for y in [.446,1.26]:box(0,y,.231,10,.177,.117,OAK,WOOD)
			if province==8:
				for j in 5:rod(Vector3(-5+j*2,.061,.289),Vector3(-3+j*2,1.546,.289),.114,BEAM)
		3,14,18,35:
			# A ruined aqueduct, seafront portico or pilgrim cloister.
			h=3.92 if province!=14 else 3.36
			if province==14:super._fence()
			else:box(0,.36,0,10,.83,.548,wall)
			var count:=4 if province in [14,35] else 3
			var w:=10./count
			for j in count:
				var x:=-5.+w*j
				var broken:=province==3 and j==1
				band(x,0,.018,.262,h-1.,IVORY,STONE,7)
				band(x,0,h-1.,.34,.231,BRASS,METAL,7)
				if broken:continue
				for i in 8:
					var a:=i*PI/8
					var b:=(i+1)*PI/8
					var p:=Vector3(x+w*.5*(1.-cos(a)),h-.863+.84*sin(a),0)
					var q:=Vector3(x+w*.5*(1.-cos(b)),h-.863+.84*sin(b),0)
					rod(p,q,.256,wall,STONE,6)
				box(x+w*.5,h+.065,0,w,.236,.581,IVORY)
				if province==18:jewel(x+w*.5,h-.336,0,.192,aura,GLASS)
		4,5,24,28,32,33:
			super._fence()
			h=3.52 if province in [5,32,33] else 2.73
			if school=="grove":
				for s in S:
					var p:=Vector3(s*2.5,0,-.19)
					rod(p,p+Vector3.UP*h,.338,BEAM,WOOD,7,.147)
					for k in S:
						rod(p+Vector3.UP,p+Vector3(1.1*k,h-.158,0),.139,BEAM)
					for j in 4:jewel(p.x+(j-1.5)*.816,h-.157+.164*sin(j),p.z,.878,PINE,CLOTH)
				box(0,h-.48,0,10,.139,.785,BEAM,WOOD)
		6,15,19,20,27:
			h=3.89 if province in [15,27] else 3.042
			box(0,.499,0,10,1.081,.443,wall)
			for i in 20:
				var x:=(i-9.5)*.5
				var y:=h-.717-.66*cos(i*PI*.2)
				rod(Vector3(x,1.006,0),Vector3(x,y,0),.073,IRON,METAL)
				ring(x,0,y,.152,y+.488,0.,IVORY if province==19 else BRONZE,METAL,5)
				if province==15 and i%5==0:jewel(x,y+.267,0,.133,aura,GLASS)
			for y in [1.073,h-1.486]:box(0,y,0,10,.142,.221,IRON,METAL)
			if province==27:
				for j in 3:box(0,1.81+j*.351,0,10,.14,.187,SOOT,METAL)
		7,10,31:
			h=3.818 if province==31 else 3.212
			box(0,1.161,0,10,2.406,.52,wall)
			for j in 8:
				var x:=(j-3.5)*1.25
				box(x,2.479,0,.884,.306,.54,wall)
				if province==7:
					box(x,2.733,0,.446,.228,.499,wall)
					box(x,1.618,.267,.117,.646,.042,BEAM,WOOD)
				elif province==31:box(x,2.827,0,.913,.477,.564,wall)
				else:box(x,1.946,.25,.483,.677,.162,BRONZE,METAL)
			for y in [.37,2.147]:box(0,y,0,10,.141,.618,Color("a74c29"))
			for s in S:box(s*2.5,1.446,-.216,.76,2.924,1.139,wall)
		9,21,22:
			super._fence()
			h=1.69 if province!=22 else 2.641
			for s in S:
				var p:=Vector3(s*4,0,0)
				if province==9:
					for j in 4:ring(p.x-.482*s*j,-.54,-.82,.831,.633+.327*sin(j),0.,IVORY,STONE,6)
				elif province==21:
					rod(p,p+Vector3.UP*2.394,.086,BEAM)
					rod(p+Vector3.UP*2.394,Vector3(s*1.9,.735,0),.043,OAK)
					for j in 6:
						var q:=p.lerp(Vector3(s*1.9,0,0),j/6.)
						rod(q+Vector3.UP*(2.39-.279*j),q+Vector3.UP*.672,.023,IVORY)
				else:
					rod(p,p+Vector3.UP*2.391,.143,IRON,METAL)
					rod(p+Vector3.UP*2.291,Vector3(0,1.976,0),.143,BRONZE,METAL)
		11,13,23,26,29,30,34:
			h=3.736
			for j in 14:
				var x:=(j-6.5)*.714
				var y:=1.217+rng.randf_range(.29,2.281)
				var p:=Vector3(x,y,-.308)
				var q:=p+Vector3(.177,.327+rng.randf()*.699,-.138)
				var c:=vary(SNOW if province==11 else wall)
				rod(Vector3(x,-.313,-.174),p,.539,c,STONE,6,.392)
				rod(p,q,.395,aura if j%3==0 else c,GLASS if j%3==0 else STONE,6,0.)
				if province in [26,30]:rod(Vector3(x,0,.223),p+Vector3(0,0,.351),.059,FIRE,GLASS)
		12:
			h=3.376
			for i in 5:
				var p:=Vector3(i*2-5,0,0)
				rod(p,p+Vector3.UP*2.811,.147,BEAM)
				for s in S:
					var q:=p+Vector3(1.+s,0,0)
					rod(q,p+Vector3(1.-s,2.582,0),.113,OAK)
			for y in [.256,1.623,2.739]:box(0,y,0,10,.204,.432,BEAM,WOOD)
			box(0,2.882,0,10,.126,.68,IRON,METAL)
		16,25:
			super._fence()
			h=3.417
			for s in S:
				var a:=Vector3(s*4.18,0,-.291)
				rod(a,a+Vector3.UP*h,.304,wall,STONE,6)
				ring(a.x,a.z,h,.589,h+.946,0.,SNOW if province==25 else roof,TILE,7)
	# A bastion has a solid footing outside the street. Its crown is visible
	# above the wall even from a low camera on the approach.
	var wood:=province in [1,4,5,8,9,12,17,21,32]
	var plinth:=BEAM if wood else wall
	var m:=WOOD if wood else STONE
	band(0,-.576,-.827,.823,h+.827,plinth,m,8)
	band(0,-.576,h-.243,.918,.244,BRONZE,METAL,8)
	_crest(Vector3(0,h,-.576),.845)

# Capitals have a covered gate, frontier towns a light open trestle.
# Leave at least 3.3 m under the span; banners are independent siege meshes.
func _arch():
	if province in [0,2]:
		super._arch()
		return
	var timber:=school in ["grove","camp","lodge","pier","caravan","stave"]
	var c:=BEAM if timber else wall
	var mat:=WOOD if timber else STONE
	var high:=school in ["spire","chapel","infernal","prism","bone"]
	for s in S:
		var x:float=s*2.92
		var h:=4.715
		band(x,0,0,.779,.456,STONE_GREY,STONE,8)
		if timber:
			for k in S:rod(Vector3(x+.343*k,.331,0),Vector3(x+.276*k,h,0),.294,c,WOOD,6)
			for y in [1.14,3.381]:box(x,y,0,1.441,.19,.692,OAK,WOOD)
		else:
			ring(x,0,.434,.786,h,.643,c,mat,8)
			for k in S:
				var p:=Vector3(x+k*.427,.392,.51)
				rod(p,p+Vector3.UP*4.373,.127,IVORY if not high else IRON,STONE,6)
		flag(x,3.349,.742,.889,2.27,cloth)
		band(x,0,h-.268,.933,.276,BRONZE,METAL,8)
		for k in S:
			var p:=Vector3(x,3.652,k*.29)
			var q:=Vector3(s*1.671,4.62,k*.29)
			rod(p,q,.202,c,mat,6)
			if high:
				rod(q,Vector3(0,6.56,k*.29),.211,roof,TILE,6)
				rod(p,Vector3(x*1.346,5.823,k*.29),.251,IRON,METAL,5,0.)
	box(0,4.52,0,6.449,.382,.816,c,mat)
	box(0,4.741,0,6.717,.156,.941,BRASS,METAL)
	var y:=4.811
	if high:
		ring(0,0,4.811,.569,6.602,.294,roof,TILE,7)
		y=6.583
	elif school in ["pagoda","garden"]:
		_pagoda(4.541,1.256,4.803,1.079)
		y=5.852
	elif school in ["forum","court","terrace"]:
		_pediment(3.916,1.191,4.814,1.51)
		y=6.068
	elif school in ["grove","stave","lodge","caravan","camp"]:
		for j in 9:
			var x:=(j-4.)*.689
			face([Vector3(x-.339,4.811,.463),Vector3(x+.339,4.811,.463),Vector3(x,3.69+.296*sin(j*.791),.626)],cloth if j%2 else IVORY,CLOTH)
	else:
		for j in 7:box((j-3.)*.914,5.073,0,.416,.521,.528,c,mat)
	band(0,0,y-.127,1.124,.224,BRONZE,METAL,8)
	_crest(Vector3(0,y+.093,0),1.147)

func _keep():
	super._keep()
	if province in [0,2]:return
	# The royal standard sits in front at z=1.091. Lanterns and lookouts
	# rise behind it on the inner court, never over the castle interaction.
	if province in [15,16,18,30,34]:
		for s in S:
			var p:=Vector3(s*2.518,4.956,.342)
			rod(p,Vector3(s*.513,8.317,-.746),.139,BRASS,METAL,6)
		_crest(Vector3(0,7.736,-.804),1.212)
		return
	if province in [10,33]:
		_crest(Vector3(0,7.149,0),.883)
		return
	if province in [28,32]:
		for s in S:_crest(Vector3(s*2.511,6.881,.311),.833)
		return
	var h:=6.137 if province in [3,9,11,14,20,22,23,25,27,31,35] else 5.137
	if province in [3,14,35]:
		for s in S:
			for k in S:band(s*1.237,-.571+k*.932,3.869,.249,h-3.869,IVORY,STONE,8)
		box(0,h,-.571,3.518,.381,2.936,IVORY)
	else:
		ring(0,-.567,3.846,1.624,h,1.271,wall,STONE,9)
		for j in 5:
			var p:=polar(0,4.453,-.567,1.437,(j-2)*.673)
			rod(p,p+Vector3.UP*(h-4.643),.109,light,GLASS,6)
	band(0,-.567,h-.104,1.773,.314,BRONZE,METAL,10)
	_crest(Vector3(0,h+.191,-.567),1.425)

func _lodge(inn:bool):
	super._lodge(inn)
	if province in [0,2]:return
	var h:=4.88 if inn else 2.85
	var d:=2.05 if inn else 1.77
	if biome in ["clay","mine","ash","fort"]:
		# A view into the working roof yard.
		_crest(Vector3(-.813,h+.078,.144),.774)
	elif province in [7,15]:
		if province==7:_oasis(Vector3(-1.317,0,d-.441),1.321,-2.13)
		else:_blackwood(Vector3(-1.714,0,d-.263),.901,-2.03,false)
	else:
		# A projecting guild sign at roof level, clear of doors and players.
		var x:=1.312
		rod(Vector3(x,h-.811,d-.411),Vector3(x,h+.271,d+.731),.147,BEAM)
		band(x,d+.514,h+.163,.66,.163,BRONZE,METAL,8)
		_crest(Vector3(x,h+.318,d+.514),.526,.413)

func _landscape():
	super._landscape()
	for side in 4:
		var old:=start(Vector3.ZERO,PI*.5*side)
		if province==7:
			_desert(side)
		elif province==15:
			for j in 26:
				var p:=Vector3(-21.+j*1.648,-.18,-rng.randf_range(21.649,25.389))
				if side==2 and absf(p.x)<3.14:continue
				_blackwood(p,rng.randf_range(.867,1.838),rng.randf()*TAU,j%3!=1)
		else:
			# A second skyline on the far bank / ridge. Towns with a royal
			# court have an upper district with its own bridges and arcades.
			for j in 3:
				var p:=Vector3((j-1)*14+rng.randf_range(-2.21,2.24),0,-30.1)
				if j==1 and side==2:continue
				var capital:=province in [0,3,5,14,16,18,27,30,31,32,33,34,35]
				var h:=rng.randf_range(8.4,12.3) if capital else rng.randf_range(3.21,7.71)
				var r:=2.29 if capital else 1.57
				ring(p.x,p.z,-1.15,r*1.29,h,r,wall,STONE,8)
				band(p.x,p.z,h-.27,r*1.075,.387,BRONZE,METAL,8)
				for k in 3:box(p.x+(k-1.)*.731,h-1.51,p.z+r-.11,.25,1.419,.34,aura,GLASS)
				_crest(p+Vector3.UP*(h+.104),r)
				if capital and j==1:
					box(p.x,h-2.64,p.z,26.,.501,1.948,wall)
					for k in 8:
						var x:=p.x+(k-3.5)*3.311
						rod(Vector3(x,0,p.z),Vector3(x,h-2.763,p.z),.491,IVORY,STONE,6)
		frame=old

func _desert(side:int):
	# Offset dune ridges prevent a circular mound silhouette. The side
	# facing the wind is pale, the slip face is steep and amber.
	for j in 9:
		var x:=(j-4.)*5.531
		if side==2 and absf(x)<3.5:continue
		var z:=-rng.randf_range(25.416,27.966)
		var h:=rng.randf_range(1.381,4.311)
		for k in 10:
			var a:=k*PI*.1
			var b:=(k+1)*PI*.1
			var p:=Vector3(x-6*cos(a),h*sin(a),z+.7*sin(2.*a))
			var q:=Vector3(x-6*cos(b),h*sin(b),z+.7*sin(2.*b))
			for s in S:
				var r:=Vector3(x-7.9*cos(a),-.134,z+s*4.29*sin(a))
				var t:=Vector3(x-7.9*cos(b),-.134,z+s*4.29*sin(b))
				_inlay([p,q,t,r],Color("e0a461") if s>0 else Color("bd6c32"),CLOTH)
		if j%2==0:_oasis(Vector3(x,0,-21.947),rng.randf_range(1.063,1.642),rng.randf()*TAU)

# Frontier's low ridge is visible between the stepped clay battlements.
# Keep the open space between the dunes free of the default stone stacks.
func _border_piece(index:int):
	if province==7:
		if index%3!=0:return
		var tent:=start(Vector3(0,1.64,0),rng.randf_range(-.26,.26))
		band(0,0,-1.73,1.87,2.81,wall,STONE,8)
		_canopy(2.267,2.267,1.076,1.36)
		frame=tent
	elif province==15:
		if index%4==0:super._border_piece(index)
		else:_blackwood(Vector3.ZERO,rng.randf_range(1.08,1.64),index*2.39,true)
	else:super._border_piece(index)
