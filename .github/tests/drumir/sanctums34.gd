extends "terraces34.gd"
const Sanctums=preload("res://delves/sanctums34.gd")

func sculpture():return Sanctums.new()

func run():
	await catalogue("SANCTUMS34",Sanctums.W4,21)
