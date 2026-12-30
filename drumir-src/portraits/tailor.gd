extends "res://portraits/facets.gd"
const Stubborn=preload("res://portraits/stubborn34.gd")

const Faces=preload("res://portraits/faces.gd")
const Weapons=preload("res://portraits/weapons.gd")

func dress(actor,k):
	actor.scale=Vector3(k.width,1.,1.)*k.size
	if k.suit!="spider":_boots(actor,k)
	_torso(actor,k)
	Faces.new().build(actor,k)
	for side in [-1,1]:_arm(actor,k,side)
	if k.suit in ["plate","night","bone","general","courier","patch","clock","rogue"]:_cape(actor,k)
	if k.who in ["Джу","Асмодей","Лилим","Серафим"]:_wings(actor,k)
	_insignia(actor,k)
	if k.who=="Шад":_shad(actor,k)

func _boots(actor,k):
	for side in [-1.,1.]:
		var p:=Vector3(.167*side,0,.026*side)
		var boot:Color=k.mail if k.heavy else LEATHER
		profile([p+Vector3(0,.162,0),p+Vector3(0,.347,-.018),p+Vector3(0,.517,.028),p+Vector3(-.028*side,.763,.016),p+Vector3(-.045*side,.943,0)],
		[.077,.092,.098,.128,.106],[.087,.097,.104,.133,.122],k.cloth.darkened(.4),9)
		var foot:=p+Vector3(0,.093,.016 if k.who=="Пуха" else .083)
		profile([foot-Vector3.UP*.092,foot-Vector3.UP*.043,foot+Vector3.UP*.032,foot+Vector3(0,.113,-.066)],[.108,.109,.106,.08],[.18,.181,.17,.092],boot,9)
		band(foot-Vector3.UP*.066,.115,.187,.041,INK,9)
		if k.who=="Грым":
			orb(foot+Vector3(0,.011,.04),Vector3(.108,.065,.142),k.skin,9,4)
			for z in [.031,.11]:block(foot+Vector3(0,.064,z),Vector3(.179,.029,.03),LEATHER)
		else:
			rod(p+Vector3.UP*.151,p+Vector3.UP*.433,.088,.108,boot,9)
			band(p+Vector3.UP*.376,.114,.117,.037,GOLD if k.heavy else k.mail.lightened(.16),9)
		if k.heavy:
			orb(p+Vector3(0,.488,.077),Vector3(.118,.132,.096),k.mail)
			gem(p+Vector3(0,.48,.176),.068,.089,k.light)
			gem(p+Vector3(0,.319,.108),.044,.119,k.mail.lightened(.29))
		if k.who=="Акимов":band(p+Vector3.UP*.284,.123,.123,.053,k.light)
		if k.who=="Оксана" and side==1.:
			band(p+Vector3.UP*.228,.106,.102,.056,IRON,9)
			for i in 3:hoop(p+Vector3(.115+i*.035,.2-i*.049,.056),.033,.008,IRON,true,7)
	settle(actor,"Feet")

func _torso(actor,k):
	var front:Color=k.mail
	var trim:Color=k.light if k.race in ["machine","dryad","drow"] else GOLD
	var hips:=Vector3(0,.96,0)
	var sash:Color=LEATHER if not k.magical else k.cloth
	var w:=.288 if k.heavy else .27
	rod(Vector3(0,1.411,0),Vector3(0,1.676,.021),.117,.097,k.skin)
	profile([Vector3(0,.79,0),hips,Vector3(0,1.076,0),Vector3(0,1.316,0),Vector3(0,1.47,0),Vector3(0,1.549,0)],
	[.22,.216,.188,w,w*.96,.116],[.148,.156,.14,.181,.142,.102],front)
	var long:bool=k.magical or k.suit in ["patch","medic"]
	var hem:=.082 if long else (.542 if k.heavy else .618)
	if k.suit=="spider":hem=.64
	var radius:=.381 if long else .266
	profile([Vector3(0,hem,-.028),Vector3(0,.754,0),Vector3(0,.961,0)],[radius,.257,.206],[radius*.8,.186,.162],k.cloth,12)
	band(Vector3(0,hem+.025,-.028),radius*.998,radius*.79,.04,trim)
	for side in [-1.,1.]:
		var start:=Vector3(side*.139,1.493,.126)
		var mid:=Vector3(side*.079,1.287,.186)
		var end:=Vector3(side*.126,1.018,.14)
		var edge:=Vector3(side*.106,hem+.022,radius*.756-.028)
		# Layered lapels and the central fall of the robe.
		line([start,mid,end],.024,sash)
		line([start,mid,end],.012,trim)
		line([end,Vector3(side*.083,.763,.186),edge],.015,trim)
		if k.heavy:
			for n in 3:
				var p:=Vector3(side*(.168+.026*n),.91-n*.11,.135)
				block(p,Vector3(.123,.14,.107),front.darkened(.09*n),Vector3(0,side*.38,0))
				block(p-Vector3.UP*.057,Vector3(.126,.024,.109),trim,Vector3(0,side*.38,0))
		if k.suit in ["rogue","smith","courier","miner","hide","medic"]:
			var pocket:=Vector3(side*.214,.902,.131)
			block(pocket,Vector3(.136,.172,.12),LEATHER)
			block(pocket+Vector3(0,.043,.053),Vector3(.142,.075,.062),Color("975e42"))
			gem(pocket+Vector3(.0,.015,.089),.019,.028,trim)
	if k.suit in ["spy","general","rogue","courier","miner"]:
		line([Vector3(-.206,1.48,.126),Vector3(0,1.274,.186),Vector3(.183,1.,.092)],.037,LEATHER)
	if k.suit=="patch":
		for i in 9:
			var p:=Vector3(.209*sin(i*7.9),.29+.129*i,.187-.048*sin(i*.7))
			block(p,Vector3(.065+.03*(i%3),.079,.024),[LEATHER,k.mail,k.cloth][i%3],Vector3(0,0,i*.7))
	if k.suit=="bone":
		for i in 5:
			var p:=Vector3(0,1.144+i*.066,.191)
			for side in [-1.,1.]:
				var shoulder:=Vector3(side*(.208+.009*i),p.y+.054,.12)
				line([p,Vector3(.135*side,p.y+.006,.185),shoulder],.016+i*.001,Color("d9c69e"),6)
		rod(Vector3(0,1.123,.196),Vector3(0,1.466,.196),.024,.029,IVORY)
	if k.who in ["Луккезе","Череп","Седой","Акимов"]:
		gem(Vector3(0,1.416,.182),.062,.121,IVORY)
		gem(Vector3(0,1.322,.207),.027,.158,k.cloth)
	if k.who=="Череп":
		for n in 4:
			block(Vector3(.089+.028*n,1.322,.173),Vector3(.024,.043,.028),[RED,GOLD,GREEN,STEEL][n])
			disc(Vector3(.09+.028*n,1.279,.187),.017,.01,GOLD,7)
	if k.suit=="rescue":
		for y in [1.124,1.288]:
			band(Vector3(0,y,0),.259 if y<1.2 else .282,.176 if y<1.2 else .19,.052,k.light)
		if k.who=="Катя":
			for side in [-1,1]:
				block(Vector3(.115*side,1.312,.173),Vector3(.196,.411,.086),Color("e27a36"),Vector3(0,side*.26,0))
				for y in [1.229,1.379]:block(Vector3(.115*side,y,.218),Vector3(.197,.037,.026),k.light)
	if k.who=="Астра":
		for i in 4:
			var p:=Vector3((i-1.5)*.084,.941,.207)
			orb(p,Vector3(.03,.057,.032),RED,7,5)
			band(p+Vector3.UP*.051,.022,.023,.019,GOLD)
	if k.who=="Жан":
		for j in 2:
			var p:=Vector3(.113,1.354+j*.048,.177)
			line([p-Vector3.RIGHT*.045,p+Vector3.UP*.027,p+Vector3.RIGHT*.045],.009,GOLD)
		block(Vector3(-.106,1.354,.181),Vector3(.117,.067,.017),STEEL)
	if k.who=="Дежурная смены":
		block(Vector3(-.101,1.326,.188),Vector3(.125,.077,.022),IVORY)
		block(Vector3(-.129,1.326,.203),Vector3(.046,.052,.016),k.cloth)
	band(hips+Vector3.UP*.046,.237,.174,.098,sash)
	band(hips+Vector3.UP*.09,.235,.174,.016,trim)
	block(hips+Vector3(0,.054,.177),Vector3(.11,.076,.031),trim)
	gem(hips+Vector3(0,.054,.196),.031,.033,k.cloth)
	band(Vector3(0,1.535,0),.156,.136,.076,k.cloth,11)
	band(Vector3(0,1.566,0),.157,.139,.017,trim,11)
	if k.suit not in ["spy","medic"]:
		var p:=Vector3(0,1.367,.224)
		disc(p,.069,.021,trim,8)
		if k.who in ["Эрик","Стас","Череп"]:star(p+Vector3.BACK*.021,.061,RED)
		else:gem(p+Vector3.BACK*.016,.049,.072,INK if k.suit=="bone" else k.light)
	if k.who in ["Руата","Оркус","Младкор"]:
		var p:=Vector3(.352,1.648,-.018)
		pearl(p,.081,INK if k.who=="Руата" else GREEN)
		if k.who=="Руата":
			for i in 8:
				var side:=signf(i-3.5)
				var q:=p+Vector3(side*.108,.028,((i%4)-1.5)*.064)
				line([p,q,q+Vector3(side*.047,-.127,.042)],.009,INK)
			for i in 4:pearl(p+Vector3((i-1.5)*.022,.0,.077),.009,RED)
		else:
			rod(p,p+Vector3(0,.086,.051),.045,.04,GREEN)
			pearl(p+Vector3(0,.105,.067),.058,GREEN)
			for side in [-1.,1.]:
				point(p+Vector3(.029*side,.135,.064),p+Vector3(.058*side,.194,.015),.018,GOLD)
				leaf(p,p+Vector3(.156*side,.125,-.113),.062,GREEN)
				pearl(p+Vector3(.031*side,.104,.111),.01,GOLD)
	if k.who=="Дана":_dana_coat(k,hem)
	if k.who in Stubborn.TEAM:Stubborn.new().coat(self,k)
	settle(actor.body,"Coat")
	if k.who in ["Лаит","Акилум"]:
		gem(Vector3.ZERO,.018,.036,k.light)
		actor.gems.append(settle(actor.body,"ChestInlay",Vector3(0,1.372,.269),true))

func _dana_coat(k,hem:float):
	var upper:=Vector3(0,.986,-.021)
	for i in 9:
		var t:=(i-4)*.39
		var rise:=.028*sin(t*3.)
		var a:=upper+Vector3(.181*sin(t),0,.183*cos(t))
		var b:=Vector3(.286*sin(t),.54,.233*cos(t))
		var c:=Vector3(.385*sin(t),hem+.048+rise,.296*cos(t)-.028)
		line([a,b,c],.012 if i%3 else .018,k.cloth.lightened(.11) if i%2 else k.cloth.darkened(.20),6)
	for side in [-1.,1.]:
		var p:=Vector3(.116*side,1.417,.174)
		var open:=Vector3(.209*side,1.277,.164)
		var end:=Vector3(.125*side,1.093,.161)
		line([p,open,end],.011,k.light.lightened(.12),7)
		for i in 3:
			var pin:=p.lerp(open,.32+i*.219)+Vector3(0,0,.008)
			disc(pin,.011,.007,GOLD,7)

func _arm(actor,k,side:float):
	var p:=Vector3(.313*side,1.407,.012)
	var elbow:=Vector3(.102*side,-.294,.037)
	var weapon:String=k.main if side>0. else k.other
	var high:=weapon in ["void","mask","cage","ruby","hour","ember","fire","slate","book","flowers","jug","silk","vial","clay","coin"]
	var hand:=Vector3(.132*side,-.497,.222) if weapon!="none" else Vector3(.067*side,-.62,.107)
	if high:hand=Vector3(.183*side,-.221,.341)
	if k.who=="Дана" and weapon=="jug":
		elbow=Vector3(-.024,-.244,.118)
		hand=Vector3(.064,-.17,.324)
	if weapon in ["scepter","pillar","hammer","trident","club","crook","portal","scythe","mace","tree","cane","staff","serpent"]:hand=Vector3(.246*side,-.283,.266)
	if weapon in ["knife","dagger","fang","rapier","sword","great","axe"]:hand=Vector3(.137*side,-.441,.278)
	if k.who=="Вжик":
		elbow+=Vector3(.038*side,0,-.055*side)
		hand+=Vector3(.054*side,.057*side,.073*side)
	var meat:Color=k.skin if k.tall or k.suit=="smith" else k.cloth
	var glove:Color=k.mail if k.heavy else (k.skin if k.magical else LEATHER)
	rod(Vector3.ZERO,elbow,.116,.094,meat,9)
	orb(elbow,Vector3(.09,.101,.092),meat,8,4)
	rod(elbow,hand,.102,.068,glove,9)
	rod(elbow.lerp(hand,.22),elbow.lerp(hand,.73),.11,.087,k.mail if k.heavy else LEATHER,9)
	for t in [.27,.68]:
		var r:=.115 if t<.5 else .094
		rod(elbow.lerp(hand,t),elbow.lerp(hand,t+.062),r,r,GOLD if k.heavy else k.light,9)
	orb(hand,Vector3(.088,.098,.108),glove)
	for i in 3:
		orb(hand+Vector3(.013*side,.049*i-.042,.066),Vector3(.067,.029,.045),glove.lightened(.09),7,4)
	var r:=.174 if k.heavy else .132
	orb(Vector3.ZERO,Vector3(r,r*.85,r*1.1),k.mail,9)
	if k.heavy:
		for i in 3:
			var off:=Vector3(.034*side*i,.079-.084*i,-.003)
			band(off,r-i*.012,r*1.12-.013*i,.072,k.mail.lightened(.05*i),10)
			band(off-Vector3.UP*.021,r+.004-i*.012,r*1.12+.004-.013*i,.018,GOLD,10)
		if k.suit in ["infernal","bone","forged"]:
			for i in 3:
				point(Vector3(.063*side,.044,.088-.084*i),Vector3((.176+.054*i)*side,.247-i*.022,.075-.12*i),.059,IVORY if k.suit=="bone" else INK)
		gem(Vector3(.036*side,.045,.198),.05,.072,k.light)
	if k.who in Stubborn.TEAM:Stubborn.new().shoulder(self,k,side,hand,glove)
	var arm:=settle(actor.body,"Arm",p)
	actor.arms.append(arm)
	if weapon!="none":Weapons.new().wield(actor,arm,k,weapon,hand,side)

func _cape(actor,k):
	if k.who in ["Зена","Вжик"]:
		Stubborn.new().cloak(self,k)
		if k.who=="Вжик":
			actor.tail=settle(actor.body,"Cloak",Vector3(0,1.475,-.118))
			return
	var cloth:Color=k.cloth.darkened(.11)
	var len:=1.363 if k.suit=="night" else (1.19 if k.magical or k.heavy else .914)
	for i in 12:
		var j:=i/6.-1.
		var j2:=j+1./6.
		var a:=Vector3(.233*j,0,0)
		var b:=Vector3(.233*j2,0,0)
		var c:=Vector3(.382*j,-len+.083*absf(j),-.219-.055*sin(i*1.54))
		var d:=Vector3(.382*j2,-len+.083*absf(j2),-.219-.055*sin((i+1)*1.54))
		quad(a,b,d,c,cloth.lightened(.036*(i%3)),Vector3.FORWARD)
		rod(c,d,.011,.011,k.light)
		if i==0:rod(a,c,.013,.013,k.light)
		if i==11:rod(b,d,.013,.013,k.light)
	actor.tail=settle(actor.body,"Cloak",Vector3(0,1.475,-.118))

func _wings(actor,k):
	for side in [-1.,1.]:
		var angel:bool=k.who=="Серафим"
		var count:=3 if angel else 1
		for j in count:
			var start:=Vector3.ZERO
			var x:=1.02 if angel else (.69 if k.who=="Лилим" else .927)
			var tip:=Vector3(side*x,.868-j*.536,-.198)
			var mid:=Vector3(side*.45,.286-j*.12,-.141)
			rod(start,mid,.071,.047,IVORY if angel else INK)
			rod(mid,tip,.052,.026,GOLD if angel else INK)
			if angel:
				for i in 10:
					var f:=i*.091
					leaf(start.lerp(tip,f),tip+Vector3(.243*side,-i*.055,-.112),.069,IVORY.darkened(.018*i))
			else:
				var prev:=start
				for i in 6:
					var f:=i/5.
					var end:=Vector3(side*(.154+1.02*f),-.611+f*.714-.13*sin(f*PI),-.473*f)
					tri(tip,prev,end,k.cloth.lightened(i*.036),Vector3.BACK)
					rod(tip,end,.026,.008,INK)
					rod(tip,tip.lerp(end,.71),.012,.003,k.light)
					prev=end
				point(tip,tip+Vector3(side*.126,.211,-.074),.041,GOLD)
		actor.wings.append(settle(actor.body,"Wing",Vector3(.128*side,1.373,-.102)))

func _insignia(actor,k):
	if k.who in ["Серафим","Макария","Хронос","Ратурас"]:
		var radius:=.628 if k.who=="Хронос" else .412
		hoop(Vector3.ZERO,radius,.012,k.light)
		for i in 24:
			var a:=TAU*i/24.
			var p:=Vector3(cos(a),sin(a),0)
			rod(p*(radius-.04),p*(radius+(.075 if i%3==0 else .015)),.012,.002,GOLD)
		if k.who=="Хронос":
			for a in [1.01,2.38]:point(Vector3.ZERO,Vector3(cos(a),sin(a),0)*.527,.036,k.light)
		actor.ring=settle(actor.body,"Nimbus",Vector3(0,1.743,-.327),true)
	if k.suit=="night" or k.who=="Стоединый":
		for i in 3:
			for j in 35:
				var a:float=i*TAU/3.+j*.18
				var b:=a+.18
				var size:=.513+.145*sin(j*.149)
				rod(Vector3(sin(a)*size,.14+.052*j,cos(a)*size),Vector3(sin(b)*size,.192+.052*j,cos(b)*size),.013,.018,k.light if i==0 and j%5==1 else k.cloth)
		actor.ribbons=settle(actor.body,"Strands")

func _shad(actor,k):
	# A second pair of arms and legs, a broad torso, and two independent
	# dragon heads grow out of the god's shoulders.
	orb(Vector3(0,1.022,-.048),Vector3(.392,.493,.437),k.mail)
	for side in [-1.,1.]:
		var p:=Vector3(.246*side,.093,-.438)
		rod(p,p+Vector3.UP*.721,.127,.144,k.mail)
		band(p,.143,.163,.163,LEATHER)
		band(p+Vector3.UP*.112,.152,.162,.042,GOLD)
	settle(actor.body,"Haunches")
	for side in [-1.,1.]:
		var elbow:=Vector3(.291*side,-.196,.115)
		var fist:=Vector3(.413*side,-.109,.472)
		rod(Vector3.ZERO,elbow,.128,.097,k.mail)
		rod(elbow,fist,.109,.081,k.skin)
		rod(elbow.lerp(fist,.33),elbow.lerp(fist,.67),.11,.102,GOLD)
		pearl(fist,.109,k.skin)
		actor.arms.append(settle(actor.body,"ExtraArm",Vector3(.233*side,1.138,-.171)))
		var neck:=Vector3(.36*side,1.416,-.086)
		var bend:=neck+Vector3(.189*side,.258,-.106)
		var skull:=neck+Vector3(.173*side,.531,.116)
		rod(neck,bend,.152,.133,k.cloth)
		rod(bend,skull,.136,.096,k.cloth)
		for j in 3:
			var p:=bend.lerp(skull,j*.271)
			point(p,p+Vector3(.071*side,.028,-.228),.068,GOLD)
		settle(actor.body,"DragonNeck")
		profile([Vector3.ZERO,Vector3(0,.021,.131),Vector3(0,-.021,.312)],[.108,.134,.072],[.108,.143,.064],k.cloth,9)
		for d in [-1.,1.]:
			point(Vector3(.077*d,.087,.033),Vector3(.158*d,.192,-.111),.046,IVORY)
			pearl(Vector3(.082*d,.051,.199),.027,RED)
			for j in 3:
				var p:=Vector3(.071*d,-.057,.162+j*.057)
				point(p,p-Vector3.UP*.07,.021,IVORY)
		actor.wings.append(settle(actor.body,"DragonHead",skull))
