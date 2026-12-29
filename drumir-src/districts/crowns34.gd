extends "res://districts/passes34.gd"

# W6. The siege state belongs to the existing council. A lit defensive
# brazier and the changed rumour are both removed when the threat recedes.
const Paving=preload("res://districts/paving.gd")
const NAMES={
	30:"Под пятым шпилем",31:"Второй номер",32:"Горшочек земли",
	33:"Дождь на нефрите",34:"Пропущенный удар",35:"Правый профиль"
}
const FINISH={
	30:[Paving.TILES,Paving.TILES_N,Color("624448"),Color("fc4b32"),Color("ac596e")],
	31:[Paving.STONE,Paving.STONE_N,Color("e7bf84"),Color("ffd36c"),Color("e5cc96")],
	32:[Paving.WOOD,Paving.WOOD_N,Color("819364"),Color("aece70"),Color("e6ce7a")],
	33:[Paving.STONE,Paving.STONE_N,Color("81aa90"),Color("7ceece"),Color("faf4ba")],
	34:[Paving.WOOD,Paving.WOOD_N,Color("5f577b"),Color("d876c9"),Color("baed68")],
	35:[Paving.TILES,Paving.TILES_N,Color("abc1c7"),Color("f6d9ad"),Color("93c7e7")]
}
const SAY={
	30:"На площади открыты все ворота. А в трактире закрывают крышками даже кружки. Говорят, по ночам оттуда видно Инферно.",
	31:"Ветеран утром ставит две лишние миски. Одна для второго номера расчёта. Спроси у него, кому вторая.",
	32:"Паломник принёс в дар Йаванне пустой горшок. Всю дорогу сюда он нёс его на вытянутых руках.",
	33:"В полдень на Столбе появилась мокрая полоса. Чэн закрыл мастерскую и велел мне отсчитать три вздоха.",
	34:"У барабанщика каждый раз пропадает один удар. Ночью я уже слышу этот ритм сквозь сон.",
	35:"Зено с утра рубит мрамор. Три раза я заглядывал к нему, три раза он стёсывал только правое ухо."
}
const ALARM={
	30:"Лучники прячутся у лавок. От первого шпиля до пятого протянули медь. Осторожнее у источника, по меди идёт жар.",
	31:"Седьмая башня снова стреляет. Второй номер у баллисты работает один за двоих. Ужин оставим на столе.",
	32:"К горшкам с семенами привязали дощечки с именами. Если уйдём за стену Ауле, садовница отыщет каждое растение.",
	33:"За Столбом никто не рубит бамбук. По стуку стеблей узнаём, откуда идут осадные машины.",
	34:"Наши вдруг сменили ритм. Если у ворот услышишь ровную дробь, не открывай. Раг никогда так не стучит.",
	35:"Зеркала сняли со стен. Зено направляет свет на дальнюю башню. Теперь и без гонца узнают, когда закрыть ворота."
}
const REPLY={
	30:["Алхимик","Ученик остудил медь в источнике. Теперь в каждой капле мерцают ворота. А за ними кто-то каждый вечер считает нас."],
	31:["Наводчик","Мальчишка целый год таскал мне болты. Сегодня привёл сына. Маленький ещё. Мы ему вместо снаряда дали тёплую миску."],
	32:["Садовница","Пока он шёл, пчела спала под ободком. Сейчас облетает седьмой цветок. Чуть было не пересадила её вместе с мхом."],
	33:["Нефритчик","Вода идёт снизу вверх. Три вздоха от ключа до корней Столба. Если медленнее, значит, кто-то перекрыл ручей."],
	34:["Барабанщик","На пустом месте слушай. Если стук всё же раздался, кто-то повторяет за нами по ту сторону рва."],
	35:["Ваятель","Он вернулся с войны без правого уха. Жена попросила оставить так. С двумя, говорит, он меня никогда не слушал."]
}
const LAVA=Color("f05029")
const OBSIDIAN=Color("302331")
const HONEY=Color("d9aa64")
const WINE=Color("a73e37")
const LEAF=Color("a3c358")
const VINE=Color("456838")
const CERISE=Color("db6b9a")
const BAMBOO=Color("9dad4f")
const INLAY=Color("228c73")
const PLUM=Color("552664")
const ACID=Color("bbd953")
const VIOLET=Color("a854cf")
const PEARL=Color("efe0c5")
const BASALT=Color("374154")
const AZURE=Color("35a7c1")
var siege:=false

func build(hall:Node3D)->ArrayMesh:
	siege=hall.alarm
	return super.build(hall)

func _crest(id:int)->Array:
	match id:
		30:return [OBSIDIAN,CINDER,LAVA]
		31:return [WINE,HONEY,IVORY]
		32:return [VINE,LEAF,CERISE]
		33:return [INLAY,BAMBOO,JADE]
		34:return [PLUM,ACID,VIOLET]
		_:return [BASALT,AZURE,PEARL]

func _bay(id:int,j:int):
	match id:
		30:_alchemy(j)
		31:_battery(j)
		32:_nursery(j)
		33:_tea_garden(j)
		34:_signal(j)
		35:_studio(j)

func _frieze(id:int):
	var palette:=_crest(id)
	box(0,0,-.057,4.972,.911,.09,palette[0],WOOD)
	for j in 9:
		var p:=X*(j-4)*.544
		var a:=p+U*.312
		var b:=p-U*.274
		for s:float in S:
			var left:=p+X*s*.261
			rod(a,left,.031,palette[1],METAL)
			rod(left,b,.031,palette[1],METAL)
		jewel(p.x,p.y,.024,.123,palette[2],GLASS)
	if siege:
		for s:float in S:_bowl(Vector3(s*1.74,.591,-.182),.387)

func _bowl(p:Vector3,k:float):
	var old:=start(p,0.,k)
	_lathe(Vector3.ZERO,[.248,0,.191,.142,.469,.416,.512,.524,.423,.535,0.,.519],[IRON,BRONZE,BRASS,IRON,TAR],METAL,12)
	for j in 8:
		var q:=polar(0,.524,0,.22,j*PI/4.)
		rod(q,q+U*(.387+.24*cos(j*1.686)),.164,FIRE if j%2 else LAVA,LIGHT,6,.004)
	frame=old

func _leaf(p:Vector3,d:Vector3,w:float,c:Color):
	var side:=d.cross(U).normalized()*w
	var ridge:=p+d*.512+U*w*(.115 if p.y<.06 else .378)
	for s:float in S:
		var q:=p+d*.444+side*s
		face([p,q,p+d,ridge],c if s>0 else c.darkened(.22),CLOTH)
	rod(p,ridge,.013,LEAF,WOOD)
	rod(ridge,p+d,.013,LEAF,WOOD)

func _inlay(id:int):
	match id:
		30:
			for j in 5:
				var t:=TAU*j/5.
				var p:=polar(0,.038,0,2.226,t)
				var next:=polar(0,.038,0,2.226,t+TAU*.4)
				face([p,polar(0,.028,0,.807,t-.598),U*.024,polar(0,.028,0,.807,t+.598)],vary(OBSIDIAN),STONE)
				rod(p,next,.042,LAVA,METAL)
				ring(p.x,p.z,.036,.243,.036,.142,BRASS,METAL,12)
		31:
			for j in 16:
				var z:=(j-5.511)*.36
				box(0,.019,z,3.396,.027,.355,vary(WINE),WOOD)
				for s:float in S:
					var p:=X*s*1.337+Z*z+U*.041
					face([p-Z*.179,p-X*.433*s,p+Z*.179,p+X*.372*s],HONEY,WOOD)
			for j in 7:
				var q:=Z*((j-2)*.737)+U*.043
				face([q-X*.462,q-Z*.374,q+X*.462,q-Z*.176],IVORY,METAL)
		32:
			for j in 19:
				var p:=Vector3(.563*cos(j*.431),.023,(j-6.45)*.293)
				var d:=X*(1.711*(1.-2*(j%2)))+Z*.753
				_leaf(p,d,.341,vary(VINE if j%3 else LEAF))
		33:
			for j in 8:
				var a:=PI*.25*j
				for k in 4:
					var r:=.456*k+.327
					var s:=.438+r
					var b:=a+.758
					face([polar(0,.017,0,r,a),polar(0,.017,0,s,a),polar(0,.017,0,s,b),polar(0,.017,0,r,b)],vary(INLAY if (j+k)%2 else JADE),METAL)
			for i in 3:ring(0,0,.032,.237+.886*i,.032,.153+.886*i,BRASS,METAL,24)
		34:
			for j in 13:
				var z:=(j-4.774)*.425
				var gap:=sin(j*1.029)*.584
				for s:float in S:
					var width:=1.686-s*gap
					box(gap+s*(width*.5+.109),.025,z,width,.022,.412,vary(PLUM),STONE)
					rod(Vector3(gap+s*.086,.042,z-.211),Vector3(gap+s*.086,.042,z+.211),.021,ACID,METAL)
				if j%3==1:box(gap,.041,z,.783,.014,.209,IRON,METAL)
		35:
			for j in 8:
				for i in 6:
					var x:=(i-2.5)*.564
					var z:=(j-2.718)*.669
					box(x,.019,z,.55,.019,.656,vary(BASALT if (i+j)%2 else PEARL),STONE)
					if (i+j)%2:band(x,z,.029,.164,.016,AZURE,METAL,8)

func _spire(p:Vector3,h:float):
	var old:=start(p)
	_lathe(Vector3.ZERO,[.319,0,.341,.193,.262,.214,.213,h*.63,.249,h*.68,.006,h],[OBSIDIAN,LAVA,OBSIDIAN,CINDER,OBSIDIAN],STONE,8)
	for i in 4:
		var a:=i*PI*.5
		rod(polar(0,.218,0,.266,a),polar(0,h*.608,0,.221,a),.025,LAVA,GLASS,6)
	frame=old

func _alchemy(j:int):
	if j==0 or j==3:
		for i in 5:
			var p:=polar(0,0,0,.883,i*TAU/5.)
			_spire(p,1.487+.43*j-.371*cos(i*TAU/5.))
		_bowl(Vector3.ZERO,1.347)
	else:
		band(0,0,0,.881,.673,OBSIDIAN,STONE,12)
		band(0,0,.652,.992,.119,CINDER,METAL,12)
		for i in 5:
			var p:=polar(0,.776,0,.619,i*TAU/5.)
			_lathe(p,[.13,0,.249,.268,.212,.456,.071,.565,.061,.857,.109,.924,0.,.928],[CINDER,LAVA,COPPER,OBSIDIAN,COPPER,BRASS],GLASS,10)
			_bow(p+U*.796,p+U*1.379,U*1.622,.051,.052,COPPER,METAL)
		rod(U*.794,U*1.622,.117,BRONZE,METAL)

func _bolt(p:Vector3,k:float):
	var old:=start(p,0.,k)
	rod(-X*1.19,X*.927,.066,BEAM,WOOD,6)
	rod(X*.889,X*1.27,.166,SILVER,METAL,5,.005)
	for s:float in S:
		face([Vector3(-1.179,0,0),Vector3(-1.247,.17*s,0),Vector3(-.977,.169*s,0),Vector3(-.811,0,0)],WINE,WOOD)
	frame=old

func _battery(j:int):
	if j==0 or j==2:
		for s:float in S:
			box(1.088*s,.773,0,.144,1.553,.294,TAR,WOOD)
			box(1.088*s,.139,0,.322,.275,1.797,HONEY,WOOD)
			for k in 4:
				var p:=X*1.089*s+U*(.287+.384*k)
				rod(p,p+Z*.453,.038,BRONZE,METAL)
		for i in 4:_bolt(Vector3(0,.374+.384*i,.204),1.132)
		if j==0:
			for s:float in S:rod(X*s*1.09+U*1.457,X*s*1.09+U*2.789,.071,BEAM)
			flag(0,2.765,0,1.718,.941,WINE)
	else:
		for s:float in S:
			box(.879*s,.462,0,.157,.919,1.528,BEAM,WOOD)
		box(0,.889,0,2.698,.165,1.641,HONEY,WOOD)
		for i in 3:
			var p:=Vector3((i-1)*.791,.978,.187)
			_lathe(p,[.153,0,.322,.117,.283,.126,.209,.066,0.,.069],[BARK,IVORY,IVORY,HONEY],WOOD,9)
			if i!=1:_bolt(p-Z*.635+U*.075,.293)

func _blooms(p:Vector3,k:float):
	var old:=start(p,0.,k)
	_lathe(Vector3.ZERO,[.273,0,.391,.412,.433,.438,.431,.516,.387,.519,0.,.5],[BARK,BRASS,CINDER,BARK,TAR],STONE,9)
	for i in 7:
		var a:=i*TAU/7.
		var d:=X*sin(a)+Z*cos(a)
		_leaf(U*.485,d*.641+U*(.193+.421*(i%2)),.166,LEAF if i%2 else VINE)
		var stem:=U*(.914+.381*sin(i))+d*.321
		rod(U*.471,stem,.021,VINE)
		jewel(stem.x,stem.y,stem.z,.149,CERISE if i%2 else IVORY,CLOTH)
	frame=old

func _nursery(j:int):
	if j==0 or j==3:
		for s:float in S:
			_bow(X*1.133*s,X*1.342*s+U*2.672,U*2.698,.214,.075,BARK,WOOD,11)
			_bow(X*1.112*s,X*.443*s+U*2.789,U*2.416,.116,.051,VINE,WOOD,9)
			for k in 5:
				var p:=Vector3(s*(1.084-.047*k*k),1.127+.374*k,0)
				_leaf(p,X*.382*s+Z*.429+U*.217,.211,LEAF)
		_blooms(Vector3.ZERO,1.334)
	else:
		for i in 3:_blooms(Vector3((i-1)*.815,0,(i%2-.5)*.712),.81+(i%2)*.536)

func _bamboo(p:Vector3,h:float):
	var v:=Vector3(.14,h,.081)
	rod(p,p+v,.076,BAMBOO,WOOD,9,.058)
	for i in 5:
		var q:=p+v*((i+1)*.2)
		band(q.x,q.z,q.y,.089,.041,VINE,WOOD,7)
		if i>=3:_leaf(q,Vector3(.31*cos(i),.209,.351*sin(i)),.079,LEAF)

func _lantern(p:Vector3,k:float):
	var old:=start(p,0.,k)
	_lathe(Vector3.ZERO,[.298,0,.24,.096,.372,.251,.332,.783,.211,.934,.256,1.025,0.,1.09],[BRONZE,INLAY,JADE,INLAY,BRASS,BRONZE],GLASS,12)
	for i in 8:
		var a:=i*PI/4.
		rod(polar(0,.247,0,.373,a),polar(0,.782,0,.341,a),.021,BRASS,METAL)
	frame=old

func _tea_garden(j:int):
	if j==0 or j==2:
		box(0,.383,0,2.449,.768,1.146,INLAY,STONE)
		box(0,.814,0,2.552,.092,1.249,JADE,METAL)
		for i in 9:
			var p:=Vector3((i-4)*.229,.855,.317*sin(i*2.))
			_bamboo(p,1.357+.439*sin(i)-j*.242)
	else:
		for i in 3:
			var p:=Vector3((i-1)*.814,0,(i%2-.5)*.793)
			var h:=.581+.741*(i%2)
			_lathe(p,[.419,0,.32,.201,.177,.261,.196,h,.467,h+.138,0.,h+.144],[INLAY,BRASS,INLAY,INLAY,BRASS],STONE,8)
			_lantern(p+U*(h+.142),.886)

func _drum(p:Vector3,k:float):
	var old:=start(p,0.,k)
	_lathe(Vector3.ZERO,[.501,.037,.613,.232,.654,.748,.543,.924,.457,.914,0.,.914],[IRON,PLUM,PLUM,BRASS,BONE],WOOD,12)
	for i in 12:
		var a:=i*PI/6.
		var q:=polar(0,.856,0,.611,a)
		rod(q,polar(0,.253,0,.626,a+.213),.027,IVORY,WOOD)
		jewel(q.x,q.y,q.z,.049,VIOLET)
	frame=old

func _signal(j:int):
	if j==0 or j==2:
		for s:float in S:
			var x:=1.103*s
			box(x,1.153,0,.197,2.312,.223,BASALT,STONE)
			box(x,.133,0,.407,.269,1.783,IRON,METAL)
			rod(X*x+U*2.134,X*.379*s+U*1.258,.046,ACID,METAL)
		rod(U*2.28+X*1.297,U*2.28-X*1.297,.134,PLUM,METAL)
		var old:=start(U*1.184)
		frame.basis=frame.basis.rotated(X,1.363)
		_drum(-U*.494,1.221)
		frame=old
	else:
		for s:float in S:
			var p:=X*s*.684
			_drum(p,.936+.117*s)
			for t:float in S:
				var q:=p+U*(.991+.118*s)+Z*t*.212
				rod(q-X*.473,q+X*.223,.031,REED)
				jewel(q.x+.223,q.y,q.z,.104,VIOLET)

func _mask(p:Vector3,k:float):
	var old:=start(p,.116,k)
	_lathe(Vector3.ZERO,[.082,0,.238,.121,.339,.482,.316,.689,.19,.822,0.,.866],[PEARL,PEARL,PEARL,SILVER,SILVER],STONE,14)
	for s:float in S:
		var q:=Vector3(s*.146,.433,.301)
		rod(q-X*.059,q+X*.066,.031,BASALT,METAL)
		rod(q+U*.073-X*.083,q+U*.089+X*.082,.032,BRONZE,METAL)
		jewel(.326*s,.361,0,.081,IVORY)
	rod(U*.533+Z*.319,U*.294+Z*.387,.04,PEARL,STONE,5,.063)
	rod(Vector3(-.099,.188,.224),Vector3(.111,.188,.224),.017,BARK)
	frame=old

func _studio(j:int):
	if j%2==0:
		for i in 3:
			var p:=Vector3((i-1)*.836,0,(i%2-.5)*.388)
			var h:=.714+.327*i+.288*sin(i*1.437)
			_lathe(p,[.409,0,.372,.197,.23,.279,.211,h,.409,h+.15,0.,h+.169],[BASALT,BRASS,PEARL,SILVER,BASALT],STONE,12)
			_mask(p+U*(h+.177),.96+.38*(i%2))
	else:
		# A chased, tilted mirror in a gallery frame.
		for s:float in S:
			box(s*.921,.756,0,.119,1.521,.107,BASALT,WOOD)
			box(s*.921,.056,0,.257,.121,1.381,SILVER,METAL)
		for i in 32:
			var a:=i*TAU/32.
			var b:=a+TAU/32.
			var p:=Vector3(0,1.47,0)
			var d:=Vector3(0,.813,-.267)
			var q:=p+X*.911*cos(a)+d*sin(a)
			var r:=p+X*.911*cos(b)+d*sin(b)
			face([p,q,r],SILVER if i%8 else AZURE,GLASS)
			rod(q,r,.064,BRASS,METAL,6)

func _relic(id:int):
	match id:
		30:
			for i in 5:
				var p:=polar(0,0,0,1.,i*TAU/5.+.633)
				_spire(p,1.186+.276*i)
		31:
			for s:float in S:
				var x:=1.014*s
				rod(Vector3(x,0,-.596),Vector3(x,2.882,-.596),.063,BEAM,WOOD,6)
				flag(x,2.841,-.596,.524,1.364,WINE)
			_bolt(U*.289+Z*.67,.754)
		32:
			for s:float in S:
				_bow(Vector3(.918*s,0,-.349),Vector3(1.47*s,2.363,-.596),U*2.836,.164,.056,VINE)
				for i in 5:
					var p:=Vector3(s*(1.054-.041*i*i),1.217+.372*i,-.194)
					_leaf(p,Vector3(.351*s,.26,.314),.117,LEAF)
		33:
			for s:float in S:
				_bamboo(Vector3(.979*s,0,-.583),2.616)
				_bamboo(Vector3(1.061*s,0,.124),1.717)
				_lantern(Vector3(.562*s,0,.698),.594)
		34:
			for s:float in S:
				var p:=Vector3(s*.981,0,-.227)
				_bow(p,p+U*3.046,U*3.179,.192,.094,PLUM,METAL)
				for i in 5:
					var x:=s*(.951-.024*i*i)
					jewel(x,.464+.599*i,-.11,.092,CERISE,GLASS)
				_drum(Vector3(.719*s,0,.469),.502)
		35:
			for s:float in S:
				rod(X*s*1.047,X*s*1.047+U*2.311,.092,BASALT,METAL,8)
				_mask(X*s*1.048+U*2.294,.761)
				_bow(X*1.047*s+U*2.157,U*2.16+X*s*.511,U*2.993,.056,.021,BRASS,METAL)
	if siege:_bowl(Vector3(0,.012,1.072),.477)

func _lintel(id:int):
	var colors:=_crest(id)
	for s:float in S:
		rod(X*1.13*s-Z*.766,X*1.13*s,.093,colors[1],METAL)
		if siege:_bowl(X*1.135*s+Z*.117,.446)
	box(0,0,0,2.701,.119,.256,colors[0],WOOD)
	match id:
		30:
			for i in 5:
				var old:=start(X*(i-2)*.367+U*.062,0.,.558)
				_spire(Vector3.ZERO,2.515-.518*absf(i-2))
				frame=old
		31:
			for i in 3:
				var top:=Vector3((i-1)*.677,.847,0)
				rod(top,top-U*.884,.047,BEAM)
			for i in 3:_bolt(U*(.16+.294*i),.87)
		32:
			for i in 3:_blooms(X*(i-1)*.621+U*.061,.646+.17*(i%2))
		33:
			for i in 3:_lantern(X*(i-1)*.612+U*.058,.787+.286*(i%2))
		34:
			for i in 3:_drum(X*(i-1)*.687+U*.043,.521+.116*(i%2))
		35:
			for i in 3:_mask(X*(i-1)*.699+U*.059,.871+.367*(i%2))
