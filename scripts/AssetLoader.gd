extends RefCounted


static func optional(path):
	return load(path) if ResourceLoader.exists(path) else null
