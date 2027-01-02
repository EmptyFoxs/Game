extends RefCounted

# The first slot still belongs to the optional side entrance. States 8+
# cannot collide with a partial tapping or prism puzzle from an older save.
const SCENT:=155
const SHELL:=157
const EDGE:="fit34_arha_edge"
const HIDE:="fit34_arha_hide"
const PAW:="fit34_arha_paw"
const REPORT:=[
	["В тени под уступом спит Багира. На камне остался запах твоей перчатки.",
	 "За стеной видны только отпечатки лап. Багира обошла зал и не попалась на глаза василиску."],
	["Под сводом шевелится мох. Детёныш вернулся к тёплой скорлупе.",
	 "Белые осколки ведут в обход гнезда. На тропе больше нет следов сапог."]
]

static func valid(a:Array)->bool:
	return a[1]==0 or a[1] in [8,9,10]

static func route(f,s)->String:
	var a:Array=f.bundle(s)
	if f.key(s)==SCENT:
		if a[1]==8:return EDGE
		if a[1]==9:return HIDE
		return f.PLACE
	if a[1]==8:return PAW
	if a[1]==9:return HIDE
	return f.PLACE

static func hint(f,s)->String:
	var stage:int=f.bundle(s)[1]
	if f.key(s)==SCENT:
		match stage:
			8:return "Приложи перчатку к сколу у бокового лаза. Пума возьмёт след."
			9:return "Иди к укрытию у входа и позови Багиру оттуда."
			10:return "Вернись к кошачьему лазу. Оставь перчатку за решёткой."
		return "Подними решётку или укрепи боковой лаз. У царапин дай Багире понюхать перчатку."
	match stage:
		8:return "Донеси тёплую половинку до крошечных следов у рычага."
		9:return "Забери мох у входа, пока детёныш ищет вторую половинку."
		10:return "Верни мох к скорлупе у сундука. Там прячется детёныш."
	return "Открой сундук или укрепи обход. У скорлупы возьми тёплую половинку. Можно сперва найти мох."

static func clear_sites(f,l):
	for key in [EDGE,HIDE,PAW]:
		if l.target==key:l.stop()
		f.drop(l,key)

static func set_up(f,l,id:int):
	var scent:=id==SCENT
	var keys:=[EDGE,HIDE] if scent else [PAW,HIDE]
	for j in 2:
		var key:String=keys[j]
		var anchor:Vector2=l.data.start if j else l.sites["chest2" if scent else "secret"].pos
		var p:Vector2=f.position_at(l,anchor)
		var title:String=(["Скол у лаза","Укрытие у входа"] if scent else ["Маленькие следы","Мох у входа"])[j]
		f.place(l,key,title,p,id,-1,-1)

static func use(f,l,key:String):
	var s=l.g.saga
	var id:int=f.key(s)
	var a:Array=f.bundle(s).duplicate()
	var n:int=a[1]
	if id==SCENT:
		if n==0 and key==f.PLACE:a[1]=8
		elif n==8 and key==EDGE:a[1]=9
		elif n==9 and key==HIDE:a[1]=10
		elif n==10 and key==f.PLACE:a[1]=11
	else:
		# Moss can be collected first, including before the chest is opened.
		if key==HIDE:a[2]=1
		if key==f.PLACE and n==0:a[1]=8
		elif key==PAW and n==8:a[1]=9
		elif key==f.PLACE and n==10:a[1]=11
		if a[1]==9 and a[2]:a[1]=10
	if a[1]==11:
		f.finish(s,l,a)
		if s.ready():s.open()
		return
	f.work[id]=a
	var title:=hint(f,s)
	if id==SHELL and a[2] and not n and key==HIDE:title="Мох собран. Подбери половинку у сундука."
	if a[1]!=n or (id==SHELL and key==HIDE):
		var prop:Dictionary=l.sites[key]
		prop.node.mesh=Art.new().build_site(id,key,0)
		l.g.trail.speech.say(l.g.trail,title,"Лаит")
	l.g.note(title,5.)
	l.g.save_game()

class Art extends "res://saga/ironwork34.gd":
	func build_site(id:int,key:String,result:int)->Mesh:
		rng.seed=id
		var green:=Color("608964")
		if key=="fit34_arha_hide" or (key=="fit34_mark" and result==0):
			for j in 7:
				var a:=TAU*j/7.
				stone(Vector3(.47*cos(a),.16,.36*sin(a)),Vector3(.24,.19,.18),green,STONE,8)
			if id==155 and key=="fit34_mark":paw(Vector3(0,.24,.0),FIRE)
			else:stone(Vector3(0,.16,.0),Vector3(.21,.25,.17),IVORY,STONE,8)
		elif key=="fit34_arha_paw" or key=="fit34_mark":
			for j in 4:paw(Vector3(.16*(1 if j%2 else -1),.07,j*.28-.44),IVORY if result<0 else TEAL)
		elif id==155:
			for x in [-.43,.43]:ashlar(Vector3(x,.33,0.),Vector3(.34,.65,.54),.06,STONE_GREY,STONE)
			ashlar(Vector3(0.,.76,0.),Vector3(1.34,.25,.59),.06,STONE_GREY,STONE)
			for j in 3:rod(Vector3(.12*j-.16,.67,.31),Vector3(.12*j-.09,.85,.31),.022,IVORY,STONE,6)
			if result>=0:paw(Vector3(0.,.12,.23),FIRE)
		else:
			for j in 6:
				var a:=TAU*j/6.
				stone(Vector3(.32*cos(a),.16,.28*sin(a)),Vector3(.17,.16+.07*(j%3),.12),IVORY,STONE,8)
			jewel(0.,.22,0.,.15,TEAL if result>=0 else FIRE,LIGHT)
		return finish()
