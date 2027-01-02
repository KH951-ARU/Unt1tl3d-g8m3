extends Node

signal settings_changed

const SAVE_PATH := "user://settings.cfg"

var mouse_sensitivity: float = 0.0025
var flight_sensitivity: float = 0.0020
var invert_flight_y: bool = false
var base_fov: float = 75.0
var master_volume: float = 0.8
var sfx_volume: float = 0.85
var music_volume: float = 0.7
var fullscreen: bool = false


func _ready() -> void:
	load_settings()
	apply_settings()


func apply_settings() -> void:
	_set_bus_volume("Master", master_volume)
	_set_bus_volume("SFX", sfx_volume)
	_set_bus_volume("Music", music_volume)

	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

	settings_changed.emit()


func _set_bus_volume(bus_name: String, linear_val: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx != -1:
		AudioServer.set_bus_volume_db(idx, linear_to_db(clampf(linear_val, 0.0001, 1.0)))
		AudioServer.set_bus_mute(idx, linear_val <= 0.001)


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("controls", "mouse_sensitivity", mouse_sensitivity)
	cfg.set_value("controls", "flight_sensitivity", flight_sensitivity)
	cfg.set_value("controls", "invert_flight_y", invert_flight_y)
	cfg.set_value("video", "base_fov", base_fov)
	cfg.set_value("video", "fullscreen", fullscreen)
	cfg.set_value("audio", "master_volume", master_volume)
	cfg.set_value("audio", "sfx_volume", sfx_volume)
	cfg.set_value("audio", "music_volume", music_volume)
	cfg.save(SAVE_PATH)


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	mouse_sensitivity = cfg.get_value("controls", "mouse_sensitivity", mouse_sensitivity)
	flight_sensitivity = cfg.get_value("controls", "flight_sensitivity", flight_sensitivity)
	invert_flight_y = cfg.get_value("controls", "invert_flight_y", invert_flight_y)
	base_fov = cfg.get_value("video", "base_fov", base_fov)
	fullscreen = cfg.get_value("video", "fullscreen", fullscreen)
	master_volume = cfg.get_value("audio", "master_volume", master_volume)
	sfx_volume = cfg.get_value("audio", "sfx_volume", sfx_volume)
	music_volume = cfg.get_value("audio", "music_volume", music_volume)
