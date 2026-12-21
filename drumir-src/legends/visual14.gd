extends RefCounted

# Additional signatures for the active skills. One depth-tested additive
# surface shared with Arcana, including the soft sparks. No render callback
# consumes the combat RNG or advances a cast. Time is supplied by world.step.
const Batch=preload("res://talents/arcana.gd")
const AMBER=Color("ff9027")
const GOLD=Color("ffda69")
const BLOOD=Color("ff2849")
const PLUM=Color("ac5fff")
const MIST=Color("7eacdf")
const CYAN=Color("40e9ff")
const ICE=Color("9ffaff")
const AZURE=Color("3377ff")
const MINT=Color("42ffa0")
const VENOM=Color("a3f432")
const WHITE=Color("fff6da")
const UP=Vector3.UP
const LIVES=[1.4,.83,0.,6.,.8,.67,6.,.65,.92,1.1,.64,.43,5.,.73,.89,0.,1.06,1.05,.52,1.8,.76]
var g
var pen:Batch
var low:=false

func _init(game):
	g=game

func emit_cast(id:int,targets:Array):
	# Later arts and the two chain finishers already submit precise endpoints.
	if id>=21 or id==2 or id==15:return
	var origin:Vector3=g.hero.position
	var life:float=LIVES[id]
	var e:={"type":"signature","id":id,"life":life,"max":life,"foot":origin,
		"from":origin+UP*1.13,"to":origin+UP*1.1,"axis":Vector3(g.face.x,0.,g.face.y)}
	if id in [3,4,7,11,18] and not targets.is_empty():
		var f=targets[0]
		e.target=f.node
		e.offset=UP*(1.42 if f.kind=="boss" else 1.04)
		e.to=f.node.position+e.offset
		e.boost=g.evolve17.execution(f) if id==7 else f.stun>0.
		if id==3:e.from=g.hero.cast_origin()
	elif id==13:
		var ends:=[]
		for i in mini(6,targets.size()):ends.append(targets[i].node.position+UP*.97)
		e.ends=ends
	g.effects.append(e)

func paint(batch:Batch,e:Dictionary,reduced:bool):
	if e.life<=0.:return
	pen=batch
	low=reduced
	pen.stroke_lane=2.
	var t:=clampf(1.-e.life/e.max,0.,1.)
	var age:float=e.max-e.life
	match e.type:
		"lightning":_corona(e)
		"starlight":_constellation(e,t)
		"signature":_signature(e,t,age)
		"technique":_accent(e,t,age)
	pen.stroke_lane=0.

func _r(a:float)->Vector3:
	return Vector3(cos(a),0.,sin(a))

func _flat(a:float)->Vector3:
	return pen.right*cos(a)+pen.up*sin(a)

func _ray(a:Vector3,b:Vector3,w:float,v:float,c:Color,k:float):
	pen._ray(a,b,w,v,c,k)

func _face(a:Vector3,b:Vector3,c:Vector3,tint:Color,k:float):
	pen._facet(a,b,c,tint,k)

# The UV 3..4 lane in Arcana's material gives a round falloff on a quad.
func _halo(p:Vector3,r:float,tint:Color,k:float):
	if k<=.013 or r<=.001:return
	if not pen.drawing:
		pen.mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,pen.light)
		pen.drawing=true
	pen.mesh.surface_set_color(Color(tint,minf(k,1.)))
	var x:=pen.right*r
	var y:=pen.up*r
	var m:=pen.mesh
	m.surface_set_uv(Vector2(0,3));m.surface_add_vertex(p-x-y)
	m.surface_set_uv(Vector2(1,3));m.surface_add_vertex(p+x-y)
	m.surface_set_uv(Vector2(0,4));m.surface_add_vertex(p-x+y)
	m.surface_set_uv(Vector2(0,4));m.surface_add_vertex(p-x+y)
	m.surface_set_uv(Vector2(1,3));m.surface_add_vertex(p+x-y)
	m.surface_set_uv(Vector2(1,4));m.surface_add_vertex(p+x+y)

func _spark(p:Vector3,size:float,c:Color,k:float,angle:=0.):
	pen._shard(p,_flat(angle),size*.72,size*.23,c,k)
	pen._shard(p,_flat(angle+PI*.5),size,size*.3,c,k)

func _chime(p:Vector3,t:float,r:float,color:Color,k:float,count:=8):
	for j in (count/2 if low else count):
		var axis:=_flat(j*2.4+.23)
		var reach:=r*(.55+.41*cos(j*3.07))
		var head:=p+axis*(.13+reach*t*(2.-t))-UP*.33*t*t
		_ray(head,head-axis*.36*(1.-t)+UP*t*.13,.1,.009,color,k)

func _corona(e):
	var u:=Batch.link_time(e)
	if u<=0. or u>.417:return
	var a:Vector3=e.from
	var b:Vector3=e.to
	var at:=a.lerp(b,minf(1.,u/Batch.HOP_SECONDS))
	var k:=1.-smoothstep(.18,.417,u)
	_halo(at+pen.view*.31,.49+.28*smoothstep(.0,Batch.HOP_SECONDS,u),CYAN,k*.53)
	# A return stroke forks back from each struck body. A sharp discharge
	# travels *along* the link, rather than painting the whole screen blue.
	var target:=b+pen.view*.49
	if u>Batch.HOP_SECONDS:
		var v:=smoothstep(Batch.HOP_SECONDS,.35,u)
		_chime(target,v,1.13,CYAN,k,8)
		if not low:
			var dir:=b.direction_to(a)
			var reach:=minf(1.44,a.distance_to(b)*.62)
			for side:float in [-1.,1.]:
				var last:=target
				for i in 5:
					var x:=(i+1)*.2
					var knot:=target+dir*x*v*reach+pen.right*side*(.39+.11*cos(11.*i))*x+UP*(.14*sin(i*2.7)+x*.35)
					_ray(last,knot,.104-.065*x,.085-.074*x,AZURE,k)
					last=knot

func _constellation(e,t:float):
	# Align the star with the lens. A fixed world tilt used to flatten it
	# into a single line at the normal isometric camera pitch.
	var k:=1.-smoothstep(.42,.92,t)
	if k<=.01:return
	var sweep:=smoothstep(.03,.38,t)
	var fall:=smoothstep(.36,.88,t)
	var high:Vector3=e.foot+UP*(3.86+.41*sweep-1.12*fall)
	var height:float=pen.up.dot(UP)
	var span:=clampf(height+.13,.62,.92)*(.50+.56*sweep-.61*fall)
	var phase:=PI*.5+.53*(sweep-1.)-.27*fall
	var last:=high+_flat(phase)*span
	var tint:=CYAN if e.charged else GOLD
	for i in range(1,6):
		var angle:=phase+TAU*i*.4
		var q:=high+_flat(angle)*span
		_ray(last,q,.056,.056,tint,k*.91)
		_spark(q,.18,tint,k,angle)
		last=q
		# Consuming a charge draws five cyan comets into the actual hit.
		# Plain rays shed gold toward the ground. Both use the same batch.
		if e.charged:
			var u:=smoothstep(.04,.43,t)
			if u>=1.:continue
			var focus:Vector3=e.to+pen.view*.48
			var p:=q.lerp(focus,u)+pen.right*sin(PI*u)*cos(angle)*.78
			_ray(q,p,.016,.124,CYAN,k)
			if not low:_halo(p,.26,CYAN,.68*k)
		elif not low:
			var u:=fposmod(t*.91+i*.618,1.)
			var p:Vector3=e.foot+_r(i*2.4+t*.8)*(.73+.21*cos(i*3.2))+UP*(.31+3.7*(1.-u))
			_ray(p,p+UP*.54,.076,.003,GOLD,k*sin(u*PI))
			_halo(p,.15,GOLD,k*.46)

func _signature(e,t:float,age:float):
	var base:Vector3=e.foot+UP*.128
	var origin:Vector3=e.from
	var hero:Vector3=g.hero.position
	var focus:Vector3=e.to
	if e.has("target") and is_instance_valid(e.target):
		if not e.target.visible:return
		focus=e.target.position+e.offset
	var k:=1.-smoothstep(.43,1.,t)
	match e.id:
		0:_mirror(hero,age,e.life)
		1:_fissure(base,t,k)
		3:_seal(origin,focus,e,age)
		4:_drain(origin,focus,t,k)
		5:_spray(base,t,k)
		6:_vow(hero,age,e.life)
		7:_execute(focus,t,k,e.boost)
		8:_freeze(base,t,k)
		9:_mana(hero,t,k)
		10:_feint(origin,e.axis,t,k)
		11:_venom(origin,focus,e,age)
		12:_armor(hero,age,e.life)
		13:_haul(origin,e.ends,t,k)
		14:_shout(base,t,k)
		16:_pyre(base,t,k)
		17:_twin(origin,t,k)
		18:_lunge(origin,focus,t,k,e.boost)
		19:_smoke(hero,base,t,k)
		20:_fan(origin,t,k)

func _mirror(hero:Vector3,age:float,left:float):
	var top:=hero+UP*(2.07+.32*smoothstep(0.,.19,age))
	var pulse:=1.-smoothstep(.13,.46,age)
	var k:=(.55+.39*pulse)*smoothstep(0.,.29,left)
	var n:=6 if low else 10
	for j in n:
		var a:=TAU*j/n+age*.87
		var foot:=hero+UP*.27
		var x:=foot+_r(a)*1.19+UP*1.13
		var y:=foot+_r(a+TAU/n)*1.19+UP*1.13
		var p:=foot+_r(a+PI/n)*1.01
		_face(p,x,y,MIST,k*.11)
		_face(x,y,top,GOLD,k*.092)
		_ray(x,y,.084,.08,GOLD,k)
		_ray(x,top,.057,.028,CYAN,k)
		_ray(x,p,.063,.039,ICE,k)
		_ray(y,p,.068,.052,GOLD,k)
		if j%2==0:_spark(x,.24,GOLD,k,a)

func _fissure(base:Vector3,t:float,k:float):
	var blast:=smoothstep(.0,.33,t)
	_halo(base+UP*.26,1.7,AMBER,.58*k*(1.-t))
	for i in (5 if low else 8):
		var axis:=_r(2.4*i)
		var side:=axis.cross(UP)
		var tail:=base+axis*.37
		for j in 5:
			var d:=float(j+1)/5.
			var head:=base+axis*(.37+3.43*blast*d)+side*.25*sin(j*3.2+i*1.47)
			head=g.floor_pos(g.xz(head),.14)
			_ray(tail,head,.176-.09*d,.153-.074*d,AMBER,k)
			if j==2 and not low:
				var branch:=head+axis*.69+side*.48
				_ray(head,branch,.095,.012,BLOOD,k)
			tail=head
		# Rock shards lift, rotate and fall with a gravity arc.
		var u:=clampf((t-.088*i/8.)*1.09,0.,1.)
		var rise:=4.*u*(1.-u)
		var p:=base+axis*(.55+2.91*(1.-(1.-u)*(1.-u)))+UP*(1.02+.45*cos(i*3.1))*rise
		var end:=p+_flat(i+u*5.)*.44
		_face(p-side*.15,p+side*.15,end,AMBER,k*.61)
		_ray(p-side*.15,end,.104,.025,GOLD,k)

func _seal(a:Vector3,b:Vector3,e,age:float):
	if g.paths.arts.exposed<=0. or not is_instance_valid(e.target):return
	var p:=b+UP*.67+pen.view*.53
	var x:=pen.right
	var y:=pen.up
	var k:=(.64+.36*(1.-smoothstep(.29,.79,age)))*smoothstep(.0,.41,e.life)
	if age<.4:_ray(a,p,.097,.18,PLUM,1.-age/.4)
	var w:=.52+.42*(1.-smoothstep(.18,.83,age))
	var blink:=.26+.74*minf(1.,absf(sin(age*3.1))+.49)
	for side:float in [-1.,1.]:
		var top:=p+y*side*w*.54*blink
		_ray(p-x*w,top,.068,.087,PLUM,k)
		_ray(top,p+x*w,.082,.048,PLUM,k)
		_face(p-x*w,top,p+x*w,PLUM,k*.14)
	_ray(p+y*w*.32*blink,p-y*w*.32*blink,.119,.067,CYAN,k)
	if not low:_halo(p,w,PLUM,k*.28)

func _drain(a:Vector3,b:Vector3,t:float,k:float):
	var here:=b+pen.view*.52
	for side:float in [-1.,1.]:
		var fang:=here+pen.right*.33*side+pen.up*(.73-.42*smoothstep(.0,.28,t))
		var point:=fang-pen.up*.8-pen.right*side*.15
		_face(fang-pen.right*.21,fang+pen.right*.21,point,BLOOD,k*.67)
		_ray(fang,point,.16,.034,BLOOD,k)
		var prev:=here
		for i in range(1,10):
			var u:=float(i)/9.
			var q:=here.lerp(a,u)+pen.right*.41*side*sin(PI*u)+UP*sin(PI*u)*(.41+side*.26)
			var pulse:=1.-smoothstep(0.,.48,absf(u-t*1.33))
			_ray(prev,q,.089,.092,BLOOD if u<.79 else MINT,pulse*k)
			prev=q
	_halo(a,.82,MINT,sin(t*PI)*.42)

func _spray(base:Vector3,t:float,k:float):
	var n:=10 if low else 22
	_halo(base+UP*.94,1.22,AMBER,.48*k)
	for i in n:
		var dir:=_r(i*TAU/n+.17)
		var curve:=clampf(t*(1.5+.22*sin(i*4.28)),0.,1.)
		var head:=base+dir*(.5+3.47*curve)+UP*maxf(.0,.92+(.76+.45*cos(i*2.4))*curve-1.66*curve*curve)
		var tail:=head-dir*(.3+.93*(1.-curve))+UP*.27*curve
		_ray(tail,head,.014,.114,AMBER,k)
		pen._shard(head,pen.up,.11,.087,GOLD,k)
		if not low:_halo(head,.32,AMBER,.51*k)

func _vow(hero:Vector3,age:float,left:float):
	var k:=(.6+.37*(1.-smoothstep(.21,.82,age)))*smoothstep(.0,.43,left)
	var n:=3 if low else 6
	for i in n:
		var u:=fposmod(age*.72+i*.618,1.)
		var axis:=_r(i*2.4+age*.84)
		var p:=hero+axis*(.72+.31*sin(u*PI))+UP*(.18+1.97*u)
		var sz:=.16+.13*sin(u*PI)
		_spark(p,sz,MINT,k*sin(PI*u))
		if not low:_halo(p,.37,MINT,.45*k*sin(PI*u))
	if age>.9:return
	for j in 8:
		var head:=hero+_r(j*PI/4.)*1.38+UP*.25
		var root:=hero+UP*.11
		var leaf:=root.lerp(head,.5)+UP*.31+_r(j*PI/4.+PI*.5)*.22
		_face(root,head,leaf,MINT,(.9-age)*.44)
		_ray(root,leaf,.039,.128,MINT,.9-age)
		_ray(leaf,head,.118,.01,GOLD,.9-age)

func _execute(focus:Vector3,t:float,k:float,boost:bool):
	var p:=focus+pen.view*.53
	var z:=smoothstep(.0,.39,t)
	var pole:=p+pen.up*(2.1-z*2.7)
	var col:=BLOOD if boost else AMBER
	var handle:=pole+pen.up*.99
	_ray(handle,pole-pen.up*.35,.116,.14,GOLD,k)
	for hand:float in [-1.,1.]:
		var x:=pen.right*hand
		var apex:=pole+x*.85+pen.up*.4
		var heel:=pole+x*.51-pen.up*.64
		_face(pole+pen.up*.17,apex,heel,col,k*.69)
		_face(pole+pen.up*.17,heel,pole-pen.up*.29,col,k*.42)
		_ray(apex,heel,.146,.088,col,k)
		_ray(heel,pole-pen.up*.29,.085,.11,GOLD,k)
		_ray(apex,apex+pen.up*1.35,.11,.003,col,k*.59)
	if t>.24:_chime(p-pen.up*.35,t,1.47,col,k,16 if boost else 8)

func _freeze(base:Vector3,t:float,k:float):
	# Six frozen veins branch at the exact outer radius of the frost cast.
	var reach:=4.7*smoothstep(.0,.39,t)
	var n:=6
	for j in n:
		var axis:=_r(j*TAU/n+.29)
		var tip:Vector3=g.floor_pos(g.xz(base+axis*reach),.152)
		_ray(base+axis*.43,tip,.18,.063,CYAN,k)
		for i in (1 if low else 3):
			var root:=base.lerp(tip,.36+i*.22)
			for hand:float in [-1.,1.]:
				var edge:=root+_r(j*TAU/n+.29+hand*1.04)*reach*.21
				_ray(root,edge,.089,.018,ICE,k)
		var p:=tip+UP*(.21+sin(t*PI)*.28)
		_spark(p,.33,ICE,k,t*3.)
		if not low:_halo(p,.64,AZURE,k*.43)

func _mana(hero:Vector3,t:float,k:float):
	var n:=8 if low else 14
	var center:=hero+UP*1.13
	for i in 3:
		var last:=center
		for j in n+1:
			var u:=float(j)/n
			var f:=maxf(0.,t-.43+u*.43)
			var axis:=_r(i*TAU/3.+f*8.)
			var q:=center+axis*(1.82-1.54*f)+UP*(f*2.73-.95)
			if j:_ray(last,q,.141*u,.155*u,PLUM if i==0 else CYAN,k*u)
			last=q
		_halo(last,.48,CYAN,k*.6)
		_spark(last,.28,CYAN,k,t*3.)

func _feint(a:Vector3,axis:Vector3,t:float,k:float):
	var x:=axis.cross(UP).normalized()
	if x.is_zero_approx():x=pen.right
	for hand:float in [-1.,1.]:
		var last:=a
		var n:=8 if low else 14
		for j in n+1:
			var u:=float(j)/n
			var v:=maxf(0.,t-.29+u*.29)
			var at:=a+x*hand*(.49+1.09*sin(PI*v))+axis*(.96-2.35*v)+UP*(.19+.74*cos(PI*v))
			if j:_ray(last,at,.164*u,.18*u,MIST if hand<0. else GOLD,k)
			last=at
		var tip:=last-axis*.54-UP*.42
		var wing:=last+x*hand*.3+UP*.41
		_ray(last,tip,.155,.023,GOLD,k)
		_face(tip,wing,last,MIST,.53*k)

func _venom(a:Vector3,b:Vector3,e,age:float):
	if not is_instance_valid(e.target):return
	var arts=g.paths.arts
	if arts.poison_steps<=0 or arts.poison.is_empty() or arts.poison.node!=e.target:return
	var focus:=b+pen.view*.51
	if age<.43:
		var dart:=a.lerp(focus,smoothstep(.0,.17,age))
		var tail:=a.lerp(focus,smoothstep(.06,.39,age))
		_ray(tail,dart,.035,.158,VENOM,.95)
		_halo(dart,.42,VENOM,.68)
		_chime(focus,age*2.,.74,MINT,age*2.)

# The poisonous projectile and the five poison ticks use different clocks.
# Draw the beads directly from the active effect; hit stop must never make
# the vulnerable target lose its marker while Verdict is still empowered.
func status(batch:Batch,reduced:bool):
	var arts=g.paths.arts
	if arts.poison_steps<=0 or arts.poison.is_empty():return
	var f=arts.poison
	if f.dead or not is_instance_valid(f.node) or f.node.is_queued_for_deletion() or f.get("veiled",false):return
	pen=batch
	low=reduced
	var b:Vector3=f.node.position+UP*(1.42 if f.kind=="boss" else 1.04)
	var focus:=b+pen.view*.51
	var age:float=g.paths.clock
	pen.stroke_lane=2.
	for i in arts.poison_steps:
		var u:float=i*1.256637+age*2.22
		var q:=focus+pen.right*cos(u)*.57+pen.up*sin(u)*.31
		_halo(q,.22,VENOM,.62)
		pen._shard(q,pen.up,.114,.109,VENOM,.94)
	if not low:
		for i in 4:
			var u:=fposmod(age+i*.239,1.)
			var q:=b+_r(i*2.4)*.53+UP*(u*1.44-.63)
			_halo(q,.24,VENOM,sin(u*PI)*.52)
	pen.stroke_lane=0.

func _armor(hero:Vector3,age:float,left:float):
	# Scales fasten in two staggered rows around the chest.
	var k:=(.47+.42*(1.-smoothstep(.23,.83,age)))*smoothstep(.0,.42,left)
	var n:=5 if low else 8
	for j in n:
		var phase:=j*TAU/n+age*.72
		var rise:=1.-smoothstep(.03,.53,age+.09*sin(j*2.43))
		var x:=_r(phase+PI*.5)*.29
		var p:=hero+_r(phase)*(.849+rise*.61)+UP*(1.22-.21*(j%2)+.092*sin(phase*3.)+rise*.74)
		var head:=p+UP*.31
		var heel:=p-UP*.59
		_face(head,p-x,heel,AZURE,k*.37)
		_face(head,p+x,heel,ICE,k*.32)
		_ray(head,p+x,.111,.051,ICE,k)
		_ray(p-x,heel,.105,.056,AZURE,k)
		_ray(p+x,heel,.094,.058,CYAN,k)
		if not low:_ray(heel,head,.053,.087,MIST,k*.81)

func _haul(a:Vector3,ends:Array,t:float,k:float):
	var count:=mini(ends.size(),3 if low else 6)
	for i in count:
		var b:Vector3=ends[i]
		var axis:=b.direction_to(a)
		var cross:=axis.cross(pen.view).normalized()
		if cross.is_zero_approx():cross=pen.up
		var lean:=smoothstep(.1,.67,t)
		var grapple:=b.lerp(a,.61*lean)
		var n:=clampi(ceili(grapple.distance_to(a)*2.8),3,7 if low else 14)
		var last:=grapple
		for j in range(1,n+1):
			var u:=float(j)/n
			var p:=grapple.lerp(a,u)-UP*(sin(PI*u)*.47*(1.-lean))
			if j%2:
				_ray(last,p,.083,.083,AMBER,k)
			else:
				var loop:=last.lerp(p,.5)
				for side:float in [-1.,1.]:
					var link:=loop+cross*side*.098
					_ray(last,link,.072,.056,GOLD,k*.84)
					_ray(link,p,.057,.074,GOLD,k*.84)
			last=p
		for hand:float in [-1.,1.]:
			var barb:=grapple+cross*hand*.41+axis*.12
			_ray(barb,grapple+axis*.52,.092,.15,GOLD,k)
			_ray(barb,barb-axis*.27,.116,.013,AMBER,k)

func _shout(base:Vector3,t:float,k:float):
	var n:=15 if low else 24
	for lane in (2 if low else 3):
		var v:=clampf(t*1.36-lane*.19,0.,1.)
		if v<=0. or v>=1.:continue
		var last:=base
		var outer:=base
		var radius:=.53+2.1*v*(2.-v)
		var power:=sin(v*PI)*k
		for j in n+1:
			var dir:=_r(j*TAU/n+t*.43)
			var wave:=base+dir*radius+UP*(.25+.72*v+lane*.31)
			var spike:=wave+dir*.17+UP*(.062+.44*(j%3))
			if j:
				_ray(last,wave,.109,.106,GOLD if lane%2 else AMBER,power)
				_face(last,wave,outer,AMBER,.21*power)
			if j%3==2:_ray(wave,spike,.089,.008,BLOOD,power)
			last=wave
			outer=spike

func _pyre(base:Vector3,t:float,k:float):
	# The fire starts at the boots, then follows the floor. Staggered
	# tongues decelerate at the edge of the attack and shed cooling embers.
	var n:=10 if low else 19
	for j in n:
		var seed:=sin(j*7.173)
		var u:=clampf((t-.065*(1.+seed))*1.19,0.,1.)
		if u<=0. or u>=1.:continue
		var a:=j*TAU/n+.073*seed
		var axis:=_r(a)
		var side:=_r(a+PI*.5)
		var v:=sin(PI*u)
		var at:Vector3=g.floor_pos(g.xz(base+axis*(.53+4.41*smoothstep(.0,.74,u))),.15)
		var height:=v*(1.46+.49*cos(j*1.69))
		var last:=at-axis*.35
		var count:=3 if low else 5
		_halo(at+UP*.25,.96,Color("ff390c"),v*.61)
		for layer in range(1,count+1):
			var y:=float(layer)/count
			var sway:=sin(7.*y-12.*u+seed*5.)*.26*y
			var tip:=at+UP*height*y+side*sway+axis*(.38*y-.24)
			var shade:=GOLD.lerp(Color("fd260e"),sqrt(y))
			var flame:=.38*(1.-y)
			_ray(last,tip,.38*(1.-float(layer-1)/count),flame,shade,v*.77)
			if not low:_halo(tip,flame+.23,shade,v*.32)
			last=tip
		if not low:
			var ember:=last+side*seed*.35+UP*(.21+.87*u)
			_ray(ember,ember+UP*.29+side*.09,.087,.009,GOLD,k)
			if j%2==0:_spark(last+UP*.12,.16,GOLD,k,a)
		var behind:=at+axis*.36+side*.31
		_ray(behind,behind+UP*height*.58+side*.21,.29,.007,AMBER,v*.76)

func _twin(p:Vector3,t:float,k:float):
	for signum:float in [-1.,1.]:
		var center:=p+pen.right*signum*(.1+1.24*smoothstep(.0,.44,t))+UP*.18*sin(PI*t)
		var x:=pen.right*signum
		var y:=pen.up
		var face:=center+y*.38
		_halo(center,.89,PLUM,.24*k)
		for side:float in [-1.,1.]:
			var peak:=face+y*.45
			var hood:=face+x*side*.31
			var shoulder:=center+x*side*.42+y*.12
			var hem:=center-y*1.02+x*side*(.44+.19*sin(t*5.))
			_face(face,peak,hood,PLUM,.34*k)
			_face(shoulder,center,hem,PLUM,.21*k)
			_ray(peak,hood,.087,.112,PLUM,k)
			_ray(hood,shoulder,.105,.11,CYAN,k*.84)
			_ray(shoulder,hem,.146,.006,PLUM,k)
			_ray(face+x*side*.06,face+x*side*.19+y*.06,.052,.062,ICE,k)
		if not low:
			for j in 6:
				var u:=fposmod(j*.34+t,1.)
				var tail:=center-y*(.67-.86*u)-x*(.24+.54*u)
				_ray(tail,tail-x*.56+y*.23,.078,.005,PLUM,k*sin(u*PI))

func _lunge(a:Vector3,b:Vector3,t:float,k:float,boost:bool):
	var dir:=a.direction_to(b)
	var side:=dir.cross(pen.view).normalized()
	if side.is_zero_approx():side=pen.right
	var progress:=smoothstep(.0,.34,t)
	var head:=a.lerp(b,progress)+pen.view*.48+dir*.43
	var hilt:=head-dir*1.16
	var tint:=GOLD if boost else MIST
	for signum:float in [-1.,1.]:
		var wing:=hilt+side*signum*.23
		_face(head,wing,hilt,tint,k*.73)
		_ray(wing,head,.109,.02,WHITE,k)
		_ray(a+side*.41*signum,wing,.017,.1,tint,k)
	_ray(hilt-side*.37,hilt+side*.37,.117,.093,GOLD,k)
	_ray(hilt,hilt-dir*.47,.121,.095,AMBER,k)
	if t>.2:_chime(head,smoothstep(.2,.89,t),1.34,tint,k,10)

func _smoke(hero:Vector3,base:Vector3,t:float,k:float):
	var n:=7 if low else 13
	for i in n:
		var u:=clampf((t-.024*(i%5))*1.18,0.,1.)
		var dir:=_r(i*2.4+t*.39)
		var at:=base+dir*(.65+1.26*smoothstep(.0,.41,u))+UP*(.25+u*(1.28+.71*sin(i*2.6)))
		var billow:=sin(u*PI)
		_halo(at,.41+.92*billow,Color("6f8dba"),billow*.26)
		_halo(at+UP*.38+dir*.26,.46+.39*billow,Color("a38bbc"),billow*.125)
		if i%2==1:_ray(at,at+UP*.51-dir*.15,.06,.003,MIST,k*.67)
	for j in 3:
		var p:=hero+_r(j*TAU/3.+t*6.)*.78+UP*(.38+.63*t)
		_spark(p,.14,MIST,k,t*PI)

func _fan(origin:Vector3,t:float,k:float):
	var n:=8 if low else 14
	for j in n:
		var a:=TAU*j/n
		var dir:=_r(a)
		var hand:=_r(a+PI*.5)
		var v:=smoothstep(.0,.76,t)
		var head:=origin+dir*(.58+4.68*v)+hand*(.59*sin(PI*v))+UP*(.31*sin(PI*v+j*1.4))
		var edge:=(dir*cos(t*10.)+(hand*.67+UP*.74)*sin(t*10.)).normalized()
		var side:=edge.cross(pen.view).normalized()
		var hilt:=head-edge*.35
		var tip:=head+edge*.51
		_face(tip,hilt+side*.14,hilt-side*.14,ICE,k*.76)
		_ray(hilt+side*.14,tip,.12,.032,MIST,k)
		_ray(hilt,hilt-edge*.31,.079,.062,GOLD,k)
		_ray(hilt-side*.2,hilt+side*.2,.076,.067,AMBER,k)
		_ray(head-dir*1.26,head,.009,.097,CYAN,k*.58)

# Finishing accents share the exact endpoints of the moving weapons. In
# particular a blast remains anchored at the mine when its owner moves away.
func _accent(e,t:float,age:float):
	var k:=1.-smoothstep(.36,.92,t)
	var b:Vector3=e.to
	match e.id:
		21:
			var ram:Vector3=e["from"].lerp(b,smoothstep(.0,.35,t))+pen.view*.48
			for side:float in [-1.,1.]:
				_halo(ram+pen.right*side*.32,.38,AMBER,k*.58)
				if t>.32:
					var toe:Vector3=e.foot+UP*.11
					var tail:=toe+pen.right*side*smoothstep(.32,.76,t)*1.33
					_ray(toe,tail,.156,.017,GOLD,k)
		22:
			var center:Vector3=e["from"].lerp(b,1.-pow(1.-t,3.))+pen.view*.37
			var axis:Vector3=e["from"].direction_to(b)
			var side:=axis.cross(pen.view).normalized()
			for i in (3 if low else 6):
				var u:=float(i)*.178
				var p:=center+side*(u-.43)*2.52-axis*(u*.73+.26)
				_ray(p,p-axis*.62,.113,.01,CYAN,k*.78)
				_halo(p,.36,AZURE,k*.45)
		23:
			if not is_instance_valid(e.source):return
			var pulse:=smoothstep(.0,.4,e.life)*(.46+.35*(1.-smoothstep(.15,.73,age)))
			for i in 3:
				var a:=i*TAU/3.+age*1.4+.42
				var turn:=_r(a)
				var center:Vector3=e.source.position+turn*1.14+UP*(.28+.88*smoothstep(.0,.29,age))
				_halo(center,.66,BLOOD,pulse*.47)
				if not low:_spark(center+UP*.13,.14,GOLD,pulse,a)
		24:
			var head:Vector3=e["from"].lerp(b,smoothstep(.0,.37,t))
			_halo(head+pen.view*.46,.71,CYAN,k*.46)
			if t>.4:
				for i in (3 if low else 6):
					var axis:=_flat(i*PI/3.+.12)
					var p:=b+pen.view*.48+axis*(.34+1.22*smoothstep(.28,.74,t))
					_spark(p,.22,ICE,k,2.*t)
		25:
			if e.get("shot",false):
				var u:=minf(1.,.14+t*2.1)
				var p:Vector3=e["from"].lerp(b,u)+pen.up*(.56*sin(PI*u))
				_halo(p,.79,PLUM,k*.83)
				if t>.42:_chime(b+pen.view*.27,t,.84,CYAN,k,6)
				return
			if not is_instance_valid(e.source):return
			for i in range(3-e.remaining,3):
				var p:Vector3=e.source.position+Batch.satellite(e.time,i)
				_halo(p,.75,PLUM,.62*smoothstep(0.,.4,e.life))
				if not low:
					var axis:=_flat(e.time*3.3+i*TAU/3.)
					_spark(p+axis*.41,.114,CYAN,.89,e.time)
		26:
			_halo(b+pen.view*.37,1.54,CYAN if e.boost else AMBER,.62*k)
			if t>.14:
				var u:=smoothstep(.14,.93,t)
				for i in (5 if low else 11):
					var at:Vector3=b+_r(i*2.4)*e.radius*u+UP*((1.26+.78*cos(i*3.11))*sin(PI*u)-.74*u)
					_halo(at,.37,AMBER,k*.68)
					_spark(at,.21,CYAN if e.boost else GOLD,k,i+t)
		27:
			if not is_instance_valid(e.source):return
			var v:=smoothstep(.0,.24,t)*(1.-smoothstep(.79,1.,t))
			var a:Vector3=e.source.position+UP*1.19
			var anchor:=a.lerp(b,v)+pen.view*.32
			_halo(anchor,.59,AMBER,k*.53)
			if t>.21:
				var u:=smoothstep(.21,.63,t)
				var knot:=anchor.lerp(a,u)
				_ray(knot,knot.lerp(anchor,.46),.148,.009,GOLD,k)
				_spark(knot,.29,GOLD,k,t*3.)
		28:
			var base:Vector3=e.foot+UP*.14
			if e.get("burst",false):
				_halo(base+UP*.56,1.58,AMBER,.72*k)
				for i in (4 if low else 8):
					var p:=base+_r(i*2.4)*1.47*t+UP*(.49+1.95*t)
					_halo(p,.69*t+.27,MIST,k*.36)
			else:
				var fuse:=base+UP*(.31+sin(e.time*7.)*.08)
				var arming:=smoothstep(.0,.36,e.time)
				_halo(fuse,.58,AMBER,.47+.28*cos(e.time*10.))
				for j in (2 if low else 4):
					var u:=fposmod(e.time*2.31+j*.618,1.)
					var hot:=fuse+_r(j*2.4)*u*.41+UP*u*.48
					_ray(hot,hot+UP*.16,.096,.015,GOLD,arming*(1.-u))
		29:
			var center:=b+pen.view*.61
			var tint:=VENOM if e.boost else PLUM
			var close:=smoothstep(.0,.54,t)
			_halo(center,1.04,tint,k*close*.59)
			if t>.28:
				var pulse:=smoothstep(.28,.62,t)
				for i in (4 if low else 8):
					var at:=center+_flat(i*TAU/8.+.39)*(1.49-.63*pulse)
					_spark(at,.21,tint,k*pulse,i-t)
