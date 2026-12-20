extends RefCounted

const RACES := ["Человек", "Высший эльф", "Гном"]
const JOBS := ["Страж", "Чернокнижник", "Дуэлянт"]
const LABELS := ["Сила", "Интеллект", "Ловкость", "Дух", "Телосложение"]
const DYES := ["Багрянец", "Лазурь", "Изумруд"]
const NAMES := [
	["Гарт", "Альрик", "Ива", "Рейнар", "Сивен", "Эрна", "Торрен", "Рада"],
	["Арен", "Илиэн", "Лаэра", "Тарис", "Асвей", "Саэль", "Тирена", "Веллир"],
	["Гран", "Рунна", "Борек", "Зорин", "Хельда", "Гримвар", "Финна", "Дарг"]
]
const BUDGET := 25
const MAX_NAME := 14
const BUILDS := [[10, 1, 3, 2, 9], [3, 11, 0, 6, 5], [7, 1, 10, 2, 5]]
var race := 1
var job := 1
var stats := [0, 0, 0, 0, 0]
var dye := 0
var hero_name := "Арен"

func left() -> int:
	var points := BUDGET
	for value in stats:
		points -= value
	return points

func preset():
	stats = BUILDS[job].duplicate()

func reset():
	stats.fill(0)

func adjust(i:int, delta:int):
	if i >= 0 and i < stats.size():
		stats[i] += clampi(delta, -stats[i], left())

func clean_name(value:String) -> String:
	var clean := ""
	for ch in value.strip_edges():
		var n := ch.unicode_at(0)
		if n >= 32 and n != 127 and (n < 0x200b or n > 0x206f) and n != 0xfeff:
			clean += ch
	return clean.left(MAX_NAME).strip_edges()

func valid() -> bool:
	if race < 0 or race >= RACES.size() or job < 0 or job >= JOBS.size() or dye < 0 or dye >= DYES.size():
		return false
	if stats.size() != LABELS.size() or clean_name(hero_name).is_empty():
		return false
	for points in stats:
		if typeof(points) != TYPE_INT or points < 0 or points > BUDGET:
			return false
	return left() == 0

func roll_name():
	var names := []
	names.assign(NAMES[race])
	names.erase(hero_name)
	hero_name = names.pick_random()

func health() -> float:
	return 100.0 + stats[4]*10 + (25 if race==2 else 0) + (30 if job==0 else 0)

func mana() -> float:
	return 35.0 + stats[1]*4 + (25 if race==1 else 0)

func damage(magic:bool) -> float:
	return (1.05 if race==0 else 1.0) * (1.0 + .04*stats[1 if magic else 0])

func attack_speed() -> float:
	return (1.2 if job==2 else 1.0) * (1.0 + .01*stats[2])

func pace() -> float:
	return 1.0 + .01*stats[2]

func write(cfg:ConfigFile):
	cfg.set_value("hero", "name", hero_name)
	cfg.set_value("hero", "race", race)
	cfg.set_value("hero", "class", job)
	cfg.set_value("hero", "stats", stats)
	cfg.set_value("hero", "dye", dye)

func read_save(cfg:ConfigFile) -> bool:
	if not cfg.has_section("hero"):
		return false
	var points = cfg.get_value("hero", "stats", [])
	if not points is Array: return false
	stats = points.duplicate()
	race = int(cfg.get_value("hero","race",-1))
	job = int(cfg.get_value("hero","class",-1))
	dye = int(cfg.get_value("hero","dye",-1))
	hero_name = clean_name(str(cfg.get_value("hero","name","")))
	return valid()
