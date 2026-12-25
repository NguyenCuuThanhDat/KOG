extends Control

const CLASSIC_SCENES: Array[String] = [
    "Ngày trước, ngươi từng là vua của một đế chế hùng mạnh. Nhưng chiến tranh đã thiêu rụi thành quách, tước đi ngai vàng và chia cắt những người lính cuối cùng.",
    "Giờ đây, ngươi chỉ còn một thanh kiếm, ngọn đuốc và lời thề không để tên tuổi vương quốc chìm vào quên lãng.",
    "Trong lòng núi, một hầm ngục cổ cất giấu của cải và những bí mật thất truyền. Ngươi bước vào bóng tối để tìm đồng minh, gom lại từng đồng vàng và dựng lại đế chế đã lụi tàn."
]

const ADVANCED_SCENES: Array[String] = [
    "Một thương nhân thần bí đã xuất hiện. Hắn lang thang trên khắp nẻo đường, từ phế tích hoang tàn đến những con dốc xa xôi. Có lẽ ngươi sẽ gặp hắn ở đâu đó phía trước...",
    "Vừa đi, hắn vừa huýt sáo một giai điệu lạ. Trên lưng hắn là những túi vàng, quân cờ và các bí kỹ có thể làm thay đổi số phận một đạo quân.",
    "Hãy bước tiếp và chuẩn bị sẵn tiền vàng. Khi gặp thương nhân lang thang, ngươi có thể đổi token lấy sức mạnh mới — nhưng mỗi lựa chọn sẽ theo đội quân đến hết hành trình."
]

var _app: Control
var _page: int = 0
var _narration: Label
var _next: Button
var _counter: Label
var _scenes: Array[String] = []
var _advanced := false

func setup(app: Control, game: GameManager) -> void:
    _app = app
    _advanced = game.advanced
    _scenes = ADVANCED_SCENES if _advanced else CLASSIC_SCENES

    var image := TextureRect.new()
    image.texture = preload("res://assets/story/mystic_merchant_road.png") if _advanced else preload("res://assets/story/fallen_king_dungeon.jpg")
    image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    image.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(image)
    image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var gradient := ColorRect.new()
    gradient.color = Color(0.04, 0.035, 0.05, 0.23)
    gradient.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(gradient)
    gradient.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var bottom := PanelContainer.new()
    bottom.anchor_left = 0.06
    bottom.anchor_right = 0.94
    bottom.anchor_top = 0.57
    bottom.anchor_bottom = 0.97
    bottom.offset_left = 0.0
    bottom.offset_right = 0.0
    bottom.offset_top = 0.0
    bottom.offset_bottom = 0.0
    bottom.add_theme_stylebox_override("panel", UIFactory.royal_frame(Color(0.08, 0.08, 0.11, 0.95), UIFactory.GOLD))
    add_child(bottom)
    UIFactory.royal_corners(bottom, 2.0)

    var margin := MarginContainer.new()
    for side in ["margin_left", "margin_right"]:
        margin.add_theme_constant_override(side, 28)
    for side in ["margin_top", "margin_bottom"]:
        margin.add_theme_constant_override(side, 22)
    bottom.add_child(margin)

    var body := VBoxContainer.new()
    body.add_theme_constant_override("separation", 11)
    margin.add_child(body)

    var head := HBoxContainer.new()
    body.add_child(head)

    var title := UIFactory.label("KHÚC DẠO ĐẦU · VỊ VUA LƯU VONG" if not _advanced else "KHÚC DẠO ĐẦU · THƯƠNG NHÂN THẦN BÍ", 26)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    head.add_child(title)

    _counter = UIFactory.label("1 / %d" % _scenes.size(), 18)
    head.add_child(_counter)
    UIFactory.royal_divider(body)

    _narration = UIFactory.label("", 21)
    _narration.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    _narration.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    _narration.size_flags_vertical = Control.SIZE_EXPAND_FILL
    body.add_child(_narration)

    var actions := HBoxContainer.new()
    actions.alignment = BoxContainer.ALIGNMENT_END
    actions.add_theme_constant_override("separation", 12)
    body.add_child(actions)

    var skip := UIFactory.button(actions, "BỎ QUA", func() -> void: _finish())
    skip.custom_minimum_size = Vector2(165, 54)
    _next = UIFactory.button(actions, "TIẾP THEO  ›", func() -> void: _advance())
    _next.custom_minimum_size = Vector2(220, 54)

    _update_page()
    bottom.modulate.a = 0.0
    var intro_tween := create_tween()
    intro_tween.tween_property(bottom, "modulate:a", 1.0, 0.45)

func _update_page() -> void:
    _narration.text = _scenes[_page]
    _counter.text = "%d / %d" % [_page + 1, _scenes.size()]
    _next.text = ("BƯỚC VÀO HẦM NGỤC" if not _advanced else "TIẾN LÊN PHÍA TRƯỚC") if _page == _scenes.size() - 1 else "TIẾP THEO  ›"
    _next.custom_minimum_size.x = 290.0 if _page == _scenes.size() - 1 else 220.0

func _advance() -> void:
    if _page >= _scenes.size() - 1:
        _finish()
    else:
        _page += 1
        if _app != null:
            var audio: MusicManager = _app.get("music") as MusicManager
            if audio != null:
                audio.play_sfx("page_turn")
        _update_page()

func _finish() -> void:
    _app.show_screen("battle")
