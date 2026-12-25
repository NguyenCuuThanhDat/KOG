extends Control

var app: Control
var game: GameManager
var speech: Label

func setup(parent: Control, manager: GameManager) -> void:
    app = parent
    game = manager
    UIFactory.background(self)
    var stage := UIFactory.fit_stage(self, Vector2(1200, 780), 12.0)
    var outer := MarginContainer.new()
    outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    outer.add_theme_constant_override("margin_left", 28)
    outer.add_theme_constant_override("margin_right", 28)
    outer.add_theme_constant_override("margin_top", 25)
    outer.add_theme_constant_override("margin_bottom", 25)
    stage.add_child(outer)

    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 20)
    outer.add_child(row)

    var portrait_panel := PanelContainer.new()
    portrait_panel.custom_minimum_size.x = 365
    portrait_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    portrait_panel.add_theme_stylebox_override("panel", UIFactory.royal_frame(Color("191b22"), UIFactory.GOLD))
    row.add_child(portrait_panel)
    var portrait_area := Control.new()
    portrait_area.clip_contents = true
    portrait_panel.add_child(portrait_area)
    var portrait := TextureRect.new()
    portrait.texture = preload("res://assets/ui/wandering_merchant_blue.png")
    portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
    portrait_area.add_child(portrait)
    portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    portrait.offset_bottom = -85

    var dialogue := PanelContainer.new()
    dialogue.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
    dialogue.offset_top = -215
    dialogue.offset_bottom = -12
    dialogue.offset_left = 10
    dialogue.offset_right = -10
    dialogue.add_theme_stylebox_override("panel", UIFactory.royal_frame(Color("252128"), Color("be985e")))
    portrait_area.add_child(dialogue)
    var dm := MarginContainer.new()
    for edge in ["margin_left", "margin_right"]:
        dm.add_theme_constant_override(edge, 16)
    for edge in ["margin_top", "margin_bottom"]:
        dm.add_theme_constant_override(edge, 10)
    dialogue.add_child(dm)
    var talk := VBoxContainer.new()
    talk.add_theme_constant_override("separation", 8)
    dm.add_child(talk)
    var npc_title := UIFactory.label("THƯƠNG NHÂN LANG THANG", 22)
    npc_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    npc_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    talk.add_child(npc_title)
    speech = UIFactory.label("", 17)
    speech.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    speech.size_flags_vertical = Control.SIZE_EXPAND_FILL
    talk.add_child(speech)

    var right := PanelContainer.new()
    right.custom_minimum_size.x = 700
    right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    right.add_theme_stylebox_override("panel", UIFactory.royal_frame(Color("201c24"), Color("a67a42")))
    row.add_child(right)
    UIFactory.royal_corners(right, 2.0)
    var rm := MarginContainer.new()
    for edge in ["margin_left", "margin_right"]:
        rm.add_theme_constant_override(edge, 25)
    for edge in ["margin_top", "margin_bottom"]:
        rm.add_theme_constant_override(edge, 19)
    right.add_child(rm)
    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 17)
    rm.add_child(col)
    col.add_child(UIFactory.label("GIAN HÀNG LỮ KHÁCH", 31))
    col.add_child(UIFactory.label("CHỌN DỊCH VỤ CỦA THƯƠNG NHÂN", 18))
    UIFactory.royal_divider(col)

    var choices := HBoxContainer.new()
    choices.alignment = BoxContainer.ALIGNMENT_CENTER
    choices.add_theme_constant_override("separation", 18)
    choices.size_flags_vertical = Control.SIZE_EXPAND_FILL
    col.add_child(choices)
    _choice(choices, "MUA QUÂN", "Chiêu mộ và sắp đội hình", preload("res://assets/pieces/white_knight.png"), func() -> void: app.show_screen("preparation"), game.phase == "preparation")
    _choice(choices, "NÂNG CẤP QUÂN", "Mở khóa bí kỹ đặc biệt", preload("res://assets/upgrades/icons/armor.png"), func() -> void: app.show_screen("merchant"), game.merchant_available)

    var wallet := UIFactory.label("NGÂN KHỐ: %d TOKEN" % game.tokens, 23)
    wallet.add_theme_color_override("font_color", Color("f8d17c"))
    col.add_child(wallet)
    var note := UIFactory.label("Có thể quay lại đây từ cả hai quầy. Hoàn tác mua quân chỉ áp dụng trong lượt chuẩn bị hiện tại.", 15)
    note.add_theme_color_override("font_color", UIFactory.MUTED)
    col.add_child(note)
    if game.level >= 10:
        var finish := UIFactory.button(col, "KẾT THÚC HÀNH TRÌNH → SẢNH", func() -> void: app.show_screen("menu"))
        UIFactory.royal_button(finish, true)
    else:
        var go := UIFactory.button(col, "BẮT ĐẦU MÀN TIẾP THEO", func() -> void:
            if game.phase == "preparation":
                game.next_level()
                app.show_screen("battle")
        )
        UIFactory.royal_button(go, true)

    if not game.merchant_available:
        speech.text = "“Hôm nay không có hàng đặc biệt. Ngài vẫn có thể ghé quầy mua quân để chỉnh đội hình.”"
    elif game.merchant_bought and not game.familiarization_run:
        speech.text = "“Bí kỹ lần này đã có chủ. Ngài vẫn có thể mua quân và chỉnh lại đội hình.”"
    else:
        speech.text = "“Chào mừng, lữ khách! Mua thêm quân hoặc xem những bí kỹ của ta. Ngài muốn ghé quầy nào trước?”"

func _choice(parent: HBoxContainer, caption: String, subtitle: String, picture: Texture2D, action: Callable, available: bool) -> void:
    var card := Button.new()
    card.custom_minimum_size = Vector2(292, 330)
    card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    card.disabled = not available
    card.add_theme_stylebox_override("normal", UIFactory.royal_frame(Color("2c2731"), Color("ab844e")))
    card.add_theme_stylebox_override("hover", UIFactory.royal_frame(Color("493627"), Color("f4d38a")))
    card.add_theme_stylebox_override("pressed", UIFactory.royal_frame(Color("614629"), UIFactory.GOLD))
    card.add_theme_stylebox_override("disabled", UIFactory.royal_frame(Color("191a20"), Color("68605a")))
    card.pressed.connect(action)
    parent.add_child(card)
    var content := VBoxContainer.new()
    content.mouse_filter = Control.MOUSE_FILTER_IGNORE
    content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    content.alignment = BoxContainer.ALIGNMENT_CENTER
    content.add_theme_constant_override("separation", 13)
    card.add_child(content)
    var icon := TextureRect.new()
    icon.texture = picture
    icon.custom_minimum_size = Vector2(135, 150)
    icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
    content.add_child(icon)
    var title := UIFactory.label(caption, 25)
    title.mouse_filter = Control.MOUSE_FILTER_IGNORE
    title.autowrap_mode = TextServer.AUTOWRAP_OFF
    content.add_child(title)
    var hint := UIFactory.label(subtitle, 16)
    hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
    content.add_child(hint)
