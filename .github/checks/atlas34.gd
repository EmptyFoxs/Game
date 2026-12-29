extends SceneTree
# Inventory only. Rendering, path, interaction and performance tests are separate.
# From Game after Godot import
# godot --headless --path drumir-src --script "$PWD/.github/checks/atlas34.gd"
# Append -- --write to refresh the checked-in file after reviewing data changes.

const Geo = preload("res://wild/geo.gd")
const Book = preload("res://journey/region_book.gd")
const Sources = preload("res://journey/sources.gd")
const Locations = preload("res://journey/locations.gd")
const Places = preload("res://wild/places.gd")
const Ranges = preload("res://wild/packs/ranges.gd")
const Plans = preload("res://districts/plans.gd")
const Wards = preload("res://districts/wards.gd")
const Rooms = preload("res://districts/rooms.gd")
const Styles = preload("res://districts/patterns.gd")
const Chronicle = preload("res://districts/chronicle.gd")
const Strata = preload("res://delves/strata.gd")
const Vault = preload("res://delves/vaults.gd")
const Art = preload("res://delves/landmarks.gd")
const Bells = preload("res://belfry29/halls.gd")
const TARGET = "../docs/drumir-0.34/Atlas34.json"
const REGIONS = 36

var errors: Array[String] = []

func check(ok: bool, label: String):
	if not ok:
		errors.append(label)

func tables():
	var columns := {
		"names": Geo.NAMES, "cells": Geo.CELLS, "biomes": Geo.BIOMES,
		"land": Book.LAND, "areas": Sources.AREAS, "exterior": Places.PLANS,
		"districts": Wards.LIST, "plans": Plans.PLANS, "styles": Styles.STYLES,
		"monuments": Chronicle.PLACES, "underground": Ranges.UNDERGROUND,
		"dungeons": Strata.BOOK, "landmarks": Art.CRAFT, "vaults": Vault.BOOK
	}
	for column in columns:
		check(columns[column].size() == REGIONS, "%s needs %d rows" % [column, REGIONS])
	check(Bells.NAMES.size() == Bells.STATIONS.size() and Bells.NAMES.size() == Bells.LAYOUT.size() and Bells.NAMES.size() == Bells.HALF.size(), "belfry floors")
	check(Geo.PORT_END - Geo.PORT_START == Geo.RADIUS.size(), "port coastlines")
	check(Vault.ID > Strata.LAYOUTS, "vault overlaps replay layouts")
	for kind in Plans.FRONTS:
		check(Wards.SIZE.has(kind) and Wards.LABEL.has(kind), "front " + kind)
	for kind in Locations.ROOMS:
		check(Rooms.PLANS.has(kind) and Wards.HOST.has(kind) and kind in Plans.FRONTS, "interior " + kind)

func inventory() -> Dictionary:
	var geo := Geo.new()
	var regions := []
	var biomes := {}
	var themes := {}
	var rules := {}
	var totals := {
		"regions": REGIONS, "ports": 0, "districts": Wards.LIST.size(),
		"front_slots": 0, "exterior_plan_slots": 0,
		"interior_combinations": REGIONS * Locations.ROOMS.size(),
		"dungeons": Strata.BOOK.size(), "base_floors": 0, "vaults": Vault.BOOK.size(),
		"corridor_plans": Strata.PLANS.size(), "replay_layouts_per_floor": Strata.LAYOUTS,
		"belfry_maps": Bells.NAMES.size(), "memory_walks": Sources.WALKS.size()
	}
	for i in REGIONS:
		var name_tag := "%d %s / " % [i, Geo.NAMES[i]]
		var biome: int = Geo.BIOMES[i]
		var ward: Array = Wards.LIST[i]
		var plan: Array = Plans.PLANS[i]
		var style: Array = Styles.STYLES[i]
		var dungeon: Array = Strata.BOOK[i]
		var vault: Array = Vault.BOOK[i]
		var art: Array = Art.CRAFT[i]
		check(Sources.AREAS[i].id == i, name_tag + "area ID")
		check(biome >= 0 and biome < Geo.COLORS.size(), name_tag + "biome")
		check(ward.size() >= 4 and plan.size() >= 6 and style.size() >= 5, name_tag + "district fields")
		check(dungeon.size() == 3 and vault.size() == 6 and art.size() == 3, name_tag + "dungeon fields")
		if not errors.is_empty():return {}
		var fronts: int = plan[5].size()
		var exterior: PackedStringArray = Places.PLANS[i].split(" ")
		check(fronts == Plans.FRONTS.size(), name_tag + "front slots")
		check(not exterior.is_empty() and exterior.size() <= Places.SITES.size(), name_tag + "exterior slots")
		for kind in exterior:
			check(Places.RADIUS.has(kind), name_tag + "exterior object " + kind)
		var titles: PackedStringArray = dungeon[1].split("|")
		var layers: PackedStringArray = dungeon[2].split(" ")
		var residents: PackedStringArray = Ranges.UNDERGROUND[i].split(" ")
		var rule := Vault.rule(i)
		check(titles.size() == layers.size() and titles.size() + 1 == residents.size(), name_tag + "floor data")
		check(rule >= 0 and rule < Book.RULES.size(), name_tag + "rule")
		check(Strata.PALETTE.has(vault[1]), name_tag + "vault theme")
		if not errors.is_empty():return {}
		var floors := []
		for j in titles.size():
			check(not titles[j].is_empty() and Strata.PALETTE.has(layers[j]), name_tag + "floor %d" % j)
			themes[layers[j]] = true
			floors.append({"id": j, "name": titles[j], "theme": layers[j], "resident": residents[j]})
		biomes[biome] = true
		rules[rule] = true
		totals.ports += int(geo.port(i))
		totals.base_floors += floors.size()
		totals.front_slots += fronts
		totals.exterior_plan_slots += exterior.size()
		regions.append({
			"id": i, "name": Geo.NAMES[i], "type": Sources.AREAS[i].kind,
			"land": Book.LAND[i], "biome": biome, "port": geo.port(i),
			"cell": [Geo.CELLS[i].x, Geo.CELLS[i].y],
			"district": ward[0], "district_terrain": ward[3], "ensemble": plan[0],
			"architecture": style[0], "skyline": style[4], "monument": Chronicle.PLACES[i][0],
			"front_slots": fronts, "exterior_plan_slots": exterior.size(), "exterior_plan": exterior,
			"dungeon": dungeon[0], "arch": art[1], "landmark": art[2], "floors": floors,
			"vault": {"name": vault[0], "theme": vault[1], "rule_id": rule,
				"rule": Book.RULES[rule], "resident": residents[-1], "relic": vault[5]}
		})
	totals.biomes = biomes.size()
	totals.floor_themes = themes.size()
	totals.vault_rules = rules.size()
	totals.replay_floors = totals.base_floors * Strata.LAYOUTS
	totals.route_configurations = totals.base_floors + totals.replay_floors + totals.vaults
	check(biomes.size() == Geo.COLORS.size(), "unused biome")
	check(rules.size() == Book.RULES.size(), "unused vault objective")
	return {
		"scope": "Состав мира из игровых справочников. Числа обозначают позиции в планах и варианты прохождения. Качество графики проверяется отдельно.",
		"totals": totals, "regions": regions, "front_keys": Plans.FRONTS,
		"room_keys": Locations.ROOMS, "belfry_maps": Bells.NAMES,
		"memory_walks": Sources.WALKS.map(func(w):return w.name)
	}

func _initialize():
	var args := OS.get_cmdline_user_args()
	var write := args.size() == 1 and args[0] == "--write"
	check(write or args.is_empty(), "expected no arguments or -- --write")
	tables()
	var atlas := inventory() if errors.is_empty() else {}
	if not errors.is_empty():
		for problem in errors:push_error("ATLAS34 " + problem)
		quit(1)
		return
	var path := ProjectSettings.globalize_path("res://").path_join(TARGET).simplify_path()
	var expected := JSON.stringify(atlas, "  ", false) + "\n"
	if write:
		var output := FileAccess.open(path, FileAccess.WRITE)
		if not output:
			push_error("ATLAS34 cannot write " + path)
			quit(1)
			return
		output.store_string(expected)
		output.close()
	if not FileAccess.file_exists(path) or FileAccess.get_file_as_string(path) != expected:
		push_error("ATLAS34 missing or stale " + path + " — review changes and run with -- --write")
		quit(1)
		return
	print("ATLAS34 ", "written " if write else "verified ", JSON.stringify(atlas.totals))
	quit(0)
