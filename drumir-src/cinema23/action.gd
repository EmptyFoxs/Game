extends "res://cinema23/blocking.gd"
## Each event is a position on the dialogue clock rather than a frame
## number. The contact, sound and the camera insert share that position.
const FOLEY=[
	[[-.4,"roll"],[.12,"heavy"],[1.21,"hit"],[1.325,"hit"],[1.44,"hit"],[1.555,"hit"],[1.67,"hit"],[1.785,"hit"],[1.9,"hit"],[2.43,"echo"]],
	[[.38,"rune"],[1.24,"hit"],[1.42,"hit"],[2.17,"echo"]],
	[[.39,"heavy"],[.8,"thrust"],[2.34,"loot"]],
	[[1.23,"loot"],[2.25,"parry"],[2.47,"step"],[2.66,"step"]],
	[[.31,"rune"],[1.23,"echo"],[2.48,"reply"]],
	[[.24,"crystal"],[.66,"chime"],[1.48,"echo"],[2.46,"rune"]],
	[[.19,"thrust"],[.37,"heavy"],[1.28,"parry"],[2.11,"roll"]],
	[[.13,"roll"],[.72,"heavy"],[1.31,"hit"],[1.46,"hit"],[2.21,"roll"]],
	[[.32,"swing"],[1.55,"thrust"],[2.21,"step"],[2.41,"step"],[2.62,"step"]],
	[[.27,"swing"],[1.26,"echo"],[2.33,"parry"]],
	[[.08,"hit"],[.29,"hit"],[.52,"hit"],[.87,"hit"],[1.09,"hit"],[1.32,"hit"],[1.58,"heavy"]],
	[[.52,"parry"],[.79,"step"],[1.45,"step"],[1.72,"step"],[2.43,"echo"]],
	[[.29,"heavy"],[1.27,"parry"],[2.14,"swing"]],
	[[.41,"parry"],[1.25,"thrust"],[2.21,"swing"]],
	[[.52,"chime"],[1.23,"loot"],[1.68,"rune"],[2.14,"swing"]]
]

func sound_at(s:float)->int:
	var which:=-1
	for key in FOLEY[act]:
		if key[0]>s:break
		which+=1
	return which

func foley(mix,id:int):
	# The world's sound pool is pausable and silent during modal panels.
	# Use its real samples and master switch without unpausing the fight.
	if not mix._enabled:return
	var cue:String=FOLEY[act][id][1]
	sound.stream=mix.EFFECTS[cue]
	sound.volume_db=mix.GAIN_DB[cue]-6.
	sound.pitch_scale=[.84,1.,.91][id%3]
	sound.play()

func _burst(start:float,s:float,width:float)->float:
	return maxf(0.,1.-absf(start-s)/width)

func _stones(s:float,from_y:float,at:float):
	for j in 9:
		var rock:Node3D=props["shale"+str(j)]
		var t:=clampf((s-at-j*.023)*4.6,0.,1.)
		var x:=1.29*cos(5.1*j)
		rock.position=Vector3(x+.39*t,.01+from_y*(1.-t*t),-.8+.48*sin(4.6*j)+.82*t)
		rock.rotation=Vector3(t*j*.45,.63*j,t*3.73)
		rock.visible=t>0.

func _coins(s:float,start:float,n:int,x:float):
	for j in n:
		var coin:Node3D=props["coin"+str(j)]
		var t:=clampf((s-start-.049*j)*2.57,0.,1.)
		var p:=1.-pow(1.-t,2.)
		coin.visible=t>0.
		coin.position=Vector3(x-p*(1.+.16*j),1.05*(1.-t*t)+.04,.32+p*(.64+.36*sin(j*2.41)))
		coin.rotation=Vector3(6.*TAU*p,1.74*j,.6*(1.-p))

func _shaft(s:float,sec:float):
	_shake=maxf(_burst(.12,s,.13),_burst(2.43,s,.18))
	var drop:=smoothstep(.01,.12,s)
	props.beam23.rotation.z=.025-.062*drop+.018*sin(sec*1.74)
	_stones(s,2.69,.01)
	var tone:=clampi(sound_at(s)-2,0,7)
	var lower:=tone==7 or s<1.21
	focus=Vector3(.31,.72,-.16) if lower else ARCH+Vector3((tone-3)*.478,2.08,.41)
	props.thread.rotation.z=(.14+.35*_shake)*sin(sec*2.78)

func _scales(s:float,sec:float):
	var tug:=smoothstep(.14,.38,s)-smoothstep(.45,.87,s)
	props.thread.position.y=1.83-tug*.31
	props.thread.rotation.z=.21*sin(sec*2.58)-.61*tug
	focus=props.thread.position+props.thread.basis*Vector3(0,-.78,0)
	var tap:=maxf(_burst(1.24,s,.08),_burst(1.42,s,.11))
	if pipes:
		props.hammer.rotation.x=.13-.58*tap
	else:
		var tilt:=.25*cos(3.1*sec)*exp(-s*.52)-.18*tug+.035*tap
		props.beam.rotation.z=tilt
		props.goods.position=props.beam.position-Vector3(cos(tilt),sin(tilt),0)*.91
		props.weights.position=props.beam.position+Vector3(cos(tilt),sin(tilt),0)*.91

func _press(s:float):
	_shake=_burst(.39,s,.066)
	var hit:=smoothstep(.28,.39,s)-smoothstep(.49,.79,s)
	props.seal_press.position.y=1.42-hit*.415
	props.wax.visible=s>=.38
	props.wax.position.x=.5-.19*smoothstep(.72,1.12,s)
	props.wax.position.z=ARCH.z+.04+.21*smoothstep(.62,1.16,s)
	focus=props.wax.position+Vector3.UP*.044
	_coins(s,2.25,4,1.46)

func _doors(s:float):
	var lift:=smoothstep(2.04,2.39,s)
	var a:=1.32*lift
	props.block.position=ARCH+Vector3(1.27-1.27*cos(a),1.15+1.27*sin(a),.15)
	props.block.rotation.z=-a
	_coins(s,1.19,6,1.39)
	focus=Vector3(.08,1.02,-1.32+.89*lift)

func _chalk(s:float):
	for j in 7:
		var trace:Node3D=props["trace"+str(j)]
		var t:=smoothstep(.03,.17,s-.109*j)-smoothstep(2.05,2.25,s-.079*j)
		trace.position=Vector3(-.97+.31*j,.023,.85-.151*j+sin(1.5*j)*.19)
		trace.rotation.y=-.91+.74*sin(j*4.28)
		trace.scale=Vector3.ONE*maxf(.001,t*1.53)
	var k:=clampi(int((s-.084)/.109),0,6)
	focus=props["trace"+str(k)].position+Vector3.UP*.044
	if s>1.:focus=focus.lerp(props.lantern.position+Vector3.UP*.23,smoothstep(1.,1.47,s))

func _shards(s:float,sec:float):
	for j in 2:
		var gem:Node3D=props["crystal"+str(j)]
		gem.rotation=Vector3(.32*sin(sec*1.78),sec*1.3,.31*cos(sec*1.43+j*PI))
		gem.position.y=1.06+.12*cos(sec*2.72+j*PI)+.44*smoothstep(.09,.44,s-.35*j)
		gem.position.x=(j-.5)*(1.14-smoothstep(.83,1.55,s)*.86)
	focus=props.crystal0.position.lerp(props.crystal1.position,smoothstep(.39,.58,s)-smoothstep(1.31,1.55,s)*.5)
	focus=focus.lerp(actors[MEL].position+Vector3(-.14,1.14,.33),smoothstep(1.54,2.33,s))

func _sluice(s:float,sec:float):
	_shake=_burst(.37,s,.16)
	var fall:=smoothstep(.19,.38,s)
	props.snap.rotation.z=1.43*fall
	props.snap.position.y=1.12-1.03*fall
	props.beam23.rotation.z=.19*fall
	var held:=smoothstep(.85,1.55,s)
	var h:=1.79-.78*fall+.64*held+.11*sin(2.62*sec)
	props.counterweight.position=Vector3(.46+sin(sec*3.43)*.17,h,-.16)
	props.counterweight.rotation.z=.12*sin(sec*3.43)
	props.cable.position=props.counterweight.position
	props.cable.scale.y=(2.71-h)/2.15
	props.flood.position.y=-.13+(.21 if diverted else .34)*smoothstep(.32,.84,s)-.18*smoothstep(1.95,2.51,s)+.031*sin(4.77*sec)
	props.flood.position.z=-.99+.08*cos(3.17*sec)
	focus=props.counterweight.position+Vector3(0,-.21,.13)

func _barrel(s:float):
	_shake=_burst(.72,s,.11)
	var speed:=smoothstep(-.06,.75,s)
	var roll:float=lerpf(-3.56,.32,speed)-.37*smoothstep(.72,1.03,s)+.069*(_burst(1.31,s,.08)+_burst(1.46,s,.07))
	props.cask.position=Vector3(roll,.51+.037*_shake,.62)
	props.cask.basis=Basis(Vector3.BACK,-roll/.38)*Basis(Vector3.RIGHT,PI*.5)
	props.wagon.position.x=-3.74+2.67*smoothstep(1.94,2.94,s)
	focus=props.cask.position+Vector3(0,0,.42)

func _register(s:float,sec:float):
	var turn:=smoothstep(.09,.65,s)
	props.folio.rotation.z=lerpf(.19,PI-.19,turn)
	props.quill.position=props.folio.position+Vector3(.12+.18*smoothstep(1.,1.55,s),.065+.29*(1.-smoothstep(.64,1.,s))+.02*sin(sec*13.),.12-.32*cos(sec*1.07)*.57)
	props.quill.rotation.z=.17*cos(sec*11.)
	focus=props.folio.position+Vector3(.14,.12,0)
	if act==9:
		var t:=smoothstep(1.86,2.34,s)
		props.bucket.position=Vector3(.48,.66,-.11)
		props.bucket.rotation.y=.47*t
		focus=focus.lerp(props.bucket.position+Vector3.UP*.14,t)

func _drum(s:float):
	var next:=maxi(0,sound_at(s))
	for j in 2:
		var hit:=0.
		for k in range(j,7,2):hit=maxf(hit,_burst(FOLEY[10][k][0],s,.082))
		beats[j]=hit
	focus=ARCH+Vector3(.45*(next%2)-.225,1.12,.18)
	_shake=_burst(1.58,s,.14)

func _ending(s:float,sec:float):
	var arrived:=smoothstep(.14,.83,s)
	if act==12:
		_shake=_burst(.27,s,.28)
		_stones(s,1.73,-.11)
		props.bucket.position=Vector3(.21,.456+.88*(1.-arrived),-.69+.81*arrived)
		props.bucket.rotation=Vector3(.11-.21*arrived,2.19-.78*arrived,.43*(1.-arrived))
		focus=props.bucket.position+Vector3.UP*.16
	elif act==13:
		props.blade.position=Vector3(.09+arrived*.508,1.28-.76*arrived,-.89+1.06*arrived)
		var tilt:=Basis(Vector3.BACK,lerpf(.96,PI*.5,arrived))
		var pivot:=Basis(Vector3.UP,.54*cos(.5*PI*arrived))
		props.blade.basis=pivot*tilt*Basis(Vector3.UP,PI*.5*arrived)
		focus=props.blade.position+Vector3(-.31,0,0)
	else:
		var fly:=smoothstep(.36,1.23,s)
		props.key.position=Vector3(.05,1.39-.85*fly+.39*sin(fly*PI),-1.25+1.49*fly)
		props.key.rotation=Vector3(-PI*.54*fly,TAU*fly,.49*(1.-fly))
		for j in 7:
			var lamp:Node3D=props["lantern"+str(j)]
			var t:=smoothstep(1.26,3.79,s-.083*j)
			lamp.position=Vector3((j-3)*.53+.42*sin(sec*1.1+j),.33+1.74*t+.16*sin(sec+j),-.48-t*(6.+j*.52))
			lamp.visible=t>0.
		focus=props.key.position
	var open:=smoothstep(1.87,2.46,s)
	props.letter.visible=s>1.87
	props.letter.position=focus.lerp(Vector3(0,1.21,.32),open)
	props.letter.scale=Vector3.ONE*maxf(.01,open*1.21)
	var flip:=smoothstep(2.38,2.67,s) if act==14 else 0.
	props.letter.rotation=Vector3(1.13*open-PI*flip,.37*sin(PI*open),.06*sin(sec*1.32))
	focus=props.letter.position

func _sparkles(s:float,sec:float,who:String):
	var answering:=(who=="Мира" and act<12) or act in [0,5,10]
	var radius:=.31 if answering else .18
	var patina:=act>=12
	var pulse:=fposmod(sec*1.87,1.)
	if act in [0,10] and sound_at(s)>=0:
		pulse=clampf(6.*(s-FOLEY[act][sound_at(s)][0]),0.,1.)
	props.echo.visible=answering and pulse<.78
	props.echo.position=focus
	props.echo.scale=Vector3.ONE*(.22+1.01*pulse)
	for j in 11:
		var dot:Node3D=props[("fleck_amber" if patina else "fleck")+str(j)]
		var a:=j*2.285+sec*1.76
		var t:=fposmod(sec*.71+j*.278,1.)
		dot.position=focus+Vector3(radius*cos(a),.74*(t-.36),.79*radius*sin(a))
		dot.scale=Vector3.ONE*maxf(.005,sin(t*PI)*(.67 if answering else .39))
		dot.visible=(answering or s>1.) and not (patina and s>2.31)
	light.position=focus+Vector3(.12,.06,.48)
	light.light_color=Color("ffd893") if patina else Color("82d7e1")
	light.light_energy=(.22 if answering else .11)+.065*sin(4.22*sec)

func animate(s:float,sec:float):
	match act:
		0:_shaft(s,sec)
		1:_scales(s,sec)
		2:_press(s)
		3:_doors(s)
		4:_chalk(s)
		5:_shards(s,sec)
		6:_sluice(s,sec)
		7:_barrel(s)
		8,9:_register(s,sec)
		10:_drum(s)
		11:focus=Vector3(0,1.56,-.81)
		12,13,14:_ending(s,sec)
