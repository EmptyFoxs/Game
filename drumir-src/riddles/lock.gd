extends RefCounted

# A seal owns only its local state. The campaign awards the prize on a
# successful return from press, and decides when to retire the instance.
const DATA = preload("res://riddles/seals.gd").DATA
enum { TRAIL, FLOW, TWINS, SUMS, GUARDS, LAMPS }
const DIRS = [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]
const TITLES = ["Лунный след", "Русло света", "Руны-близнецы", "Весы мастера", "Стражи башни", "Созвездие"]
# Separate expeditions have local numbering and names tied to their chapters.
const STORY = preload("res://chronicle/story.gd")
const MAIN_SEALS = 36
const SIDE_TITLES = [
	"След лодочника", "Мера соли", "Две ноты", "Водосброс",
	"Дыхание горна", "Клинья под осью", "Вес меди", "Часы смены",
	"След на льду", "Лишняя звезда", "Ледовый дозор", "Две тени"
]
const RULES = [
	["Веди огонь от кольца к звезде.", "Шагай по соседним плитам без диагоналей.", "Пройди каждую светлую плиту один раз."],
	["Поворот плиты идёт по часовой стрелке.", "Соедини все каналы с золотой искрой,", "чтобы свет дошёл до каждой плиты."],
	["Открывай по две руны и ищи пары.", "Разные знаки исчезнут при следующем", "касании. Найди всех близнецов."],
	["Касайся камней, чтобы набрать нужную", "сумму в каждом ряду и столбце. После", "черты указан нужный вес."],
	["Поставь по стражу в каждом ряду.", "Не ставь двоих на одной вертикали", "или диагонали. Обходи кресты."],
	["Зажги все звёзды. Касание переключает", "выбранную звезду и её соседей сверху,", "снизу, слева и справа."]
]
const COUNTS = ["Путь", "Каналы", "Пары", "Верные суммы", "Стражи", "Звёзды"]
const AQUA = Color("9bfff3")
const WINE = Color("ff9880")
const LIGHT = Color("ffe6a5")
const SHADOW = Color("080e12")
const CMD = "lock_"

var skipped := false
var index := 0
var d:Dictionary
var n:int
var kind:int
var count:int
var cells:Array
var picks:Array
var open_cards:Array
var lamps:int
var parity:int
var undo:Array
var lit:Array
var sums:Array
var conflicts:Array
var confirm := false
var hint := false
var notice := ""
var done := false
var last_cell := -1
var last_time := 0

func start(quest:int):
	index = clampi(quest,0,DATA.size()-1)
	d = DATA[index]
	n = d.n
	kind = d.kind
	count = n * d.get("h",n)
	skipped = false
	confirm = false
	done = false
	last_cell = -1
	hint = false
	notice = ""
	undo = []
	picks = [d.goal[0]] if kind == TRAIL else []
	open_cards = []
	cells = d.board.duplicate() if kind == FLOW else []
	lamps = d.board if kind == LAMPS else 0
	parity = 0
	_refresh()

func _xy(i:int)->Vector2:
	return Vector2(i%n,floori(float(i)/n))

func _dist(i:int,j:int)->int:
	var delta := (_xy(i)-_xy(j)).abs()
	return int(delta.x+delta.y)

func _turn(v:int)->int:
	return ((v<<1)&15) | (v>>3)

func _weight(v:int)->int:
	var total := 0
	while v:
		total += 1
		v &= v-1
	return total

func _refresh():
	match kind:
		FLOW:
			lit = [d.source]
			var k := 0
			while k < lit.size():
				var i:int = lit[k]
				k += 1
				for side in 4:
					if not (cells[i] & (1<<side)):
						continue
					var j:int = i+[-n,1,n,-1][side]
					if j>=0 and j<count and j not in lit and _dist(i,j)==1 and (cells[j] & (1<<((side+2)%4))):
						lit.append(j)
		SUMS:
			sums = []
			sums.resize(n*2)
			sums.fill(0)
			for i in picks:
				sums[floori(float(i)/n)] += d.board[i]
				sums[n+i%n] += d.board[i]
		GUARDS:
			conflicts = []
			for i in picks:
				for j in picks:
					var v := (_xy(i)-_xy(j)).abs()
					if i<j and (v.x==0 or v.y==0 or v.x==v.y):
						conflicts.append([i,j])

func _score()->Vector2i:
	match kind:
		TRAIL: return Vector2i(picks.size(),d.goal.size())
		FLOW: return Vector2i(lit.size(),count)
		TWINS: return Vector2i(picks.size()>>1,count>>1)
		SUMS:
			var correct := 0
			for i in n*2:
				if sums[i]==d.sums[i]:
					correct += 1
			return Vector2i(correct,n*2)
		GUARDS: return Vector2i(picks.size(),n)
		LAMPS: return Vector2i(_weight(lamps),count)
	return Vector2i.ZERO

func _blocked(i:int)->bool:
	return (kind==TRAIL and i not in d.goal) or (kind==GUARDS and i in d.board)

func _input_cell(i:int)->bool:
	if _blocked(i):
		notice = "Эта плита расколота."
		return false
	match kind:
		TRAIL:
			if i in picks:
				if picks.back()==i:
					return false
				picks.resize(picks.find(i)+1)
			elif _dist(i,picks.back())!=1:
				notice = "Шагни на соседнюю плиту по прямой."
				return false
			elif i==d.goal.back() and picks.size()+1!=d.goal.size():
				notice = "Оставь звезду напоследок."
				return false
			else:
				picks.append(i)
		FLOW:
			var value := _turn(cells[i])
			if value==cells[i]:
				notice = "Этот перекрёсток открыт со всех сторон."
				return false
			cells[i]=value
		TWINS:
			if i in picks:
				return false
			if open_cards.size()==2:
				open_cards.clear()
			if i in open_cards:
				return false
			open_cards.append(i)
			if open_cards.size()==2 and d.board[open_cards[0]]==d.board[i]:
				picks.append_array(open_cards)
				open_cards.clear()
		SUMS,GUARDS:
			if i in picks:
				picks.erase(i)
			elif kind==GUARDS and picks.size()>=n:
				notice = "Коснись стража, чтобы убрать его."
				return false
			else:
				picks.append(i)
		LAMPS:
			lamps ^= d.masks[i]
			parity ^= (1<<i)
	return true

func press(cmd:String)->bool:
	if done or not cmd.begins_with(CMD):
		return false
	if confirm:
		if cmd=="lock_confirm":
			skipped = true
			done = true
		elif cmd=="lock_cancel":
			confirm = false
		return done
	notice = ""
	match cmd:
		"lock_skip":
			confirm = true
		"lock_reset":
			start(index)
		"lock_hint":
			hint = not hint
		"lock_undo":
			if undo.is_empty():
				notice = "Пока нечего отменять."
			else:
				last_cell = -1
				var entry:Array = undo.pop_back()
				picks = entry[0]
				open_cards = entry[1]
				cells = entry[2]
				lamps = entry[3]
				parity = entry[4]
				_refresh()
		_:
			var key := cmd.trim_prefix(CMD)
			if not key.is_valid_int():
				return false
			var i := int(key)
			if i<0 or i>=count:
				return false
			var entry := [picks.duplicate(),open_cards.duplicate(),cells.duplicate(),lamps,parity]
			if _input_cell(i):
				last_cell = i
				last_time = Time.get_ticks_msec()
				undo.append(entry)
				if undo.size()>128:
					undo.pop_front()
				_refresh()
				var score := _score()
				done = score.x==score.y and (kind!=GUARDS or conflicts.is_empty())
	return done

# The same solver provides the next legal move after mistakes and the QA route.
func solution_commands()->Array:
	if done:
		return []
	var commands:Array = ["lock_cancel"] if confirm else []
	var steps:Array = []
	match kind:
		TRAIL:
			var k := 0
			while k<picks.size() and picks[k]==d.goal[k]:
				k += 1
			if k<picks.size():
				steps.append(picks[k-1])
			steps.append_array(d.goal.slice(k))
		FLOW:
			for i in count:
				var value:int = cells[i]
				while value!=d.goal[i]:
					steps.append(i)
					value = _turn(value)
		TWINS:
			var solved := picks.duplicate()
			if open_cards.size()==1:
				var current:int = open_cards[0]
				for j in count:
					if j!=current and d.board[j]==d.board[current]:
						steps.append(j)
						solved.append_array([current,j])
						break
			for i in count:
				if i in solved:
					continue
				for j in range(i+1,count):
					if d.board[i]==d.board[j]:
						solved.append_array([i,j])
						steps.append_array([i,j])
						break
		SUMS,GUARDS:
			var goal:Array = []
			for i in count:
				if (kind==SUMS and d.goal[i]==1) or (kind==GUARDS and i in d.goal):
					goal.append(i)
			for i in picks:
				if i not in goal:
					steps.append(i)
			for i in goal:
				if i not in picks:
					steps.append(i)
		LAMPS:
			var best:int = d.goal^parity
			for mask in d.nulls:
				var v:int = d.goal^parity^mask
				if _weight(v)<_weight(best):
					best = v
			for i in count:
				if best & (1<<i):
					steps.append(i)
	for i in steps:
		commands.append(CMD+str(i))
	return commands

# Each constellation has its own icon, even when the colour is hard to see.
const RUNE_COLORS = [
	Color("ffbb7a"),Color("cbb7ff"),Color("80ffce"),Color("f98094"),
	Color("fff7a4"),Color("9fbfff"),Color("ff9468"),Color("85e5ff"),
	Color("d2ff91"),Color("ffadf6"),Color("ffdfaa"),Color("f5faff")
]
const GLYPHS = [
	[[0,2,4,0],[1,3,5,1]], [[2,5],[0,2,4],[1,5,3]],
	[[0,3],[5,1],[4,2]], [[4,0,2,4],[3,0]],
	[[5,0,1,2,3,4,5],[5,2],[4,1]], [[0,3,2,1,0,5,4,3]],
	[[1,4,3,0,5,2]], [[0,1,5,0],[3,2,4,3],[0,3]],
	[[4,5,1,2],[0,3]], [[5,4,1,2,5],[3,0]],
	[[4,5,0,3,2,1]], [[2,1,0,5,4,3,2],[0,2,4,0]]
]

func _sigil(h,p:Vector2,r:float,id:int):
	var col:Color = RUNE_COLORS[id]
	var points := PackedVector2Array()
	for i in 6:
		points.append(p+Vector2.UP.rotated(i*TAU/6)*r)
	h.draw_circle(p,r*1.24,Color(col,.07))
	h.draw_arc(p,r*1.21,0,TAU,32,Color(col,.37),1.25,true)
	for line in GLYPHS[id]:
		var pen := PackedVector2Array()
		for j in line:
			pen.append(points[j])
		h.draw_polyline(pen,Color(col,.19),6,true)
		h.draw_polyline(pen,col,2.7,true)
	for dot in points:
		h.gem(dot,3.8,col)

func _prism(h,p:Vector2,r:float,c:Color):
	var pts := PackedVector2Array()
	for k in 6:
		pts.append(p+Vector2.UP.rotated(k*TAU/6)*r)
	h.draw_circle(p,r*1.45,Color(c,.1))
	for k in 6:
		h.draw_colored_polygon(PackedVector2Array([p,pts[k],pts[(k+1)%6]]),c.darkened([.09,.29,.45,.37,.11,.0][k]))
	h.gem(p,r*.48,c.lightened(.42))

func _star(h,p:Vector2,r:float,col:Color):
	h.draw_circle(p,r*1.12,Color(col,.09))
	h.draw_circle(p,r*.7,Color(col,.15))
	var pts := PackedVector2Array()
	for i in 16:
		pts.append(p+Vector2.UP.rotated(i*TAU/16)*r*(.25 if i%2 else (.63 if i%4 else 1.0)))
	h.draw_colored_polygon(pts,col)
	h.gem(p,r*.18,col.lightened(.55))

func _tower(h,p:Vector2,r:float,c:Color):
	var points := PackedVector2Array()
	for v in [Vector2(-.83,-1),Vector2(-.5,-1),Vector2(-.5,-.65),Vector2(-.19,-.65),Vector2(-.19,-1),Vector2(.19,-1),Vector2(.19,-.65),Vector2(.5,-.65),Vector2(.5,-1),Vector2(.83,-1),Vector2(.83,-.35),Vector2(.48,-.17),Vector2(.59,.65),Vector2(.82,.77),Vector2(.82,1),Vector2(-.82,1),Vector2(-.82,.77),Vector2(-.59,.65),Vector2(-.48,-.17),Vector2(-.83,-.35)]:
		points.append(p+v*r)
	h.draw_colored_polygon(points,c)
	h.gem(p+Vector2.DOWN*r*.19,r*.26,SHADOW)
	h.draw_line(p+Vector2(-.62,.65)*r,p+Vector2(.62,.65)*r,SHADOW,2,true)

func _status(next:int)->String:
	if not notice.is_empty():
		return notice
	if next>=0:
		if kind==TRAIL and next in picks:
			return "Вернись к плите в золотой рамке."
		if kind in [GUARDS,SUMS] and next in picks:
			return "Убери отметку в золотой рамке."
		return "Коснись плиты в золотой рамке."
	match kind:
		TRAIL: return "Коснись пройденной плиты для возврата."
		FLOW: return "Касайся плит, чтобы повернуть их."
		TWINS:
			if open_cards.size()==2:
				return "Запомни их и выбери новую пару."
			return "Открой вторую руну." if open_cards.size()==1 else "Коснись закрытой руны."
		SUMS:
			for i in n*2:
				if sums[i]>d.sums[i]:
					return "Вес превышен. Сними лишний камень."
			return "Коснись камня ещё раз, чтобы снять его."
		GUARDS:
			if not conflicts.is_empty():
				return "Убери одного из красных стражей."
			return "Повторное касание убирает стража."
		LAMPS: return "Звезду можно переключать снова."
	return ""

func _tile(h,p:Vector2,b:Rect2,i:int,active:bool,warning:bool):
	var r := b.size.x*.29
	var col:Color = WINE if warning else (AQUA if active else h.GOLD)
	var fill := Color("482a29") if warning else (Color("17464c") if active else Color("24282d"))
	if _blocked(i):
		h.draw_colored_polygon(h.bevel(b,8),Color("111416"))
		for sign_x in [-1,1]:
			var v := Vector2(sign_x,1)*r*.45
			h.draw_line(p-v,p+v,Color("584733"),3,true)
		return
	h.draw_colored_polygon(h.bevel(b,8),fill)
	h.rim(b,8,Color(col,.73 if active else .52),Color(col,.27))
	h.rim(b.grow(-4),6,Color(col,.14),Color(col,.05))
	match kind:
		TRAIL:
			if i==d.goal.back():
				_star(h,p,r,LIGHT)
			elif i!=picks.back() and not active:
				h.gem(p,r*.24,h.GOLD)
				h.gem(p,r*.15,SHADOW)
		FLOW:
			var pipe:Color = AQUA if active else h.GOLD
			for side in 4:
				if cells[i] & (1<<side):
					var end:Vector2 = p+DIRS[side]*(b.size.x*.5+3)
					h.draw_line(p,end,Color(pipe,.24),13,true)
					h.draw_line(p,end,pipe,5,true)
			h.draw_circle(p,r*.48,SHADOW)
			if i==d.source:
				h.draw_arc(p,r*.67,0,TAU,32,LIGHT,3,true)
				_prism(h,p,r*.5,LIGHT)
			else:
				_prism(h,p,r*.36,pipe)
		TWINS:
			if i in open_cards or active:
				_sigil(h,p,r,d.board[i])
			else:
				for rot in [0.0,PI/4]:
					var pts := PackedVector2Array()
					for k in 5:
						pts.append(p+Vector2.UP.rotated(rot+k*PI/2)*r*.85)
					h.draw_polyline(pts,Color(h.GOLD,.6),1.3,true)
				h.gem(p,r*.42,h.BRASS)
				h.gem(p,r*.33,SHADOW)
				h.gem(p,r*.17,h.GOLD)
		SUMS:
			h.words(str(d.board[i]),p,int(r*1.3),col)
			if active:
				h.gem(p+Vector2.DOWN*r*1.08,4,col)
		GUARDS:
			if active:
				_tower(h,p,r,col)
			else:
				h.draw_arc(p,r*.35,0,TAU,16,h.BRASS,2,true)
				h.gem(p,2,h.BRASS)
		LAMPS:
			if active:
				_star(h,p,r,AQUA)
			else:
				h.draw_arc(p,r*.63,0,TAU,28,h.BRASS,2,true)
				h.gem(p,r*.25,h.BRASS)
			for v in DIRS:
				h.gem(p+v*r*1.29,3,col)

func _board(h,center:Vector2,next:int):
	var pitch := 506.0/(n+1 if kind==SUMS else n)
	var rows:int = d.get("h",n)
	var start_pos := center-Vector2(253,pitch*(rows+1 if kind==SUMS else rows)*.5)+Vector2.ONE*pitch*.5
	var unit := Vector2.ONE*pitch
	var danger:Array = []
	for pair in conflicts:
		danger.append_array(pair)
	for i in count:
		var p := start_pos+_xy(i)*pitch
		var b := Rect2(p-unit*.5,unit)
		var active := i in picks
		if kind==FLOW:
			active = i in lit
		elif kind==LAMPS:
			active = (lamps & (1<<i))!=0
		var warning := (kind==GUARDS and i in danger) or (kind==TWINS and i in open_cards and open_cards.size()==2)
		if not confirm and not _blocked(i):
			h.zones[CMD+str(i)] = b
		_tile(h,p,b.grow(-3),i,active,warning)
	if kind==TRAIL:
		var path := PackedVector2Array()
		for i in picks:
			path.append(start_pos+_xy(i)*pitch)
		if path.size()>1:
			h.draw_polyline(path,Color(AQUA,.24),13,true)
			h.draw_polyline(path,AQUA,4,true)
		for p in path:
			h.gem(p,7,AQUA)
		var tip := path[path.size()-1]
		h.draw_circle(tip,23,SHADOW)
		h.draw_arc(tip,22,0,TAU,32,AQUA,2,true)
		_prism(h,tip,14,AQUA)
	elif kind==GUARDS:
		for pair in conflicts:
			h.draw_line(start_pos+_xy(pair[0])*pitch,start_pos+_xy(pair[1])*pitch,WINE,3,true)
	elif kind==SUMS:
		for i in n*2:
			var p := start_pos+(Vector2(n,i) if i<n else Vector2(i-n,n))*pitch
			var col:Color = AQUA if sums[i]==d.sums[i] else (WINE if sums[i]>d.sums[i] else LIGHT)
			h.words("%d/%d"%[sums[i],d.sums[i]],p,mini(25,int(pitch*.25)),col)
			h.gem(p+Vector2.DOWN*19,3 if sums[i]!=d.sums[i] else 5,col)
	# Visual feedback never blocks a subsequent tap. Lamps show affected cells.
	var elapsed := (Time.get_ticks_msec()-last_time)/350.0
	if not confirm and last_cell>=0 and elapsed<1.0:
		for i in count:
			if i!=last_cell and (kind!=LAMPS or _dist(i,last_cell)!=1):
				continue
			var pos := start_pos+_xy(i)*pitch
			var t := maxf(0.0,elapsed-.16 if i!=last_cell else elapsed)
			h.draw_arc(pos,pitch*(.18+.26*t),0,TAU,32,Color(LIGHT,.72*(1.0-elapsed)),2.2,true)
	if next>=0:
		var box := Rect2(start_pos+_xy(next)*pitch-unit*.5,unit).grow(-3)
		for margin in [0,1,2,3]:
			h.rim(box.grow(-margin),7,LIGHT,LIGHT)
		for side in DIRS:
			h.gem(box.get_center()+side*box.size.x*.45,6,LIGHT)

func _label(h,text:String,p:Vector2,px:int,col:Color,width:=505.0):
	while px>16 and h.BODY.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width:
		px -= 1
	h.words(text,p,px,col)

func draw(h):
	var c:Vector2 = h.size*.5
	var bg := Rect2(c-Vector2(571,308),Vector2(1142,616))
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("010509c2"))
	h.draw_colored_polygon(h.bevel(bg.grow(10),26),SHADOW)
	h.rim(bg.grow(7),23,h.GOLD,h.BRASS)
	h.draw_leather(bg,.1)
	h.rim(bg,16,h.BRASS,Color("58402d"))
	var pane := c+Vector2(278,0)
	var plate := c-Vector2(276,0)
	var board := Rect2(plate-Vector2(265,265),Vector2(530,530))
	h.draw_colored_polygon(h.bevel(board.grow(7),14),Color("080c0f"))
	h.rim(board.grow(5),11,h.BRASS,Color("644b32"))
	h.rim(board,7,Color("4b4032"),Color("40321e"))
	for xy in [Vector2(-1,-1),Vector2(-1,1),Vector2(1,-1),Vector2(1,1)]:
		h.gem(plate+xy*265,8,h.GOLD)
		h.gem(plate+xy*265,5,SHADOW)
		h.gem(plate+xy*265,3,h.HIGHLIGHT)
	var next := -1
	if hint and not done and not confirm:
		next = int(solution_commands()[0].trim_prefix(CMD))
	_board(h,plate,next)
	var heading := "П Е Ч А Т Ь   П А М Я Т И     ·     %02d / %02d"%[index+1,MAIN_SEALS]
	var title:String = TITLES[kind]
	if index >= MAIN_SEALS:
		heading = "%s     ·     ПЕЧАТЬ  %d / 4"%[STORY.REGIONS[index/4].to_upper(),1+index%4]
		title = SIDE_TITLES[index-MAIN_SEALS]
	h.words(heading,pane+Vector2(0,-252),17,h.GOLD)
	h.words(title,pane+Vector2(0,-200),52,h.IVORY,h.TITLE)
	h.linework(pane+Vector2(0,-158),200)
	if confirm:
		h.words("Оставить печать?",pane+Vector2(0,-88),39,LIGHT,h.TITLE)
		h.words("Путь дальше останется открыт.",pane+Vector2(0,-27),22,h.IVORY)
		h.words("Дополнительной награды не будет.",pane+Vector2(0,7),22,h.IVORY)
		h.button("lock_cancel","Вернуться к печати",pane+Vector2(0,113),406.0,true,71.0)
		h.button("lock_confirm","Пропустить без награды",pane+Vector2(0,207),406.0,false,71.0)
		return
	for i in 3:
		_label(h,RULES[kind][i],pane+Vector2(0,-114+32*i),22,h.IVORY)
	var score := _score()
	h.words("%s    %d / %d"%[COUNTS[kind],score.x,score.y],pane+Vector2(0,12),23,AQUA if conflicts.is_empty() else WINE)
	var segment := 408.0/score.y
	for i in score.y:
		var pos := pane+Vector2(-204+i*segment+2,37)
		h.draw_rect(Rect2(pos,Vector2(segment-4,5)),(AQUA if conflicts.is_empty() else WINE) if i<score.x else Color("4a453e"))
	_label(h,_status(next),pane+Vector2(0,86),20,LIGHT if notice.is_empty() else WINE)
	h.button("lock_undo","Шаг назад",pane+Vector2(-126,156),232.0,false,68.0)
	h.button("lock_hint","Без подсказки" if hint else "Подсказка",pane+Vector2(126,156),232.0,hint,68.0)
	h.button("lock_reset","Сначала",pane+Vector2(-126,240),232.0,false,68.0)
	h.button("lock_skip","Пропустить",pane+Vector2(126,240),232.0,false,68.0)
