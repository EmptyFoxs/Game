extends "res://portraits/facets.gd"
const Stubborn=preload("res://portraits/stubborn34.gd")

func wield(actor,arm,k,w:String,hand:Vector3,s:float):
	if k.who in Stubborn.TEAM and w in ["mace","portal","club","fang"]:
		Stubborn.new().wield(actor,arm,k,hand,s)
		return
	var accent:Color=k.light
	var p:=Vector3.ZERO
	var glow:=Vector3.ZERO
	if w in ["yangur","fox","sun","vets","star"]:
		_shield(k,w,s)
		var shield:=settle(arm,"Shield",hand+Vector3(.028*s,.045,.147))
		shield.rotation.y=.27*s
		return
	match w:
		"serpent":
			var v:=Vector3(.138*s,.928,0)
			rod(-v*.934,v,.031,.047,LEATHER)
			var last:=v*.214
			for i in 28:
				var p2:=v*(.214+i*.026)+Vector3(cos(i*.624),0,sin(i*.624))*.051
				rod(last,p2,.016,.018,GREEN)
				last=p2
			pearl(last,.044,GREEN)
			pearl(last+Vector3(.021,.017,.031),.009,GOLD)
			pearl(v,.067,GOLD)
		"cleaver":
			rod(Vector3.ZERO,Vector3(.036,-.207,.053),.033,.036,LEATHER)
			block(Vector3(.081,-.387,.098),Vector3(.207,.383,.035),STEEL,Vector3(-.23,0,.24))
			block(Vector3(.183,-.369,.098),Vector3(.026,.383,.036),IVORY,Vector3(-.23,0,.24))
		"clay":
			for j in 3:pearl(Vector3(0,.132+.092*j,0),.074,Color("be7b4c"))
			for dx in [-.037,.037]:pearl(Vector3(dx,.321,.066),.011,INK)
		"vial":
			orb(Vector3.UP*.181,Vector3(.069,.102,.069),RED)
			band(Vector3.UP*.276,.044,.044,.044,GOLD)
		"cloth":
			for i in 6:
				var a:=Vector3(-.09+.032*i,.041,.087)
				var b:=a+Vector3(.034,0,0)
				var c:=Vector3(-.133+.046*i,-.37,.04+.037*sin(i))
				var f:=Vector3(-.133+.046*(i+1),-.37,.04+.037*sin(i+1))
				quad(a,b,f,c,k.cloth.lightened((i%3)*.06),Vector3.BACK)
		"flute":
			var dir:=Vector3(.4,.862,0)
			rod(-dir*.214,dir*.436,.029,.024,IVORY)
			for i in 6:disc(dir*(.123+.049*i)+Vector3.BACK*.024,.011,.008,INK,7)
		"coin":disc(Vector3.BACK*.127,.072,.022,GOLD,14)
		"sword","knife","dagger","fang","great","rapier":
			var len:=.45 if w in ["knife","dagger","fang"] else (1.055 if w=="great" else .784)
			var width:=.021 if w=="rapier" else (.084 if w=="great" else .053)
			var d:=Vector3(.297*s,-.775,.56).normalized()
			if len>.89:d=Vector3(.407*s,-.651,.63).normalized()
			var transverse:=Vector3(d.y,-d.x,0).normalized()
			rod(-d*.176,d*.173,.031,.029,LEATHER)
			pearl(-d*.169,.039,GOLD)
			var root:=d*.15
			rod(root-transverse*.136,root+transverse*.136,.021,.022,GOLD)
			gem(root+Vector3.BACK*.041,.032,.051,accent)
			var blade:=Color("d02262") if w=="fang" else STEEL
			for i in 6:
				var a:=i/6.
				var b:=(i+1)/6.
				var r:=.049 if w in ["knife","fang"] else 0.
				var v:=root+d*len*a+transverse*r*a*a
				var t:=root+d*len*b+transverse*r*b*b
				for sign2 in [-1.,1.]:
					quad(v,v+transverse*width*sign2*(1.-a*a),t+transverse*width*sign2*(1.-b*b),t,blade if sign2>0. else blade.darkened(.29),Vector3.BACK)
		"scepter","mace","crook","portal","scythe","pillar","club","trident","hammer","axe","pick","cane","staff","tree","wrench","jewel":
			var high:=.652
			var low:=.863
			match w:
				"jewel","wrench","cane":
					high=.154 if w=="cane" else .357
					low=.939 if w=="cane" else .176
				"axe","pick","hammer","scepter","mace","club":low=.406
				"pillar","trident","scythe","portal","tree":
					low=1.054
					high=.858
			var d:=Vector3(.106*s,1.,.04)
			var shaft:=STEEL if w in ["pillar","scepter","wrench"] else LEATHER
			var fat:=.057 if w=="pillar" else .033
			rod(-d*low,d*high,fat*.77,fat,shaft,8)
			for a in [-low*.98,-.127,.127,high*.88,high*.984]:rod(d*a,d*(a+.028),fat*1.23,fat*1.27,GOLD,8)
			p=d*high
			match w:
				"mace","scepter","staff":
					pearl(p,.081,GOLD)
					for i in 5:
						var a:=i*TAU/5.
						point(p+Vector3(cos(a),0,sin(a))*.054,p+Vector3(.144*cos(a),.219,.144*sin(a)),.044,STEEL)
					glow=p+Vector3.UP*.135
				"crook","portal":
					p.y+=.112
					hoop(p,.138,.025,GOLD if w=="portal" else LEATHER)
					hoop(p,.11,.008,k.light)
					glow=p
				"pillar","club":
					var v:=p-Vector3.UP*.389
					rod(v,p,.108,.13,STEEL if w=="pillar" else ASH,9)
					for j in 4:
						var t:=v+Vector3.UP*.127*j
						rod(t,t+Vector3.UP*.028,.141,.141,GOLD if w=="pillar" else IRON,9)
					for j in 7:
						var a:=TAU*j/7.
						for m in 3:
							var c:=p+Vector3(.138*sin(a),-.069-m*.115,.138*cos(a))
							if w=="pillar":gem(c,.026,.046,[ICE,RED,GOLD][m])
							else:point(c,c+Vector3(.065*sin(a),.021,.065*cos(a)),.033,IVORY)
				"trident":
					for sign2 in [-1.,0.,1.]:
						var q:=p+Vector3(sign2*.155,.194,0)
						rod(p-Vector3.UP*.032,q,.029,.019,GOLD)
						point(q,q+Vector3(0,.162-.059*absf(sign2),0),.052,FIRE)
				"tree":
					for j in 5:
						var q:=p+Vector3(.20*cos(j*1.22),.19+.106*sin(j*4.),.089*sin(j*1.11))
						rod(p,q,.021,.005,LEATHER)
						leaf(q-Vector3.UP*.053,q+Vector3(.018,.138,0),.067,GREEN)
				"wrench":
					for sign2 in [-1.,1.]:
						var q:=p+Vector3(sign2*.085,.084,0)
						line([p,q,q+Vector3(-.031*sign2,.071,0)],.034,STEEL)
				"scythe","axe","pick":
					for sign2 in [-1.,1.]:
						if w=="scythe" and sign2==1.:continue
						var dir:Vector3=Vector3.RIGHT*sign2
						var span:=.541 if w=="scythe" else .28
						if w=="axe":
							quad(p-Vector3.UP*.065,p+Vector3.UP*.042,p+dir*span+Vector3.UP*.154,p+dir*span-Vector3.UP*.175,STEEL,Vector3.BACK)
							block(p+dir*.23,Vector3(.041,.276,.028),GOLD)
						else:
							tri(p+Vector3.UP*.035,p-Vector3.UP*.052,p+dir*span-Vector3.UP*.132,STEEL,Vector3.BACK)
					pearl(p,.059,GOLD)
				"cane":pearl(p,.071,GOLD)
				_:
					var f:=.65 if w=="jewel" else 1.
					block(p,Vector3(.445,.19,.207)*f,ASH)
					for sign2 in [-1.,1.]:
						block(p+Vector3(.216*sign2,0,0)*f,Vector3(.07,.236,.249)*f,STEEL)
						block(p+Vector3(.152*sign2,0,0)*f,Vector3(.022,.221,.236)*f,GOLD)
					gem(p+Vector3(0,0,.112)*f,.048*f,.077*f,k.light)
		"whip","chain":
			rod(Vector3.DOWN*.118,Vector3.UP*.165,.023,.023,GOLD)
			p=Vector3.UP*.165
			for i in 18:
				var a:=i/17.
				var q:=Vector3((.075+.504*sin(a*PI))*s,.242-.974*a*a,.071+.232*a)
				if w=="chain":hoop(q,.05,.009,GOLD,true,7)
				else:rod(p,q,.019-a*.007,.017-a*.009,LEATHER)
				p=q
			point(p,p+Vector3(.028*s,-.121,0),.031,RED)
		"scroll","book","slate","satchel":
			var color:Color=IVORY if w=="scroll" else (ASH if w=="slate" else LEATHER)
			block(Vector3(0,0,.082),Vector3(.241,.309,.062),color)
			if w=="book":
				block(Vector3(0,0,.141),Vector3(.213,.284,.064),IVORY)
				block(Vector3(0,0,.183),Vector3(.241,.309,.028),k.cloth)
			if w=="slate":
				block(Vector3(0,0,.117),Vector3(.208,.26,.019),k.light)
				for i in 4:block(Vector3(-.011,.087-i*.039,.129),Vector3(.124-i*.013,.014,.006),ASH)
			else:
				for y in [-.139,.139]:rod(Vector3(-.127,y,.124),Vector3(.127,y,.124),.023,.023,GOLD)
				gem(Vector3(0,0,.202 if w=="book" else .132),.039,.056,k.light)
		"fist","ring":
			if w=="fist":
				block(Vector3(0,.0,.033),Vector3(.216,.195,.197),k.mail)
				for j in 4:block(Vector3(.021,.116-.059*j,.151),Vector3(.152,.054,.084),GOLD if j==0 else STEEL)
			else:
				hoop(Vector3(0,0,.089),.029,.008,GOLD,true,8)
				gem(Vector3(0,0,.102),.022,.028,RED)
		"hour","jug":
			p=Vector3.UP*.24
			if w=="hour":
				for s2 in [-1.,1.]:
					var v:Vector3=p+Vector3.UP*.162*s2
					rod(v,p,.087,.013,IVORY,8)
					band(v,.126,.126,.031,GOLD,10)
					rod(p+Vector3(.109*s2,-.164,0),p+Vector3(.109*s2,.164,0),.013,.013,GOLD)
			elif k.who=="Дана":
				var at:=Vector3(.127,.106,-.02)
				profile([at-Vector3.UP*.145,at-Vector3.UP*.108,at,at+Vector3.UP*.104,at+Vector3.UP*.157],
					[.076,.116,.136,.084,.064],[.077,.117,.132,.086,.068],Color("b4a087"),14,.32)
				var rim:=at+Vector3.UP*.165
				band(rim,.076,.079,.024,Color("c9c3a5"),14)
				orb(rim-Vector3.UP*.006,Vector3(.061,.008,.064),Color("e2d6b8"),12,4)
				line([at+Vector3(-.102,.093,.001),Vector3(.008,.146,0),Vector3(-.022,.047,0),Vector3(.006,-.029,0),at+Vector3(-.111,-.057,0)],.017,Color("9e8d79"),9)
				band(at+Vector3.UP*.058,.119,.115,.019,Color("7a5861"),14)
				gem(at+Vector3(0,-.015,.134),.018,.025,k.light)
			else:
				orb(p,Vector3(.114,.154,.117),Color("b55438"))
				band(p+Vector3.UP*.157,.076,.076,.064,GOLD)
				hoop(p+Vector3(.124,0,0),.069,.016,LEATHER)
		"flowers":
			for i in 6:
				var q:=Vector3(.111*cos(i*1.08),.217+.066*sin(i*1.527),.046*sin(i))
				rod(Vector3.DOWN*.132,q,.009,.005,GREEN)
				for j in 5:pearl(q+Vector3(.031*cos(j*TAU/5.),.031*sin(j*TAU/5.),0),.025,IVORY if i%2 else k.cloth)
				pearl(q+Vector3(0,0,.019),.016,GOLD)
		"mask":
			orb(Vector3.UP*.153,Vector3(.122,.17,.047),Color("cbaa8e"))
			for dx in [-.056,.056]:disc(Vector3(dx,.182,.047),.02,.015,INK)
		_:
			glow=Vector3.UP*.245
			if w=="cage":
				for i in 7:
					var a:=TAU*i/7.
					rod(glow+Vector3(.101*cos(a),-.129,.101*sin(a)),glow+Vector3(.08*cos(a),.132,.08*sin(a)),.012,.013,GOLD)
				for y in [-.129,.132]:band(glow+Vector3.UP*y,.122,.122,.036,INK)
			elif w in ["ember","fire"]:rod(Vector3.UP*.057,Vector3.UP*.142,.04,.113,GOLD)
			elif w=="silk":hoop(glow,.129,.006,IVORY)
			else:band(Vector3.UP*.09,.065,.074,.032,GOLD)
	settle(arm,"Relic",hand)
	if not glow.is_zero_approx():
		if w in ["fire","ember","scepter"]:
			var tint:=INK if w=="scepter" else (FIRE if w=="fire" else ICE)
			for j in 5:
				var v:=Vector3(.048*sin(j*1.211),-.017,.043*cos(j*1.211))
				point(v,v+Vector3(.021,.171+.092*cos(j*1.923),-.01),.054,tint if j%2==0 else accent)
			pearl(Vector3.ZERO,.095,tint)
		else:
			pearl(Vector3.ZERO,.067 if w=="portal" else .088,accent)
			star(Vector3.BACK*.091,.052,IVORY,4)
		actor.gems.append(settle(arm,"Light",hand+glow,true))

func _shield(k,w:String,s:float):
	var metal:=GOLD if w!="yangur" else STEEL
	var base:Color=k.cloth.darkened(.17)
	if w in ["yangur","sun","star"]:
		disc(Vector3.ZERO,.315,.063,metal,18)
		disc(Vector3.BACK*.034,.292,.039,base,18)
		for i in 14:
			var a:=TAU*i/14.
			var p:=Vector3(.263*cos(a),.263*sin(a),.067)
			pearl(p,.014,metal)
		star(Vector3.BACK*.061,.241,metal,8 if w=="sun" else 5)
		disc(Vector3.BACK*.092,.093,.028,INK,10)
		gem(Vector3.BACK*.113,.058,.081,k.light)
		if w=="yangur":hoop(Vector3.BACK*.097,.112,.011,k.light)
		return
	var edge:=[Vector3(0,.364,.023),Vector3(.267,.244,0),Vector3(.228,-.143,.029),Vector3(0,-.394,.082),Vector3(-.228,-.143,.029),Vector3(-.267,.244,0)]
	for i in edge.size():
		var a:Vector3=edge[i]
		var b:Vector3=edge[(i+1)%edge.size()]
		tri(a,b,Vector3.BACK*.089,base,Vector3.BACK)
		rod(a,b,.017,.017,metal)
	if w=="vets":veterans(Vector3(0,.021,.103),.222)
	else:
		var p:=Vector3(0,.047,.107)
		for sign2 in [-1.,1.]:
			var ear:=p+Vector3(.157*sign2,.19,0)
			var cheek:=p+Vector3(.182*sign2,-.018,0)
			var snout:=p+Vector3(0,-.197,.038)
			tri(p,ear,cheek,GOLD,Vector3.BACK)
			tri(p,cheek,snout,IVORY,Vector3.BACK)
			point(p+Vector3(.042*sign2,-.027,.023),p+Vector3(.128*sign2,.013,.012),.015,INK)
			pearl(snout,.022,INK)
