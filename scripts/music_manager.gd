class_name MusicManager
extends Node

# Music streams are OGG/Vorbis instead of 16 kHz WAV. Keep each track
# looping and leave SFX independent, so short UI sounds cannot cut BGM off.
const TRACKS := {
    "menu": preload("res://assets/music/main_menu.ogg"),
    "early": preload("res://assets/music/levels_01_03.ogg"),
    "middle": preload("res://assets/music/levels_04_07.ogg"),
    "late": preload("res://assets/music/levels_08_09.ogg"),
    "boss": preload("res://assets/music/level_10.ogg"),
    "event_flood": preload("res://assets/music/event_flood.ogg"),
    "event_volcano": preload("res://assets/music/event_volcano.ogg"),
    "event_bounty": preload("res://assets/music/event_bounty.ogg"),
    "event_meteor": preload("res://assets/music/event_meteor.ogg")
}
const AUDIO_CONFIG := "user://kog_audio.cfg"
const SFX_ALIASES := {"win": "victory_fanfare", "lose": "defeat_sting"}
const SFX_POOL_SIZE := 5
var bgm: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
var current_track: String = ""
var music_percent: float = 85.0
var effects_percent: float = 85.0
var _recovery_clock: float = 0.0
var _requested_track: String = ""
var _sfx_cursor: int = 0

func _ready() -> void:
    _load_settings()
    bgm = AudioStreamPlayer.new()
    bgm.name = "BGM"
    bgm.bus = "Master"
    bgm.process_mode = Node.PROCESS_MODE_ALWAYS
    add_child(bgm)
    for i in range(SFX_POOL_SIZE):
        var player := AudioStreamPlayer.new()
        player.name = "SFX_%d" % i
        player.bus = "Master"
        player.process_mode = Node.PROCESS_MODE_ALWAYS
        add_child(player)
        sfx_players.append(player)
    _apply_volumes()
    bgm.finished.connect(_on_track_finished)

func _process(delta: float) -> void:
    if _requested_track == "" or music_percent <= 0.0 or bgm == null:
        return
    _recovery_clock += delta
    if _recovery_clock < 1.5:
        return
    _recovery_clock = 0.0
    if not bgm.playing and bgm.stream != null:
        bgm.play()
        if not bgm.playing:
            push_warning("KOG BGM failed to restart: " + _requested_track)

func _on_track_finished() -> void:
    if _requested_track != "" and music_percent > 0.0 and bgm.stream != null:
        bgm.play()

static func track_for_level(level: int) -> String:
    if level <= 3:
        return "early"
    if level <= 7:
        return "middle"
    if level <= 9:
        return "late"
    return "boss"

func play_track(track_name: String) -> void:
    if not TRACKS.has(track_name):
        push_warning("Unknown BGM track: " + track_name)
        return
    _requested_track = track_name
    if current_track == track_name and bgm.playing:
        return
    bgm.stop()
    var selected: AudioStream = TRACKS[track_name]
    # Each file is bundled and should play in a continuous loop.
    if selected is AudioStreamOggVorbis:
        (selected as AudioStreamOggVorbis).loop = true
    bgm.stream = selected
    current_track = track_name
    _apply_volumes()
    if music_percent > 0.0:
        bgm.play()
        if not bgm.playing:
            push_warning("BGM could not start: " + track_name)

func replay_current() -> void:
    var target: String = _requested_track if _requested_track != "" else "menu"
    current_track = ""
    play_track(target)

func play_sfx(name: String) -> void:
    if effects_percent <= 0.0 or sfx_players.is_empty():
        return
    var real_name: String = String(SFX_ALIASES.get(name, name))
    var path := "res://assets/sfx/%s.wav" % real_name
    if not ResourceLoader.exists(path):
        push_warning("Missing SFX file: " + path)
        return
    var player: AudioStreamPlayer = sfx_players[_sfx_cursor]
    _sfx_cursor = (_sfx_cursor + 1) % sfx_players.size()
    player.stop()
    player.stream = load(path)
    player.volume_db = linear_to_db(maxf(effects_percent / 100.0, 0.0001))
    player.play()

func set_music_volume(percent: float) -> void:
    music_percent = clampf(percent, 0.0, 100.0)
    _apply_volumes()
    if music_percent == 0.0:
        bgm.stop()
    elif _requested_track != "" and not bgm.playing:
        bgm.play()
    _save_settings()

func set_sfx_volume(percent: float) -> void:
    effects_percent = clampf(percent, 0.0, 100.0)
    _apply_volumes()
    _save_settings()

func _apply_volumes() -> void:
    if bgm != null:
        bgm.volume_db = linear_to_db(maxf(music_percent / 100.0, 0.0001))
    for player in sfx_players:
        player.volume_db = linear_to_db(maxf(effects_percent / 100.0, 0.0001))

func _load_settings() -> void:
    var config := ConfigFile.new()
    if config.load(AUDIO_CONFIG) == OK:
        music_percent = clampf(float(config.get_value("audio", "music", 85.0)), 0.0, 100.0)
        effects_percent = clampf(float(config.get_value("audio", "sfx", 85.0)), 0.0, 100.0)

func _save_settings() -> void:
    var config := ConfigFile.new()
    config.set_value("audio", "music", music_percent)
    config.set_value("audio", "sfx", effects_percent)
    config.save(AUDIO_CONFIG)

func diagnostics() -> String:
    if bgm == null:
        return "BGM chưa khởi tạo"
    var bus_idx: int = AudioServer.get_bus_index("Master")
    if bus_idx < 0:
        return "Master bus không tồn tại"
    var master: float = AudioServer.get_bus_volume_db(bus_idx)
    var muted: bool = AudioServer.is_bus_mute(bus_idx)
    var driver: String = AudioServer.get_driver_name()
    var device: String = AudioServer.get_output_device()
    var stream_state: String = "OK" if bgm.stream != null else "Không có stream"
    return "Track: %s | Playing: %s | Stream: %s\nBGM: %d%% · SFX: %d%% · Master: %.1f dB · Muted: %s\nDriver: %s · Device: %s" % [current_track, str(bgm.playing), stream_state, int(music_percent), int(effects_percent), master, str(muted), driver, device]
