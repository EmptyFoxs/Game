extends RefCounted

# A piece is stored as rank 1..3 for Sunrise or 4..6 for Moonlight.
# The forge keeps the patterns already crafted, including lower ranks.
const MATERIALS:=["Руда","Древесина","Шкуры","Лён","Кристалл","Эссенция"]
const SLOTS:=["Оружие","Доспех","Венец","Плащ"]
const LINES:=["Рассвет","Сумерки"]
const TITLES:=[["Рассвета","Сумерек"],["Зари","Ночи"],["Авроры","Луны"],["Искр","Туманов"]]
const WEAPON:=["Меч","Посох","Рапира"]
const RANKS:=["","I","II","III"]
const LABELS:=["Урон","Защита","Здоровье","Бег"]
const PARTS:=[[0,1],[1,0],[2,0],[0,2],[0,3],[2,1],[3,2],[3,1]]
# Values are additive percentages, except for HP. Two matching pieces grant
# an extra 2%, four grant 4%. The two patterns may be mixed.
const BONUS:=[
	[20,0,0,0],[13,0,28,0],
	[4,8,0,0],[0,12,42,0],
	[7,0,20,0],[0,6,40,0],
	[3,0,0,15],[0,4,10,7]]
var g
var materials:Array=[2,1,0,0,0,0]
var made:Array=[0,0,0,0,0,0,0,0]
var worn:Array=[0,0,0,0]
var slot:=0
var pattern:=0
var tier:=1
var notice:=""
var trying:=true
var help_id:=-1
var _stats:Array=[0,0,0,0]
var _models=preload("res://workshop/outfit.gd").new()
var _mirror=preload("res://workshop/fitting.gd").new()
var _panel=preload("res://workshop/bench.gd").new()

func fresh():
	close()
	materials=[2,1,0,0,0,0]
	made=[0,0,0,0,0,0,0,0]
	worn=[0,0,0,0]
	_stats=[0,0,0,0]
	slot=0
	pattern=0
	tier=1

func read_save(cfg):
	fresh()
	if not cfg.has_section("workshop"):return
	# Don't let a malformed slot unlock a piece that was never made.
	for i in 6:materials[i]=maxi(0,int(cfg.get_value("workshop","stock%d"%i,0)))
	for i in 8:made[i]=clampi(int(cfg.get_value("workshop","made%d"%i,0)),0,3)
	for i in 4:
		var id:=int(cfg.get_value("workshop","equip%d"%i,0))
		if id>=1 and id<=6 and owns(i,id):worn[i]=id
	_stats=bonuses(worn)

func write(cfg):
	for i in 6:cfg.set_value("workshop","stock%d"%i,materials[i])
	for i in 8:cfg.set_value("workshop","made%d"%i,made[i])
	for i in 4:cfg.set_value("workshop","equip%d"%i,worn[i])

func health()->int:return _stats[2]
func power()->float:return _stats[0]*.01
func armor()->float:return _stats[1]*.01
func speed()->float:return _stats[3]*.01

func bonuses(items:Array)->Array:
	var out:=[0,0,0,0]
	var counts:=pairs(items)
	for i in 4:
		var id:int=items[i]
		if id==0:continue
		var piece:Array=BONUS[2*i+line(id)]
		var scale:float=[0.,.42,.71,1.][rank_of(id)]
		for j in 4:out[j]+=roundi(piece[j]*scale)
	for p in 2:
		if counts[p]>=2:out[p]+=2
		if counts[p]==4:out[p]+=2
	return out

func pairs(items:Array)->Array:
	var counts:=[0,0]
	for id in items:
		if id>0:counts[line(id)]+=1
	return counts

func line(id:int)->int:return int(id>3)
func rank_of(id:int)->int:return id-3*line(id)
func choice()->int:return 3*pattern+tier

func item_name(place:int,id:int)->String:
	if id==0:return "Не надето"
	var name:String=WEAPON[g.build.job] if place==0 else SLOTS[place]
	return "%s %s  %s"%[name,TITLES[place][line(id)],RANKS[rank_of(id)]]

func owns(place:int,id:int)->bool:
	return id>0 and made[2*place+line(id)]>=rank_of(id)

func preview()->Array:
	var items:=worn.duplicate()
	items[slot]=choice()
	return items

func cost()->Dictionary:
	var part:Array=PARTS[2*slot+pattern]
	var recipe:={part[0]:2*tier,part[1]:tier}
	if tier>1:recipe[4]=tier-1
	if tier==3:recipe[5]=1
	return recipe

func missing()->int:
	var price:=cost()
	for key in price:
		if materials[key]<price[key]:return key
	return -1

func apply():
	if not is_instance_valid(g.hero) or g.hero._job<0:return
	g.hero.outfit(g.build.race,g.build.job,g.build.dye)
	_models.dress(g.hero,worn)

# Called just after Actor.outfit(draft.*) on character creation.
# The equipped pieces remain in the saved game if creation is cancelled.
func clear_preview():
	if is_instance_valid(g.hero):_models.dress(g.hero,[0,0,0,0])

func _select(place:int):
	trying=true
	slot=place
	pattern=line(worn[slot])
	tier=maxi(1,rank_of(worn[slot]))
	_mirror.angle=4 if slot==3 else 0
	help_id=-1
	notice=""

func open():
	_mirror.open(g)
	_select(slot)
	_mirror.show_gear(g,_models,preview() if trying else worn)
	g.hud.queue_redraw()

func close():
	_mirror.close()

func _change(id:int):
	worn[slot]=id
	_stats=bonuses(worn)
	apply()
	g.refresh_gear()
	g.save_game()

func _make_or_wear():
	var id:=choice()
	if worn[slot]==id:return
	if owns(slot,id):
		notice="Надето • "+item_name(slot,id)
	else:
		var index:=2*slot+pattern
		if made[index]!=tier-1:
			notice="Сначала создай предыдущую ступень этого предмета."
			return
		var need:=missing()
		if need>=0:
			help_id=need
			return
		var recipe:=cost()
		for key in recipe:materials[key]-=recipe[key]
		made[index]=tier
		notice="Создано и надето • "+item_name(slot,id)
	_change(id)

func command(cmd:String)->bool:
	if g.page!="workshop" or not cmd.begins_with("gear_"):return false
	cmd=cmd.trim_suffix("_need")
	notice=""
	help_id=-1
	if cmd=="gear_back":
		g.close_gear()
		return true
	elif cmd in ["gear_slot0","gear_slot1","gear_slot2","gear_slot3"]:_select(int(cmd.right(1)))
	elif cmd in ["gear_line0","gear_line1"]:
		if pattern!=int(cmd.right(1)):
			pattern=int(cmd.right(1))
			trying=true
			tier=maxi(1,made[2*slot+pattern])
	elif cmd in ["gear_grade1","gear_grade2","gear_grade3"]:
		tier=int(cmd.right(1))
		trying=true
	elif cmd in ["gear_info0","gear_info1","gear_info2","gear_info3","gear_info4","gear_info5"]:
		help_id=int(cmd.right(1))
		g.hud.queue_redraw()
		return true
	elif cmd=="gear_compare":trying=not trying
	elif cmd=="gear_turn":_mirror.angle=(_mirror.angle+1)%8
	elif cmd=="gear_turn_back":_mirror.angle=(_mirror.angle+7)%8
	elif cmd=="gear_wear":
		trying=true
		_make_or_wear()
	elif cmd=="gear_remove" and worn[slot]>0:
		trying=false
		notice="Снято • "+item_name(slot,worn[slot])
		_change(0)
	elif cmd=="gear_previous":
		trying=true
		tier=maxi(1,tier-1)
	else:return true
	_mirror.show_gear(g,_models,preview() if trying else worn)
	g.hud.queue_redraw()
	return true

func draw(h):
	_panel.paint(h,self,_mirror.texture())
