extends Control

var music: MusicManager
var manager: GameManager
var transition_layer: ColorRect
var transition_tween: Tween
var transition_busy := false
var current_screen: Control
var _classic_briefing_pending := false
var result_victory := false
var result_text := ""
var best_level := 0
var run_count := 0
const SAVE_PATH := "user://rogue_chess_history.json"

func _ready() -> void:
    DisplaySettings.load_saved()
    music = MusicManager.new()
    music.name = "MusicManager"
    add_child(music)
    manager = GameManager.new()
    manager.name = "GameManager"
    add_child(manager)
    manager.battle_ended.connect(_on_battle_ended)
    manager.sfx_requested.connect(func(sound: String): music.play_sfx(sound))
    _load_history()
    show_screen("welcome")

func show_screen(name: String) -> void:
    if transition_busy:
        return
    if current_screen == null:
        _swap_screen(name)
        return
    transition_busy = true
    _ensure_transition()
    transition_layer.color.a = 0.0
    transition_layer.show()
    transition_tween = create_tween()
    transition_tween.tween_property(transition_layer, "color:a", 1.0, 0.18)
    transition_tween.tween_callback(func(): _swap_screen(name))
    transition_tween.tween_property(transition_layer, "color:a", 0.0, 0.25)
    transition_tween.tween_callback(func():
        transition_busy = false
        transition_layer.hide()
    )

func _ensure_transition() -> void:
    if is_instance_valid(transition_layer):
        return
    transition_layer = ColorRect.new()
    transition_layer.color = Color(0.04, 0.055, 0.09, 0.0)
    transition_layer.mouse_filter = Control.MOUSE_FILTER_STOP
    transition_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(transition_layer)
    transition_layer.hide()

func _swap_screen(name: String) -> void:
    if is_instance_valid(current_screen):
        current_screen.queue_free()
    var paths := {
        "menu": "res://scenes/main_menu.tscn",
        "welcome": "res://scenes/welcome.tscn",
        "tutorial": "res://scenes/tutorial.tscn",
        "story": "res://scenes/story_intro.tscn",
        "modes": "res://scenes/mode_select.tscn",
        "battle": "res://scenes/battle.tscn",
        "result": "res://scenes/result.tscn",
        "bounty_audit": "res://scenes/bounty_audit.tscn",
        "preparation": "res://scenes/preparation.tscn",
        "merchant": "res://scenes/merchant.tscn",
        "merchant_hub": "res://scenes/merchant_hub.tscn",
        "history": "res://scenes/history.tscn",
        "settings": "res://scenes/settings.tscn"
    }
    current_screen = load(paths[name]).instantiate() as Control
    current_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(current_screen)
    current_screen.setup(self, manager)
    _sync_music(name)
    if name == "battle" and _classic_briefing_pending:
        _classic_briefing_pending = false
        current_screen.call_deferred("show_first_level_briefing")
    if music != null and name != "battle": music.play_sfx("click")
    if is_instance_valid(transition_layer):
        move_child(transition_layer, get_child_count() - 1)

func _sync_music(screen_name: String) -> void:
    if screen_name == "battle" or screen_name == "preparation" or screen_name == "merchant" or screen_name == "merchant_hub":
        var song := MusicManager.track_for_level(manager.level)
        if screen_name == "battle" and manager.events.kind != "":
            song = "event_" + manager.events.kind
        music.play_track(song)
    elif screen_name == "menu" or screen_name == "modes" or screen_name == "history" or screen_name == "settings" or screen_name == "welcome" or screen_name == "tutorial":
        music.play_track("menu")
    elif screen_name == "story":
        music.play_track("early")
    elif screen_name == "bounty_audit" or screen_name == "result":
        music.play_track(MusicManager.track_for_level(manager.level))
    # Event music is restricted to the battle scene.

func show_tutorial() -> void:
    show_screen("tutorial")

func start_classic() -> void:
    manager.reset_game(false)
    _classic_briefing_pending = true
    show_screen("story")

func start_advanced() -> void:
    _classic_briefing_pending = false
    manager.reset_game(true)
    show_screen("story")

func start_familiarization(stage: int, is_advanced: bool, difficulty: int, enable_event: bool = false, selected_event: String = "random") -> void:
    _classic_briefing_pending = false
    manager.start_familiarization(stage, is_advanced, difficulty, enable_event, selected_event)
    show_screen("merchant_hub")

func start_test_level(is_advanced: bool, stage: int) -> void:
    manager.start_debug_level(is_advanced, stage)
    show_screen("battle")

func _on_battle_ended(victory: bool, reason: String) -> void:
    result_victory = victory
    result_text = reason
    if manager.debug_run:
        _show_battle_summary()
        return # Test runs do not overwrite records or count towards history.
    best_level = maxi(best_level, manager.level)
    if not victory or manager.level == 10:
        run_count += 1
    if victory and manager.advanced:
        manager.roll_merchant()
    _save_history()
    _show_battle_summary()

func _show_battle_summary() -> void:
    if manager.events != null and manager.events.kind == "bounty" and manager.events.audit_text != "":
        show_screen("bounty_audit")
    else:
        show_screen("result")

func continue_after_win() -> void:
    if manager.level >= 10:
        if manager.advanced:
            show_screen("merchant_hub")
        else:
            show_screen("menu")
        return
    manager.enter_preparation()
    if manager.advanced:
        show_screen("merchant_hub")
    else:
        show_screen("preparation")

func _load_history() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        return
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file == null:
        return
    var data = JSON.parse_string(file.get_as_text())
    if data is Dictionary:
        best_level = int(data.get("highest_level_reached", 0))
        run_count = int(data.get("completed_runs", 0))

func _save_history() -> void:
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file == null:
        push_error("Cannot save history")
        return
    file.store_string(JSON.stringify({"highest_level_reached": best_level, "completed_runs": run_count}, "  "))
