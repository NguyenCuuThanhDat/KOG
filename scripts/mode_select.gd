extends Control

var _practice_overlay: ColorRect

func setup(app: Control, _game: GameManager) -> void:
    UIFactory.background(self)
    var col := UIFactory.center_column(self, 660.0)
    col.add_child(UIFactory.label("CHỌN HÀNH TRÌNH", 32))
    col.add_child(UIFactory.label("Mỗi quyết định đều có giá của nó.", 16))
    col.add_child(HSeparator.new())
    UIFactory.button(col, "CƠ BẢN · 10 MÀN", func(): app.start_classic())
    UIFactory.button(col, "NÂNG CAO · THƯƠNG NHÂN", func(): app.start_advanced())
    UIFactory.button(col, "VÔ TẬN · SẮP RA MẮT", func(): pass, false)
    col.add_child(HSeparator.new())
    var familiar := UIFactory.button(col, "LÀM QUEN CƠ CHẾ · TÙY CHỈNH TRẬN", func(): _open_practice(app))
    familiar.tooltip_text = "Chọn màn, chế độ, mức AI rồi thử nâng cấp, mua quân và chiến đấu. Không ghi kỷ lục."
    UIFactory.button(col, "TRỞ VỀ SẢNH", func(): app.show_screen("menu"))

func _open_practice(app: Control) -> void:
    if is_instance_valid(_practice_overlay):
        _practice_overlay.queue_free()

    _practice_overlay = ColorRect.new()
    _practice_overlay.color = Color(0, 0, 0, 0.68)
    _practice_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _practice_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    add_child(_practice_overlay)

    var stage := UIFactory.fit_stage(_practice_overlay, Vector2(900, 710), 12.0)
    var shell := Control.new()
    shell.position = Vector2(10, 10)
    shell.size = Vector2(880, 690)
    stage.add_child(shell)

    var panel := PanelContainer.new()
    panel.position = Vector2(10, 10)
    panel.size = Vector2(860, 670)
    panel.add_theme_stylebox_override("panel", _practice_panel_style())
    shell.add_child(panel)
    UIFactory.royal_corners(panel, 2.0)
    _add_practice_corner(shell, Vector2(0, 0), "◈")
    _add_practice_corner(shell, Vector2(848, 0), "◈")
    _add_practice_corner(shell, Vector2(0, 658), "◈")
    _add_practice_corner(shell, Vector2(848, 658), "◈")

    var margin := MarginContainer.new()
    margin.add_theme_constant_override("margin_left", 28)
    margin.add_theme_constant_override("margin_right", 28)
    margin.add_theme_constant_override("margin_top", 22)
    margin.add_theme_constant_override("margin_bottom", 20)
    panel.add_child(margin)

    var root := VBoxContainer.new()
    root.add_theme_constant_override("separation", 11)
    margin.add_child(root)

    var header := HBoxContainer.new()
    header.add_theme_constant_override("separation", 16)
    root.add_child(header)

    var title_box := VBoxContainer.new()
    title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    title_box.add_theme_constant_override("separation", 6)
    header.add_child(title_box)

    var title := UIFactory.label("LÀM QUEN CƠ CHẾ", 30)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    title_box.add_child(title)

    var subtitle := UIFactory.label("Thiết lập một trận luyện tập hoàn chỉnh trước khi vào chiến trường.", 15)
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    subtitle.add_theme_color_override("font_color", UIFactory.MUTED)
    title_box.add_child(subtitle)

    var close_btn := Button.new()
    close_btn.text = "✕"
    close_btn.custom_minimum_size = Vector2(52, 52)
    close_btn.focus_mode = Control.FOCUS_NONE
    _style_action_button(close_btn, true)
    close_btn.pressed.connect(_close_practice)
    header.add_child(close_btn)

    root.add_child(_ornament_line())

    var body := HBoxContainer.new()
    body.add_theme_constant_override("separation", 22)
    body.size_flags_vertical = Control.SIZE_EXPAND_FILL
    root.add_child(body)

    var left := VBoxContainer.new()
    left.custom_minimum_size = Vector2(230, 0)
    left.add_theme_constant_override("separation", 14)
    body.add_child(left)

    var emblem := TextureRect.new()
    emblem.texture = preload("res://assets/branding/kog_icon_royal.png")
    emblem.custom_minimum_size = Vector2(104, 104)
    emblem.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
    emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    emblem.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    left.add_child(emblem)

    var info_panel := PanelContainer.new()
    info_panel.add_theme_stylebox_override("panel", UIFactory.royal_frame(Color("221f23")))
    left.add_child(info_panel)
    var info_margin := MarginContainer.new()
    info_margin.add_theme_constant_override("margin_left", 14)
    info_margin.add_theme_constant_override("margin_right", 14)
    info_margin.add_theme_constant_override("margin_top", 14)
    info_margin.add_theme_constant_override("margin_bottom", 14)
    info_panel.add_child(info_margin)
    var info_text := UIFactory.label("• Tùy chỉnh màn chơi, chế độ và độ khó AI.\n• Sau khi bắt đầu, bạn sẽ lần lượt vào Thương nhân, Mua quân rồi mới vào ván đã custom.\n• Ngân sách thử: 500 token.\n• Mỗi loại quân chỉ được chọn duy nhất một nhánh nâng cấp.", 15)
    info_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    info_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    info_margin.add_child(info_text)

    var right := VBoxContainer.new()
    right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    right.add_theme_constant_override("separation", 9)
    body.add_child(right)

    var stage_picker := _build_picker_row(right, "MÀN CHƠI", [
        ["Màn 1 / 10", 1], ["Màn 2 / 10", 2], ["Màn 3 / 10", 3], ["Màn 4 / 10", 4], ["Màn 5 / 10", 5],
        ["Màn 6 / 10", 6], ["Màn 7 / 10", 7], ["Màn 8 / 10", 8], ["Màn 9 / 10", 9], ["Màn 10 / 10", 10]
    ], 4)

    var mode_picker := _build_picker_row(right, "CHẾ ĐỘ", [["Cơ bản", 0], ["Nâng cao", 1]], 1)

    var ai_picker := _build_picker_row(right, "ĐỘ KHÓ AI", [
        ["Dễ · Tập di chuyển", 0],
        ["Vừa · Biết phòng thủ", 1],
        ["Khó · Có phản công", 2],
        ["Rất khó · Chiến thuật", 3]
    ], 1)

    var event_panel := PanelContainer.new()
    event_panel.add_theme_stylebox_override("panel", UIFactory.royal_frame(Color("232126")))
    right.add_child(event_panel)
    var event_row := HBoxContainer.new()
    event_row.add_theme_constant_override("separation", 7)
    event_panel.add_child(event_row)
    var event_switch := CheckButton.new()
    event_switch.text = "SỰ KIỆN"
    event_switch.button_pressed = false
    event_switch.custom_minimum_size.x = 145
    event_switch.add_theme_font_size_override("font_size", 16)
    event_row.add_child(event_switch)
    var event_picker := OptionButton.new()
    event_picker.custom_minimum_size = Vector2(250, 42)
    event_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    for label_id in [
        ["Ngẫu nhiên", "random"], ["Ngập lụt", "flood"],
        ["Núi lửa phun trào", "volcano"], ["Truy nã", "bounty"],
        ["Sao băng", "meteor"]
    ]:
        event_picker.add_item(label_id[0])
        event_picker.set_item_metadata(event_picker.item_count - 1, label_id[1])
    event_picker.disabled = true
    event_switch.toggled.connect(func(on: bool) -> void: event_picker.disabled = not on)
    event_row.add_child(event_picker)

    var preview_panel := PanelContainer.new()
    preview_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
    preview_panel.add_theme_stylebox_override("panel", UIFactory.royal_frame(Color("1d1a1e")))
    right.add_child(preview_panel)

    var preview_margin := MarginContainer.new()
    preview_margin.add_theme_constant_override("margin_left", 16)
    preview_margin.add_theme_constant_override("margin_right", 16)
    preview_margin.add_theme_constant_override("margin_top", 14)
    preview_margin.add_theme_constant_override("margin_bottom", 14)
    preview_panel.add_child(preview_margin)

    var preview_box := VBoxContainer.new()
    preview_box.add_theme_constant_override("separation", 8)
    preview_margin.add_child(preview_box)

    var preview_title := UIFactory.label("LỘ TRÌNH LUYỆN TẬP", 18)
    preview_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    preview_box.add_child(preview_title)

    var preview_desc := UIFactory.label("1. Chọn màn và luật chơi\n2. Gặp Thương nhân để mở các nhánh nâng cấp mong muốn\n3. Mua quân, sắp đội hình\n4. Vào ván đấu với AI theo độ khó đã chọn", 15)
    preview_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    preview_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    preview_box.add_child(preview_desc)

    var footer := HBoxContainer.new()
    footer.alignment = BoxContainer.ALIGNMENT_END
    footer.add_theme_constant_override("separation", 12)
    root.add_child(footer)

    var cancel_btn := Button.new()
    cancel_btn.text = "TRỞ LẠI"
    cancel_btn.custom_minimum_size = Vector2(190, 54)
    _style_action_button(cancel_btn, false)
    cancel_btn.pressed.connect(_close_practice)
    footer.add_child(cancel_btn)

    var start_btn := Button.new()
    start_btn.text = "BẮT ĐẦU VÀO TRẬN"
    start_btn.custom_minimum_size = Vector2(260, 58)
    _style_action_button(start_btn, true, true)
    start_btn.pressed.connect(func() -> void:
        var chosen_event: String = String(event_picker.get_selected_metadata())
        app.start_familiarization(stage_picker.get_selected_id(), mode_picker.get_selected_id() == 1, ai_picker.get_selected_id(), event_switch.button_pressed, chosen_event)
        _close_practice()
    )
    footer.add_child(start_btn)


func _add_practice_corner(parent: Control, pos: Vector2, symbol: String) -> void:
    var mark := Label.new()
    mark.text = symbol
    mark.position = pos
    mark.size = Vector2(32, 32)
    mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    mark.add_theme_font_size_override("font_size", 20)
    mark.add_theme_color_override("font_color", UIFactory.GOLD)
    mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(mark)

func _build_picker_row(parent: VBoxContainer, caption: String, items: Array, selected_index: int) -> OptionButton:
    var panel := PanelContainer.new()
    panel.add_theme_stylebox_override("panel", UIFactory.royal_frame(Color("232126")))
    parent.add_child(panel)

    var margin := MarginContainer.new()
    margin.add_theme_constant_override("margin_left", 14)
    margin.add_theme_constant_override("margin_right", 14)
    margin.add_theme_constant_override("margin_top", 6)
    margin.add_theme_constant_override("margin_bottom", 6)
    panel.add_child(margin)

    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 16)
    margin.add_child(row)

    var title := UIFactory.label(caption, 16)
    title.custom_minimum_size = Vector2(118, 38)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    row.add_child(title)

    var picker := OptionButton.new()
    picker.custom_minimum_size = Vector2(260, 42)
    picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    picker.add_theme_font_override("font", UIFactory.medieval_font())
    picker.add_theme_font_size_override("font_size", 16)
    picker.add_theme_color_override("font_color", UIFactory.TEXT)
    picker.add_theme_stylebox_override("normal", UIFactory.royal_frame(Color("17151a")))
    picker.add_theme_stylebox_override("hover", UIFactory.royal_frame(Color("2a2017")))
    picker.add_theme_stylebox_override("pressed", UIFactory.royal_frame(Color("3e2b1a")))
    for item in items:
        picker.add_item(item[0], item[1])
    picker.select(selected_index)
    row.add_child(picker)
    return picker

func _practice_panel_style() -> StyleBoxFlat:
    var sb := UIFactory.royal_frame(Color("17151a"), Color("b48a4e"))
    sb.set_border_width_all(3)
    sb.shadow_size = 12
    sb.shadow_color = Color(0, 0, 0, 0.45)
    return sb

func _ornament_line() -> Control:
    var wrap := HBoxContainer.new()
    wrap.alignment = BoxContainer.ALIGNMENT_CENTER
    wrap.add_theme_constant_override("separation", 10)
    var left := HSeparator.new()
    left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    wrap.add_child(left)
    var gem := Label.new()
    gem.text = "✦"
    gem.add_theme_font_size_override("font_size", 20)
    gem.add_theme_color_override("font_color", UIFactory.GOLD)
    wrap.add_child(gem)
    var right := HSeparator.new()
    right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    wrap.add_child(right)
    return wrap

func _style_action_button(button: Button, emphasize: bool, large: bool = false) -> void:
    UIFactory.royal_button(button, emphasize)
    button.add_theme_font_size_override("font_size", 18 if not large else 20)
    button.add_theme_color_override("font_color", UIFactory.TEXT)
    button.add_theme_color_override("font_hover_color", Color("fff0bd"))
    button.add_theme_color_override("font_pressed_color", Color("fff7d8"))
    var normal_fill := Color("211d21") if not emphasize else Color("47301c")
    var hover_fill := Color("312528") if not emphasize else Color("634122")
    var pressed_fill := Color("46353a") if not emphasize else Color("7a522a")
    button.add_theme_stylebox_override("normal", UIFactory.style(normal_fill, UIFactory.GOLD, 8))
    button.add_theme_stylebox_override("hover", UIFactory.style(hover_fill, UIFactory.GOLD, 8))
    button.add_theme_stylebox_override("pressed", UIFactory.style(pressed_fill, UIFactory.GOLD, 8))

func _close_practice() -> void:
    if is_instance_valid(_practice_overlay):
        _practice_overlay.queue_free()
        _practice_overlay = null
