extends RefCounted

# Saved item IDs are 1..3 for Sunrise, 4..6 for Moonlight, 7..9 for Tide.
# The forge keeps the patterns already crafted, including lower ranks.
const MATERIALS:=["Руда","Древесина","Шкуры","Лён","Кристалл","Эссенция"]
const PEARL:=6 # Only a recipe and display key. Trading still uses six materials.
const SLOTS:=["Оружие","Доспех","Венец","Плащ"]
const LINES:=["Рассвет","Сумерки","Прилив"]
const TITLES:=[["Рассвета","Сумерек","Прилива"],["Зари","Ночи","Рифа"],["Авроры","Луны","Глубин"],["Искр","Туманов","Бриза"]]
const WEAPON:=["Меч","Посох","Рапира"]
const RANKS:=["","I","II","III"]
const LABELS:=["Урон","Защита","Здоровье","Бег"]
const PARTS:=[[0,1],[1,0],[2,0],[0,2],[0,3],[2,1],[3,2],[3,1],
	[0,PEARL],[2,PEARL],[1,PEARL],[3,PEARL]]
# Values are additive percentages, except for HP. Two matching pieces grant
# an extra 2%, four grant 4%. The patterns may be mixed.
const BONUS:=[
	[20,0,0,0],[13,0,28,0],
	[4,8,0,0],[0,12,42,0],
	[7,0,20,0],[0,6,40,0],
	[3,0,0,15],[0,4,10,7],
	[16,0,0,4],[0,9,16,3],[4,2,26,3],[0,0,12,12]]
const SET_STAT:=[0,1,3]
var g
var materials:Array=[2,1,0,0,0,0]
var pearls:=0
var made:Array=[0,0,0,0,0,0,0,0,0,0,0,0]
var worn:Array=[0,0,0,0]
var slot:=0
var pattern:=0
var tier:=1
var notice:=""
var trying:=true
var help_id:=-1
var _stats:Array=[0,0,0,0]
var _models=preload("res://workshop/outfit.gd").new()
var temper=preload("res://workshop/temper.gd").new()
var runes=preload("res://workshop/runes.gd").new()
var _mirror=preload("res://workshop/fitting.gd").new()
var _panel=preload("res://workshop/bench.gd").new()

func fresh():
	close()
	temper.fresh()
	runes.fresh()
	materials=[2,1,0,0,0,0]
	pearls=0
	made.fill(0)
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
	pearls=maxi(0,int(cfg.get_value("workshop","pearls",0)))
	for i in made.size():made[i]=clampi(int(cfg.get_value("workshop","made%d"%i,0)),0,3)
	for i in 4:
		var id:=int(cfg.get_value("workshop","equip%d"%i,0))
		if owns(i,id):worn[i]=id
	temper.read_save(cfg,self)
	runes.read_save(cfg)
	_stats=bonuses(worn)

func write(cfg):
	temper.write(cfg)
	runes.write(cfg)
	for i in 6:cfg.set_value("workshop","stock%d"%i,materials[i])
	cfg.set_value("workshop","pearls",pearls)
	for i in made.size():cfg.set_value("workshop","made%d"%i,made[i])
	for i in 4:cfg.set_value("workshop","equip%d"%i,worn[i])

func health()->int:return _stats[2]
func power()->float:return _stats[0]*.01
func armor()->float:return _stats[1]*.01
func speed()->float:return _stats[3]*.01
func sailing()->float:
	var tide:=0
	for id in worn:
		if id>6:tide+=1
	return .10*floori(tide*.5)

# The source (chest, quest, guardian) saves the item and its consumed state together.
func add_pearl(n:int):
	if n>0:pearls+=mini(n,9223372036854775807-pearls)

func stock(key:int)->int:return pearls if key==PEARL else materials[key]
func label(key:int)->String:return "Жемчуг" if key==PEARL else MATERIALS[key]

# Keep indices 0..7 of the original workshop save exactly as they were.
func design(place:int,style:int)->int:return 8+place if style==2 else 2*place+style

func bonuses(items:Array)->Array:
	var out:=[0,0,0,0]
	var counts:=pairs(items)
	for i in 4:
		var id:int=items[i]
		if id==0:continue
		var piece:Array=BONUS[design(i,line(id))]
		var scale:float=[0.,.42,.71,1.][rank_of(id)]
		var code:=design(i,line(id))*3+rank_of(id)-1
		var extra:Array=temper.bonus(rank_of(id),temper.cuts[code],temper.best[code])
		for j in 4:out[j]+=roundi(piece[j]*scale)+extra[j]
	for p in LINES.size():
		if counts[p]>=2:out[SET_STAT[p]]+=2
		if counts[p]==4:out[SET_STAT[p]]+=2
	return out

func pairs(items:Array)->Array:
	var counts:=[0,0,0]
	for id in items:
		if id>0:counts[line(id)]+=1
	return counts

func line(id:int)->int:return int(id>3)+int(id>6)
func rank_of(id:int)->int:return id-3*line(id)
func choice()->int:return 3*pattern+tier

func item_name(place:int,id:int)->String:
	if id==0:return "Не надето"
	var name:String=WEAPON[g.build.job] if place==0 else SLOTS[place]
	return "%s %s  %s"%[name,TITLES[place][line(id)],RANKS[rank_of(id)]]

func owns(place:int,id:int)->bool:
	return id>0 and id<=9 and made[design(place,line(id))]>=rank_of(id)

func preview()->Array:
	var items:=worn.duplicate()
	items[slot]=choice()
	return items

func cost()->Dictionary:
	return temper.raw(self,slot,pattern,tier,false)

func missing()->int:
	var price:=cost()
	for key in price:
		if stock(key)<price[key]:return key
	return -1

func apply():
	if not is_instance_valid(g.hero) or g.hero._job<0:return
	g.hero.outfit(g.build.race,g.build.job,g.build.dye)
	_models.dress(g.hero,worn)
	g.life.dress(g.hero)
	g.relics.dress(g.hero)
	g.display16.lighting.gear.apply(g,g.detail_quality()==2)

# Called just after Actor.outfit(draft.*) on character creation.
# The equipped pieces remain in the saved game if creation is cancelled.
func clear_preview():
	if is_instance_valid(g.hero):_models.dress(g.hero,[0,0,0,0])
	g.life.dress(g.hero,true)
	g.relics.dress(g.hero,true)

func _select(place:int):
	trying=true
	slot=place
	pattern=line(worn[slot])
	tier=maxi(1,rank_of(worn[slot]))
	_mirror.angle=4 if slot==3 else 0
	help_id=-1
	notice=""

func open():
	g.visible=false
	_mirror.open(g)
	_select(slot)
	_mirror.show_gear(g,_models,preview() if trying else worn)
	g.hud.queue_redraw()

func close():
	temper.close()
	_mirror.close()

func _change(id:int):
	# Removing the weapon must not bypass the rune's combat lock.
	if slot==0 and runes.active>=0 and (rank_of(id)>=2)!=(rank_of(worn[0])>=2):
		var lock:String=runes.blocked(self)
		if lock!="":
			notice=lock
			return
	worn[slot]=id
	_stats=bonuses(worn)
	apply()
	g.refresh_gear()
	g.save_game()

func _make_or_wear():
	var id:=choice()
	if worn[slot]==id:return
	if not owns(slot,id):
		if made[design(slot,pattern)]!=tier-1:
			notice="Сначала создай предыдущую ступень этого предмета."
		else:temper.begin(self)
		return
	notice="Надето • "+item_name(slot,id)
	_change(id)

func command(cmd:String)->bool:
	if g.page!="workshop" or not cmd.begins_with("gear_"):return false
	if temper.opened:
		temper.command(self,cmd)
		g.hud.zones.clear()
		g.hud.queue_redraw()
		return true
	cmd=cmd.trim_suffix("_need")
	notice=""
	help_id=-1
	if cmd=="gear_back":
		g.close_gear()
		return true
	elif cmd in ["gear_slot0","gear_slot1","gear_slot2","gear_slot3"]:_select(int(cmd.right(1)))
	elif cmd in ["gear_line0","gear_line1","gear_line2"]:
		if pattern!=int(cmd.right(1)):
			pattern=int(cmd.right(1))
			trying=true
			tier=maxi(1,made[design(slot,pattern)])
	elif cmd in ["gear_grade1","gear_grade2","gear_grade3"]:
		tier=int(cmd.right(1))
		trying=true
	elif cmd in ["gear_info0","gear_info1","gear_info2","gear_info3","gear_info4","gear_info5","gear_info6"]:
		help_id=int(cmd.right(1))
		g.hud.queue_redraw()
		return true
	elif cmd=="gear_compare":trying=not trying
	elif cmd=="gear_turn":_mirror.angle=(_mirror.angle+1)%8
	elif cmd=="gear_turn_back":_mirror.angle=(_mirror.angle+7)%8
	elif cmd=="gear_runes":runes.open(self)
	elif cmd=="gear_forge" and (owns(slot,choice()) or tier==made[design(slot,pattern)]+1):temper.begin(self)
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
	if temper.opened:
		temper.paint(h,self)
		return
	_panel.paint(h,self,_mirror.texture())
