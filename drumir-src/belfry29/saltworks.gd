extends RefCounted

# The first expedition left the two pans connected to different cisterns.
# New and returning heroes can both read the physical marks on the crossbar.
const Props=preload("res://belfry29/scale.gd")
const ORIGIN=Vector2(-229,116)
const KEYS=["salt29_beam","salt29_shell","salt29_weight"]
const POINTS=[ORIGIN,ORIGIN+Vector2(-2.65,0),ORIGIN+Vector2(2.65,0)]
const TITLES=["Весы экспедиции","Чаша с ракушкой","Чаша с гирей"]
const PREFIX="bell29/"
const READ=PREFIX+"beam"
const FIRST=PREFIX+"shell"
const OPEN=PREFIX+"spillway"
const SCRATCH=PREFIX+"surge"
var _pieces:={}

func anchors(w,k:Vector2i,c:Vector2,spec:Array,items:Array):
	if k!=w.cell(ORIGIN):return
	for i in KEYS.size():
		items.append({"kind":"salt29","key":KEYS[i],"site":i,"pos":POINTS[i],"title":TITLES[i]})
		spec.append(POINTS[i]-c)
		spec.append(POINTS[i]-c+Vector2(0,1.3))

func build(w,item:Dictionary,holder:Node3D,solid:Array):
	var i:int=item.site
	var model:=MeshInstance3D.new()
	model.name="SaltBalance"+str(i)
	model.material_override=w.places._material
	model.visibility_range_end=45.
	holder.add_child(model)
	_update(w,model,i)
	var p:Vector2=item.pos
	solid.append(Vector3(p.x,p.y+1.12,.78 if i else .85))

func _update(w,model:MeshInstance3D,i:int):
	var marks:Dictionary=w.g.locals.marks
	var low:bool=marks.has(OPEN) or (i==1 and marks.has(FIRST))
	var id:=i+3*int(low)
	if not _pieces.has(id):_pieces[id]=Props.new().make(i,low)
	model.mesh=_pieces[id]

func reaches(w,i:int)->bool:
	if not w.active or w.sail() or i<0 or i>=POINTS.size():return false
	var p:Vector2=w.pos()
	return p.y<ORIGIN.y+.4 and p.distance_squared_to(POINTS[i])<w.DIST*w.DIST and w.clear(p,POINTS[i],.07)

func inspect(trail)->String:
	if trail.progress(1)>=4:
		return "Три следа за спиной звонаря. На ракушке один, на гире два." if trail.choice(39)==0 else "Лодочник увёл поток. Здесь порядок тот же. Ракушка, затем гиря."
	if trail.choice(38)==0:return "На канате звонаря два узла. Сначала опусти ракушку, потом гирю."
	if trail.choice(38)==1:return "Ракушка звякнула раз, гиря дважды. Как тогда, у малого колокола."
	match trail.choice(37):
		0:return "Из трещины в гире бьёт вода. Сперва ракушка, потом гиря."
		1:return "На подменной гире две насечки. На ракушке одна."
	if trail.choice(36)==1:return "Как на крыше пристани. Вода сперва дошла до ракушки, потом до гири."
	if trail.choice(36)==0:return "На весах узел лодочника. Первая петля у ракушки, вторая у гири."
	if trail.marsh32.clues&4:return "На коромысле та же насечка, что на полой гире с крыши. Сначала ракушка, затем гиря."
	return "Зарубки под коромыслом. Ракушка — одна. Гиря — две."

func use(w,i:int):
	if not reaches(w,i):return
	var marks:Dictionary=w.g.locals.marks
	if w.danger():
		w.g.note("Сначала оторвись от погони")
		return
	if marks.has(OPEN):
		if i==0:
			w.g.locals.enter(9,"belfry",0,"exit")
			return
		w.g.note("Под весами сухая лестница. Внизу горит чужой фонарь.",4.)
		return
	if i==0:
		marks[READ]=true
		w.g.note(inspect(w.g.trail),5.)
	elif not marks.has(READ):
		w.g.note("Цепь коротка. Осмотри коромысло в середине.",4.)
		return
	elif i==1:
		marks[FIRST]=true
		w.g.note("Ракушка ушла под воду. Из пустой гири слышен стук.",4.)
	elif not marks.has(FIRST):
		marks[SCRATCH]=true
		w.g.note("Чан переполнился. Вода ушла через левый жёлоб. Начни с него.",4.)
	else:
		marks[OPEN]=true
		marks.erase(FIRST)
		w.g.note("Вода ушла. На третьей ступени свежий след босой ноги.",4.)
	for j in KEYS.size():
		if w.objs.has(KEYS[j]):_update(w,w.objs[KEYS[j]].node.get_child(0),j)
	w.g.save_game()
