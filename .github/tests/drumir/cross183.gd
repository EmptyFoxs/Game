extends "quick182.gd"

# Only the opening of 182 is seeded. Leave the merchant, sail across the
# western channel, save mid-passage and walk into South Castle via its gate.
func debt182(side:int):
	await super.debt182(side)
	await voyage183(side)
