extends "res://delves/mason.gd"

# One local craft for each region, shared by the stairs and the large vault.
# The individual stratum still controls geology, water, traps and side rooms.
# Accent, structural system, identifying object.
const CRAFT:=[
	["58eeec","aqueduct","Ворот цистерны"],["ff8049","tusks","Барабан Красноуха"],
	["ffdfa6","tusks","Трон из рёбер"],["ffb950","arcade","Макет старого города"],
	["aaff76","vines","Золотые первоцветы"],["83d671","stockade","Дубовый заслон"],
	["4bdcff","bells","Яма камертонов"],["ffbf70","stockade","Смотровая вышка"],
	["ffae47","tusks","Лик зверя"],["befff8","aqueduct","Соляной чан"],
	["ff6332","kiln","Печь горшечника"],["b6deff","glass","Серебряная звезда"],
	["ffda50","kiln","Весы золотопромышленника"],["69b6ff","glass","Пасть горы"],
	["79ffd4","rigging","Грузовая стрела"],["ff55b9","oculus","Око сумерек"],
	["da8dff","oculus","Сеть матриарха"],["b777ff","tusks","Гнездо страха"],
	["ffcf79","bells","Орган Первохрама"],["90efe2","arcade","Урна забвения"],
	["76fff8","bells","Песочные часы"],["54cafa","rigging","Косой парус"],
	["fe9050","kiln","Перегонный куб"],["89f9ff","glass","Тройное зеркало"],
	["ffa0bc","vines","Коралловый сад"],["b0f7ff","glass","Ледяная корона"],
	["ff9d35","rigging","Дозорный маяк"],["c2ccfe","stockade","Подвесная клеть"],
	["ffc050","arcade","Кошачий идол"],["e6b77b","vines","Окаменелая спираль"],
	["ff5624","kiln","Рога Инферно"],["ffcc74","stockade","Баллиста ветеранов"],
	["97ffb8","vines","Чаша Йаванны"],["5bffd4","glass","Нефритовая пагода"],
	["f0acff","oculus","Щит обета"],["fff2a9","arcade","Длань колосса"]
]
var accent:Color
var arch:String
var index:=0
const Gallery=preload("res://delves/gallery34.gd")
var terrace_fixture:=Transform3D.IDENTITY
var landmarks:=0
var vault:=false
var spans:=0
var entrance_span:=false

func draw(p):
	index=p.region_id
	accent=Color(CRAFT[index][0])
	arch=CRAFT[index][1]
	vault=p.result.layout==13
	p.colors[0]=p.colors[0].lerp(accent.darkened(.47),.31)
	p.colors[1]=p.colors[1].lerp(accent,.12)
	p.colors[2]=p.colors[2].lerp(accent,.48)
	p.colors[3]=p.colors[3].lerp(accent.darkened(.44),.29)
	super.draw(p)
	_landing()
	_motes()

# Every model uses the same protected pedestal footprint as the regular
# room dressing. Broader parts overhang it above head or shoulder height.
func _fixture(entry:bool,amount:int):
	if (entry and amount==2) or (not entry and contact.size()%4==0):
		landmarks+=1
		var old:=start(Vector3.ZERO,.0,1.11 if entry else .9)
		var begin:=_uv.size()
		_landmark()
		frame=old
		# Keep the original triangles for live changes to Retro. UV.y is
		# unused on static props. Preserve the lighting bake and RNG.
		if entry and Gallery.school(index)!=null:
			terrace_fixture=frame
			for i in range(begin,_uv.size()):_uv[i]=Vector2(_uv[i].x,-1.)
		_hot(Vector3(.0,1.42,.09),accent,5.05 if entry else 3.45)
	else:super._fixture(entry,amount)

func _spoke(p:Vector3,a:float,r:float)->Vector3:
	return p+Vector3(sin(a)*r,cos(a)*r,0)

func _wheel(p:Vector3,r:float,w:float,c:Color,material:=METAL,n:=12):
	for i in n:
		rod(_spoke(p,i*TAU/n,r),_spoke(p,(i+1)*TAU/n,r),w,c,material,5)

func _post(x:float,z:float,h:float,c:=OAK):
	box(x,h*.5,z,.15,h,.15,c,WOOD)
	for y in [.19,h-.18]:box(x,y,z,.188,.105,.188,BRONZE,METAL)

func _socket(h:=.44):
	band(0,0,.01,.63,.14,ground,STONE,8)
	ring(0,0,.15,.54,h,.39,wall,STONE,8)
	band(0,0,h,.47,.09,BRASS,METAL,8)

func _crystal(p:Vector3,d:Vector3,r:float,c:Color):
	var first:=_uv.size()
	rod(p,p+d*.72,r,c,GLASS,5,r*.77)
	rod(p+d*.72,p+d,.77*r,c.lightened(.15),LIGHT,5,.0)
	if index==9:
		var foot:=frame*p
		var axis:=frame.basis*d
		var gradient:=axis/axis.length_squared()
		for j in range(first,_uv.size()):
			_uv[j].y=2.+clampf((_vert[j]-foot).dot(gradient),0.,1.)

func _bloom(at:Vector3,size:float,c:Color):
	var old:=start(at,.0,size)
	for k in 8:
		var a:=k*PI*.25
		var l:=polar(0,.29,0,.41,a-.46)
		var r:=polar(0,.29,0,.41,a+.46)
		var tip:=polar(0,.56+.13*(k%2),0,.76,a)
		var mid:=polar(0,.22,0,.46,a)
		face([Vector3.ZERO,l,tip,mid],c,GLASS)
		face([Vector3.ZERO,mid,tip,r],c.lightened(.17),GLASS)
		rod(mid,tip,.043,c.lightened(.25),GLASS,4,.0)
	jewel(.0,.39,.0,.28,BRIGHT,LIGHT)
	frame=old

func _landmark():
	match index:
		0: # Cistern, windlass, suspended bucket
			band(0,0,0,.62,.71,ground,STONE,10)
			band(0,0,.715,.53,.022,accent,LIGHT)
			for v in S:
				_post(v*.56,0,2.38)
				rod(Vector3(v*.56,2.32,.0),Vector3(.0,2.97,.0),.09,BEAM)
			rod(Vector3(-.76,2.09,.0),Vector3(.76,2.09,.0),.132,OAK,WOOD,7)
			rod(Vector3(.76,2.09,.0),Vector3(.79,1.73,.0),.046,BRASS,METAL)
			rod(Vector3(.0,2.09,.0),Vector3(.0,1.22,.0),.036,IVORY)
			ring(0,0,1.01,.19,1.42,.24,BRONZE,METAL)
			band(0,0,1.41,.241,.041,BRASS,METAL)
		1:
			for v in S:
				_post(.42*v,.0,2.09)
				rod(Vector3(.42*v,2.,.0),Vector3(.57*v,2.56,.0),.142,IVORY,STONE,5,.0)
			band(0,0,.54,.52,.9,ROSE,CLOTH)
			for h in [.53,1.42]:band(0,0,h,.55,.071,IVORY,CLOTH)
			for k in 10:rod(polar(0,.57,0,.55,k*.628),polar(0,1.44,0,.55,(k+1)*.628),.028,BRASS,METAL)
			rod(Vector3(-.42,2.,0),Vector3(.42,2.,0),.06,OAK)
			for k in 3:jewel(.23*(k-1),1.93,.12,.113,accent,LIGHT)
		2:
			box(0,.43,0,.98,.86,.87,wall)
			box(0,1.51,-.38,.98,1.55,.17,ROSE,CLOTH)
			for v in S:
				for k in 4:
					var tip:=Vector3(v*(.71+.055*k),1.87+.24*k,.4-k*.28)
					rod(Vector3(.41*v,.16,tip.z),tip,.136,IVORY,STONE,5,.073)
					rod(tip,tip+Vector3(-.32*v,.39,.0),.085,IVORY,STONE,5,0.)
			jewel(0,2.49,-.26,.365,IVORY,STONE)
			for v in S:jewel(.13*v,2.5,.0,.074,accent,LIGHT)
		3:
			_socket(.67)
			box(0,1.04,0,1.19,.65,1.19,ground)
			for i in S:
				for j in S:
					band(i*.49,j*.49,1.24,.2,.87,IVORY,STONE,7)
					ring(i*.49,j*.49,2.11,.29,2.67,.0,ROSE,METAL,7)
			band(0,0,1.24,.29,1.36,ground)
			ring(0,0,2.6,.39,3.31,.0,BRASS,METAL)
			for k in 3:box(.24*(k-1),1.05,.606,.115,.31,.035,accent,LIGHT)
		4:
			for i in 5:
				var p:=polar(0,1.08+.46*(i%3),0,.51,i*1.257)
				rod(Vector3.ZERO,p,.079,PINE,CLOTH,5,.05)
				_bloom(p,.69,accent if i%2 else BRIGHT)
		5:
			for k in 5:
				var h:=2.44-absf(k-2)*.34
				var p:=Vector3(.29*(k-2),h,.0)
				rod(Vector3(p.x,0,0),p,.16,OAK,WOOD,6)
				rod(p,p+Vector3.UP*.46,.16,IVORY,WOOD,6,0.)
			for h in [.51,1.61]:box(.0,h,.18,1.63,.17,.14,BEAM,WOOD)
			flag(0,1.96,.29,.86,1.53,PINE)
			for v in S:rod(Vector3(.0,1.05,.34),Vector3(v*.81,1.58,.54),.11,accent,CLOTH,5,.0)
		6:
			_socket()
			for k in 3:
				var x:=.47*(k-1)
				var h:=2.93-absf(x)*1.54
				band(x,.0,.49,.08,.69,BRASS,METAL,6)
				box(x,1.18,0,.42,.12,.13,BRASS,METAL)
				for v in S:
					rod(Vector3(x+.16*v,1.18,0),Vector3(x+.16*v,h,0),.068,IVORY,METAL)
					jewel(x+.16*v,h,0,.086,accent,LIGHT)
				jewel(x,h-.48,.0,.099,accent,GLASS)
		7:
			for v in S:
				for u in S:_post(v*.46,u*.46,2.78)
				rod(Vector3(.46*v,.23,.46),Vector3(-.46*v,1.96,.46),.052,BEAM)
			box(0,1.97,0,1.39,.18,1.39,OAK,WOOD)
			ring(0,0,2.79,1.11,3.48,0.,ROSE,CLOTH,4,PI*.25)
			lantern(0,0,2.06,.36)
			for i in 6:box(-.26,.32*i+.11,.58,.42,.084,.1,OAK,WOOD)
		8:
			_post(0,0,2.18)
			jewel(0,1.68,.09,.62,IVORY,STONE)
			rod(Vector3(0,1.53,.26),Vector3(0,1.21,.68),.334,IVORY,STONE,5,.192)
			for v in S:
				rod(Vector3(v*.29,1.85,.0),Vector3(v*.98,2.27,0),.21,BRONZE,WOOD,6,.14)
				rod(Vector3(v*.98,2.27,.0),Vector3(v*.79,3.08,.12),.15,IVORY,STONE,6,.0)
				jewel(v*.21,1.72,.53,.125,SOOT)
				jewel(v*.21,1.72,.62,.066,accent,LIGHT)
		9:
			_socket(.6)
			ring(0,0,.65,.27,1.05,.74,BRONZE,METAL)
			band(0,0,1.04,.73,.04,accent,GLASS)
			for i in 7:
				var p:=polar(0,1.08,0,.39,i*.899)
				_crystal(p,Vector3(p.x*.87,.42+.36*(i%3),p.z),.17,IVORY)
			for i in 5:jewel(.19*sin(i),1.55+i*.26,.18*cos(i),.088,accent,LIGHT)
		10:
			band(0,0,.0,.69,1.07,BRONZE,STONE)
			ring(0,0,1.07,.69,1.81,.29,BRONZE,STONE)
			band(0,0,1.81,.29,.94,BRONZE,STONE)
			for y in [.27,.95,2.46,2.66]:
				band(0,0,y,.705 if y<1. else .31,.065,IRON,METAL)
			box(0,.61,.66,.68,.63,.1,SOOT)
			for k in 4:
				var p:=Vector3(.16*k-.24,.34,.721)
				rod(p,p+Vector3(.04,.53-.12*(k%2),0),.113,accent,LIGHT,5,.0)
		11:
			_socket(.83)
			var p:=Vector3(0,1.93,0)
			_wheel(p,.68,.083,IRON)
			for k in 8:_crystal(p,_spoke(Vector3.ZERO,k*PI*.25,1.06 if k%2==0 else .73),.18,SNOW)
			jewel(.0,1.93,.16,.26,accent,LIGHT)
		12:
			_socket()
			band(.0,.0,.45,.09,2.11,BRASS,METAL)
			for v in S:
				var arm:=Vector3(v*.7,2.21+v*.19,0)
				rod(Vector3(.0,2.21,.0),arm,.078,BRASS,METAL)
				for i in 3:rod(arm,polar(arm.x,arm.y-.98,0,.35,i*2.094),.021,BRASS,METAL)
				ring(arm.x,0,arm.y-1.15,.14,arm.y-.98,.35,BRASS,METAL)
				for i in 3:box(arm.x,arm.y-1.+.08*i,0,.4,.077,.23,accent,GLASS)
			jewel(0,2.62,.0,.16,accent,LIGHT)
		13:
			_socket(.62)
			for v in S:
				var base:=Vector3(0,.78,.0)
				for i in 7:
					var end:=_spoke(Vector3(0,1.79,.0),v*(PI-(i+1)*.414),.96)
					rod(base,end,.149,IVORY,STONE,6)
					rod(end,end.lerp(Vector3(0,1.79,.0),.39),.113,accent,GLASS,5,.0)
					base=end
			jewel(0,1.79,.0,.27,accent,LIGHT)
		14:
			_post(-.42,0,2.94)
			rod(Vector3(-.63,2.76,0),Vector3(.8,2.76,0),.124,OAK)
			rod(Vector3(-.42,1.58,.0),Vector3(.67,2.76,.0),.086,BEAM)
			rod(Vector3(.55,2.76,.0),Vector3(.55,1.49,.0),.034,IVORY)
			_wheel(Vector3(-.42,1.18,.22),.42,.069,BRASS)
			barrel(.55,0,.64,.95)
			barrel(-.06,.31,0,.69)
			lantern(-.44,-.07,2.82,.42)
		15:
			_spire()
			var p:=Vector3(0,1.42,0)
			_wheel(p,.84,.062,accent,GLASS)
			for i in 12:
				var a:=i*TAU/12.
				rod(_spoke(p,a,.83),_spoke(p,a,1.18),.104,BRONZE,METAL,4,.0)
			jewel(0,1.42,.21,.52,accent,LIGHT)
			rod(Vector3(0,1.13,.74),Vector3(0,1.42,.77),.012,DARK,METAL,5,.093)
			rod(Vector3(0,1.42,.77),Vector3(0,1.71,.74),.093,DARK,METAL,5,.012)
		16:
			_socket(.59)
			var p:=Vector3(0,1.71,.0)
			_wheel(p,1.08,.081,SOOT)
			for i in 8:
				var a:=i*TAU/8.
				rod(p,_spoke(p,a,1.09),.028,IVORY,CLOTH)
				for r in [.35,.68,.97]:
					rod(_spoke(p,a,r),_spoke(p,a+PI*.25,r),.018,accent,GLASS)
			jewel(.0,1.71,.0,.23,accent,LIGHT)
		17:
			for v in S:
				var top:=Vector3(v*.7,2.65,0)
				rod(Vector3(.32*v,0,.0),top,.21,SOOT,WOOD,6,.113)
				rod(top,Vector3(.0,3.01,.0),.119,SOOT)
			for i in 3:
				var h:=1.54-.57*(i%2)
				var x:=.41*(i-1)
				rod(Vector3(x,2.92,.0),Vector3(x,h,.11),.029,SNOW,CLOTH)
				ring(x,.11,h-.56,.0,h,.28,IVORY,CLOTH,6)
				ring(x,.11,h,.28,h+.61,.0,IVORY,CLOTH,6)
				for v in S:jewel(x+v*.081,h,.33,.058,accent,LIGHT)
		18:
			box(0,.59,0,1.25,1.18,.74,BEAM,WOOD)
			for k in 9:
				var x:=.15*(k-4)
				var h:=1.33+.19*absi(4-k)
				band(x,-.17,1.18,.078,h,BRASS,METAL,6)
				band(x,-.17,1.18+h,.064,.011,SOOT,METAL,6)
				box(x,1.21,.23,.132,.076,.33,IVORY,CLOTH)
				if k%2:box(x,1.26,.17,.072,.077,.21,SOOT,METAL)
			for v in S:
				band(v*.53,.22,1.21,.069,.68,IVORY,CLOTH,6)
				jewel(v*.53,1.97,.22,.109,accent,LIGHT)
		19:
			_socket(.45)
			ring(0,0,.53,.27,1.45,.65,SOOT,METAL)
			ring(0,0,1.45,.65,1.93,.32,SOOT,METAL)
			for h in [.61,1.46,1.93]:band(0,0,h,.66 if h==1.46 else .37,.067,BRASS,METAL)
			ring(0,0,2.,.42,2.28,.04,BRONZE,METAL)
			trim(0,1.39,.66,.48,.57,BRASS)
			for v in S:_wheel(Vector3(v*.59,1.61,0),.28,.052,BRASS)
			for k in 5:jewel(.21*sin(k),2.32+.16*k,.17*cos(k),.105-.01*k,accent,LIGHT)
		20:
			for y in [.0,2.57]:
				band(0,0,y,.73,.18,BEAM,WOOD,8)
				band(0,0,y+.09,.74,.042,BRASS,METAL,8)
			for i in 4:
				var p:=polar(0,0,0,.61,i*PI*.5+PI*.25)
				band(p.x,p.z,.18,.058,2.39,BRASS,METAL,6)
			ring(0,0,.17,.51,1.34,.046,accent,GLASS)
			ring(0,0,1.34,.046,2.57,.51,BRIGHT,GLASS)
			for h in [.19,2.49]:band(0,0,h,.52,.066,BRASS,METAL)
			jewel(.0,1.35,.0,.082,BRIGHT,LIGHT)
			_dial(0,2.69,.21,.51)
		21:
			_post(-.3,0,3.13)
			rod(Vector3(-.98,1.99,.015),Vector3(.92,2.91,.015),.075,OAK)
			for i in 6:
				var p:=Vector3(-.97+i*.31,2.+.15*i,-.015)
				var q:=Vector3(-.66+i*.31,2.15+.15*i,-.015)
				var tail:=Vector3(.76,.74,.22)
				var m:=p.lerp(tail,.54)+Vector3.BACK*.33
				var l:=q.lerp(tail,.54)+Vector3.BACK*.33
				face([p,m,l,q],IVORY if i%3 else ROSE,CLOTH)
				face([m,tail,l],IVORY if i%3 else ROSE,CLOTH)
			box(0,.36,0,1.12,.72,.91,BEAM,WOOD)
			lantern(.31,.32,.73,.51)
		22:
			_socket(.37)
			band(0,0,.42,.6,.81,BRONZE,METAL)
			ring(0,0,1.23,.61,1.77,.21,OAK,METAL)
			for h in [.51,1.2]:band(0,0,h,.62,.077,BRASS,METAL)
			var prev:=Vector3(.0,1.76,.0)
			for i in 19:
				var p:=polar(0,1.87+i*.061,0,.41,i*.87)
				rod(prev,p,.072,BRASS,METAL,5)
				prev=p
			for k in 5:jewel(.12*sin(k),1.94+k*.2,.12*cos(k),.093,accent,LIGHT)
			_dial(.0,.88,.62,.24)
		23:
			_socket(.35)
			for k in 3:
				var f:=start(Vector3(.58*(k-1),0,.24*absf(k-1)),.77*(1-k))
				var high:=2.43+.51*int(k==1)
				var top:=Vector3(.0,high,.0)
				var bottom:=Vector3(.0,.4,.0)
				for v in S:
					var mid:=Vector3(.32*v,1.47,.0)
					face([bottom,mid,top],SNOW if v>0 else accent,GLASS)
					rod(bottom,mid,.045,BRASS,METAL)
					rod(mid,top,.045,BRASS,METAL)
				jewel(.0,high,.0,.091,accent,LIGHT)
				frame=f
		24:
			_socket()
			for i in 6:
				var a:=i*1.047
				var p:=polar(0,.62,0,.29,a)
				for k in 4:
					var q:=p+Vector3(.18*sin(a+k),.46+.055*i,.23*cos(a+k))
					rod(p,q,.099,ROSE,CLOTH,5,.074)
					rod(p,p+Vector3(.33*cos(a),.41,.33*sin(a)),.079,accent,GLASS,5,.014)
					p=q
				jewel(p.x,p.y,p.z,.123,accent,LIGHT)
			_bloom(Vector3(0,1.62,.14),.81,accent)
		25:
			for i in 9:
				var a:=i*TAU/9.
				var p:=polar(0,0,0,.41,a)
				_crystal(p,Vector3(p.x,1.89+.79*(i%2),p.z),.22,accent)
			_crystal(Vector3.ZERO,Vector3(.0,3.45,.0),.47,SNOW)
			for h in [.79,1.07]:ring(0,0,h,.72,h+.082,.72,IRON,METAL,9)
		26:
			ring(0,0,0,.71,2.12,.36,IVORY,STONE,8)
			ring(0,0,.91,.57,1.37,.51,ROSE,CLOTH,8)
			band(0,0,2.12,.63,.14,IRON,METAL,8)
			band(0,0,2.26,.32,.59,accent,LIGHT,8)
			for i in 6:
				var p:=polar(0,2.26,0,.44,i*1.047)
				rod(p,p+Vector3.UP*.61,.052,IRON,METAL)
			ring(0,0,2.87,.64,3.31,.04,ROSE,METAL,8)
			jewel(.0,3.34,.0,.109,BRASS)
		27:
			for v in S:_post(.68*v,0.,3.02,BEAM)
			box(0,3.03,0,1.83,.23,.22,OAK,WOOD)
			for y in [.58,1.74,2.17]:band(0,0,y,.54,.104,BRONZE,METAL)
			for i in 10:
				var p:=polar(0,.68,0,.53,i*.628)
				rod(p,p+Vector3.UP*1.52,.047,IRON,METAL)
				if i%2==0:rod(p+Vector3.UP*1.53,Vector3(0,2.96,0),.032,IRON,METAL)
			for i in 3:jewel(.12*(i-1),1.07+i*.23,.06,.147,accent,LIGHT)
		28:
			_socket(.47)
			ring(0,0,.55,.51,1.72,.37,SOOT,METAL,7)
			band(0,0,1.63,.45,.15,BRASS,METAL)
			jewel(0,2.13,0,.63,SOOT,METAL)
			jewel(0,2.02,.51,.095,BRASS)
			for v in S:
				rod(Vector3(v*.343,2.35,0),Vector3(v*.54,2.99,0),.292,SOOT,METAL,4,.0)
				jewel(v*.206,2.23,.43,.111,accent,LIGHT)
				rod(Vector3(v*.25,.57,.41),Vector3(v*.25,1.59,.25),.138,BRONZE,METAL)
				for k in 3:rod(Vector3(v*.11,2.,.5),Vector3(v*.74,1.84+.127*k,.53),.019,BRASS,METAL)
			jewel(.0,1.57,.42,.133,accent,GLASS)
		29:
			_socket(.41)
			var prev:=Vector3(.0,1.56,.0)
			for k in 35:
				var p:=_spoke(Vector3(0,1.56,0),k*.44,.03*(k+1))
				rod(prev,p,.117+.003*k,ground,TILE,6)
				if k%2==0:rod(prev,p,.157+.003*k,BRONZE,STONE,6,.136+.003*k)
				prev=p
			jewel(.0,1.56,.16,.181,accent,LIGHT)
			for v in S:rod(Vector3(.19*v,0,0),Vector3(1.12*v,1.57,-.26),.24,wall,TILE,6,.0)
		30:
			_basalt()
			for v in S:
				var p:=Vector3(.23*v,.0,-.14)
				for i in 7:
					var q:=Vector3(v*(.36+.69*sin(i*.48)),.56+.45*i,-.13)
					rod(p,q,.348-.05*i,SOOT if i%2 else BRONZE,TILE,7,.301-.05*i)
					p=q
			jewel(.0,2.17,-.04,.49,accent,LIGHT)
			_wheel(Vector3(.0,2.17,.0),.64,.038,FIRE,LIGHT)
		31:
			_socket(.91)
			rod(Vector3(.0,.92,-.77),Vector3(.0,1.76,.78),.172,BEAM)
			for v in S:
				rod(Vector3(.0,1.56,.36),Vector3(1.11*v,1.6,-.41),.099,OAK,WOOD,5,.05)
				rod(Vector3(1.11*v,1.6,-.41),Vector3(0,1.2,-.77),.023,IVORY,CLOTH)
				rod(Vector3(.43*v,.31,.0),Vector3(.43*v,1.32,.0),.11,IRON,METAL)
				_wheel(Vector3(v*.45,.45,.17),.41,.089,OAK,WOOD,8)
			rod(Vector3(.0,1.21,-.77),Vector3(.0,2.05,.96),.057,IVORY)
			rod(Vector3(.0,2.05,.96),Vector3(.0,2.21,1.29),.141,accent,METAL,4,.0)
		32:
			_socket(.54)
			for i in 4:
				var p:=polar(0,.58,0,.32,i*PI*.5)
				for k in 6:
					var q:=polar(0,.82+.29*k,0,.32,i*PI*.5+.69*(k+1))
					rod(p,q,.112,PINE,CLOTH,6)
					if k==2:rod(p,Vector3(p.x*3.,1.75,p.z*3.),.185,accent,CLOTH,5,.0)
					p=q
			_bloom(Vector3(0,2.13,0),1.49,accent)
			jewel(.0,3.23,.0,.185,BRIGHT,LIGHT)
		33:
			_socket(.49)
			for i in 3:
				var y:=.58+i*.78
				var width:=.96-.144*i
				box(0,y+.19,0,width,.38,width,PINE,STONE)
				for v in S:
					for u in S:
						band(width*v*.4,width*u*.4,y,.062,.43,BRASS,METAL,5)
						jewel(width*v*.74,y+.49,width*u*.74,.066,accent,LIGHT)
				ring(0,0,y+.37,1.09*width,y+.78,.24*width,accent,GLASS,4,PI*.25)
			_crystal(Vector3(0,2.88,0),Vector3.UP*.57,.14,accent)
		34:
			_socket(.41)
			var p:=Vector3(.0,1.71,.0)
			for i in 12:
				var q:=_spoke(p,i*TAU/12.,.94)
				var r:=_spoke(p,(i+1)*TAU/12.,.94)
				face([q,r,p+Vector3.BACK*.34],ROSE if i%3 else BRASS,METAL)
				if i%2==0:rod(q,_spoke(p,i*TAU/12.,1.33),.14,IVORY,METAL,4,.0)
			_wheel(p,.94,.081,BRASS)
			_wheel(p+Vector3.BACK*.21,.44,.05,accent,LIGHT)
			jewel(0,1.71,.38,.23,BRASS)
		35:
			_socket(.33)
			ring(0,0,.38,.47,1.49,.32,IVORY,STONE,7)
			band(0,0,1.19,.43,.18,BRASS,METAL,8)
			box(0,1.84,.0,1.06,.91,.59,IVORY,STONE)
			for i in 5:
				var a:=Vector3(.219*(i-2),2.16,.0)
				var b:=Vector3(.306*(i-2),2.89-.14*absi(i-2),.06)
				rod(a,b,.136,IVORY,STONE,5,.11)
				rod(b,b+Vector3(.0,.28,.24),.109,IVORY,STONE,5,.083)
			jewel(0,2.24,.73,.407,accent,LIGHT)
			_wheel(Vector3(0,2.24,.73),.53,.052,BRASS)

# The first span and alternating passages express local construction. Keep
# the intervening spans native to the stratum (caverns, mines, jetties).
func _arcade(width:float):
	spans+=1
	if spans%2==0 and not entrance_span:
		super._arcade(width)
		return
	var cap:=3.81 if vault else 3.38
	match arch:
		"aqueduct":
			for v in S:
				box(v*width,1.54,0,.46,3.08,.49,ground)
				for y in [.19,2.72,3.04]:box(v*width,y,0,.64,.19,.61,BRONZE,METAL)
				rod(Vector3(v*width,2.12,0),Vector3(v*width*.42,3.11,0),.17,ground,STONE,5)
				rod(Vector3(v*width,3.53,.0),Vector3(v*width,.0,.0),.067,accent,GLASS,5)
			for v in S:box(0,3.26,v*.26,width*2+.74,.38,.17,wall)
			box(0,3.42,0,width*2+.61,.11,.42,accent,GLASS)
		"tusks":
			for v in S:
				for i in 3:
					var p:=Vector3(v*width,.0,(i-1)*.74)
					for k in 5:
						var a:=float(k+1)/5.
						var q:=Vector3(width*v*(1.-.88*pow(a,3)),(cap+.55*int(i==1))*a,p.z)
						rod(p,q,.23-.039*k,IVORY,STONE,6,.23-.046*(k+1))
						p=q
				jewel(width*v,1.96,.14,.17,accent,LIGHT)
		"vines":
			_tree_arch(width)
			for v in S:
				var a:=Vector3(v*width,0,.0)
				for k in 8:
					var b:=Vector3(v*width+.46*sin(k*1.41),.27+k*.34,.46*cos(k*1.41))
					rod(a,b,.11,PINE,CLOTH,5,.088)
					a=b
				_bloom(Vector3(v*width,2.56,.23),.87,accent)
		"stockade":
			for v in S:
				for k in 3:
					var p:=Vector3(v*width,0,(k-1)*.27)
					var h:=cap+.44-.33*absf(k-1)
					rod(p,p+Vector3.UP*h,.161,OAK,WOOD,5)
					rod(p+Vector3.UP*h,p+Vector3.UP*(h+.41),.161,IVORY,WOOD,5,.0)
				for y in [.31,2.19,2.46]:box(v*width,y,0,.4,.137,.92,IRON,METAL)
				rod(Vector3(v*width,2.08,.0),Vector3(v*width*.47,cap-.19,.0),.142,BEAM)
				flag(v*width,cap-.37,.49,.79,1.59,ROSE if index==31 else accent.darkened(.58))
			for z in [-.18,.18]:box(0,cap-.2,z,width*2+.77,.33,.28,BEAM,WOOD)
		"rigging":
			_jetty(width)
			for v in S:
				_post(v*width,0,cap)
				rod(Vector3(v*width,cap,.0),Vector3(-v*width*.17,cap-.87,.0),.028,IVORY)
				rod(Vector3(v*width,cap,.0),Vector3(v*width,1.,1.69),.035,IVORY)
				lantern(v*width,-.83,0,.84)
			rod(Vector3(-width,cap,.0),Vector3(width,cap,.0),.077,BEAM)
			for i in 7:
				var x:=width*(i-3)*.27
				face([Vector3(x-.17,cap,0),Vector3(x+.17,cap,0),Vector3(x,cap-.41,.09)],IVORY if i%2 else ROSE,CLOTH)
		"kiln":
			for v in S:
				for i in 3:
					var h:=cap-.44*i
					var p:=Vector3(v*width,h,.42*(i-1))
					band(p.x,p.z,0,.21,h,SOOT,TILE,6)
					band(p.x,p.z,h,.204,.105,accent,LIGHT,6)
				rod(Vector3(v*width,2.35,0),Vector3(.36*v,cap+.45,.0),.31,IRON,METAL,6)
				rod(Vector3(v*width,2.39,.24),Vector3(.36*v,cap+.46,.24),.053,accent,GLASS)
			_wheel(Vector3(0,cap+.21,.0),.51,.093,BRONZE)
			jewel(.0,cap+.21,.0,.28,accent,LIGHT)
		"bells":
			_rib(width)
			for i in 3:
				var x:=.57*(i-1)
				var h:=2.39+.35*absf(i-1)
				rod(Vector3(x,3.87,.0),Vector3(x,h+.41,.0),.043,IRON,METAL)
				ring(x,.0,h,.33,h+.47,.17,BRASS,METAL,8)
				band(x,.0,h,.33,.066,BRONZE,METAL,8)
				jewel(x,h-.065,.0,.104,accent,LIGHT)
		"glass":
			for v in S:
				for i in 4:
					var q:=Vector3(v*(width+.17*sin(i)),0,.34*(i-1.5))
					_crystal(q,Vector3(-v*(.1+.58*i),1.72+.69*i,.0),.236,accent)
			jewel(.0,cap,.0,.38,accent,LIGHT)
		"oculus":
			for v in S:
				var p:=Vector3(v*width,0,0)
				for i in 8:
					var a:=(i+1)*PI/16.
					var q:=Vector3(v*width*cos(a),sin(a)*(cap+.91),.0)
					rod(p,q,.237,SOOT,METAL,6)
					rod(p+Vector3.BACK*.22,q+Vector3.BACK*.22,.038,accent,LIGHT)
					p=q
				rod(Vector3(v*width,0,0),Vector3(v*width*1.19,cap+.31,0),.25,SOOT,TILE,6,.0)
			_wheel(Vector3(0,cap,.0),.67,.071,BRASS)
			jewel(.0,cap,.0,.32,accent,LIGHT)
		"arcade":
			for v in S:
				for z in [-.43,.43]:
					var x:float=width*v
					band(x,z,.0,.183,cap,IVORY,STONE,7)
					for h in [.12,cap-.51,cap-.17]:band(x,z,h,.258,.135,BRASS,METAL,7)
			box(0,cap,.0,width*2.+.74,.36,1.42,ground)
			for v in S:
				rod(Vector3(v*(width+.35),cap+.24,.0),Vector3(.0,cap+1.15,.0),.198,IVORY,STONE,5)
			trim(0,cap,.76,1.29,.59,BRASS)
	_hot(Vector3(.0,cap-.27,.0),accent,3.54)

# This inlay is flush with the landing. Keep the universal stair arrows,
# levers, traps and reward markers unobscured.
func _landing():
	var old:=start(_at(plan.result.start),.0)
	var r:=1.06
	var count:=5+index%5
	var ink:=accent.darkened(.33)
	var bronze:=BRONZE.lerp(ink,.46)
	if vault:
		# A stepped lintel at the mouth of the large side expedition.
		var base:=start(Vector3(.0,.0,-3.67))
		entrance_span=true
		_arcade(2.76)
		entrance_span=false
		frame=base
	for v in S:
		for k in count:
			var a:float=v*(.74+(PI-.74)*k/count)
			var b:float=v*(.74+(PI-.74)*(k+1)/count)
			var p:=polar(0,.019,0,r,a)
			var q:=polar(0,.019,0,r,b)
			var m:=polar(0,.024,0,r+.29,.5*(a+b))
			var t:=polar(0,.024,0,r-.15,.5*(a+b))
			match arch:
				"glass","oculus","tusks":
					face([p,m,q],ink if k%2 else bronze,METAL)
					if vault:face([p,t,q],ink,GLASS)
				"vines","bells","rigging":
					face([p,m,t],ink,CLOTH)
					face([t,m,q],bronze,METAL)
				_:
					face([p,polar(0,.019,0,1.19,a),polar(0,.019,0,1.19,b),q],bronze,METAL)
					rod(m,t,.023,ink,GLASS)
			rod(p,q,.027,ink,GLASS)
	frame=old

func _reliquary():
	if not vault:
		super._reliquary()
		return
	for site in plan.result.sites:
		if site.key=="boss":
			super._reliquary()
			return
	box(0,.14,0,1.41,.27,.94,wall)
	box(0,.54,0,1.18,.63,.77,IRON,METAL)
	for h in [.28,.79,.88]:box(0,h,0,1.24,.076,.84,BRASS,METAL)
	for v in S:
		for u in S:
			box(v*.53,.57,u*.33,.13,.66,.16,BRONZE,METAL)
			jewel(v*.53,.91,u*.33,.096,accent,LIGHT)
		box(.32*v,.57,.414,.062,.61,.075,BRASS,METAL)
	trim(0,.54,.41,.44,.38,BRASS)
	box(0,.92,0,.93,.048,.48,accent,GLASS)
	_hot(Vector3(.0,1.01,.0),accent,2.8)

# Tiny diamonds in the same draw as the walls. Only their vertices move
# in the shader. A cycle is shared by all four corners of each particle.
func _motes():
	var tag:=11 if red_coal or arch=="kiln" else (12 if frozen or arch=="glass" else 13)
	for hall in plan.halls:
		var p:=Vector2(plan.halls[hall])
		for k in 23:
			var q:=_at(p+Vector2(rng.randf_range(-3.4,3.4),rng.randf_range(-3.4,3.4)),rng.randf_range(.42,3.2))
			var r:=rng.randf_range(.009,.031)
			var dy:=Vector3.UP*r*(2.3 if tag==11 else 1.3)
			var dx:=Vector3.RIGHT*r
			var n:=_uv.size()
			face([q-dx,q-dy,q+dx,q+dy],FIRE if tag==11 else accent,tag)
			var phase:=rng.randf_range(.0,TAU)
			for j in range(n,_uv.size()):_uv[j]=Vector2(tag,phase)
