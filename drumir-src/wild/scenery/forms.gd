extends "res://wild/places/atelier.gd"
# Material slots of wild/terrain/scatter. Solid colour is the cloth slot
# with the flexible end disabled. Only actual pennants should lift in wind.
const PAINT=7
const SANDSTONE=13
const LAMP=5
const BRIGHT=6
const LOG=2
const ROCK=1
const BONE=Color("ffedbc")
const LEAF=Color("77be64")
const JADE=Color("26dba0")
const SKY=Color("3bbbee")
const VIOLET=Color("bb78ec")
const RED=Color("d5442a")
const CLAY=Color("d46736")
const INK=Color("392f43")
const P=Vector3.ZERO
const U=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK

func make(key:String)->ArrayMesh:
	rng.seed=key.hash()*91+78
	if key in ["witch","willow","fir"]:return preload("res://wild/scenery/blackwood.gd").new().tree(key)
	match key:
		"golem","crane","ballista","fallen":relic(key)
		"yucca","scree","briar":ground(key)
		"saguaro","prickly","ribs","hoodoo","ochre","trail","shale":desert(key)
		"sheaves","hive","basket","sprout","lotus","fern","thorn","fungus","cypress","nest","vine":garden(key)
		"anchor","buoy","lens","beacon","copper","ice","salt","crystal","jade","stalagmite","agate":marine(key)
		_:ruins(key)
	for i in _uv.size():
		if _uv[i].x==PAINT:_uv[i].y=1.
	return finish()

func debris(c:Color):
	for i in 7:
		var a:=TAU*i/7.+.41
		var r:=rng.randf_range(.09,.24)
		var at:=polar(0,.04,0,rng.randf_range(.51,.88),a)
		jewel(at.x,at.y,at.z,r,vary(c),PAINT)

# Asymmetric erosional shelves. Reuse the horizontal profile at every level
# so veins turn around the buttresses and follow the windward face.
func spire(red:bool):
	var widths:=[1.,.91,.74,.69,.56,.43,.37,.59,.69,.57]
	var levels:=[-.49,.10,.16,.29,.33,.59,.64,.71,.89,.97]
	var tones:=["8d3827","b54d2d","cf6339","e8834d","cb5834","b84d2c","d26c38","c85a31","dd7245","e69054"]
	var prior:=PackedVector3Array()
	for k in levels.size():
		var t:float=levels[k]
		var band_color:=Color(tones[k]) if red else Color(tones[k]).lerp(Color("f1bd6b"),.5)
		var row:=PackedVector3Array()
		for i in 10:
			var a:=TAU*i/10.
			var d:float=(widths[k]*(.99+.14*cos(a*4.)+.05*sin(k*2.+i)) if red else (.74*widths[k]+.24*(1.-t)))
			row.append(Vector3(sin(a)*d+.27*t,t*3.46+.16*cos(a+.77)+.065*sin(3.*a+t*4.),cos(a)*d))
		for i in 10:
			var j:=(i+1)%10
			if k:face([prior[i],prior[j],row[j],row[i]],vary(band_color,.91,1.04),SANDSTONE)
			if k==9:face([row[i],row[j],Vector3(.27,3.42,0)],vary(Color("e5965c")),SANDSTONE)
		prior=row

func cactus(x:float,z:float,y:float,h:float,r:float):
	var tint:=Color("459965")
	ring(x,z,y,r*.77,y+h,r,tint,PAINT,10)
	ring(x,z,y+h,r,y+h+r*.64,r*.71,LEAF,PAINT,10)
	ring(x,z,y+h+r*.64,r*.71,y+h+r,.0,LEAF,PAINT,10)
	for i in 8:
		var a:=TAU*i/8.
		rod(polar(x,y,z,r*.76,a),polar(x,y+h,z,r,a),.028,LEAF,PAINT,3,.019)
		for n in 5:
			var f:=.14+.19*n
			rod(polar(x,y+h*f,z,r*(.75+f*.25),a),polar(x,y+h*f+.088,z,r*(1.04+f*.25),a),.017,BONE,PAINT,3,.0)
	for i in 3:
		var p:=polar(x,y+h+r,z,.065,i*2.1)
		jewel(p.x,p.y,p.z,.087,Color("ff365b"),PAINT)

func desert(key:String):
	match key:
		"saguaro":
			cactus(0,0,-.34,3.4,.28)
			for side in S:
				var y:float=1.24+.39*side
				var elbow:=Vector3(.71*side,y+.14,.15*side)
				var lower:=elbow*Vector3(.74,1.,.74)-U*.177
				rod(U*y-U*.048,lower,.214,Color("47935c"),PAINT,8)
				rod(lower,elbow+U*.074,.214,Color("47935c"),PAINT,8)
				jewel(lower.x,lower.y,lower.z,.243,Color("47935c"),PAINT)
				jewel(elbow.x,elbow.y,elbow.z,.238,Color("47935c"),PAINT)
				cactus(elbow.x,elbow.z,elbow.y-.05,1.17-.16*side,.202)
			debris(CLAY)
		"prickly":
			for i in 6:
				var p:=polar(0,0,0,.49,i*2.4)
				var h:=.32+.129*i
				ring(p.x,p.z,-.24,.11,h*.64,.29,Color("468e5c"),PAINT,7)
				ring(p.x,p.z,h*.64,.29,h,.13,Color("8db852"),PAINT,7)
				jewel(p.x,h,p.z,.129,Color("ff5755"),PAINT)
				for j in 5:
					var v:=polar(p.x,h*.64,p.z,.27,j*1.26)
					rod(v,polar(p.x,h*.64+.06,p.z,.36,j*1.26),.029,IVORY,PAINT,3,.0)
		"ribs":
			rod(-X*.94+U*.19,X*.85+U*.13,.112,BONE,PAINT,6)
			for i in 6:
				var origin:=X*(i*.31-.78)
				var rise:=1.-absf(i-2.4)*.16
				for side in S:
					var knee:=origin+Vector3(.08,.24,side*.49)*rise
					var bend:=origin+Vector3(.1,.73,side*.67)*rise
					rod(origin-U*.13,knee,.084,BONE,PAINT,5)
					rod(knee,bend,.084,BONE,PAINT,5,.069)
					rod(bend,origin+Vector3(.18,1.2,.43*side)*rise,.069,BONE,PAINT,5,.006)
		"hoodoo","ochre":
			spire(key=="hoodoo")
			var old:=start(Vector3(-.58,0,.46),1.14,.5)
			spire(key=="hoodoo")
			frame=old
			debris(CLAY)
		"trail":
			band(0,0,-.32,.15,2.85,BEAM,LOG,7)
			for i in 3:
				var side:=1. if i!=1 else -1.
				var p:=Vector3(.64*side,2.21-i*.42,.24)
				box(0,p.y,.12,1.34,.34,.157,BEAM,LOG)
				face([p+U*.24,p+X*side*.37,p-U*.24],BRASS,PAINT)
				for j in 2:
					var q:=p-X*side*(.36+j*.27)
					for signum in S:rod(q,q-X*side*.16+U*signum*.112,.046,BONE,PAINT)
			band(0,0,2.49,.169,.113,RED,PAINT)
			debris(CLAY)
		"shale":
			for i in 5:
				var p:=polar(0,0,0,.43,2.4*i)
				var h:=.27+.24*i
				ring(p.x,p.z,-1.29,.56,h,.38,vary(CLAY),SANDSTONE,6)
				band(p.x,p.z,h,.41,.112,BRASS,SANDSTONE,6)

func garden(key:String):
	match key:
		"sheaves":
			for i in 3:
				var p:=polar(0,0,0,.44,i*2.1)
				var h:=1.14+.17*i
				ring(p.x,p.z,-.23,.44,.71,.21,BRASS,PAINT,9)
				ring(p.x,p.z,.71,.21,h,.37,Color("ffc350"),PAINT,9)
				band(p.x,p.z,.64,.26,.14,BRONZE,PAINT)
				for j in 10:
					var q:=p+polar(0,h,0,.27,j*.628)
					rod(q-U*.34,q+U*rng.randf_range(.06,.39),.103,vary(BONE),PAINT,4,.02)
		"hive","basket","nest":
			var hive:=key=="hive"
			var nest:=key=="nest"
			var y:=1.31 if nest else .03
			if nest:rod(-U*.35,U*1.36,.46,BEAM,LOG,6,.31)
			for i in 7:
				var radius:=.47+.09*sin(.55*i)+(.16 if nest else .0)
				band(0,0,y+i*.105,radius,.113,vary(BRASS if hive else OAK),PAINT,9)
			if hive:
				ring(0,0,.76,.48,1.28,.0,BONE,PAINT,10)
				box(0,.21,.57,.24,.19,.1,SOOT,PAINT)
			else:
				for i in 9:
					var p:=polar(0,y+.74,0,.41,i*.698)
					if nest:rod(p*Vector3(1.36,.91,1.36),p*Vector3(2.2,1.1,2.2),.06,BEAM,LOG)
					else:rod(Vector3(p.x,-.19,p.z),p*1.26,.055,BRONZE,LOG)
					jewel(p.x*.69,p.y,p.z*.69,.213,vary(BONE if nest else STONE_GREY),PAINT)
				jewel(0,y+.87,0,.24,IVORY if nest else SOOT,PAINT)
		"cypress":
			band(0,0,-.34,.19,2.,BEAM,LOG)
			for i in 5:ring(0,0,.49+i*.53,.96-i*.126,2.19+i*.53,.0,vary(PINE),PAINT,8)
		"thorn","vine":
			for i in 7:
				var base:=polar(0,-.25,0,.36,i*2.4)
				var tip:=polar(0,1.53+.21*i,0,.19,i*2.4+2.)
				var elbow:=polar(0,.83,0,.79,i*2.4+1.5)
				rod(base,elbow,.16,BEAM,LOG,6,.09)
				rod(elbow,tip,.13,INK if key=="thorn" else PINE,PAINT,6,.014)
				if key=="thorn":rod(elbow,elbow*1.44,.13,SOOT,PAINT,4,.0)
				else:jewel(tip.x,tip.y,tip.z,.21,Color("ff6295"),PAINT)
			debris(LEAF if key=="vine" else INK)
		"fungus":
			for i in 8:
				var p:=polar(0,0,0,.62,i*2.4)
				var h:=.44+i*.207
				band(p.x,p.z,-.22,.064,.22+h,IVORY,PAINT,6)
				ring(p.x,p.z,h-.15,.36,h+.17,.08,vary(VIOLET),PAINT,8)
				jewel(p.x,h+.16,p.z,.088,SKY,LAMP)
		_:
			var lotus:=key=="lotus"
			var stem:=key=="sprout"
			var h:=1.44 if stem else .18
			band(0,0,-.37,.117,h+.39,PINE,PAINT)
			for i in 16:
				var t:=i*TAU/16.
				var q:=polar(0,h,0,.4,t)
				var l:=polar(0,h+.23,0,1.04,t)
				var half:=polar(0,0,0,.18,t+PI*.5)
				if i%2:
					q.y+=.45
					l=polar(0,h+.81,0,.67,t)
				var c:=vary(Color("ff8db1") if lotus and i%2 else LEAF)
				face([U*h,q+half,l,q-half],c,PAINT)
				rod(U*h,q+U*.08,.034,BONE,PAINT,3)
				if not lotus and not stem:
					for side in S:
						for j in 4:
							var a:=q.lerp(l,j*.2)
							face([a,a+half*side*1.65+(l-q)*.2,a+(l-q)*.21],vary(PINE),PAINT)
			jewel(0,h+.43,0,.21,BRASS if lotus else LEAF,PAINT)

func wheel(origin:Vector3,r:float,c:Color):
	for i in 12:
		var a:=TAU*i/12.
		var p:=origin+(X*cos(a)+U*sin(a))*r
		var q:=origin+(X*cos(a+PI/6.)+U*sin(a+PI/6.))*r
		rod(p,q,.085,c,BRIGHT)
		if i%2==0:rod(origin,p,.058,c,BRIGHT)
		rod(p,p+(p-origin)*.19,.082,BRASS,BRIGHT)
	jewel(origin.x,origin.y,origin.z,.17,BRASS,BRIGHT)

func marine(key:String):
	match key:
		"anchor":
			band(0,0,-.25,.103,2.06,IRON,BRIGHT)
			for signum in S:
				var e:=Vector3(signum*.76,.73,0)
				rod(U*.13,e,.13,IRON,BRIGHT)
				rod(e,e+U*.49,.22,IRON,BRIGHT,4,.0)
			box(0,1.56,0,1.43,.18,.23,OAK,LOG)
			wheel(U*2.12,.29,BRASS)
		"copper":
			band(0,0,-.3,.24,1.91,BEAM,LOG)
			wheel(U*1.37+Z*.3,.81,CLAY)
			wheel(U*.57+Z*.52-X*.51,.42,BRASS)
		"beacon","lens","buoy":
			var h:=1.0 if key=="buoy" else 2.14
			var dye:Color={"beacon":FIRE,"lens":SKY,"buoy":RED}[key]
			ring(0,0,-.36,.77,h,.36,STONE_GREY if key!="buoy" else RED,PAINT,8)
			for j in 3:band(0,0,h*(.15+j*.36),.69-.136*j,.13,IVORY,PAINT,8)
			band(0,0,h,.59,.12,IRON,BRIGHT)
			if key=="lens":
				jewel(0,h+.66,0,.52,dye,LAMP)
				wheel(U*(h+.67),.69,BRASS)
			else:
				band(0,0,h+.1,.32,.64,dye,LAMP,6)
				for side in S:box(.36*side,h+.42,.04,.073,.76,.19,IRON,BRIGHT)
				ring(0,0,h+.77,.49,h+1.19,.0,BRONZE,BRIGHT,6)
		_:
			var tint:Color={"ice":SKY,"salt":IVORY,"crystal":Color("74fde8"),"jade":JADE,"stalagmite":STONE_GREY,"agate":VIOLET}[key]
			for i in 6:
				var a:=TAU*i/6.
				var p:=polar(0,-.34,0,.35,a)
				var q:=polar(0,.71+i*.41,0,.71,a)
				if key=="salt":q.y*=.48
				var r:=.15 if key=="stalagmite" else .33
				var kind:=ROCK if key=="stalagmite" else PAINT
				rod(p,q,.41,vary(tint),kind,5,r)
				rod(q,q+U*.59,r,tint.lightened(.34),kind,5,.0)
				if key in ["jade","agate","crystal"]:rod(q,q+U*.127,r+.04,BRASS if key=="jade" else tint,LAMP,5)
			debris(tint)

func ruins(key:String):
	match key:
		"bolts","stake":
			for i in 5:
				var p:=polar(0,-.27,0,.36,i*2.4)
				var q:=polar(0,1.38+i*.23,0,.69,i*2.4)
				var tint:=IRON if key=="bolts" else IVORY
				rod(p,q,.121,OAK,LOG,6)
				rod(q,q+U*.62,.18,tint,BRIGHT if key=="bolts" else PAINT,5,.0)
			band(0,0,.68,.58,.13,BRONZE,PAINT)
			band(0,0,.91,.62,.093,BRONZE,PAINT)
		"snag","fang","horns":
			var bone:=key=="fang"
			var tint:=BONE if bone else (STONE_GREY if key=="snag" else SOOT)
			if key=="snag":
				band(0,0,-.37,.34,3.49,tint,ROCK,6)
				jewel(.0,3.08,.0,.37,JADE,LAMP)
			for side in S:
				var elbow:=Vector3(side*.77,1.12,0)
				var top:=Vector3(side*(.35 if bone else 1.),2.39+side*.26,.07)
				rod(X*.29*side-U*.48,elbow,.46,tint,PAINT,6,.28)
				rod(elbow,top,.28,tint,PAINT,6,.0)
				if key=="snag":rod(elbow,elbow+Vector3(-side*.37,.7,.46),.16,tint,ROCK,6,.0)
			if key=="horns":jewel(0,1.3,0,.47,RED,LAMP)
			debris(tint)
		"portico","bell","winch":
			var stone:=key=="portico"
			var tint:=IVORY if stone else OAK
			var mat:=0 if stone else LOG
			for side in S:
				box(side*.73,1.,0,.31,2.81,.53,tint,mat)
				box(side*.73,.14,0,.51,.44,.71,tint,mat)
				box(side*.73,2.21,0,.48,.21,.61,BRASS,BRIGHT)
			box(0,2.57,0,2.16,.31,.69,tint,mat)
			if key=="bell":
				ring(0,0,1.03,.58,1.44,.34,BRASS,BRIGHT,10)
				ring(0,0,1.44,.34,2.04,.27,BRASS,BRIGHT,10)
				band(0,0,2.04,.083,.43,IRON,BRIGHT)
				jewel(.0,.97,.0,.18,BRASS,BRIGHT)
			if key=="winch":
				rod(X+U*1.6,-X+U*1.6,.28,BEAM,LOG,8)
				band(0,0,.52,.043,1.,BRONZE,LOG)
				band(0,0,.11,.44,.47,IRON,BRIGHT,7)
				jewel(0,.57,0,.34,BRASS,BRIGHT)
			if stone:
				for side in S:rod(U*3.34,Vector3(side*1.21,2.68,0),.185,IVORY,0)
				debris(IVORY)
		"cat","effigy":
			band(0,0,-.31,.7,.59,STONE_GREY,0,8)
			var tint:=BONE if key=="cat" else IVORY
			ring(0,0,.24,.61,1.29,.37,tint,PAINT)
			ring(0,0,1.29,.37,1.96,.64,tint,PAINT)
			band(0,0,1.96,.38,.22,BRASS,BRIGHT)
			jewel(0,2.49,0,.56,tint,PAINT)
			for side in S:
				if key=="cat":
					rod(Vector3(side*.29,2.69,0),Vector3(side*.48,3.18,0),.227,tint,PAINT,4,.0)
					jewel(side*.16,2.49,.41,.073,JADE,LAMP)
				else:rod(Vector3(side*.47,1.91,0),Vector3(side*.91,1.09,.4),.21,tint,PAINT)
			if key=="effigy":
				var spear:=Vector3(-.9,0,.4)
				rod(spear-U*.27,spear+U*3.4,.061,BRASS,BRIGHT,6)
				rod(spear+U*3.37,spear+U*3.89,.16,IVORY,BRIGHT,4,.0)
				band(0,0,2.64,.43,.09,BRASS,BRIGHT,9)
				jewel(0,2.48,.48,.12,IVORY,PAINT)
				for side in S:
					jewel(side*.19,2.54,.38,.068,INK,PAINT)
					rod(Vector3(side*.29,2.74,.15),Vector3(side*.56,3.07,.01),.107,BRASS,BRIGHT,4,.0)
					rod(Vector3(side*.37,1.94,.32),Vector3(.0,1.64,.55),.067,BRASS,BRIGHT)
				jewel(0,1.64,.59,.13,JADE,BRIGHT)
				for i in 12:
					var t:=i*TAU/12.
					rod(polar(0,.32,0,.58,t),polar(0,1.28,0,.36,t),.055,IVORY,PAINT,4)
			else:
				for side in S:
					for i in 3:
						var a:=Vector3(.13*side,2.33,.48)
						rod(a,a+Vector3(side*.46,.07*(i-1),.04),.021,BRASS,BRIGHT,3,.0)
				var bend:=Vector3(.93,1.07,-.24)
				rod(Vector3(0,.47,-.36),bend,.106,BONE,PAINT,6)
				rod(bend,bend+U*.57,.106,BONE,PAINT,6,.067)
				jewel(0,2.35,.46,.067,ROSE,PAINT)
		"chains","shield","seal":
			band(0,0,-.37,.27,2.78,INK,ROCK,6)
			if key=="chains":
				box(0,2.21,0,1.86,.22,.29,SOOT,BRIGHT)
				for side in S:
					for i in 6:
						var q:=Vector3(side*.69,2.14-.31*i,0)
						var width:=(X if i%2 else Z)*.126
						for j in S:
							rod(q+width*j,q+U*.213,.051,IRON,BRIGHT)
							rod(q+width*j,q-U*.213,.051,IRON,BRIGHT)
			else:
				var center:=Vector3(0,1.65,.38)
				var hue:=JADE if key=="shield" else VIOLET
				for i in 8:
					var a:=i*PI/4.
					var p:=center+(X*cos(a)+U*sin(a))*.81
					var q:=center+(X*cos(a+PI/4.)+U*sin(a+PI/4.))*.81
					rod(p,q,.083,BRASS,BRIGHT)
					if key=="shield":face([p,q,center+Z*.16],vary(PINE),PAINT)
					else:rod(p,center+Z*.1,.049,VIOLET,LAMP)
				jewel(0,1.65,.58,.21,hue,LAMP)
		"altar","spire","hourglass","ore":
			band(.0,.0,-.35,.82,.62,STONE_GREY,ROCK,8)
			band(.0,.0,.27,.71,.22,INK,ROCK,8)
			if key=="hourglass":
				ring(0,0,.489,.61,1.54,.08,BRASS,BRIGHT,8)
				ring(0,0,1.54,.08,2.6,.61,BRASS,BRIGHT,8)
				band(0,0,2.6,.81,.21,INK,ROCK,8)
				for i in 4:
					var p:=polar(0,.47,0,.67,i*PI*.5+PI*.25)
					rod(p,p+U*2.17,.064,OAK,LOG,6)
			if key=="spire":
				ring(0,0,.49,.56,3.66,.07,INK,PAINT,5)
				jewel(0,3.36,0,.26,VIOLET,LAMP)
				for i in 3:band(0,0,.65+i*.46,.57-.079*i,.074,BRASS,BRIGHT,5)
			if key=="altar":
				box(0,.73,0,1.44,.46,1.26,INK,0)
				box(0,1.,0,1.63,.14,1.36,BRASS,BRIGHT)
				jewel(.0,1.44,.0,.41,VIOLET,LAMP)
			if key=="ore":
				for i in 6:
					var p:=polar(0,.43,0,.43,i*2.4)
					rod(p,p*1.34+U*i*.17,.3,BRASS,BRIGHT,6,.17)
					jewel(p.x*1.34,p.y*1.34+i*.17,p.z*1.34,.197,BONE,BRIGHT)

# Three low-profile groundcover meshes are tilted to the local terrain by
# Scenery. Include a small scree apron so stalks have a root on steep slopes.
func ground(key:String):
	var dark:=key=="briar"
	var dry:=key=="yucca"
	for i in 9:
		var t:=i*2.4
		var p:=polar(0,.026,0,rng.randf_range(.19,.83),t)
		jewel(p.x,p.y,p.z,rng.randf_range(.044,.143),vary(INK if dark else (BRASS if dry else CLAY)),PAINT)
	if dry or dark:
		for i in 16:
			var t:=i*2.4
			var side:=polar(0,0,0,.072,t+PI*.5)
			var p:=polar(0,.08,0,.155,t)
			var mid:=polar(0,.21,0,.283,t)
			var tip:=polar(0,.28+i*.025,0,.625-i*.029,t)
			var tint:=vary(Color("69558d") if dark else Color("789953"))
			face([p-side,mid,tip],tint,PAINT)
			face([p+side,tip,mid],tint.darkened(.18),PAINT)
			face([p-side,P-U*.118,p+side,mid],tint.darkened(.3),PAINT)
	if dark:
		for i in 3:
			var p:=polar(0,.17+i*.076,0,.43,i*.71)
			rod(p-U*.42,p,.02,IVORY,PAINT)
			ring(p.x,p.z,p.y,.133,p.y+.074,.053,Color("6ba6ca"),LAMP,6)
			jewel(p.x,p.y+.084,p.z,.062,Color("c8faf4"),PAINT)
	else:
		for i in 15:
			var p:=polar(.41,-.06,.23,.13,2.4*i)
			var q:=polar(.41,.23+i*.023,.23,.5-i*.027,2.4*i+.26)
			var edge:=polar(0,0,0,.039,i*2.4+PI*.5)
			face([p+edge,p-edge,q],vary(Color("dbbb76")),PAINT)
			if i%4==0:rod(q,q+U*.114,.027,BONE,PAINT,3,.0)

func relic(key:String):
	match key:
		"golem":
			# A broken automaton embedded in the ground outside Freetown.
			band(0,0,-.32,.72,.72,SOOT,BRIGHT,7)
			ring(0,0,.38,.59,1.5,.87,BRONZE,BRIGHT,7)
			band(0,0,1.48,.89,.17,BRASS,BRIGHT,7)
			wheel(Vector3(0,1.14,.84),.32,BRASS)
			box(0,1.97,0,.86,.72,.71,IRON,BRIGHT)
			box(0,2.04,.37,.72,.16,.04,SOOT,PAINT)
			for side in S:
				jewel(side*.19,2.04,.42,.075,SKY,LAMP)
				var elbow:=Vector3(side*1.14,1.52,.0)
				jewel(elbow.x,elbow.y,elbow.z,.39,BRASS,BRIGHT)
				rod(X*side*.67+U*1.38,elbow,.24,IRON,BRIGHT,6)
				rod(elbow,elbow-U*.79+Z*.23,.33,IRON,BRIGHT,6,.21)
			debris(IRON)
		"fallen":
			# A snapped marble shaft lies diagonally in a bed of fragments.
			band(-.47,-.29,-.42,.63,.67,STONE_GREY,0,8)
			band(-.47,-.29,.25,.47,.84,IVORY,0,8)
			for i in 8:
				var p:=polar(-.47,.18,-.29,.45,i*PI*.25)
				rod(p,p+U*(.89+.33*sin(i)),.098,IVORY,PAINT,5)
			var a:=Vector3(.89,.21,-.41)
			var b:=Vector3(-.29,.34,.77)
			rod(a,b,.382,IVORY,0,8)
			rod(b,b*.94,.47,BRASS,BRIGHT,8)
			debris(IVORY)
		"crane":
			band(0,0,-.23,.66,.57,STONE_GREY,0,8)
			band(0,0,.34,.29,2.49,BRONZE,BRIGHT,6)
			for side in S:
				rod(Vector3(side*.71,-.21,0),U*1.7,.12,OAK,LOG)
			var arm:=Vector3(1.17,3.11,.0)
			rod(U*1.48,arm,.12,BEAM,LOG)
			rod(U*2.42-X*.79,arm,.164,OAK,LOG)
			wheel(U*2.31-X*.48+Z*.26,.51,CLAY)
			wheel(arm,.21,BRASS)
			var hook:=arm-U*1.84
			rod(arm,hook,.03,BEAM,LOG)
			rod(hook,hook+X*.19-U*.24,.065,IRON,BRIGHT)
			rod(hook+X*.19-U*.24,hook+X*.33+U*.04,.065,IRON,BRIGHT,5,.0)
		"ballista":
			for side in S:
				rod(X*.61*side-U*.32,U*1.24,.15,OAK,LOG)
				rod(Z*.56*side-U*.32,U*1.24,.15,OAK,LOG)
			band(0,0,1.11,.51,.24,IRON,BRIGHT)
			box(0,1.48,0,.34,.23,2.11,BEAM,LOG)
			for side in S:
				var origin:=Vector3(.12*side,1.56,.56)
				var elbow:Vector3=origin+X*.96*side-Z*.25
				var end:Vector3=elbow+X*.41*side-Z*.39
				rod(origin,elbow,.107,OAK,LOG)
				rod(elbow,end,.11,OAK,LOG,4,.052)
				rod(end,Vector3(.0,1.63,-.89),.023,BONE,PAINT,3)
				jewel(elbow.x,elbow.y,elbow.z,.15,BRASS,BRIGHT)
			rod(Vector3(0,1.66,-.93),Vector3(0,1.66,1.08),.066,BRASS,BRIGHT)
			rod(Vector3(0,1.66,1.08),Vector3(0,1.66,1.54),.17,IRON,BRIGHT,4,.0)
