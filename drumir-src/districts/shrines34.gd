extends "res://districts/passes34.gd"

# W4. A spoken clue on the square, then a second speaker at the inn.
const Paving=preload("res://districts/paving.gd")
const NAMES={
	18:"Две ладони",19:"Очаг без дыма",20:"Пятое стекло",
	27:"У замочной скважины",28:"Кошачья мята",29:"Каменный сок"
}
const FINISH={
	18:[Paving.STONE,Paving.STONE_N,Color("f1ddbc"),Color("ffb09b"),Color("ecd0ae")],
	19:[Paving.TILES,Paving.TILES_N,Color("786462"),Color("f38355"),Color("759cb3")],
	20:[Paving.WOOD,Paving.WOOD_N,Color("a08869"),Color("f3b248"),Color("e9d996")],
	27:[Paving.STONE,Paving.STONE_N,Color("718799"),Color("cf7796"),Color("799bb6")],
	28:[Paving.TILES,Paving.TILES_N,Color("dcac7c"),Color("ffdfa5"),Color("c2e891")],
	29:[Paving.STONE,Paving.STONE_N,Color("8a9981"),Color("8fefc4"),Color("a6a9d6")]
}
const SAY={
	18:"Паломники касаются алтаря правой рукой. А мой брат вырезал на подсвечнике две ладони. Скажи ему, что я заметила.",
	19:"Над очагом караула тянутся пустые цепи. Дрова там давно не жгут. А вчера я обжёгся о дверную ручку.",
	20:"В трактире поставили часы под тенью стены. Сегодня они отмерили лишний час. Из чьей жизни его взяли?",
	27:"В Бастионе пропал ключник. Из камеры слышно, как гончая скребёт у порога. Хочешь знать, кто запер дверь?",
	28:"Под куполом ни одна кошка не подаёт голоса. Мурр повесил на стойку семь бубенцов. Звенит только восьмой.",
	29:"Ард срубил ветвь каменного дерева. Утром на спиле появился новый круг. Теперь он угощает за свой счёт."
}
const REPLY={
	18:["Резчик","Одну ладонь приложит сестра, вторую мама. Я уезжаю до рассвета. Попрошу их каждый вечер держать за руку друг друга."],
	19:["Костоправ","Яйцам дракона наконец хватило тепла. Одно уже треснуло. Понял теперь, почему отменили ночную смену у очага?"],
	20:["Подмастерье","Четыре стекла считают время города. Пятое вынесли из склепа. Тот час я провёл у постели раненого. Мы оба помним каждую минуту."],
	27:["Ключник","Ключ у меня. Слышишь скрежет? Это камень качается на цепочке. Гончая уснула у моих ног, и я не смел пошевелиться."],
	28:["Игрушечник","Погляди под стол. Видишь кончик хвоста? Там мой ученик. Торопился на крышу, да зацепился ошейником за ножку."],
	29:["Каменотёс","За год новый круг, за ночь ещё один. Я промыл спил. Вот они, корни. Я срубил верхушку, а камень принялся расти вниз."]
}
const MARBLE=Color("f1dabb")
const BERRY=Color("9f2954")
const VERDIGRIS=Color("487363")
const SAGE=Color("79a358")
const LIME=Color("b5ce6a")
const SLATE=Color("3e4553")
const BLUSH=Color("b7446a")
const CAT=Color("cf7432")
const DARKROCK=Color("404854")
const AGATE=Color("85d1b5")
const MOSS=Color("727a3d")

func _crest(id:int)->Array:
	match id:
		18:return [BERRY,MARBLE,BRASS]
		19:return [TAR,IRON,BONE]
		20:return [BARK,BRASS,GOLD]
		27:return [SLATE,SILVER,BLUSH]
		28:return [SAGE,IVORY,CAT]
		_:return [DARKROCK,MOSS,AGATE]

func _bay(id:int,j:int):
	match id:
		18:_abbey(j)
		19:_embers(j)
		20:_glasshouse(j)
		27:_jail(j)
		28:_catio(j)
		29:_agate(j)

func _frieze(id:int):
	var colors:=_crest(id)
	box(0,0,-.057,4.97,.913,.096,colors[0],WOOD)
	for k in 14:
		var x:=(k-6.5)*.343
		rod(Vector3(x,.41,0),Vector3(x,-.42,0),.061,colors[1],METAL)
		rod(Vector3(x,.212,0),Vector3(x-.156,-.339,0),.036,colors[2],METAL)
	for s:float in S:box(0,s*.395,.019,4.987,.093,.107,colors[1],METAL)

func _inlay(id:int):
	match id:
		18:
			# Two intertwined marble ribbons and the wax seals of pilgrims.
			for s:float in S:
				for i in 36:
					var t:=i*PI/18.
					var a:=Vector3(s*(1.18+.644*cos(2*t)),.026,(t-2.51)*.827)
					var b:=Vector3(s*(1.18+.644*cos(2*t+.349)),.026,(t-2.335)*.827)
					face([a-X*.251,b-X*.251,b+X*.251,a+X*.251],vary(MARBLE),STONE)
					rod(a,b,.037,BRASS,METAL)
			for i in 3:
				var z:=i*2.52-1.49
				band(0,z,.008,.433,.016,BRASS,METAL,20)
				ring(0,z,.027,.371,.027,0.,BERRY,WOOD,20)
				for s:float in S:rod(Vector3(s*.184,.042,z),Vector3(-s*.171,.042,z+.207*s),.025,IVORY,METAL)
		19:
			for j in 14:
				var z:=(j-5.)*.407
				box(0,.018,z,1.938+.976*sin(j*PI*.42),.026,.398,vary(TAR),WOOD)
				for s:float in S:
					rod(Vector3(s*.774,.039,z-.162),Vector3(s*.476,.039,z+.154),.049,BONE,WOOD,5)
			for j in 10:
				var d:=.227 if j%2==0 else .079
				for s:float in S:
					var p:=Vector3(s*d,.044,j*.521-1.786)
					rod(p-Z*.289,p+Z*.289,.037,IRON,METAL)
					for t:float in S:rod(p+t*Z*.289,t*Z*.325+p-X*s*d,.039,IRON,METAL)
		20:
			band(0,0,.009,2.35,.012,BARK,WOOD,48)
			ring(0,0,.024,2.31,.024,2.194,BRASS,METAL,48)
			for j in 48:
				var a:=j*TAU/48
				rod(polar(0,.039,0,1.971 if j%4 else 1.591,a),polar(0,.039,0,2.144,a),.024 if j%4 else .061,IVORY,METAL)
			for r in [1.464,1.39,.668,.373]:ring(0,0,.034,r,.034,r-.045,BRONZE if r>1.45 else GOLD,METAL,36)
			for s:float in S:
				rod(U*.041,polar(0,.041,0,1.824,1.673*s),.051,BRASS,METAL,6,.016)
		27:
			for i in 13:
				var z:=(i-4.94)*.429
				for s:float in S:
					box(s*.998,.017,z,1.966,.023,.405,vary(SLATE),STONE)
					for j in 3:
						var x:=s*(.593+.507*j)
						box(x,.04,z,.083,.02,.331,SILVER,METAL)
			ring(0,-.439,.038,.948,.038,0.,BRASS,METAL,24)
			ring(0,-.439,.042,.776,.042,0.,INK,METAL,24)
			face([Vector3(-.32,.048,.04),Vector3(-.618,.048,2.037),Vector3(.621,.048,2.037),Vector3(.32,.048,.04)],INK,METAL)
		28:
			for j in 10:
				var p:=Vector3((.278 if j%2 else -.278)+.629*sin(j*.716),.029,j*.588-1.817)
				ring(p.x,p.z,p.y,.196,p.y,0.,TAR,WOOD,12)
				for k in 4:
					var q:=polar(p.x,.029,p.z,.279,PI+(k-1.5)*.632)
					ring(q.x,q.z,q.y,.086,q.y,0.,TAR,WOOD,8)
			for s:float in S:
				for k in 10:
					var p:=Vector3(s*1.881,.025,(k-3.5)*.574)
					box(p.x,p.y,p.z,.282,.02,.553,SAGE if k%2 else IVORY,WOOD)
		29:
			for i in 8:
				var a:=i*PI*.25
				var p:=polar(0,.025,0,1.638,a)
				_slice(p,.628+.113*sin(i))
			_slice(U*.025,1.008)

func _slice(p:Vector3,r:float):
	for i in 6:
		var a:=r*(1.-i/6.)
		var b:=r*(1.-(i+1)/6.)
		ring(p.x,p.z,p.y,a,p.y,b,[DARKROCK,AGATE,SLATE,CHALK,MOSS,AGATE][i],STONE,13,.237)

func _candle(p:Vector3,h:float):
	band(p.x,p.z,p.y,.111,h,IVORY,WOOD,8)
	jewel(p.x,p.y+h+.083,p.z,.086,GOLD,LIGHT)
	rod(p+U*(h+.073),p+U*(h+.208),.076,FIRE,LIGHT,7,.003)

func _vault(p:Vector3,k:float):
	var old:=start(p,0.,k)
	for s:float in S:
		var x:=s*.948
		_lathe(X*x,[.304,0,.284,.216,.141,.336,.129,1.437,.227,1.557,.213,1.726,0.,1.727],[MARBLE,BRASS,MARBLE,BRASS,MARBLE,MARBLE],STONE,10)
		for i in 4:
			var q:=polar(x,.353,0,.145,i*PI*.5)
			rod(q,q+U*1.042,.023,BRONZE,METAL)
		_bow(Vector3(x,1.727,0),Vector3(x,2.499,0),U*2.806,.152,.101,MARBLE,STONE,10)
		_bow(Vector3(x*.845,1.685,.023),Vector3(x*.731,2.38,.022),U*2.589,.047,.031,BRASS,METAL,8)
	jewel(0,2.758,0,.163,BERRY,GLASS)
	frame=old

func _abbey(j:int):
	if j%2==0:
		_vault(-Z*.462,1.096 if j==0 else .758)
		box(0,.29,.284,2.521,.581,1.038,MARBLE,STONE)
		box(0,.654,.284,2.647,.172,1.087,BERRY,WOOD)
		for i in 7:_candle(Vector3((i-3.)*.339,.742,.418),.219+.137*absf(i-3.))
	else:
		for i in 3:
			var p:=Vector3((i-1)*.801,0,(i%2-.5)*.628)
			var h:=.454+.612*(i%2)+.116*j
			_lathe(p,[.32,0,.228,.173,.119,.23,.106,h,.406,h+.183,.369,h+.209,.28,h+.107,0.,h+.106],[MARBLE,BRASS,VERDIGRIS,BRASS,BRASS,BRONZE,IRON],METAL,9)
			_candle(p+U*(h+.127),.319)
			for s:float in S:_candle(p+U*(h+.13)+X*.184*s,.242)

func _chain(p:Vector3,k:float,n:int):
	var old:=start(p,0.,k)
	for i in n:
		var center:=U*(i*.291+.121)
		var side:=X if i%2 else Z
		for j in 8:
			var a:=j*PI*.25
			var b:=a+.7854
			rod(center+side*.093*cos(a)+U*.19*sin(a),center+side*.093*cos(b)+U*.19*sin(b),.034,IRON,METAL,4)
	frame=old

func _embers(j:int):
	if j%2==0:
		var h:=2.26 if j==0 else 1.638
		for s:float in S:
			var foot:=Vector3(s*1.134,0,0)
			_bow(foot,foot+U*h*.868+X*s*.344,Vector3(s*.778,h,0),.193,.113,BONE,STONE)
			jewel(foot.x,.22,0,.261,TAR)
			_chain(Vector3(.591*s,.735,0),(h-.73)/1.445,5)
		rod(Vector3(-1.064,h,0),Vector3(1.064,h,0),.099,TAR)
		_lathe(Vector3.ZERO,[.962,0,.878,.197,.709,.292,.927,.761,.791,.789,.674,.499,0.,.484],[SLATE,IRON,TAR,BRONZE,IRON,SOOT],STONE,12)
		for i in 14:
			var p:=polar(0,.611,0,.476*rng.randf(),i*1.048)
			jewel(p.x,p.y,p.z,.218,CINDER if i%3 else FIRE,LIGHT if i%2 else STONE)
	else:
		# Notched vials, identified in the dark by touch.
		box(0,.38,0,2.391,.764,1.55,TAR,WOOD)
		for j0 in 3:
			var z:=(j0-1)*.456
			var h:=1.006-.119*j0
			box(0,h-.132,z,2.476,.263,.466,vary(SLATE),STONE)
			for k in 4:
				var p:=Vector3((k-1.5)*.55,h,z)
				_lathe(p,[.132,0,.143,.219,.071,.262,.071,.354,0.,.357],[VERDIGRIS,VERDIGRIS,BRONZE,BONE],GLASS,7)
				for n in j0+1:rod(p+Vector3(-.063,.047+.056*n,.141),p+Vector3(.071,.047+.056*n,.141),.016,IVORY,METAL)

func _glass(p:Vector3,k:float):
	var old:=start(p,0.,k)
	for h:float in [0.,1.796]:
		band(0,0,h,.685,.119,BRONZE,METAL,16)
		band(0,0,h+.071,.727,.057,BRASS,METAL,16)
	for i in 4:
		var pt:=polar(0,.128,0,.596,i*PI*.5+.639)
		rod(pt,pt+U*1.668,.053,BRASS,METAL,6)
		jewel(pt.x,.931,pt.z,.097,BERRY,GLASS)
	_lathe(Vector3.ZERO,[.333,.134,.464,.291,.439,.509,.096,.888,.087,1.033,.441,1.481,.475,1.674,.327,1.799],[SILVER,GOLD,SILVER,BRASS,SILVER,JADE,SILVER],GLASS,16)
	frame=old

func _glasshouse(j:int):
	if j==0:_glass(Vector3.ZERO,1.512)
	elif j==2:
		for s:float in S:_glass(Vector3(.724*s,0,0),.903+.089*s)
	else:
		var h:=.698 if j==1 else .924
		for s:float in S:
			var x:=s*.952
			box(x,.5*h,0,.134,h,1.227,BEAM,WOOD)
			rod(Vector3(x,0,.625),Vector3(x,h,.625),.085,BRONZE,METAL)
		box(0,h,0,2.624,.181,1.447,BRONZE,METAL)
		_gear(Vector3(.48,h+.096,0),.568,14,BRASS)
		if j==1:
			_glass(Vector3(-.638,h+.101,-.01),.715)
		else:
			# Missing hand from the clock, laid across the workbench.
			rod(Vector3(-1.,h+.16,.311),Vector3(.909,h+.161,-.52),.097,GOLD,METAL,7,.011)
			jewel(-.925,h+.161,.278,.172,BERRY)

func _key(p:Vector3,k:float):
	var old:=start(p,0.,k)
	for i in 12:
		var a:=i*PI/6.
		var b:=a+PI/6.
		rod(Vector3(.218*cos(a),1.163+.263*sin(a),0),Vector3(.218*cos(b),1.163+.263*sin(b),0),.047,BRASS,METAL)
	rod(Vector3.ZERO,U*.904,.067,BRASS,METAL,7)
	for i in 3:box(.117,.043+i*.123,0,.241+.063*sin(i),.078,.077,GOLD,METAL)
	frame=old

func _jail(j:int):
	if j==0 or j==3:
		var h:=2.612 if j==0 else 1.12
		for s:float in S:
			for i in 4:
				box(1.192*s,h*(i+.5)/4.,-.319,.394,h*.242,1.021,vary(STONE_GREY),STONE)
		for y:float in [.156,h]:
			box(0,y,-.481,2.782,.191,.714,SLATE,METAL)
		for i in 9:
			var x:=(i-4.)*.216
			rod(Vector3(x,.239,-.473),Vector3(x,h,-.473),.048,IRON,METAL,6)
			jewel(x,h-.139,-.47,.097,SILVER)
		box(0,.389,.283,2.572,.281,.886,SLATE,STONE)
		if j==0:
			_chain(Vector3(0,1.586,.064),.851,4)
			jewel(0,1.495,.063,.277,BLUSH,GLASS)
	else:
		# Locksmith's display of warded keys.
		var h:=1.863 if j==1 else 2.104
		for s:float in S:
			var x:=1.142*s
			box(x,h*.5,0,.192,h,.171,TAR,WOOD)
			box(x,.165,0,.307,.312,1.467,SLATE,STONE)
		rod(U*h-X*1.233,U*h+X*1.233,.081,SILVER,METAL,8)
		for i in 4:
			var k:=.61+.134*i
			_key(Vector3((i-1.5)*.538,h-k*1.381,0),k)

func _kitten(p:Vector3,k:float,shade:Color):
	var old:=start(p,.314,k)
	_lathe(Vector3.ZERO,[.163,.019,.318,.149,.292,.361,.183,.655,.171,.685,.314,.772,.352,.947,.273,1.122,0.,1.159],[shade],WOOD,10)
	for s:float in S:
		rod(Vector3(.173*s,1.036,0),Vector3(.254*s,1.357,0),.148,shade,WOOD,6,.011)
		jewel(.123*s,.977,.309,.061,LIME,GLASS)
		jewel(.119*s,.968,.341,.034,SOOT)
		rod(Vector3(.13*s,.149,.249),Vector3(.144*s,.547,.155),.083,shade,WOOD,6,.073)
		for i in 2:rod(Vector3(s*.066,.882,.324),Vector3(s*.392,.809+i*.117,.36),.014,IVORY,WOOD)
	_bow(Vector3(0,.164,-.22),Vector3(-.677,.022,-.301),Vector3(-.506,.804,-.114),.066,.031,shade)
	band(0,0,.592,.226,.068,OXIDE,METAL)
	jewel(0,.593,.233,.077,GOLD)
	jewel(0,.861,.327,.052,BLUSH)
	frame=old

func _catio(j:int):
	if j%2==0:
		# Narrow climbing steps and mint pots around a rope-wrapped post.
		band(0,0,0,.991,.159,TAR,WOOD,12)
		band(0,0,.116,.196,2.146,REED,WOOD,9)
		for i in 7:
			var a:=i*1.033
			var p:=polar(0,.366+.276*i,0,.562,a)
			ring(0,0,p.y,.221,p.y+.066,.22,IVORY,WOOD,8)
			band(p.x,p.z,p.y,.516,.097,OAK,WOOD,10)
			band(p.x,p.z,p.y+.081,.472,.033,SAGE,WOOD,10)
			if i==6 or (i==2 and j==0):_kitten(p+U*.123,.634,CAT if j==0 else IVORY)
	else:
		box(0,.926,0,2.616,.155,1.524,SAGE,WOOD)
		for s:float in S:
			for t:float in S:rod(Vector3(s*1.149,0,t*.591),Vector3(s*.933,.926,t*.57),.101,OAK)
		for i in 7:
			rod(Vector3((i-3)*.303,.85,.708),Vector3((i-3)*.303,.61,.708),.022,REED)
			jewel((i-3)*.303,.568,.708,.096,BRASS)
		if j==1:_kitten(Vector3(-.71,0,.336),.619,TAR)
		for i in 3:
			var p:=Vector3((i-1)*.819,1.002,0)
			_lathe(p,[.215,0,.314,.273,.319,.317,0.,.319],[CAT,BRASS,TAR],WOOD,9)
			for m in 7:
				var q:=polar(p.x,p.y+.467,p.z,.265,m*TAU/7.)
				var tip:=q+(q-p).normalized()*.168
				var side:=(q-p).cross(U).normalized()*.097
				face([p+U*.262,q+side,tip,q-side],vary(LIME if m%2 else PINE),CLOTH)

func _tree(p:Vector3,k:float):
	var old:=start(p,0.,k)
	var trunk:=Vector3(.132,1.503,-.186)
	_bow(Vector3.ZERO,Vector3(-.241,.596,.119),trunk,.319,.144,DARKROCK,STONE)
	for i in 6:
		var limb:=polar(0,1.369+.228*i,0,.94,i*TAU/6.)
		var fork:=limb.lerp(trunk,.384)+U*.219
		rod(trunk,fork,.093,STONE_GREY,STONE,7,.082)
		rod(fork,limb,.082,SLATE,STONE,7,.032)
		rod(fork,fork+U*.348,.062,AGATE,GLASS,6,.006)
		rod(limb,limb+U*.215,.037,MOSS,STONE,6,.009)
		var foot:=polar(0,.019,0,.908,i*TAU/6.)
		_bow(foot,foot*.427+U*.095,U*.767,.081,.113,AGATE,STONE,5)
	frame=old

func _agate(j:int):
	if j%2==0:_tree(Vector3.ZERO,1.124 if j==0 else .891)
	else:
		for i in 3:
			var p:=Vector3((i-1)*.767,0,(i%2-.5)*.628)
			var h:=.669+(i%2)*.587+.083*j
			_lathe(p,[.437,0,.504,.266,.448,h*.718,.481,h,.531,h+.071,0.,h+.072],[MOSS,SLATE,DARKROCK,AGATE,DARKROCK],STONE,11)
			_slice(p+U*(h+.077),.478)

func _relic(id:int):
	match id:
		18:
			_vault(-Z*.419,1.131)
			for i in 7:_candle(Vector3((i-3)*.218,.291,.824),.136+.075*(i%3))
		19:
			for s:float in S:
				var p:=X*1.047*s-Z*.37
				_bow(p,p+U*2.589+X*s*.569,p+U*2.881-X*s*.647,.193,.031,BONE,STONE)
				_chain(p+U*.523,.741,9)
				jewel(p.x,.415,p.z,.198,BLUSH,GLASS)
		20:
			for s:float in S:_glass(X*.91*s+Z*.164,.553)
			for i in 24:
				var p:=polar(0,.036,0,1.092,i*TAU/24.)
				rod(p,p+U*(.289 if i%3 else .487),.032,BRASS,METAL)
		27:
			for s:float in S:
				_key(X*s*.936+Z*.098,1.24)
				rod(X*s*.949+U*1.508,X*s*.648+U*2.258,.059,SLATE,METAL)
			for i in 7:
				var p:=polar(0,.037,0,1.021,(i-3)*.397)
				jewel(p.x,p.y,p.z,.091,BLUSH,GLASS)
		28:
			for i in 3:
				var p:=polar(0,0,0,1.02,(i-1)*1.21)
				_kitten(p,.502+.163*(i%2),[CAT,IVORY,TAR][i])
		29:
			for s:float in S:_tree(X*s*.822-Z*.41,.555)
			_slice(Vector3(.223,.014,.866),.333)

func _lintel(id:int):
	var palette:=_crest(id)
	for s:float in S:rod(X*1.118*s-Z*.861,X*1.118*s,.095,palette[1],METAL)
	box(0,0,0,2.798,.168,.394,palette[0],WOOD)
	match id:
		18:
			for s:float in S:_vault(X*s*.582,.514)
			for i in 3:_candle(X*.293*(i-1)+U*.087,.321+.16*(i%2))
		19:
			for s:float in S:
				_bow(X*s*1.118,X*s*1.208+U*1.118,U*1.192,.123,.024,BONE)
				_chain(X*s*.422+U*.058,.589,6)
			jewel(0,.616,0,.281,BLUSH,GLASS)
		20:
			for i in 3:_glass(X*.747*(i-1)+U*.062,.418+.247*(i%2))
		27:
			for i in 5:_key(Vector3((i-2)*.51,.051,0),.56+.107*(2-abs(i-2)))
		28:
			for i in 3:_kitten(Vector3((i-1)*.777,.073,0),.781+.189*(i%2),[TAR,CAT,IVORY][i])
		29:
			for i in 4:_tree(Vector3((i-1.5)*.614,.076,0),.353+.115*(i%2))
