extends RefCounted
## Keeps the best score between sessions.

const PATH := "user://emberwing.cfg"


static func load_best() -> int:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) == OK:
		return int(cfg.get_value("scores", "best", 0))
	return 0


static func save_best(best: int) -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("scores", "best", best)
	cfg.save(PATH)
