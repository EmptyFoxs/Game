extends "res://hunt/sculpt.gd"

# A crouched, unarmed mine worker. The two cached surfaces give the
# guide an independent gaze without adding the combat controller.
const COAT=Color("a86640")
const PAW=Color("4c312a")
const SAND=Color("deb579")
const VEST=Color("296161")
const BELT=Color("442d2c")
const STUD=Color("d6a14f")
const EYE=Color("171b27")
const BOTH=[-1.,1.]

func _init():
	species24="miner"

func body():
	oval(Vector3(0,.59,.07),Vector3(.265,.23,.22),BELT)
	shaft(Vector3(0,.49,.09),Vector3(0,1.16,-.087),.245,.32,VEST,.15,0.,13,.76)
	oval(Vector3(0,1.02,-.006),Vector3(.36,.29,.258),COAT)
	oval(Vector3(0,1.14,-.12),Vector3(.242,.21,.21),PAW)
	for s in BOTH:
		var knee:=Vector3(s*.22,.44,-.225)
		var ankle:=Vector3(s*.21,.18,.067)
		shaft(Vector3(s*.13,.64,.05),knee,.163,.12,COAT)
		shaft(knee,ankle,.116,.079,PAW)
		shaft(ankle,ankle+Vector3(0,-.14,-.13),.069,.087,COAT)
		oval(Vector3(s*.21,.071,-.118),Vector3(.101,.075,.148),PAW)
		for j in 3:
			var toe:=Vector3(s*.21+(j-1)*.051,.031,-.238)
			fang(toe,toe+Vector3(0,-.015,-.058),.02,SAND)
		var elbow:=Vector3(s*.387,.734,-.079)
		var wrist:=Vector3(s*.34,.539,-.294)
		shaft(Vector3(s*.244,1.042,-.047),elbow,.127,.105,COAT)
		shaft(elbow,wrist,.112,.064,PAW)
		shaft(wrist,wrist.lerp(elbow,.38),.09,.096,STUD,.17)
		oval(wrist+Vector3(0,-.066,-.032),Vector3(.077,.105,.082),PAW)
		if _tier24>=2:
			for j in 4:
				var tip:=wrist+Vector3((j-1.5)*.034,-.081,-.048)
				curl24(tip,tip+Vector3(0,-.122,-.063),tip+Vector3(-.019*s,-.115,.058),.024,.013,COAT)
			curl24(wrist,wrist+Vector3(-.115*s,-.064,-.11),wrist+Vector3(-.023*s,-.129,-.122),.032,.015,COAT)
		for j in 3:
			oval(Vector3(s*.32,.9+j*.062,.062),Vector3(.053,.033,.044),PAW)
		shaft(Vector3(s*.245,1.154,.064),Vector3(s*.16,.624,-.117),.062,.041,BELT)
	shaft(Vector3(0,.64,.04),Vector3(0,.74,.013),.288,.281,BELT,.18,0.,13,.74)
	oval(Vector3(0,.69,-.201),Vector3(.061,.056,.015),STUD)
	shaft(Vector3(0,1.081,-.093),Vector3(0,1.194,-.144),.24,.221,BELT,.15,0.,14)
	for i in 7:
		var a:=i*.415-1.245
		oval(Vector3(.223*sin(a),1.118,-.137-.219*cos(a)),Vector3.ONE*.024,STUD)
	shaft(Vector3(0,.61,.232),Vector3(.13,.28,.5),.084,.057,COAT)
	oval(Vector3(.129,.249,.527),Vector3(.09,.137,.081),PAW,.24,0.,9,-.51)

func head():
	oval(Vector3.ZERO,Vector3(.249,.226,.224),COAT,.15,0.,15)
	for s in BOTH:
		if _tier24>=2:
			for j in 4:
				var p:=Vector3(.091*s,-.055-.016*j,-.326)
				curl24(p,p+Vector3(.133*s,.082,-.024),p+Vector3(.252*s,.087-.037*j,.06),.005,.001,SAND)
				curl24(Vector3(.171*s,.021-.027*j,-.139),Vector3(.261*s,-.072,-.102),Vector3(.246*s,-.127-.022*j,-.09),.031,.002,COAT if j%2 else SAND)
		oval(Vector3(s*.173,.202,.047),Vector3(.098,.144,.061),COAT)
		oval(Vector3(s*.176,.212,.005),Vector3(.069,.106,.039),PAW)
		oval(Vector3(s*.124,.038,-.162),Vector3(.084,.056,.054),PAW)
		oval(Vector3(s*.121,.035,-.198),Vector3(.041,.031,.027),Color("ffc867"),.09,.23)
		oval(Vector3(s*.117,.036,-.219),Vector3(.017,.025,.014),EYE)
		shaft(Vector3(s*.063,.063,-.211),Vector3(s*.19,.102,-.13),.039,.028,COAT)
		fang(Vector3(s*.167,-.034,-.106),Vector3(s*.23,-.161,-.18),.074,SAND)
		oval(Vector3(s*.083,-.072,-.239),Vector3(.078,.078,.121),SAND)
		fang(Vector3(s*.095,-.095,-.304),Vector3(s*.103,-.174,-.313),.026,Color("f8e8c1"))
	oval(Vector3(.174,.137,-.034),Vector3(.026,.032,.022),STUD)
	oval(Vector3(0,-.13,-.228),Vector3(.127,.059,.127),PAW)
	shaft(Vector3(0,.013,-.118),Vector3(0,-.056,-.319),.105,.081,COAT)
	oval(Vector3(0,-.049,-.333),Vector3(.096,.061,.06),EYE)
	for j in 6:
		fang(Vector3(0,.204-j*.044,.08+j*.043),Vector3(0,.308-j*.04,.178+j*.044),.091,PAW)
