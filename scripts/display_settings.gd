class_name DisplaySettings
extends RefCounted

const SAVE_FILE := "user://kog_display.cfg"
const RESOLUTIONS: Array[Vector2i] = [Vector2i(960, 640), Vector2i(1024, 768), Vector2i(1220, 820), Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1600, 900), Vector2i(1920, 1080)]

static func load_saved() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(SAVE_FILE) != OK:
        return
    var selected_size := Vector2i(int(cfg.get_value("display", "width", 1220)), int(cfg.get_value("display", "height", 820)))
    var full_screen := bool(cfg.get_value("display", "fullscreen", false))
    apply(selected_size, full_screen, false)

static func apply(selected_size: Vector2i, full_screen: bool, save: bool = true) -> void:
    if full_screen:
        DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
    else:
        DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
        var screen_size: Vector2i = DisplayServer.screen_get_size()
        var target_size := Vector2i(mini(selected_size.x, screen_size.x), mini(selected_size.y, screen_size.y))
        DisplayServer.window_set_size(target_size)
        DisplayServer.window_set_position((screen_size - target_size) / 2)
    if save:
        var cfg := ConfigFile.new()
        cfg.set_value("display", "width", selected_size.x)
        cfg.set_value("display", "height", selected_size.y)
        cfg.set_value("display", "fullscreen", full_screen)
        cfg.save(SAVE_FILE)

static func saved_size() -> Vector2i:
    var cfg := ConfigFile.new()
    if cfg.load(SAVE_FILE) == OK:
        return Vector2i(int(cfg.get_value("display", "width", 1220)), int(cfg.get_value("display", "height", 820)))
    return Vector2i(1220, 820)
