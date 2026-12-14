extends RefCounted


static func choose(distance):
	return (2 if distance > 0 else 1) if abs(distance) > 128 else [4, 5, 5, 6, 7].pick_random()
