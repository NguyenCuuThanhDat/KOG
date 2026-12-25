extends Control

func setup(app: Control, game: GameManager) -> void:
    UIFactory.background(self)
    var won: bool = app.result_victory

    var veil := ColorRect.new()
    veil.color = Color(0.01, 0.01, 0.02, 0.54) if won else Color(0.03, 0.0, 0.0, 0.62)
    veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(veil)
    veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(center)

    var frame := PanelContainer.new()
    frame.custom_minimum_size = Vector2(700, 430)
    frame.add_theme_stylebox_override("panel", _result_frame(won))
    center.add_child(frame)
    UIFactory.royal_corners(frame, 2.0)

    var margin := MarginContainer.new()
    margin.add_theme_constant_override("margin_left", 24)
    margin.add_theme_constant_override("margin_right", 24)
    margin.add_theme_constant_override("margin_top", 22)
    margin.add_theme_constant_override("margin_bottom", 22)
    frame.add_child(margin)

    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 14)
    margin.add_child(col)

    var crest := UIFactory.label("✦  VINH QUANG THUỘC VỀ NGÀI  ✦" if won else "✦  BÓNG TỐI TẠM THẮNG  ✦", 17)
    crest.add_theme_color_override("font_color", Color("cfeaff") if won else Color("d77a7a"))
    col.add_child(crest)

    var title := UIFactory.label("CHIẾN THẮNG!" if won else "THẤT BẠI", 42)
    title.add_theme_color_override("font_color", Color("fff8ed") if won else Color("ffe2e2"))
    col.add_child(title)
    UIFactory.royal_divider(col)

    var summary := UIFactory.label(app.result_text, 24)
    summary.add_theme_color_override("font_color", Color("f1e8d9") if won else Color("f0d0d0"))
    summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    col.add_child(summary)

    var stats := HBoxContainer.new()
    stats.alignment = BoxContainer.ALIGNMENT_CENTER
    stats.add_theme_constant_override("separation", 16)
    col.add_child(stats)
    _stat_card(stats, "MÀN CHƠI", "%d / 10" % game.level, won)
    _stat_card(stats, "TOKEN", str(game.tokens), won)

    var flavor := UIFactory.label(
        "Ngọn cờ hoàng gia lại được dựng lên. Hãy chuẩn bị cho thử thách tiếp theo." if won else
        "Đế chế chưa thể hồi sinh trong lần này. Hãy tập hợp lực lượng và trở lại hầm ngục.", 18)
    flavor.add_theme_color_override("font_color", Color("e7dcc3") if won else Color("e7bbbb"))
    col.add_child(flavor)

    var buttons := VBoxContainer.new()
    buttons.add_theme_constant_override("separation", 10)
    col.add_child(buttons)
    if won and game.level < 10:
        var cont := UIFactory.button(buttons, "TIẾP TỤC → CHUẨN BỊ", func(): app.continue_after_win())
        cont.custom_minimum_size = Vector2(0, 60)
        UIFactory.royal_button(cont, true)
    if won and game.level == 10:
        var complete := UIFactory.label("Bạn đã hoàn thành cả 10 màn!", 22)
        complete.add_theme_color_override("font_color", Color("b8e8ff"))
        col.add_child(complete)
        if game.advanced and game.merchant_available:
            var end_shop := UIFactory.button(buttons, "THƯƠNG NHÂN CUỐI HÀNH TRÌNH", func(): app.show_screen("merchant"))
            end_shop.custom_minimum_size = Vector2(0, 58)
    var back := UIFactory.button(buttons, "TRỞ VỀ SẢNH CHÍNH", func(): app.show_screen("menu"))
    back.custom_minimum_size = Vector2(0, 56)

    frame.modulate.a = 0.0
    var result_tween := create_tween().set_parallel(true)
    result_tween.tween_property(frame, "modulate:a", 1.0, 0.38).set_trans(Tween.TRANS_SINE)
    result_tween.tween_property(frame, "scale", Vector2.ONE, 0.42).from(Vector2(0.94, 0.94)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _result_frame(won: bool) -> StyleBoxFlat:
    var frame := StyleBoxFlat.new()
    frame.bg_color = Color("18202d") if won else Color("251417")
    frame.border_color = Color("77c7ff") if won else Color("d45151")
    frame.set_border_width_all(3)
    frame.set_corner_radius_all(10)
    frame.set_content_margin_all(4.0)
    frame.shadow_size = 10
    frame.shadow_color = Color("1b5e9a") if won else Color("6b0000")
    frame.shadow_color.a = 0.30 if won else 0.36
    return frame

func _stat_card(parent: Node, title_text: String, value_text: String, won: bool) -> void:
    var card := PanelContainer.new()
    card.custom_minimum_size = Vector2(180, 92)
    card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    card.add_theme_stylebox_override("panel", UIFactory.style(Color("20324a"), Color("e0c06f"), 8) if won else UIFactory.style(Color("311719"), Color("d45151"), 8))
    parent.add_child(card)

    var margin := MarginContainer.new()
    margin.add_theme_constant_override("margin_left", 10)
    margin.add_theme_constant_override("margin_right", 10)
    margin.add_theme_constant_override("margin_top", 8)
    margin.add_theme_constant_override("margin_bottom", 8)
    card.add_child(margin)

    var col := VBoxContainer.new()
    col.alignment = BoxContainer.ALIGNMENT_CENTER
    col.add_theme_constant_override("separation", 4)
    margin.add_child(col)

    var title := UIFactory.label(title_text, 14)
    title.autowrap_mode = TextServer.AUTOWRAP_OFF
    title.add_theme_color_override("font_color", Color("d7eefe") if won else Color("f3b4b4"))
    col.add_child(title)

    var value := UIFactory.label(value_text, 28)
    value.autowrap_mode = TextServer.AUTOWRAP_OFF
    value.add_theme_color_override("font_color", Color("fff7ea") if won else Color("ffe5e5"))
    col.add_child(value)
