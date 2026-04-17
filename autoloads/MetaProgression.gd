extends Node

const SAVE_PATH = "user://meta.cfg"

var total_runs: int = 0
var best_wave: int = 0
var unlocked_towers: Array[String] = ["turret"]
var soul_shards: int = 0

func _ready() -> void:
	_load()

func record_run(victory: bool, waves_reched: int) -> void:
	total_runs += 1
	best_wave = max(best_wave, waves_reched)
	soul_shards += waves_reched + (10 if victory else 0)
	_save()

func unlock_tower(id: String) -> void:
	if id not in unlocked_towers:
		unlocked_towers.append(id)
		_save()

func _save() -> void:
	var cfg = ConfigFile.new()
	cfg.set_value("meta", "total_runs", total_runs)
	cfg.set_value("meta", "best_wave", best_wave)
	cfg.set_value("meta", "unlocked_towers", unlocked_towers)
	cfg.set_value("meta", "soul_shards", soul_shards)
	cfg.save(SAVE_PATH)

func _load() -> void:
	var cfg = ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	total_runs = cfg.get_value("meta", "total_runs", 0)
	best_wave  = cfg.get_value("meta", "best_wave", 0)
	unlocked_towers = cfg.get_value("meta", "unlocked_towers", ["turret"])
	soul_shards = cfg.get_value("meta", "soul_shards", 0)
