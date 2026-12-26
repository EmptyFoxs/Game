extends "res://cinema23/action.gd"
## Edit points use the same timeline as the dialogue. Keep the witnesses on
## their own side of the axis, with the subject looking into the frame.
const CUTS=[
	[[-1.,"entry"],[.11,MASTER],[.78,"pair"],[1.21,"lamps"],[2.08,MASTER],[2.4,"insert"],[2.8,MEL]],
	[[-1.,"pair"],[.04,"insert"],[.87,"machine"],[1.46,MASTER],[2.13,"low"]],
	[[-1.,"pair"],[.01,"insert"],[.66,CAPTAIN],[1.,MASTER],[1.66,"machine"],[2.,CAPTAIN],[2.27,"coins"],[2.71,"pair"]],
	[[-1.,"pair"],[.01,PRIEST],[.77,"pair"],[1.,CAPTAIN],[1.31,"coins"],[1.67,CAPTAIN],[2.12,"pair"],[2.42,"crowd"]],
	[[-1.,"pair"],[.07,"high"],[.81,PRIEST],[1.23,"machine"],[2.04,PRIEST],[2.69,"pair"]],
	[[-1.,"pair"],[.03,"machine"],[.76,MASTER],[1.12,"insert"],[1.72,MEL],[2.22,"pair"],[2.58,MEL]],
	[[-1.,"pair"],[.31,"machine"],[.77,MASTER],[1.,PRIEST],[1.38,"insert"],[2.,MASTER],[2.51,"low"]],
	[[-1.,"pair"],[.08,"cask"],[.83,CAPTAIN],[1.16,"insert"],[1.82,"low"],[2.18,"pair"]],
	[[-1.,"pair"],[.02,"insert"],[.76,PRIEST],[1.,CAPTAIN],[1.45,"insert"],[2.02,"company"],[2.58,"pair"]],
	[[-1.,"pair"],[.04,CAPTAIN],[.51,"insert"],[1.,PRIEST],[1.39,FATHER],[2.02,"pair"],[2.35,"helmet"],[2.64,CAPTAIN]],
	[[-1.,"pair"],[.01,"machine"],[.58,"high"],[1.04,MASTER],[1.48,"company"],[1.97,"machine"],[2.5,"pair"]],
	[[-1.,"pair"],[.01,"helmet"],[.62,FATHER],[1.02,PRIEST],[1.31,"company"],[2.03,"pair"],[2.49,FATHER]],
	[[-1.,"pair"],[-.29,FATHER],[.36,"low"],[.92,CAPTAIN],[1.45,"insert"],[2.02,"letter"],[2.74,"home"]],
	[[-1.,"pair"],[-.28,PRIEST],[.22,"low"],[.94,CAPTAIN],[1.41,"hilt"],[1.98,"letter"],[2.86,"home"]],
	[[-1.,"pair"],[-.19,CAPTAIN],[.26,FATHER],[.78,"insert"],[1.45,"company"],[2.02,"letter"],[2.89,"home"]]
]
var cut:=""
var aim:=Vector3.ZERO
var boom:=Vector3.ZERO
var lens:=35.

func action(cam:Camera3D,sec:float,s:float,dt:float,who:String):
	animate(s,sec)
	_cast(dt,sec,s,who)
	_sparkles(s,sec,who)
	var sheet:Array=CUTS[act]
	var j:=0
	while j+1<sheet.size() and s>=sheet[j+1][0]:j+=1
	cut=sheet[j][1]
	var end:float=sheet[j+1][0] if j+1<sheet.size() else 4.
	var blend:=smoothstep(sheet[j][0],end,s)
	hero.visible=cut in ["entry","pair","home"]
	# One camera throughout. Subject, boom and lens are prescribed at each
	# instant, so seeking or replaying cannot accumulate camera drift.
	lens=35.
	var sign_x:=1. if act%2 else -1.
	match cut:
		"entry":
			aim=Vector3(-.31,1.09,.71).lerp(Vector3(0,1.09,-.13),blend)
			boom=Vector3(3.15,3.79,8.05).lerp(Vector3(.82,1.22,6.08),blend)
			lens=39.
		"pair":
			aim=Vector3(0,1.08,.23)
			boom=Vector3(sign_x*1.49,1.38,6.39).lerp(Vector3(-.21*sign_x,.96,5.53),blend)
			if s>=2.:boom.x*=-1.
			lens=39.
		"lamps":
			aim=ARCH+Vector3(0,1.84,.31)
			boom=Vector3(.84-.94*blend,.93,3.7-.36*blend)
			lens=38.
		"machine":
			aim=ARCH+Vector3(.07,1.14,.27)
			boom=Vector3(-.98+1.27*blend,1.37-.52*blend,3.69)
			if act==10:
				aim.y=1.26
				boom.y+=.21
				boom.z+=.48
			if act==4:aim.x=.46
		"coins":
			aim=Vector3(.53,.26,.92)
			boom=Vector3(-1.17+.73*blend,1.19,2.16)
		"crowd":
			aim=Vector3(0,1.32,-2.+blend)
			boom=Vector3(.42,.69,3.94)
		"company":
			aim=Vector3(0,1.18,-2.71)
			boom=Vector3(-1.19+1.48*blend,2.51,5.64)
			if act==14:aim.y=.99
		"cask":
			aim=focus+Vector3(.34,.09,-.18)
			boom=Vector3(.98+.74*blend,.89,2.16)
		"low":
			aim=Vector3(0,1.07,-.42)
			boom=Vector3(1.31*sign_x,.83,3.81-.7*blend)
			if act==7:aim=Vector3(-.23,.68,.56)
			if act>=12:
				aim=Vector3(0,1.11,-.1)
				boom=Vector3(sign_x*1.12,1.04,4.86-.48*blend)
		"high":
			aim=Vector3(0,.09,.39) if act==4 else Vector3(0,1.16,-.83)
			boom=Vector3(1.23-1.61*blend,2.71,1.46-.46*blend)
		"insert","hilt","letter","helmet":
			aim=focus
			boom=Vector3(.59-.88*blend,.55,1.91-.29*blend)
			if act in [2,8,9] or act>=12:boom=Vector3(.32-.64*blend,1.05,1.46-.34*blend)
			if cut=="helmet":boom=Vector3(-.91+.66*blend,.39,2.44)
			if cut=="hilt":boom=Vector3(-.43+.75*blend,1.22,1.55)
			if cut=="letter":boom=Vector3(-.18+.35*blend,.66,1.72-.29*blend)
			if act==10:boom.y+=.82
			lens=32.
		"home":
			aim=Vector3(0,1.15,-.19).lerp(Vector3(0,1.32,-1.08),blend)
			boom=Vector3(.91,1.06,5.53).lerp(Vector3(-2.83,3.99,8.11),blend)
			lens=39.
		_:
			var body:Node3D=actors[cut]
			var side:float=signf(body.position.x)
			var height:=1.48 if cut!=MEL else 1.12
			aim=body.position+Vector3(-side*.17,height,.04)
			if act==0 and cut==MASTER:aim.y=1.54
			boom=Vector3(-side*(1.37-.44*blend),.54,2.23-.21*blend)
			lens=39. if act==0 else 34.
	var wobble:=Vector3(.022*sin(sec*47.),.027*sin(sec*51.),0)*_shake
	cam.fov=lens
	cam.global_position=to_global(aim+boom+wobble)
	cam.look_at(to_global(aim-Vector3.UP*(.019*boom.length())+wobble*.3))
