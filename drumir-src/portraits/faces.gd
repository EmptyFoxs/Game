extends "res://portraits/facets.gd"
const Stubborn=preload("res://portraits/stubborn34.gd")

func build(actor,k):
	var big:bool=k.tall or k.race in ["dwarf","goblin","machine"]
	var length:=.092 if big else (.043 if k.slim else .064)
	var stern:bool=k.who in ["Гунар","Тавор","Грым","Череп","Седой","Умка","Кремень","Стас","Бомба","Бурый"] or k.race in ["demon","machine","lich"]
	var mild:bool=k.who in ["Таали","Гестия","Лена","Кирилл","Эрик","Таня","Мира","Асклепий","Макария","Пуха","Лана","Анастасия Павловна"] or k.race in ["girl","boy"]
	var dana:bool=k.who=="Дана"
	var skin:Color=k.skin
	var chin:=.126 if big else (.072 if k.slim else .088)
	var brow:Color=k.mane.darkened(.44) if k.hair!="none" else INK
	if k.who in Stubborn.TEAM:Stubborn.new().likeness(self,k)
	elif dana:_dana_face(skin)
	else:
		_cheeks(skin,chin,big,length)
	var lips:=Vector3(0,-.099,.159)
	for s in [-1.,1.]:
		var ear:=Vector3(.143*s,-.014,-.017)
		var pointed:bool=k.race in ["elf","goblin","drow","dryad","troll","snow"]
		if pointed and k.who not in Stubborn.TEAM:
			var tip:=ear+Vector3((.187 if k.race=="goblin" else .136)*s,.125,-.075)
			point(ear,tip,.068,skin)
			leaf(ear+Vector3(.026*s,0,.048),tip+Vector3(-.019*s,-.011,.023),.021,skin.darkened(.27))
			if k.race in ["goblin","drow"]:hoop(ear+Vector3(.045*s,-.048,.024),.023,.005,GOLD,true,9)
		elif not pointed:orb(ear,Vector3(.038,.062,.032),skin,7,5)
		var eye:=Vector3(.076*s,.004,.151)
		var axis:=Vector3(.041*s,.008 if k.slim else .003,-.023)
		if k.race=="lich":
			pearl(eye,.062,INK)
			pearl(eye+Vector3(0,0,.054),.031,k.light)
			for i in 4:
				block(Vector3((i+.5)*.021*s,-.104,.151-i*.004),Vector3(.018,.056,.031),IVORY)
			continue
		var iris:=Color("448e7e") if k.slim else Color("624936")
		match k.race:
			"shadow","machine","angel","dryad":iris=k.light
			"snow","demon","drow":iris=RED
			"elf":iris=Color("2a8b8b")
			"goblin":iris=Color("7e9f37")
		if dana:iris=Color("a33b4d")
		if k.who=="Грым":iris=Color("ffba3d") if s>0 else Color("369eff")
		if k.who in ["Лаит","Кремень"]:iris=Color("90a5d6")
		eyelid(eye,axis,iris,big,k.race not in ["shadow","machine"])
		var arch:=eye+Vector3(0,.049 if mild else .042,.003)
		var slope:=.016 if stern else (.001 if mild else .008)
		if k.who in ["Грым","Трор","Павший","Седой"] and s<0.:arch.y+=.019
		var thick:=.008 if k.slim else .014
		var out:=arch+Vector3(.022*s,slope,-.012)
		rod(arch-Vector3(.037*s,slope,-.016),out,thick*.69,thick,brow,6)
		point(out,arch+Vector3(.059*s,-.008,-.041),thick,brow)
		var smile:=.018 if mild else (-.007 if stern else .006)
		var tint:=Color("6b455a") if dana else (Color("994544") if k.slim else skin.darkened(.5))
		var edge:=lips+Vector3(.052*s,smile,-.011)
		rod(lips,lips+Vector3(.029*s,.001,-.003),.007,.006,tint)
		point(lips+Vector3(.029*s,.001,-.003),edge,.006,tint)
		if k.race in ["girl","boy","woman"]:
			orb(eye+Vector3(.016*s,-.046,-.016),Vector3(.029,.012,.008),skin.lerp(Color("df7062"),.4),7,4)
		if k.race in ["snow","troll","demon","goblin"] and k.who!="Бомба":
			var tooth:=lips+Vector3(s*.056,-.011,-.01)
			point(tooth,tooth+Vector3(s*.018,.082 if k.tall else .037,.017),.018 if k.tall else .012,IVORY)
		if k.race=="machine":
			block(ear,Vector3(.082,.216,.191),k.mail)
			disc(ear+Vector3(0,.032,.102),.028,.017,k.light)
	if k.who=="Приблуда":line([Vector3(.106,-.028,.145),Vector3(.08,-.05,.159),Vector3(.086,-.063,.15),Vector3(.064,-.077,.158)],.006,Color("8b382c"))
	if dana:_dana_seal(k.light)
	if k.who=="Гунар":
		for j in 3:
			var p:=Vector3(-.111+.019*j,-.038,.147)
			rod(p,p+Vector3(.039,-.049,.011),.004,.002,Color("873f33"))
		rod(Vector3(.078,.106,.157),Vector3(.111,-.081,.146),.007,.003,Color("8f4839"))
	_hair(k)
	if k.who in Stubborn.TEAM:Stubborn.new().crown(self,k)
	elif dana:_dana_diadem(k.light)
	else:_crown(k)
	actor.head=settle(actor.body,"Head",Vector3(0,1.743,.048))
	actor.head.scale=Vector3(.91 if big else 1.08,1.08 if k.race=="goblin" else 1.,1.)
	if k.race=="goblin":actor.head.scale*=1.13
	if k.race in ["boy","girl"]:actor.head.scale*=1.22
	if k.who=="Асклепий":actor.head.scale.x*=.86

func _dana_face(skin:Color):
	profile([Vector3(0,-.171,.051),Vector3(0,-.133,.036),Vector3(0,-.083,.013),Vector3(0,-.045,.001),Vector3(0,.027,-.014),Vector3(0,.121,-.034),Vector3(0,.167,-.046)],
		[.057,.108,.131,.147,.161,.153,.102],[.067,.107,.128,.149,.167,.141,.103],skin,16,.4)
	profile([Vector3(0,-.072,.153),Vector3(.003,-.052,.195),Vector3(.002,-.019,.187),Vector3(0,.036,.152)],
		[.023,.033,.022,.013],[.013,.027,.025,.016],skin.lightened(.052),10)
	for side in [-1.,1.]:
		orb(Vector3(.103*side,-.039,.121),Vector3(.041,.028,.025),skin.lightened(.027),8,4)
		orb(Vector3(.027*side,-.062,.173),Vector3(.013,.008,.014),skin.darkened(.065),6,3)

func _dana_seal(light:Color):
	var p:=Vector3(.105,-.074,.139)
	line([p+Vector3(-.018,.014,.008),p+Vector3(-.011,0,.006),p+Vector3(.010,.0,-.003),p+Vector3(.018,.014,-.007)],.0025,Color("c5a47a"),5)
	for j in [-1.,0.,1.]:
		pearl(p+Vector3(.016*j,.017+.008*(1.-absf(j)),-.008*j),.0038,GOLD)
	gem(p+Vector3(0,-.013,.004),.008,.009,light)

func _dana_diadem(light:Color):
	for side in [-1.,1.]:
		var outer:=Vector3(.179*side,.171,-.046)
		var temple:=Vector3(.152*side,.185,.081)
		var arch:=Vector3(.087*side,.216,.134)
		var crest:=Vector3(0,.244,.16)
		line([outer,temple,arch,crest],.008,Color("926e56"),8)
		line([outer,temple-Vector3.UP*.011,arch-Vector3.UP*.024,crest-Vector3.UP*.037],.0065,GOLD,8)
		pearl(arch+Vector3(0,-.012,.007),.007,light.darkened(.17))
	gem(Vector3(0,.229,.172),.018,.028,light)

func _hair(k):
	var c:Color=k.mane
	if k.hair not in ["none","bald","mohawk"]:
		orb(Vector3(0,.133,-.044),Vector3(.188,.112,.206),c)
		for j in 9:
			var x:float=(j-4)*.035
			var start:=Vector3(x,.174,-.005)
			var tip:=Vector3(x+.047,.087+absf(x)*.25+.016*sin(j*2.7),.181-absf(x)*.27)
			point(start,tip,.058,c.lightened(.045*(j%3)),6)
	if k.hair=="mohawk":
		for j in 8:
			var a:float=j*.26-.53
			point(Vector3(0,.17*cos(a),-.16*sin(a)),Vector3(.025*sin(j),.328*cos(a),-.36*sin(a)),.067,c)
	if k.hair in ["long","braid","bun","silver","dwarf"]:
		orb(Vector3(0,.055,-.121),Vector3(.186,.187,.134),c)
		for j in 7:
			var x:float=(j-3)*.052
			var length:float=.36+.19*cos(x*9.) if k.hair in ["long","silver"] else .187
			profile([Vector3(x,.135,-.092),Vector3(x,.022,-.147),Vector3(x*1.14,-length*.63,-.225),Vector3(x*1.56,-length,-.299)],
			[.063,.067,.042,.005],[.104,.118,.053,.007],c.lightened((j%3)*.045),7)
	if k.hair=="flame":
		for i in 12:
			var a:=TAU*i/12.
			var root:=Vector3(.112*sin(a),.149,.124*cos(a)-.043)
			var h:=.161+.119*cos(i*4.6)
			point(root,root+Vector3(.068,h,-.072),.095,FIRE if i%2 else GOLD)
	if k.hair in ["long","braid","silver"]:
		for side in [-1.,1.]:
			if k.hair=="braid" and side>0:continue
			for i in 3:
				var start:=Vector3((.123+.013*i)*side,.124,.091-i*.023)
				var mid:=Vector3((.169+.011*i)*side,-.069,.066-i*.017)
				var end:=Vector3((.188+.024*i)*side,-.232-.039*i,.127-i*.044)
				rod(start,mid,.031,.029,c.lightened(.052*i))
				point(mid,end,.029,c.lightened(.052*i))
	if k.hair=="bun":
		pearl(Vector3(0,.187,-.16),.116,c)
		rod(Vector3(-.154,.191,-.121),Vector3(.167,.241,-.121),.01,.016,GOLD)
	if k.hair=="braid":
		for i in 12:
			var p:=Vector3(.15+.014*sin(i*2.),.076-i*.046,.036+i*.017)
			pearl(p,.053-.0017*i,c.lightened((i%3)*.043))
			if i in [3,9]:band(p,.054,.047,.018,GOLD,8)
		point(Vector3(.15,-.435,.205),Vector3(.17,-.55,.29),.04,c)
	for s in [-1.,1.]:
		if k.hair=="none":continue
		point(Vector3(.132*s,.079,-.067),Vector3(.168*s,-.081,.059),.063,c)
		if k.hair=="bald":
			for j in 4:
				point(Vector3(.116*s,.115-j*.041,-.074),Vector3(.21*s,.153-j*.059,-.174),.059,c)
			rod(Vector3(.168*s,.036,-.006),Vector3(.135*s,-.22,.058),.044,.009,c)
		if k.hair in ["beard","dwarf","moustache","bald"]:
			var root:=Vector3(.008*s,-.078,.17)
			rod(root,root+Vector3(.062*s,-.019,-.012),.018,.029,c)
			point(root+Vector3(.062*s,-.019,-.012),root+Vector3(.112*s,-.052,-.026),.031,c)
	if k.hair in ["beard","dwarf","bald"]:
		for j in 7:
			var x:float=(j-3)*.039
			var l:float=(.505 if k.hair=="dwarf" else (.335 if k.hair=="bald" else .246))-.72*absf(x)
			var center:=Vector3(x,-.11,.126-x*x*3.1)
			profile([center,Vector3(x*1.03,-.171,.15),Vector3(x*1.04,-l*.77,.197),Vector3(x*.96,-l,.24)],
			[.049,.061,.041,.008],[.056,.063,.043,.012],c.lightened((j%3)*.056),7)
			if k.hair=="dwarf" and j%2==1:
				var p:=Vector3(x,-l*.78,.209)
				band(p,.045,.052,.044,STEEL if k.who=="Дурин" else GOLD,8)
				gem(p+Vector3(0,0,.054),.019,.029,k.light)

func _crown(k):
	var gold:Color=k.light if k.who=="Дурин" else GOLD
	match k.crown:
		"none":return
		"band":
			band(Vector3(0,.119,-.013),.184,.19,.046,k.cloth)
			gem(Vector3(0,.12,.18),.022,.032,gold)
		"lens","visor","mask":
			band(Vector3(0,.093,-.012),.183,.192,.053,LEATHER)
			if k.crown=="visor":
				block(Vector3(0,.105,.174),Vector3(.251,.035,.038),k.light)
				return
			for s in [-1.,1.]:
				var p:=Vector3(.082*s,.131 if k.who=="Приблуда" else .006,.18)
				if k.crown=="mask":
					leaf(p-Vector3(.059*s,.029,0),p+Vector3(.135*s,.115,-.079),.054,GOLD)
				else:
					disc(p,.066,.028,Color("417278"))
					hoop(p+Vector3.BACK*.017,.066,.009,gold,true,11)
				if k.who=="Трор":break
		"hood":
			orb(Vector3(0,.055,-.058),Vector3(.227,.243,.223),k.cloth)
			for s in [-1.,1.]:
				var a:=Vector3(0,.18,.207)
				var b:=Vector3(.181*s,.073,.135)
				var c:=Vector3(.207*s,-.203,.107)
				var d:=Vector3(0,.263,-.019)
				var e:=Vector3(.229*s,.053,-.08)
				var f:=Vector3(.226*s,-.253,-.168)
				quad(a,b,e,d,k.cloth,Vector3.UP)
				quad(b,c,f,e,k.cloth,Vector3.RIGHT*s)
				line([a,b,c],.016,k.light)
		"hat","hatband":
			band(Vector3(0,.149,-.027),.291,.29,.035,k.mail)
			if k.crown=="hat":
				profile([Vector3(0,.145,-.027),Vector3(0,.278,-.029),Vector3(.083,.415,-.04),Vector3(.245,.433,-.05)],[.197,.143,.071,.003],[.185,.14,.08,.008],k.cloth)
			else:band(Vector3(0,.225,-.027),.186,.191,.155,k.mail)
			band(Vector3(0,.18,-.025),.196,.195,.041,gold)
		"rescue":
			orb(Vector3(0,.133,-.021),Vector3(.221,.167,.224),RED)
			band(Vector3(0,.097,-.015),.249,.269,.034,RED)
			band(Vector3(0,.144,-.021),.222,.234,.032,GOLD)
			star(Vector3(0,.172,.226),.044,IVORY)
		"crest","forge","wing":
			orb(Vector3(0,.13,-.04),Vector3(.2,.144,.229),k.mail)
			band(Vector3(0,.105,-.027),.201,.222,.036,gold)
			for s in [-1.,1.]:
				point(Vector3(.165*s,.079,.04),Vector3(.147*s,-.152,.087),.065,k.mail)
				if k.crown=="wing":
					for i in 4:
						leaf(Vector3(.159*s,.059,.046),Vector3((.39-.047*i)*s,.135+i*.076,-.084),.043,IVORY)
				if k.crown=="forge":point(Vector3(.162*s,.134,-.029),Vector3(.289*s,.292,-.073),.059,STEEL)
			if k.crown=="crest":
				for j in 10:
					var a:=j*.219-.49
					point(Vector3(0,.105+.125*cos(a),-.055-.168*sin(a)),Vector3(0,.115+.262*cos(a),-.055-.359*sin(a)),.056,k.cloth)
		"ram","horns":
			for s in [-1.,1.]:
				var p:=Vector3(.135*s,.146,-.071)
				if k.crown=="ram":
					for i in 13:
						var a:=i*.377
						var next:=Vector3(s*(.19+.129*sin(a*.54)),.132+.18*sin(a),.059-.18*cos(a))
						rod(p,next,.09-i*.0068,.083-i*.0068,gold if i%4==0 else INK,8)
						p=next
				else:
					rod(p,p+Vector3(.124*s,.132,-.022),.072,.043,INK)
					point(p+Vector3(.124*s,.132,-.022),p+Vector3(.121*s,.306,.057),.048,INK)
		_:
			var metal:Color=INK if k.who in ["Лаит","Акилум"] else gold
			band(Vector3(0,.123,-.01),.191,.206,.047,metal)
			for i in 11:
				var a:=TAU*i/11.
				var p:=Vector3(.177*sin(a),.142,.194*cos(a)-.009)
				if k.crown=="flowers":
					for j in 5:pearl(p+Vector3(.026*cos(j*TAU/5.),.026*sin(j*TAU/5.),0),.021,IVORY)
					pearl(p+Vector3(0,0,.019),.019,GOLD)
				elif k.crown=="tree":
					var q:=p+Vector3(.185*sin(a),.225+.07*sin(i*4.),.089*cos(a))
					rod(p,q,.017,.007,LEATHER)
					leaf(q-Vector3.UP*.072,q+Vector3(.057,.104,0),.037,k.mane)
				else:
					var h:float=(.21 if k.crown in ["king","web"] else .088)*(.68+.32*cos(i*3.))
					point(p,p+Vector3(.043*sin(a),h,.039*cos(a)),.046,metal)
					if k.crown=="web":line([p,p+Vector3(0,h,0),p+Vector3(.081,.036,-.032)],.006,STEEL)
			gem(Vector3(0,.146,.204),.032,.053,k.light)

func _cheeks(skin:Color,chin:float,big:bool,length:float):
	profile([Vector3(0,-.18,.045),Vector3(0,-.121,.026),Vector3(0,-.048,.013),Vector3(0,.044,-.004),Vector3(0,.14,-.024),Vector3(0,.207,-.038)],
	[chin*.73,chin+.023,.157,.166,.146,.071],[.076,.12,.157,.168,.146,.078],skin,14,.32)
	var nose:=Vector3(0,-.048,.164)
	rod(nose+Vector3.UP*.096,nose+Vector3(0,-.011,length*.51),.019,.034 if big else .021,skin,6)
	rod(nose+Vector3(-.017,-.01,.003),nose+Vector3(.017,-.01,.003),.018,.018,skin.darkened(.16),6)
