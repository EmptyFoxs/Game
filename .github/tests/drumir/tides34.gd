extends "terraces34.gd"
const Style=preload("res://delves/tides34.gd")

func sculpture():return Style.new()

func run():
	await catalogue("TIDES34",Style.W5,18)
