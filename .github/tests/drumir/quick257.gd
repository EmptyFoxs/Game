extends "shard257.gd"

func go():
	await start_eight(257,quick257)

func quick257(side:int):
	await pair257(side,side)
