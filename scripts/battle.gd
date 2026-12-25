extends Control

var board_view: ChessBoard
var status_label: Label
var token_label: Label
var level_label: Label
var game: GameManager
var promotion_dialog: PopupPanel
var skill_button: Button
var skill_icon: TextureRect
var cancel_skill_button: Button

func setup(app: Control, manager: GameManager) -> void:
    game = manager
    UIFactory.background(self)
    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(center)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 22)
    center.add_child(row)
    board_view = ChessBoard.new()
    board_view.game = game
    row.add_child(board_view)
    board_view.square_clicked.connect(game.click_square)
    board_view.square_right_clicked.connect(func(square: Vector2i): game.inspect_enemy(square))
    game.enemy_inspection_requested.connect(_show_enemy_inspection)
    # Fixed-size HUD column: the former unconstrained wallet HBox could
    # shrink the amount label to a few pixels and wrap each letter vertically.
    var hud := PanelContainer.new()
    hud.custom_minimum_size = Vector2(352, 672)
    hud.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    hud.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    hud.add_theme_stylebox_override("panel", UIFactory.style(Color("161820", 0.96), Color("a88650"), 8))
    row.add_child(hud)
    var hud_margin := MarginContainer.new()
    hud_margin.add_theme_constant_override("margin_left", 12)
    hud_margin.add_theme_constant_override("margin_right", 12)
    hud_margin.add_theme_constant_override("margin_top", 8)
    hud_margin.add_theme_constant_override("margin_bottom", 8)
    hud.add_child(hud_margin)

    var col := VBoxContainer.new()
    col.custom_minimum_size.x = 300
    col.add_theme_constant_override("separation", 7)
    hud_margin.add_child(col)

    var heading: Label = UIFactory.label("KOG  ·  KING OF MERCENARY", 20)
    heading.autowrap_mode = TextServer.AUTOWRAP_OFF
    UIFactory.decorate_title(heading)
    col.add_child(heading)
    var motto: Label = UIFactory.label("✦  ĐẠI SẢNH CHIẾN THUẬT  ✦", 12)
    motto.add_theme_color_override("font_color", Color("bca77f"))
    motto.autowrap_mode = TextServer.AUTOWRAP_OFF
    col.add_child(motto)
    var difficulty_label := UIFactory.label(_difficulty_name(game.level), 15)
    difficulty_label.add_theme_color_override("font_color", _difficulty_color(game.level))
    col.add_child(difficulty_label)
    level_label = UIFactory.label("", 23)
    level_label.autowrap_mode = TextServer.AUTOWRAP_OFF
    col.add_child(level_label)

    # In-game wallet: keep the icon and value in a single horizontal row.
    var wallet_panel := PanelContainer.new()
    wallet_panel.custom_minimum_size = Vector2(300, 74)
    wallet_panel.add_theme_stylebox_override("panel", UIFactory.style(Color("30251d"), Color("d6aa62"), 9))
    col.add_child(wallet_panel)
    var wallet_row := HBoxContainer.new()
    wallet_row.alignment = BoxContainer.ALIGNMENT_CENTER
    wallet_row.add_theme_constant_override("separation", 10)
    wallet_panel.add_child(wallet_row)

    var token_icon := TextureRect.new()
    token_icon.texture = preload("res://assets/ui/gold_token.png")
    token_icon.custom_minimum_size = Vector2(49, 49)
    token_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    token_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    token_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    wallet_row.add_child(token_icon)

    var wallet_text := VBoxContainer.new()
    wallet_text.custom_minimum_size.x = 150
    wallet_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    wallet_text.add_theme_constant_override("separation", 0)
    wallet_row.add_child(wallet_text)
    var wallet_caption := UIFactory.label("NGÂN KHỐ · TOKEN", 12)
    wallet_caption.autowrap_mode = TextServer.AUTOWRAP_OFF
    wallet_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    wallet_caption.add_theme_color_override("font_color", Color("ccb08a"))
    wallet_text.add_child(wallet_caption)
    token_label = UIFactory.label("", 30)
    token_label.autowrap_mode = TextServer.AUTOWRAP_OFF
    token_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    token_label.add_theme_color_override("font_color", Color("ffd586"))
    wallet_text.add_child(token_label)

    col.add_child(HSeparator.new())
    var status_heading := UIFactory.label("DIỄN BIẾN TRẬN ĐẤU", 13)
    status_heading.add_theme_color_override("font_color", UIFactory.GOLD)
    col.add_child(status_heading)
    status_label = UIFactory.label("", 15)
    status_label.custom_minimum_size.y = 94
    status_label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
    status_label.add_theme_color_override("font_color", Color("e9d7b9"))
    col.add_child(status_label)
    var instructions := UIFactory.label("Trắng đi trước · AI đáp trả sau mỗi nước.\nTốt đến hàng 8 được chọn quân phong cấp.", 13)
    instructions.add_theme_color_override("font_color", Color("c8b99c"))
    col.add_child(instructions)

    var spacer := Control.new()
    spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
    col.add_child(spacer)
    _create_promotion_dialog()
    game.promotion_requested.connect(_show_promotion_dialog)
    game.state_changed.connect(_refresh)
    game.skill_requested.connect(_on_skill_requested)
    var skill_hint := UIFactory.label("Chọn quân đã nâng cấp để kích hoạt kỹ năng.", 12)
    skill_hint.add_theme_color_override("font_color", Color("c8b99c"))
    col.add_child(skill_hint)
    skill_button = UIFactory.button(col, "KỸ NĂNG", func(): game.start_selected_skill())
    _rounded_action(skill_button, Color("252838"), Color("d9ad64"), Color("514024"))
    skill_icon = TextureRect.new()
    skill_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    skill_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    skill_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
    skill_button.add_child(skill_icon)
    skill_icon.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
    skill_icon.offset_left = 12.0
    skill_icon.offset_right = 46.0
    skill_icon.offset_top = -17.0
    skill_icon.offset_bottom = 17.0
    skill_icon.visible = false
    cancel_skill_button = UIFactory.button(col, "HỦY KỸ NĂNG", func(): game.cancel_skill())
    _rounded_action(cancel_skill_button, Color("302a26"), Color("b69a74"), Color("5b4030"))
    cancel_skill_button.visible = false
    var surrender_button := UIFactory.button(col, "ĐẦU HÀNG", func(): game.surrender())
    _rounded_action(surrender_button, Color("331d23"), Color("b96563"), Color("5c292e"))
    surrender_button.add_theme_color_override("font_color", Color("ffd3c9"))
    _refresh()
    if game.events != null and game.events.kind != "":
        call_deferred("_show_event_intro")

func _show_event_intro() -> void:
    if game.events == null or game.events.kind == "":
        return
    var kind: String = game.events.kind
    var stories := {
        "flood": "Một trận mưa lớn đã đổ xuống suốt đêm. Nước từ thượng nguồn cuồn cuộn tràn về, chia cắt hai bờ chiến trường. Những người lính phải dò từng bước qua dòng nước xiết.",
        "volcano": "Mặt đất rung chuyển dưới chân đoàn quân. Những vết nứt đỏ rực bỗng tách toạc nền đá, phun lên dòng nham thạch nóng chảy. Từng bước chân giờ có thể là bước cuối cùng.",
        "bounty": "Một mật lệnh treo thưởng vừa được chuyển đến doanh trại. Những kẻ thù nguy hiểm đã bị đánh dấu bằng ấn chú đỏ. Hãy săn chúng trước khi lệnh truy nã mất hiệu lực.",
        "meteor": "Bầu trời rạn nứt bởi ánh tím ma thuật. Một thiên thạch khổng lồ đang lao về chiến trường, mang theo sức mạnh đủ nghiền nát mọi thứ trong tầm rơi. Cả hai đạo quân phải tìm đường thoát thân."
    }
    var rules := {
        "flood": "A4–H4 và A5–H5 là sông. Trong sông, Tốt đi thẳng 1 ô; Mã đi ngang/dọc 1 ô; các quân khác giữ hướng đi vốn có nhưng chỉ 1 ô. Ngoài sông, áp dụng luật thường.",
        "volcano": "Có 4–7 ô nham thạch. Quân đứng yên quá 2 lượt phe mình hoặc quay lại ô nóng quá giới hạn sẽ bị thiêu rụi.",
        "bounty": "Hạ các mục tiêu có tâm ngắm đỏ trước thời hạn. Token truy nã được giữ riêng và tổng kết sau trận.",
        "meteor": "Vùng 3×3 sẽ có dấu ấn cảnh báo tím. Mỗi phe có 2 lượt để di tản trước khi thiên thạch giáng xuống; tối đa 3 lần/trận."
    }
    var banners := {
        "flood": preload("res://assets/events/banner_flood.png"),
        "volcano": preload("res://assets/events/banner_volcano.png"),
        "bounty": preload("res://assets/events/banner_bounty.png"),
        "meteor": preload("res://assets/events/banner_meteor.png")
    }
    var accents := {
        "flood": Color("8bd6ff"),
        "volcano": Color("ff9857"),
        "bounty": Color("f2cd7e"),
        "meteor": Color("c999ff")
    }
    var accent: Color = accents[kind]
    var overlay := ColorRect.new()
    overlay.name = "SpecialEventAnnouncement"
    overlay.color = Color(0.02, 0.015, 0.026, 0.84)
    overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    add_child(overlay)
    overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    overlay.add_child(center)
    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2(810, 615)
    var skin := UIFactory.royal_frame(Color("171922"), accent)
    skin.set_corner_radius_all(12)
    panel.add_theme_stylebox_override("panel", skin)
    center.add_child(panel)
    UIFactory.royal_corners(panel, 2.0)

    var margin := MarginContainer.new()
    margin.add_theme_constant_override("margin_left", 20)
    margin.add_theme_constant_override("margin_right", 20)
    margin.add_theme_constant_override("margin_top", 17)
    margin.add_theme_constant_override("margin_bottom", 17)
    panel.add_child(margin)
    var content := VBoxContainer.new()
    content.add_theme_constant_override("separation", 9)
    margin.add_child(content)

    var eyebrow := UIFactory.label("✦  BIẾN CỐ TRÊN CHIẾN TRƯỜNG  ✦", 15)
    eyebrow.add_theme_color_override("font_color", accent)
    content.add_child(eyebrow)
    var title := UIFactory.label(String(BattleEvents.EVENT_NAMES[kind]), 32)
    title.add_theme_color_override("font_color", Color("fff0cc"))
    content.add_child(title)

    var banner_frame := PanelContainer.new()
    banner_frame.custom_minimum_size.y = 168
    banner_frame.add_theme_stylebox_override("panel", UIFactory.style(Color("11131b"), Color("a67d4b"), 8))
    content.add_child(banner_frame)
    var banner := TextureRect.new()
    banner.texture = banners[kind]
    banner.custom_minimum_size = Vector2(714, 168)
    banner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    banner.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
    banner_frame.add_child(banner)

    var narrative := UIFactory.label(String(stories[kind]), 18)
    narrative.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    narrative.add_theme_color_override("font_color", Color("f5e6c8"))
    narrative.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    content.add_child(narrative)
    var rule_panel := PanelContainer.new()
    rule_panel.add_theme_stylebox_override("panel", UIFactory.style(Color("22212a"), accent.darkened(0.28), 7))
    content.add_child(rule_panel)
    var rule_margin := MarginContainer.new()
    rule_margin.add_theme_constant_override("margin_left", 10)
    rule_margin.add_theme_constant_override("margin_right", 10)
    rule_margin.add_theme_constant_override("margin_top", 7)
    rule_margin.add_theme_constant_override("margin_bottom", 7)
    rule_panel.add_child(rule_margin)
    var rule_text := UIFactory.label("LUẬT SỰ KIỆN  ·  " + String(rules[kind]), 16)
    rule_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    rule_text.add_theme_color_override("font_color", accent.lightened(0.35))
    rule_margin.add_child(rule_text)

    var confirm := UIFactory.button(content, "ĐÃ HIỂU · BƯỚC VÀO CHIẾN TRƯỜNG", func() -> void:
        overlay.queue_free()
    )
    confirm.custom_minimum_size.y = 49
    UIFactory.royal_button(confirm, true)
    panel.modulate.a = 0.0
    var tween := create_tween()
    tween.tween_property(panel, "modulate:a", 1.0, 0.26)

func _rounded_action(target: Button, fill: Color, outline: Color, highlight: Color) -> void:
    for mode in ["normal", "hover", "pressed", "disabled"]:
        var color := fill
        var border := outline
        if mode == "hover":
            color = highlight
            border = Color("ffe1a0")
        elif mode == "pressed":
            color = highlight.darkened(0.10)
        elif mode == "disabled":
            color = fill.darkened(0.45)
            border = outline.darkened(0.50)
        var skin := UIFactory.style(color, border, 17)
        skin.set_corner_radius_all(17)
        target.add_theme_stylebox_override(mode, skin)
    target.add_theme_font_override("font", UIFactory.medieval_font())

func show_first_level_briefing() -> void:
    if game == null or game.advanced or game.level != 1 or game.debug_run:
        return
    var overlay := ColorRect.new()
    overlay.name = "FirstBriefingOverlay"
    overlay.color = Color(0.01, 0.01, 0.02, 0.74)
    overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    add_child(overlay)
    var root_app: Control = get_parent() as Control
    if root_app != null:
        var audio: MusicManager = root_app.get("music") as MusicManager
        if audio != null:
            audio.play_sfx("royal_decree")

    var shell := Control.new()
    shell.custom_minimum_size = Vector2(860, 560)
    shell.size = shell.custom_minimum_size
    overlay.add_child(shell)
    shell.position = (overlay.size - shell.size) / 2.0
    overlay.resized.connect(func() -> void:
        if is_instance_valid(shell):
            shell.position = (overlay.size - shell.size) / 2.0
    )

    var panel := PanelContainer.new()
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    panel.add_theme_stylebox_override("panel", UIFactory.royal_frame(Color("18161d"), Color("ddb46e")))
    shell.add_child(panel)
    UIFactory.royal_corners(panel, 2.0)

    var close_button := Button.new()
    close_button.text = "✕"
    close_button.custom_minimum_size = Vector2(52, 52)
    close_button.position = Vector2(shell.size.x - 64.0, 12.0)
    close_button.add_theme_font_size_override("font_size", 24)
    UIFactory.royal_button(close_button)
    close_button.pressed.connect(func() -> void: overlay.queue_free())
    shell.add_child(close_button)

    var margin := MarginContainer.new()
    margin.add_theme_constant_override("margin_left", 28)
    margin.add_theme_constant_override("margin_right", 28)
    margin.add_theme_constant_override("margin_top", 22)
    margin.add_theme_constant_override("margin_bottom", 22)
    panel.add_child(margin)

    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 14)
    margin.add_child(col)

    var eyebrow := UIFactory.label("CHÀO MỪNG ĐẾN HẦM NGỤC", 18)
    eyebrow.add_theme_color_override("font_color", Color("f1d7a1"))
    col.add_child(eyebrow)

    var headline := UIFactory.label("SẮC LỆNH ĐẦU TIÊN", 33)
    col.add_child(headline)
    UIFactory.royal_divider(col)

    var intro := UIFactory.label("Đây là bước đầu để giành lại vương quốc.", 21)
    intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    intro.add_theme_color_override("font_color", Color("f3e6c8"))
    col.add_child(intro)

    var body := RichTextLabel.new()
    body.bbcode_enabled = true
    body.fit_content = true
    body.scroll_active = false
    body.size_flags_vertical = Control.SIZE_EXPAND_FILL
    body.add_theme_font_size_override("normal_font_size", 21)
    body.add_theme_color_override("default_color", UIFactory.TEXT)
    body.add_theme_color_override("font_selected_color", UIFactory.TEXT)
    body.add_theme_constant_override("line_separation", 10)
    body.text = """• [color=#ffd36f]Diệt hết quân địch[/color] để qua màn.
• Nhận [color=#ffd36f]TOKEN[/color] khi hạ địch, dùng để [color=#7fd4ff]mua quân mới[/color].
• [color=#ffd36f]Giữ an toàn cho Nhà Vua[/color]. Quân đã mất sẽ không trở lại.

[color=#ffdfa5]Mục tiêu màn 1:[/color] hạ [color=#ffd36f]3 quân Tốt địch[/color] và bắt đầu khôi phục đế chế."""
    col.add_child(body)

    var note_panel := PanelContainer.new()
    note_panel.add_theme_stylebox_override("panel", UIFactory.style(Color("211c1a"), Color("8f6a3c"), 6))
    col.add_child(note_panel)
    var note_margin := MarginContainer.new()
    note_margin.add_theme_constant_override("margin_left", 12)
    note_margin.add_theme_constant_override("margin_right", 12)
    note_margin.add_theme_constant_override("margin_top", 10)
    note_margin.add_theme_constant_override("margin_bottom", 10)
    note_panel.add_child(note_margin)
    var note := UIFactory.label("Hiểu mục tiêu, rồi bắt đầu hành trình.", 17)
    note.add_theme_color_override("font_color", Color("eac88a"))
    note_margin.add_child(note)

    var buttons := HBoxContainer.new()
    buttons.alignment = BoxContainer.ALIGNMENT_END
    buttons.add_theme_constant_override("separation", 14)
    col.add_child(buttons)
    var later := UIFactory.button(buttons, "ĐỂ SAU", func() -> void: overlay.queue_free())
    later.custom_minimum_size = Vector2(180, 56)
    var start := UIFactory.button(buttons, "BẮT ĐẦU HÀNH TRÌNH", func() -> void: overlay.queue_free())
    start.custom_minimum_size = Vector2(300, 58)
    UIFactory.royal_button(start, true)
    shell.modulate.a = 0.0
    var final_y: float = shell.position.y
    shell.position.y = final_y + 24.0
    var opening := create_tween().set_parallel(true)
    opening.tween_property(shell, "modulate:a", 1.0, 0.26)
    opening.tween_property(shell, "position:y", final_y, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _refresh() -> void:
    level_label.text = "MÀN %d / 10" % game.level
    token_label.text = str(game.tokens)
    # Compose the HUD text without nested ternaries; each optional section
    # gets a newline only when it actually contains information.
    var status_parts: Array[String] = [game.message]
    var event_text: String = game.event_status()
    var boss_text: String = game.boss_status()
    var endgame_text: String = game.endgame_status()
    if not event_text.is_empty():
        status_parts.append(event_text)
    if not boss_text.is_empty():
        status_parts.append(boss_text)
    if not endgame_text.is_empty():
        status_parts.append(endgame_text)
    status_label.text = "\n".join(status_parts)
    board_view.queue_redraw()
    if skill_button != null:
        var available: String = game.selected_skill()
        skill_icon.visible = available != ""
        skill_icon.texture = UpgradeIcons.get_icon(available) if available != "" else null
        skill_button.disabled = available == ""
        skill_button.text = "KỸ NĂNG" if available == "" else ("KỸ NĂNG: HÓA LÍNH GIÁO" if available == "spear" else "KỸ NĂNG: ĐI THÊM" if available == "knight_extra" else "KỸ NĂNG: BẮN TỈA" if available == "snipe" else "KỸ NĂNG: HOÁN ĐỔI")
        if game.knight_skill_armed and available == "knight_extra":
            skill_button.text = "KỸ NĂNG: ĐÃ KÍCH HOẠT"
        cancel_skill_button.visible = game.skill_mode != "" or game.knight_skill_armed
        cancel_skill_button.disabled = not cancel_skill_button.visible

func _create_promotion_dialog() -> void:
    # Icon-only promotion choices; the existing GameManager remains authoritative.
    promotion_dialog = PopupPanel.new()
    promotion_dialog.name = "PromotionPicker"
    promotion_dialog.exclusive = true
    promotion_dialog.unresizable = true
    promotion_dialog.add_theme_stylebox_override("panel", UIFactory.style(Color("191a20"), Color("d6aa62"), 8))
    add_child(promotion_dialog)

    var content := VBoxContainer.new()
    content.custom_minimum_size = Vector2(610, 205)
    content.add_theme_constant_override("separation", 15)
    promotion_dialog.add_child(content)

    var heading := UIFactory.label("PHONG CẤP QUÂN TỐT", 25)
    UIFactory.decorate_title(heading)
    content.add_child(heading)
    var explanation := UIFactory.label("Chọn biểu tượng quân muốn phong cấp", 15)
    content.add_child(explanation)

    var choices := HBoxContainer.new()
    choices.alignment = BoxContainer.ALIGNMENT_CENTER
    choices.add_theme_constant_override("separation", 13)
    content.add_child(choices)
    _add_promotion_choice(choices, ChessPiece.Kind.KNIGHT, "MÃ", "white_knight.png")
    _add_promotion_choice(choices, ChessPiece.Kind.BISHOP, "TƯỢNG", "white_bishop.png")
    _add_promotion_choice(choices, ChessPiece.Kind.ROOK, "XE", "white_rook.png")
    _add_promotion_choice(choices, ChessPiece.Kind.QUEEN, "HẬU", "white_queen.png")

    var note := UIFactory.label("Quân phong cấp trở lại thành Tốt khi sang màn tiếp theo.", 13)
    note.add_theme_color_override("font_color", Color("c8b99c"))
    content.add_child(note)
    promotion_dialog.popup_hide.connect(func():
        if game != null and game.phase == "promotion":
            call_deferred("_show_promotion_dialog")
    )

func _add_promotion_choice(parent: HBoxContainer, kind: int, caption: String, filename: String) -> void:
    var choice := Button.new()
    choice.custom_minimum_size = Vector2(132, 142)
    choice.add_theme_stylebox_override("normal", UIFactory.style(Color("292a31"), Color("8d6a3d"), 7))
    choice.add_theme_stylebox_override("hover", UIFactory.style(Color("493726"), Color("f0c87c"), 7))
    choice.add_theme_stylebox_override("pressed", UIFactory.style(Color("674324"), Color("ffd88d"), 7))
    choice.tooltip_text = "Phong cấp thành " + caption
    choice.focus_mode = Control.FOCUS_ALL
    parent.add_child(choice)

    var inner := VBoxContainer.new()
    inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
    inner.alignment = BoxContainer.ALIGNMENT_CENTER
    choice.add_child(inner)
    var icon := TextureRect.new()
    icon.texture = load("res://assets/pieces/" + filename)
    icon.custom_minimum_size = Vector2(82, 96)
    icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
    inner.add_child(icon)
    var name_label := UIFactory.label(caption, 16)
    name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    inner.add_child(name_label)
    choice.pressed.connect(func():
        promotion_dialog.hide()
        game.choose_promotion(kind)
    )

func _show_promotion_dialog() -> void:
    if game.phase == "promotion" and not promotion_dialog.visible:
        promotion_dialog.popup_centered()

func _show_enemy_inspection(details: String) -> void:
    var panel := AcceptDialog.new()
    panel.title = "THÔNG TIN QUÂN ĐỊCH"
    panel.dialog_text = details
    panel.min_size = Vector2i(500, 230)
    panel.add_theme_stylebox_override("panel", UIFactory.style(Color("181d26"), Color("9d3e40"), 6))
    panel.confirmed.connect(func(): panel.queue_free())
    panel.canceled.connect(func(): panel.queue_free())
    add_child(panel)
    panel.popup_centered()

func _difficulty_name(stage: int) -> String:
    if stage <= 2:
        return "I · KHỞI ĐẦU"
    if stage <= 4:
        return "II · HIỂM NGUY"
    if stage <= 6:
        return "III · KHẮC NGHIỆT"
    if stage <= 8:
        return "IV · TỬ CHIẾN"
    return "V · ÁC MỘNG"

func _difficulty_color(stage: int) -> Color:
    if stage <= 2:
        return Color("79bcb2")
    if stage <= 4:
        return Color("d9ac62")
    if stage <= 6:
        return Color("d48b63")
    return Color("db6573")

func _on_skill_requested(kind: String) -> void:
    if kind != "knight_extra": return
    var dialog := ConfirmationDialog.new()
    dialog.title = "MÃ: ĐI THÊM MỘT LẦN"
    dialog.dialog_text = "Dùng lượt di chuyển bổ sung ngay bây giờ?"
    dialog.confirmed.connect(func(): game.resolve_extra_knight(true); dialog.queue_free())
    dialog.canceled.connect(func(): game.resolve_extra_knight(false); dialog.queue_free())
    add_child(dialog)
    dialog.popup_centered()
