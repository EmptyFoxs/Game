extends RefCounted

# The old kill counter is only a save-format identifier. Neither the field
# patrol nor a kill anywhere in the region can resolve the new trace.
const ID:=146
const REGION:=33
const KEY:=585
const SITES:=["sho_pennant","sho_winch","sho_rack"]
const OFFSETS:=[Vector2(-13,9),Vector2(13,9),Vector2(0,12)]
const AFTER:=["Ложное знамя увело Шо. Смена отошла целой.","Барабан вырвал ступени. Шо бросил лестницу."]
enum {FREE, FLAG, LATCH, WOUND}

static func tracing(s)->bool:
	return s.active and s.current()==ID and s.tracing and not s.receipt and not s.ready()

static func stage(s)->int:return s.witness.progress.get(KEY,FREE)

static func guide(s)->int:
	match stage(s):
		FLAG,WOUND:return 2
		LATCH:return 1
	return 1 if s.answers.size()>145 and s.answers[145]==1 else 0

static func target(w)->Vector2:
	var s=w.g.saga
	var at:Vector2=w.center(REGION)+OFFSETS[guide(s)]
	if stage(s)==WOUND:at.y-=1.55
	if stage(s)==FLAG:at.y+=1.55
	return at

static func hint(s)->String:
	match stage(s):
		FLAG:return "Отойди от стены за лестницу. Закрепи вымпел со стороны поля."
		LATCH:return "Стопор поднят. Взведи барабан повторным нажатием или забери вымпел."
		WOUND:return "Трос натянут. Зайди к лестнице со стороны ворот и выбей чеку."
	return "За воротами сними вымпел слева, чтобы обмануть Шо, или взведи лебёдку справа."

static func anchors(w,k:Vector2i,center:Vector2,spots:Array,objects:Array):
	if k!=w.data.CELLS[REGION]:return
	for j in SITES.size():
		spots.append(OFFSETS[j])
		objects.append({"key":SITES[j],"kind":"tackle146","title":"Лестницы Шо","pos":center+OFFSETS[j],"job":j})

static func visible(s,item:Dictionary)->bool:
	return tracing(s) or (item.job==2 and s.witness.history.has(KEY))

static func create(w,_item:Dictionary,holder:Node3D):
	var prop:=MeshInstance3D.new()
	prop.name="Tackle"
	prop.material_override=w.scenery._style(false)
	prop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(prop)

static func refresh(s,item:Dictionary):
	var state:int=4+s.witness.history[KEY][2] if s.witness.history.has(KEY) else stage(s)
	if item.get("rig_state",-1)==state:return
	item.rig_state=state
	match item.job:
		0:item.title="Вернуть вымпел" if state==FLAG else "Снять вымпел Шо"
		1:item.title=["Поднять стопор","Поднять стопор","Взвести барабан","Ослабить трос"][state] if state<4 else "Лебёдка"
		2:item.title=["Осмотреть лестницу","Закрепить вымпел","Осмотреть чеку","Выбить чеку","Ложное знамя","Сломанные ступени"][state]
	item.node.get_node("Tackle").mesh=Art.new().model(item.job,state)

static func use(w,item:Dictionary):
	var s=w.g.saga
	if not tracing(s):
		if visible(s,item):w.g.note(AFTER[s.witness.history[KEY][2]],5.)
		return
	var state:=stage(s)
	match item.job:
		0:state=FREE if state==FLAG else FLAG
		1:state=WOUND if state==LATCH else (FREE if state==WOUND else LATCH)
		2:
			var dy:float=w.pos().y-item.pos.y
			if (state==FLAG and dy>.52) or (state==WOUND and dy<-.52):
				var result:=int(state==WOUND)
				s.witness.progress.erase(KEY)
				s.witness.history[KEY]=[REGION,"city",result]
				s.signal_event("kill",REGION,item.key)
				w.g.trail.speech.say(w.g.trail,AFTER[result],"Череп")
				if s.ready():s.open()
				w.g.save_game()
				return
			w.g.note(hint(s),4.)
			return
	s.witness.progress[KEY]=state
	w.g.note(hint(s),4.)
	w.g.save_game()

class Art extends "res://craft24/geometry.gd":
	func pennant(show:bool):
		rod(U*.02,U*2.1,.061,BEAM,WOOD,7)
		rod(U*2.04,U*2.23,.092,BRASS,METAL,6,.01)
		if show:
			for j in 7:
				box(.077+.14*j,1.69-j*.022,.095*sin(j*.85),.153,.61-.045*j,.055,BRASS if j==2 else ROSE,CLOTH)
	func model(job:int,state:int)->Mesh:
		if job==0:pennant(state!=1)
		elif job==1:
			for x in S:
				rod(X*.51*x,X*.51*x+U*.92,.082,BEAM,WOOD,6)
			rod(-X*.68+U*.65,X*.68+U*.65,.24,OAK,WOOD,12)
			for j in 7:
				var p:=X*(j-3)*.095+U*.65
				rod(p,p+X*.082,.266,IVORY,CLOTH,8)
			rod(X*.68+U*.65,X*.68+U*(1.1 if state==2 else .31),.065,BRASS,METAL,6)
		else:
			for x in S:rod(X*.47*x+U*.1-Z*1.13,X*.47*x+U*.31+Z*1.13,.068,OAK,WOOD,6)
			for j in 6:
				var p:=Z*(j-2.5)*.38+U*(.12+j*.034)
				rod(p-X*.47,p+X*.47+(Z*.53 if state==5 and j%2 else Vector3.ZERO),.057,BEAM,WOOD,6)
			if state==4:pennant(true)
			elif state==3:rod(Vector3(.47,.12,-1.),Vector3(2.,.22,-1.4),.044,IVORY,CLOTH,5)
		return finish()
