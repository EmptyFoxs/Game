extends "debt182.gd"

# Follow both routes from Mira through Copper Bay without re-seeding 182.
func debt182(side:int):
	await super.debt182(side)
	await voyage183(side)
