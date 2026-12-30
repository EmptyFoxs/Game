extends "res://portraits/facets.gd"

const ROLES=["Тузик","Гумунгус","Бэтээр","Багира","Саблезуб","Белка","Тяньлунь","Бэрримор","Пятый"]
var coat:Color
var trim:Color
var accent:Color
var bear:=false
var dog:=false
var fangs:=false
var armed:=false
var gnoll:=false
var puma:=false

func build(actor,k:String):
	match k:
		"Тяньлунь":_dragon(actor)
		"Бэрримор":_keep(actor)
		"Пятый":_eye(actor)
		_:
			bear=k in ["Гумунгус","Бэтээр"]
			dog=k=="Белка"
			fangs=k=="Саблезуб"
			armed=dog or bear
			gnoll=k=="Тузик"
			puma=k=="Багира"
			coat=Color({"Тузик":"887554","Бэтээр":"70826a","Гумунгус":"ae4332","Багира":"38353a","Саблезуб":"454854","Белка":"595970"}[k])
			trim=Color("658983") if k=="Бэтээр" else (Color("8b98b7") if armed else coat.lightened(.11))
			accent=ICE if dog or fangs else (Color("9eff63") if gnoll else GOLD)
			if gnoll:_hyena(actor)
			else:_pet(actor,k)
			_muzzle(actor)

func _pet(actor,k:String):
	var bulky:=bear or fangs
	var w:=.432 if bear else (.354 if fangs else .284)
	var ankle:=.121 if bulky else .089
	var size:=1.13 if bear else (1.26 if fangs else .95)
	actor.scale=Vector3.ONE*size
	profile([Vector3(0,.914,-.916),Vector3(0,.84,-.63),Vector3(0,.799,-.227),Vector3(0,.904,.335),Vector3(0,.983,.589),Vector3(0,1.036,.825)],
	[.081,w*.91,w*.88,w,w*.96,w*.61],[.17,w*.99,w*.89,w*1.14,w*1.12,w*.61],coat)
	for sign2 in [-1.,1.]:
		for i in 2:
			var front:=i==1
			var x:float=sign2*w*.617
			var z:=.549 if front else -.573
			var foot:=Vector3(x,.122,z+.082*sign2)
			var hip:Vector3=Vector3(x,.91 if front else .819,z)
			var hock:=hip+Vector3(0,-.418 if front else -.384,-.074 if front else -.157)
			var knee:=hip+Vector3(0,-.22,.029 if front else .172)
			profile([hip+Vector3.UP*.181,hip,knee,hock,foot],[w*.32,w*.539,w*.43,ankle,ankle*.893],[w*.45,w*.63,w*.541,ankle*1.27,ankle],coat,9)
			orb(foot+Vector3(0,-.017,.067),Vector3(ankle*1.243,.093,ankle*1.51),coat,8,4)
			for j in 3:
				var p:=foot+Vector3((j-1)*ankle*.711,-.053,ankle*1.52)
				orb(p,Vector3(ankle*.495,.064,ankle*.73),coat.lightened(.126),7,4)
				point(p,p+Vector3(0,-.061,.132),.026,IVORY)
			if armed:
				rod(foot,hock,ankle*1.127,ankle*1.164,trim,9)
				rod(foot.lerp(hock,.6),foot.lerp(hock,.74),ankle*1.21,ankle*1.23,GOLD,9)
				if front:
					orb(hip+Vector3(x*.252,.086,.029),Vector3(w*.546,w*.714,w*.737),trim,10)
					for j in 3:
						var pa:=hip+Vector3(x*.35,.217-.076*j,w*.554)
						point(pa,pa+Vector3(.158*sign2,.055,.094),.041,GOLD)
			if not armed:
				for j in 4:
					var v:=hip+Vector3(x*.724,.075-j*.075,.154)
					point(v,v+Vector3(.005,-.077,.097),.043,INK if fangs else coat.darkened(.4))
	if armed:
		var y:=1.226 if bear else 1.078
		orb(Vector3(0,y,-.132),Vector3(w*1.048,.13,.461),LEATHER)
		for j in range(5 if dog else 2):
			var z:=.172-.186*j
			orb(Vector3(0,y+.031,z),Vector3(w*1.06,.124,.133),trim,10)
		for side in [-1.,1.]:
			var p:=Vector3((w*.94)*side,.943,-.108)
			block(p,Vector3(.083,.471,.551),Color("2d394e"))
			block(p-Vector3.UP*.211,Vector3(.103,.027,.577),GOLD)
			if k=="Бэтээр":
				if side>0:
					for j in 3:
						var a:=p+Vector3(.052,.126,.136-j*.133)
						block(a-Vector3.UP*.114,Vector3(.021,.235,.026),IVORY,Vector3(0.33 if j==1 else 0.,0,0))
						block(a+Vector3(0,0,.03),Vector3(.021,.029,.084),IVORY)
			else:
				for j in 4:
					var a:=p+Vector3(.065*side,.152,.181-j*.117)
					rod(a,a+Vector3(0,-.25,-.084),.017,.009,accent)
		if bear:
			block(Vector3(0,.899,.833),Vector3(.339,.314,.11),trim)
			disc(Vector3(0,.938,.906),.11,.042,GOLD)
			star(Vector3(0,.938,.949),.088,RED)
		else:
			for i in 5:point(Vector3(0,1.089,.37-i*.224),Vector3(0,1.367,.271-i*.228),.059,ICE)
	settle(actor.body,"Harness")
	if k=="Бэтээр":
		veterans(Vector3.ZERO,.21)
		var badge:=settle(actor.body,"Badge",Vector3(-w-.022,.942,-.11))
		badge.rotation.y=-PI*.5
	if bear:pearl(Vector3(0,.031,-.055),.129,coat)
	else:
		profile([Vector3.ZERO,Vector3(0,.108,-.283),Vector3(.178,.196,-.535),Vector3(.339,.441,-.589),Vector3(.419,.615,-.457),Vector3(.388,.628,-.376)],
		[.093,.079,.063,.056,.064,.03],[.107,.081,.072,.054,.072,.028],coat,8)
		if dog:
			for i in 4:point(Vector3(.171+.053*i,.234+.079*i,-.542),Vector3(.165+.04*i,.284+.088*i,-.707),.043,ICE)
	actor.tail=settle(actor.body,"Tail",Vector3(0,.914,-.773))

func _muzzle(actor):
	var size:=1.14 if bear else (.894 if gnoll else 1.)
	var long:=dog or bear or gnoll
	var pale:=Color("d4b68f") if bear or gnoll else Color("96a1b4")
	if not long and not fangs:pale=Color("a59480") if puma else Color("d1ab82")
	var snout:=.398 if long else (.264 if puma else .292)
	orb(Vector3(0,.031,.033),Vector3(.279,.249,.274),coat)
	profile([Vector3(0,.061,.118),Vector3(0,.014,.238),Vector3(0,-.032,snout)],
	[.194,.126,.107],[.159,.134,.093],pale,9)
	orb(Vector3(0,.005,snout),Vector3(.107,.061,.066),INK,9,5)
	rod(Vector3(0,-.059,snout),Vector3(0,-.083,snout),.015,.009,INK)
	for side in [-1.,1.]:
		var ear:=Vector3(side*.177,.193,.018)
		if bear:
			pearl(ear,.1,coat)
			disc(ear+Vector3.BACK*.089,.064,.016,LEATHER)
		elif puma:
			var top:Vector3=ear+Vector3(side*.034,.087,-.01)
			orb(top,Vector3(.077,.088,.039),coat,10,6)
			orb(top+Vector3(0.,.002,.032),Vector3(.043,.053,.012),Color("665b60"),8,5)
		else:
			var tip:=ear+Vector3(side*.071,.206 if long else .121,-.062)
			point(ear,tip,.11,coat)
			leaf(ear+Vector3(.014*side,-.037,.087),tip+Vector3(0,-.045,.038),.051,LEATHER)
		var eye:=Vector3(.137*side,.071,.243)
		orb(eye,Vector3(.056,.037,.031),INK,7,5)
		pearl(eye+Vector3(0,0,.018),.028,accent)
		pearl(eye+Vector3(-.003*side,.006,.041),.011,INK)
		pearl(eye+Vector3(.011*side,.014,.042),.006,IVORY)
		rod(eye+Vector3(-.06*side,.022,.021),eye+Vector3(.079*side,.065,-.047),.021,.038,coat.darkened(.174))
		line([Vector3(0,-.09,snout+.021),Vector3(.087*side,-.095,snout-.003),Vector3(.124*side,-.069,.191)],.012,INK)
		for i in 3:
			var src:=Vector3(.202*side,.064-.069*i,.091)
			point(src,src+Vector3(.167*side,-.156,-.077),.084,coat.lightened(i*.054))
		if fangs or dog or gnoll:
			var p:=Vector3(.091*side,-.068,snout-.042)
			point(p,p+Vector3(.013*side,-.211 if fangs else -.086,.024),.042,IVORY)
	if armed:
		orb(Vector3(0,.18,.029),Vector3(.242,.132,.231),trim)
		block(Vector3(0,.144,.247),Vector3(.067,.183,.059),GOLD,Vector3(.269,0,0))
		gem(Vector3(0,.207,.281),.043,.061,accent)
		if dog:
			for i in 5:
				rod(Vector3(-.219,.263,.077-i*.023),Vector3(.19,.254,.123-i*.023),.012,.013,ICE)
	actor.head=settle(actor.body,"Muzzle",Vector3(0,1.534,.184) if gnoll else Vector3(0,1.119,.832))
	actor.head.scale=Vector3.ONE*size

func _hyena(actor):
	profile([Vector3(0,.603,-.062),Vector3(0,.897,-.021),Vector3(0,1.201,.088),Vector3(0,1.373,.117)],[.174,.214,.267,.17],[.154,.193,.22,.187],coat,10)
	band(Vector3(0,.822,0),.24,.222,.095,LEATHER)
	for i in 9:
		point(Vector3(0,1.414-i*.046,.091-i*.023),Vector3(.026*sin(i),1.579-i*.082,-.218-i*.01),.078,INK)
	for side in [-1.,1.]:
		var hip:=Vector3(.154*side,.744,-.064)
		var ankle:=Vector3(.196*side,.092,0)
		profile([hip,hip+Vector3(0,-.25,.211),ankle+Vector3(0,.184,-.114),ankle],[.123,.111,.066,.059],[.138,.118,.074,.061],coat,8)
		orb(ankle+Vector3(0,-.02,.083),Vector3(.108,.076,.156),coat)
		for j in 4:
			var p:=Vector3(.016*side,1.273-.063*j,.295-.013*j)
			line([p,p+Vector3(.164*side,.0,-.041),p+Vector3(.219*side,-.024,-.1)],.014,IVORY)
	settle(actor.body,"Gnoll")
	for side in [-1.,1.]:
		var elbow:=Vector3(.118*side,-.284,-.014)
		var hand:=Vector3(.087*side,-.547,.267)
		rod(Vector3.ZERO,elbow,.121,.081,coat)
		rod(elbow,hand,.079,.062,coat)
		rod(elbow.lerp(hand,.42),elbow.lerp(hand,.73),.084,.076,LEATHER)
		pearl(hand,.089,coat)
		for i in 3:point(hand+Vector3(.031*side,0,.05*i),hand+Vector3(0,-.136,.032*i),.024,IVORY)
		var arm:=settle(actor.body,"Claw",Vector3(.221*side,1.274,.079))
		actor.arms.append(arm)
	actor.scale=Vector3.ONE*.864

func spider(actor):
	var chitin:=Color("34233e")
	orb(Vector3(0,.538,-.468),Vector3(.564,.399,.716),chitin)
	orb(Vector3(0,.517,.032),Vector3(.414,.304,.427),chitin.lightened(.11))
	for side in [-1.,1.]:
		for i in 4:
			var p:=Vector3(.23*side,.487,.285-i*.197)
			var dir:=Vector3((.861-.014*i)*side,0,.756-.57*i)
			var knee:=p+Vector3.UP*(.401+i*.036)+dir*.66
			var foot:=Vector3(dir.x*1.236,.015,dir.z)
			rod(p,knee,.091,.064,chitin.lightened(.13))
			pearl(knee,.079,RED)
			point(knee,foot,.052,chitin)
			point(p+Vector3(.087*side,.06,0),knee+Vector3(0,.145,0),.034,chitin)
			pearl(Vector3(.064*side*i,.578-.033*i,.452-i*.019),.037,RED)
		point(Vector3(.124*side,.464,.416),Vector3(.065*side,.247,.557),.059,IVORY)
	settle(actor,"Carapace")

func _dragon(actor):
	var bone:=Color("e1d3b1")
	var shade:=Color("876938")
	for i in 17:
		var p:=Vector3(0,1.027+.179*sin(i*.238),-.812+i*.11)
		var a:=Vector3(0,.05*cos(i*.238),.127)
		rod(p,p+a,.093,.076,bone,7)
		point(p,p+Vector3(0,.207,-.093),.058,shade)
		if i<4 or i>12:continue
		for side in [-1.,1.]:
			var v:=Vector3(.352*side,-.208,0)
			var q:=p+v
			line([p,q,p+Vector3(.24*side,-.475,.006),p+Vector3(.056*side,-.598,.053)],.041,bone,6)
	for i in 7:
		var p:=Vector3(0,1.046+i*.107,.798+i*.059)
		pearl(p,.116,bone)
		point(p,p+Vector3(0,.036,-.236),.041,shade)
	for side in [-1.,1.]:
		for z in [-.612,.512]:
			var hip:=Vector3(.19*side,1.055,z)
			var elbow:=Vector3(.315*side,.534,z-.157)
			var ankle:=Vector3(.355*side,.163,z)
			rod(Vector3(0,1.073,z),hip,.118,.116,bone)
			rod(hip,elbow,.102,.069,bone)
			pearl(elbow,.103,shade)
			rod(elbow,ankle,.062,.047,bone)
			for j in 3:point(ankle,ankle+Vector3((j-1)*.112,-.157,.279),.049,bone)
	settle(actor.body,"Ribs")
	var skull:=Vector3(0,1.804,1.27)
	profile([Vector3.ZERO,Vector3(0,.08,.137),Vector3(0,.043,.326),Vector3(0,-.046,.547)],[.134,.233,.142,.118],[.149,.219,.119,.076],bone,9)
	for side in [-1.,1.]:
		var eye:=Vector3(.137*side,.111,.289)
		pearl(eye,.093,INK)
		pearl(eye+Vector3(.027*side,.005,.041),.063,ICE)
		var horn:=Vector3(.139*side,.207,.024)
		point(horn,horn+Vector3(.191*side,.276,-.394),.089,shade)
		for i in 6:
			var t:=Vector3(.112*side,-.047-i*.009,.197+i*.058)
			point(t,t+Vector3(0,-.115,.011),.033,IVORY)
		line([Vector3(.112*side,-.018,.034),Vector3(.097*side,-.241,.417),Vector3(0,-.251,.514)],.041,bone)
	actor.head=settle(actor.body,"Skull",skull)
	for side in [-1.,1.]:
		var knuckle:=Vector3(.855*side,.677,-.172)
		var start:=Vector3(.0,.051,-.097)
		rod(Vector3.ZERO,knuckle,.074,.049,bone)
		for i in 6:
			var tip:=Vector3((.315+.283*i)*side,.128+i*.133,-1.113+.243*i)
			tri(knuckle,start,tip,Color("3c637a").lightened(i*.036),Vector3.BACK)
			rod(knuckle,tip,.036,.012,bone,6)
			point(knuckle,knuckle+Vector3(.136*side,.143,.044),.061,bone)
			start=tip
		actor.wings.append(settle(actor.body,"Pinions",Vector3(.181*side,1.17,.348)))
	var prev:=Vector3.ZERO
	for i in 12:
		var q:=Vector3(.35*sin((i+1)*.226),-.046*(i+1),-.118*(i+1))
		rod(prev,q,.085-i*.006,.077-i*.006,bone)
		point(q,q+Vector3(0,.102,-.043),.033,shade)
		prev=q
	actor.tail=settle(actor.body,"Spine",Vector3(0,1.022,-.801))
	actor.scale=Vector3.ONE*.87

func _keep(actor):
	actor.floating=true
	rod(Vector3.UP*.118,Vector3.UP*.832,.044,.588,ASH,9)
	band(Vector3.UP*.826,.59,.59,.11,STEEL,9)
	for i in 6:
		var a:=TAU*i/6.
		var p:=Vector3(.422*sin(a),.84,.422*cos(a))
		var h:=.596+.106*(i%2)
		rod(p,p+Vector3.UP*h,.154,.138,IRON,9)
		point(p+Vector3.UP*h,p+Vector3.UP*(h+.298),.17,Color("315577"),9)
		band(p+Vector3.UP*h,.156,.156,.041,GOLD,9)
		for j in 7:
			var b:=TAU*j/7.
			block(p+Vector3(.138*sin(b),.323,.138*cos(b)),Vector3(.043,.142,.043),ICE)
	rod(Vector3.UP*.843,Vector3.UP*1.856,.245,.21,STEEL,9)
	point(Vector3.UP*1.845,Vector3.UP*2.37,.259,Color("43668b"),9)
	pearl(Vector3.UP*2.367,.052,GOLD)
	settle(actor.body,"Citadel")
	for i in 6:
		var a:=TAU*i/6.
		var p:=Vector3(cos(a)*.602,.557,sin(a)*.602)
		pearl(p,.059,ICE)
	hoop(Vector3.UP*.557,.601,.015,GOLD,false)
	actor.ribbons=settle(actor.body,"Ward",Vector3.ZERO,true)

func _eye(actor):
	actor.floating=true
	pearl(Vector3.ZERO,.421,Color("372755"))
	disc(Vector3.BACK*.337,.324,.084,GOLD,14)
	disc(Vector3.BACK*.397,.243,.047,IVORY,14)
	pearl(Vector3.BACK*.409,.19,Color("73378e"))
	orb(Vector3.BACK*.541,Vector3(.053,.151,.078),INK)
	actor.head=settle(actor.body,"Eye",Vector3.UP*1.01)
	hoop(Vector3.ZERO,.571,.02,STEEL)
	for i in 5:
		var a:=i*TAU/5.
		var p:=Vector3(.621*sin(a),.621*cos(a),0)
		var dir:=p.normalized()
		rod(p-dir*.152,p,.001,.108,GOLD,6)
		point(p,p+dir*.242,.108,Color("b988f0"))
	actor.ring=settle(actor.body,"Five",Vector3.UP*1.01)
