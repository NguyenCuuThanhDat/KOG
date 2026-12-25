extends Control

# Full-screen reward tribunal before the victory/defeat result, never a popup.
func setup(app: Control, game: GameManager) -> void:
    UIFactory.background(self)
    var veil := ColorRect.new()
    veil.color = Color(0.015, 0.024, 0.040, 0.68)
    veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
    veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(veil)

    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(center)
    var frame := PanelContainer.new()
    frame.custom_minimum_size = Vector2(860, 690)
    frame.add_theme_stylebox_override("panel", UIFactory.royal_frame(Color("101722"), Color("83d4ff")))
    center.add_child(frame)
    UIFactory.royal_corners(frame, 2.0)

    var margin := MarginContainer.new()
    margin.add_theme_constant_override("margin_left", 30)
    margin.add_theme_constant_override("margin_right", 30)
    margin.add_theme_constant_override("margin_top", 18)
    margin.add_theme_constant_override("margin_bottom", 18)
    frame.add_child(margin)
    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 12)
    margin.add_child(col)

    var heading := UIFactory.label("✦  HỘI ĐỒNG KIỂM TOÁN HOÀNG GIA  ✦", 16)
    heading.add_theme_color_override("font_color", Color("8dd5ff"))
    col.add_child(heading)
    var title := UIFactory.label("KIỂM TOÁN TRUY NÃ", 39)
    title.add_theme_color_override("font_color", Color("ffe0a0"))
    col.add_child(title)
    var caption := UIFactory.label("Bảng tổng kết phần thưởng đặc biệt", 18)
    col.add_child(caption)

    var image_frame := PanelContainer.new()
    image_frame.custom_minimum_size.y = 165
    image_frame.add_theme_stylebox_override("panel", UIFactory.royal_frame(Color("10121b"), UIFactory.GOLD))
    col.add_child(image_frame)
    var banner := TextureRect.new()
    banner.texture = preload("res://assets/events/banner_bounty.png")
    banner.custom_minimum_size = Vector2(740, 164)
    banner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    banner.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
    image_frame.add_child(banner)

    var bounty: BattleEvents = game.events
    var cleared: bool = bounty.bounty_captured.size() == bounty.bounty_original.size() and not bounty.bounty_failed
    var total_base: int = 0
    for unit in bounty.bounty_captured:
        total_base += int(BattleEvents.BASE_REWARDS.get(unit.base_kind, 0))
    var multiplier: int = (30 if bounty.bounty_elite_included else 5) if cleared else 2
    _line(col, "TÌNH TRẠNG", "HOÀN THÀNH" if cleared else "CHƯA HOÀN THÀNH", Color("a7e6ff") if cleared else Color("f5b0a6"))
    _line(col, "MỤC TIÊU ĐÃ HẠ", "%d / %d" % [bounty.bounty_captured.size(), bounty.bounty_original.size()], Color("fff0d5"))
    _line(col, "TỔNG GIÁ TRỊ GỐC", "%d TOKEN" % total_base, Color("fff0d5"))
    _line(col, "HỆ SỐ TRUY NÃ", "×%d" % multiplier, Color("fff0d5"))
    var bonus := PanelContainer.new()
    bonus.add_theme_stylebox_override("panel", UIFactory.royal_frame(Color("203a4f"), Color("f0c46a")))
    col.add_child(bonus)
    var bonus_text := UIFactory.label("THƯỞNG KIỂM TOÁN:  +%d TOKEN" % (total_base * multiplier), 25)
    bonus_text.add_theme_color_override("font_color", Color("ffdf91"))
    bonus.add_child(bonus_text)
    var narrative := UIFactory.label("Hội đồng đã xác nhận chiến công và chuyển thưởng vào ngân khố." if cleared else "Thời hạn đã khép lại. Hội đồng chỉ thanh toán các mục tiêu đã hạ.", 17)
    narrative.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    col.add_child(narrative)
    var continue_button := UIFactory.button(col, "TIẾP TỤC → KẾT QUẢ TRẬN ĐẤU", func() -> void: app.show_screen("result"))
    continue_button.custom_minimum_size.y = 54
    UIFactory.royal_button(continue_button, true)

func _line(parent: VBoxContainer, label_text: String, value: String, tint: Color) -> void:
    var line := HBoxContainer.new()
    line.custom_minimum_size.y = 32
    parent.add_child(line)
    var label := UIFactory.label(label_text, 17)
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    line.add_child(label)
    var number := UIFactory.label(value, 19)
    number.add_theme_color_override("font_color", tint)
    number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    number.custom_minimum_size.x = 220
    line.add_child(number)
