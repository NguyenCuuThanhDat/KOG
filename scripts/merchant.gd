extends Control

var game: GameManager
var app: Control
var info: Label
var detail_title: Label
var detail_body: Label
var branch_box: GridContainer
var piece_buttons: Dictionary = {}
var selected_kind: int = -1
var merchant_portrait: TextureRect
var merchant_panel: PanelContainer
var merchant_scroller: ScrollContainer
var npc_speech: Label
var npc_button: Button
var continue_button: Button
const MERCHANT_FLAG := "user://kog_merchant_intro.cfg"

const KINDS: Array[int] = [ChessPiece.Kind.PAWN, ChessPiece.Kind.KNIGHT, ChessPiece.Kind.QUEEN, ChessPiece.Kind.ROOK, ChessPiece.Kind.BISHOP]
const TITLES := {0: "VUA", 1: "HẬU", 2: "XE", 3: "TƯỢNG", 4: "MÃ", 5: "TỐT"}
const SYMBOLS := {1: "♕", 2: "♖", 3: "♗", 4: "♘", 5: "♙"}
const BRANCHES := {
    5: ["guardian", "spear"],
    4: ["trample", "knight_extra"],
    2: ["armor", "pierce"],
    3: ["snipe", "short_queen"],
    1: ["swap", "queen_knight"]
}
const NAMES := {
    "guardian": "Hộ vệ", "spear": "Lính giáo",
    "trample": "Mã giẫm đạp", "knight_extra": "Chiến mã",
    "armor": "Xe thiết giáp", "pierce": "Xe xuyên phá",
    "snipe": "Tượng bắn tỉa", "short_queen": "Đánh đổi",
    "swap": "Hoán đổi", "queen_knight": "Toàn năng"
}
const DESCRIPTIONS := {
    "guardian": "Mỗi trận, chọn ngẫu nhiên duy nhất một Tốt đang có trên sân làm hộ vệ. Khi một đồng minh không phải Tốt sắp bị bắt, hộ vệ hy sinh để cứu quân đó. Không có Tốt thì không xuất hiện hộ vệ.",
    "spear": "Mỗi trận, tối đa 2 Tốt chưa di chuyển được hóa Lính giáo. Lính giáo tiến như Tốt, có thể bắt quân phía trước và cả hai ô chéo. Mỗi Tốt chỉ chuyển hóa một lần.",
    "trample": "Mã được phép nhảy qua quân và gây sát thương lên quân địch nằm trên đường nhảy chữ L. Giới hạn một lần kích hoạt mỗi Mã trong một trận.",
    "knight_extra": "Toàn bộ Mã thuộc nhánh Chiến mã dùng chung 2 lượt kích hoạt trong mỗi trận. Sau khi bắt quân, Mã được chọn có thể đi thêm một nước.",
    "armor": "Mỗi Xe nhận một lớp giáp chặn một đòn bắt. Kẻ tấn công bị phản đẩy về ô liền trước Xe theo hướng tấn công.",
    "pierce": "Xe có thể bắt hai quân địch liên tiếp trên cùng đường thẳng và dừng tại vị trí quân bị bắt sau cùng. Mỗi Xe dùng tối đa một lần trong một trận.",
    "snipe": "Chọn Tượng rồi nhấn KỸ NĂNG để bắn quân địch đầu tiên trên một đường chéo mà không cần di chuyển. Mỗi Tượng dùng tối đa 2 lần trong một trận.",
    "short_queen": "Tượng được di chuyển theo tám hướng như Hậu, nhưng tối đa hai ô mỗi nước.",
    "swap": "Chọn Hậu rồi nhấn KỸ NĂNG, sau đó chọn một đồng minh để hoán đổi vị trí. Mỗi Hậu có 2 lượt hoán đổi trong trận và phải chờ 2 lượt của phe mình trước khi dùng lại.",
    "queen_knight": "Hậu được đi chữ L không xuyên quân, tối đa 2 lần mỗi Hậu trong một trận. Các nước đi Hậu thông thường không bị giới hạn."
}

func setup(parent: Control, manager: GameManager) -> void:
    app = parent
    game = manager
    UIFactory.background(self)

    var stage := UIFactory.fit_stage(self, Vector2(1200, 790), 8.0)
    var outer := MarginContainer.new()
    outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    outer.add_theme_constant_override("margin_left", 20)
    outer.add_theme_constant_override("margin_right", 20)
    outer.add_theme_constant_override("margin_top", 16)
    outer.add_theme_constant_override("margin_bottom", 16)
    stage.add_child(outer)

    var halves := HBoxContainer.new()
    halves.add_theme_constant_override("separation", 16)
    outer.add_child(halves)

    # Merchant portrait sits in a bounded frame. The dialog overlays the
    # lower half, like a character dialogue card, rather than stretching it.
    var npc_panel := PanelContainer.new()
    npc_panel.custom_minimum_size = Vector2(300, 0)
    npc_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    npc_panel.size_flags_stretch_ratio = 0.82
    npc_panel.add_theme_stylebox_override("panel", UIFactory.royal_frame(Color("181b23")))
    halves.add_child(npc_panel)

    var npc_stage := Control.new()
    npc_stage.clip_contents = true
    npc_panel.add_child(npc_stage)
    merchant_portrait = TextureRect.new()
    merchant_portrait.texture = preload("res://assets/ui/wandering_merchant_blue.png")
    merchant_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    merchant_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    merchant_portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    merchant_portrait.offset_left = 6
    merchant_portrait.offset_right = -6
    merchant_portrait.offset_top = 2
    merchant_portrait.offset_bottom = -72
    merchant_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
    npc_stage.add_child(merchant_portrait)

    var dialogue_panel := PanelContainer.new()
    dialogue_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
    dialogue_panel.offset_top = -222
    dialogue_panel.offset_left = 8
    dialogue_panel.offset_right = -8
    dialogue_panel.offset_bottom = -10
    dialogue_panel.add_theme_stylebox_override("panel", UIFactory.royal_frame(Color("26232a")))
    npc_stage.add_child(dialogue_panel)
    var dialogue_margin := MarginContainer.new()
    dialogue_margin.add_theme_constant_override("margin_left", 14)
    dialogue_margin.add_theme_constant_override("margin_right", 14)
    dialogue_margin.add_theme_constant_override("margin_top", 10)
    dialogue_margin.add_theme_constant_override("margin_bottom", 9)
    dialogue_panel.add_child(dialogue_margin)
    var talk_column := VBoxContainer.new()
    talk_column.add_theme_constant_override("separation", 5)
    dialogue_margin.add_child(talk_column)
    var npc_name := _fit_label("THƯƠNG NHÂN LANG THANG", 20, UIFactory.GOLD)
    npc_name.add_theme_font_override("font", UIFactory.medieval_font())
    talk_column.add_child(npc_name)
    npc_speech = _fit_label("", 15, UIFactory.TEXT)
    npc_speech.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    npc_speech.size_flags_vertical = Control.SIZE_EXPAND_FILL
    talk_column.add_child(npc_speech)
    npc_button = _small_button(talk_column, "XEM NÂNG CẤP", func() -> void:
        _set_npc_speech("Chọn một quân bên phải để xem hai nhánh nâng cấp. Ta chỉ bán một bí kỹ mỗi lần gặp!")
    )

    # The entire shop is designed to fit 1220x820 without vertical scrolling.
    var shop_panel := PanelContainer.new()
    shop_panel.custom_minimum_size = Vector2(690, 0)
    shop_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    shop_panel.size_flags_stretch_ratio = 1.85
    shop_panel.add_theme_stylebox_override("panel", UIFactory.royal_frame(Color("211d20"), Color("98703e")))
    halves.add_child(shop_panel)
    var shop_margin := MarginContainer.new()
    for margin in ["margin_left", "margin_right"]:
        shop_margin.add_theme_constant_override(margin, 18)
    shop_margin.add_theme_constant_override("margin_top", 11)
    shop_margin.add_theme_constant_override("margin_bottom", 11)
    shop_panel.add_child(shop_margin)
    var shop_col := VBoxContainer.new()
    shop_col.add_theme_constant_override("separation", 9)
    shop_margin.add_child(shop_col)
    UIFactory.royal_corners(shop_panel, 2.0)

    var header_panel := PanelContainer.new()
    header_panel.add_theme_stylebox_override("panel", UIFactory.royal_frame(Color("1b1920"), Color("a17a45")))
    shop_col.add_child(header_panel)
    var header_margin := MarginContainer.new()
    header_margin.add_theme_constant_override("margin_left", 12)
    header_margin.add_theme_constant_override("margin_right", 12)
    header_margin.add_theme_constant_override("margin_top", 10)
    header_margin.add_theme_constant_override("margin_bottom", 10)
    header_panel.add_child(header_margin)
    var header_col := VBoxContainer.new()
    header_col.add_theme_constant_override("separation", 4)
    header_margin.add_child(header_col)
    var headline := _fit_label("QUẦY NÂNG CẤP", 26, UIFactory.GOLD)
    headline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    headline.add_theme_font_override("font", UIFactory.medieval_font())
    header_col.add_child(headline)
    var caption := _fit_label("Mỗi lần gặp chỉ mua 1 nâng cấp · Mỗi loại quân chọn 1 nhánh trong run", 13, UIFactory.MUTED)
    caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    header_col.add_child(caption)
    info = _fit_label("", 17, UIFactory.GOLD)
    info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    header_col.add_child(info)

    var ornament := HBoxContainer.new()
    ornament.alignment = BoxContainer.ALIGNMENT_CENTER
    ornament.add_theme_constant_override("separation", 8)
    shop_col.add_child(ornament)
    var line_a := HSeparator.new()
    line_a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    ornament.add_child(line_a)
    var gem := _fit_label("✦", 20, UIFactory.GOLD)
    ornament.add_child(gem)
    var line_b := HSeparator.new()
    line_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    ornament.add_child(line_b)

    # Cross arrangement, cards are compact to keep all upgrade choices visible.
    var grid := GridContainer.new()
    grid.columns = 3
    grid.add_theme_constant_override("h_separation", 7)
    grid.add_theme_constant_override("v_separation", 5)
    grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    shop_col.add_child(grid)
    _blank(grid)
    _piece_card(grid, ChessPiece.Kind.KNIGHT)
    _blank(grid)
    _piece_card(grid, ChessPiece.Kind.PAWN)
    _piece_card(grid, ChessPiece.Kind.QUEEN)
    _piece_card(grid, ChessPiece.Kind.ROOK)
    _blank(grid)
    _piece_card(grid, ChessPiece.Kind.BISHOP)
    _blank(grid)

    var detail_panel := PanelContainer.new()
    detail_panel.add_theme_stylebox_override("panel", UIFactory.royal_frame(Color("1d1b22"), Color("8f6c3e")))
    shop_col.add_child(detail_panel)
    var detail_margin := MarginContainer.new()
    detail_margin.add_theme_constant_override("margin_left", 10)
    detail_margin.add_theme_constant_override("margin_right", 10)
    detail_margin.add_theme_constant_override("margin_top", 8)
    detail_margin.add_theme_constant_override("margin_bottom", 8)
    detail_panel.add_child(detail_margin)
    var detail_col := VBoxContainer.new()
    detail_col.add_theme_constant_override("separation", 4)
    detail_margin.add_child(detail_col)
    detail_title = _fit_label("CHỌN MỘT LOẠI QUÂN", 20, UIFactory.GOLD)
    detail_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    detail_title.add_theme_font_override("font", UIFactory.medieval_font())
    detail_col.add_child(detail_title)
    detail_body = _fit_label("Nhấn biểu tượng để xem hai hướng nâng cấp.", 13, UIFactory.TEXT)
    detail_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    detail_col.add_child(detail_body)

    branch_box = GridContainer.new()
    branch_box.columns = 2
    branch_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    branch_box.add_theme_constant_override("h_separation", 8)
    detail_col.add_child(branch_box)
    var spacer := Control.new()
    spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
    shop_col.add_child(spacer)
    var button_panel := PanelContainer.new()
    button_panel.add_theme_stylebox_override("panel", UIFactory.royal_frame(Color("1a181d"), Color("8f6c3e")))
    shop_col.add_child(button_panel)
    var button_margin := MarginContainer.new()
    button_margin.add_theme_constant_override("margin_left", 8)
    button_margin.add_theme_constant_override("margin_right", 8)
    button_margin.add_theme_constant_override("margin_top", 6)
    button_margin.add_theme_constant_override("margin_bottom", 6)
    button_panel.add_child(button_margin)
    var button_col := VBoxContainer.new()
    button_margin.add_child(button_col)
    continue_button = _small_button(button_col, "← TRỞ VỀ CHỌN DỊCH VỤ", func() -> void: app.show_screen("merchant_hub"))
    _refresh()
    _set_npc_speech("Mời hiệp sĩ xem qua các món bí kỹ. Chỉ một lựa chọn cho mỗi loại quân trong hành trình!")
    call_deferred("_show_first_meeting")

func _compact_style(fill: Color, border: Color) -> StyleBoxFlat:
    var style := UIFactory.royal_frame(fill, border)
    style.content_margin_left = 4
    style.content_margin_right = 4
    style.content_margin_top = 4
    style.content_margin_bottom = 4
    return style

func _fit_label(value: String, font_size: int, color: Color) -> Label:
    var label := Label.new()
    label.text = value
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_color", color)
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    return label

func _small_button(parent: Node, caption: String, action: Callable) -> Button:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size.y = 38
    UIFactory.royal_button(button, true)
    button.add_theme_color_override("font_hover_color", UIFactory.GOLD)
    button.add_theme_stylebox_override("normal", _compact_style(Color("27232a"), Color("967346")))
    button.add_theme_stylebox_override("hover", _compact_style(Color("493728"), UIFactory.GOLD))
    button.pressed.connect(action)
    parent.add_child(button)
    return button

func _set_npc_speech(speech: String) -> void:
    npc_speech.text = "“%s”" % speech

func _show_first_meeting() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(MERCHANT_FLAG) == OK and bool(cfg.get_value("merchant", "introduced", false)):
        return
    cfg.set_value("merchant", "introduced", true)
    cfg.save(MERCHANT_FLAG)
    _set_npc_speech("Chào mừng đến quầy hàng! Mỗi lần ghé, ngài có thể mua MỘT nâng cấp. Một loại quân chỉ chọn một nhánh suốt hành trình, kể cả khi chưa sở hữu quân đó.")

func _blank(grid: GridContainer) -> void:
    var spacer := Control.new()
    spacer.custom_minimum_size = Vector2(158, 0)
    grid.add_child(spacer)

func _piece_card(grid: GridContainer, kind: int) -> void:
    var card := Button.new()
    card.custom_minimum_size = Vector2(158, 68)
    card.add_theme_font_size_override("font_size", 17)
    UIFactory.royal_button(card)
    card.add_theme_color_override("font_hover_color", UIFactory.GOLD)
    card.add_theme_color_override("font_disabled_color", Color("8a8b91"))
    card.add_theme_stylebox_override("normal", _compact_style(Color("242b3b"), Color("46516a")))
    card.add_theme_stylebox_override("hover", _compact_style(Color("394558"), UIFactory.GOLD))
    card.add_theme_stylebox_override("pressed", _compact_style(Color("725630"), UIFactory.GOLD))
    card.add_theme_stylebox_override("disabled", _compact_style(Color("282b31"), Color("44464e")))
    card.pressed.connect(func() -> void: _select_piece(kind))
    grid.add_child(card)
    var bought_icon := TextureRect.new()
    bought_icon.name = "BoughtUpgradeIcon"
    bought_icon.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
    bought_icon.offset_left = -34.0
    bought_icon.offset_top = 5.0
    bought_icon.offset_right = -5.0
    bought_icon.offset_bottom = 34.0
    bought_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    bought_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    bought_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
    bought_icon.visible = false
    card.add_child(bought_icon)
    piece_buttons[kind] = card

func _select_piece(kind: int) -> void:
    selected_kind = kind
    _refresh()

func _refresh() -> void:
    info.text = "TOKEN: %d   ·   %s" % [game.tokens, "LUYỆN TẬP: MỖI LOẠI CHỌN 1 NHÁNH" if game.familiarization_run else ("ĐÃ MUA LẦN NÀY" if game.merchant_bought else "CHỌN 1 NÂNG CẤP")]
    for kind in KINDS:
        var card: Button = piece_buttons[kind]
        var purchased: bool = game.upgrade_by_kind.has(kind)
        card.text = "%s  %s\n%s" % [SYMBOLS[kind], TITLES[kind], "ĐÃ NÂNG CẤP" if purchased else "CHƯA NÂNG CẤP"]
        card.disabled = purchased
        var owned_icon := card.get_node("BoughtUpgradeIcon") as TextureRect
        owned_icon.visible = purchased
        owned_icon.texture = UpgradeIcons.get_icon(String(game.upgrade_by_kind[kind])) if purchased else null
        card.tooltip_text = ("Đã mở khóa: %s" % NAMES[String(game.upgrade_by_kind[kind])]) if purchased else "Chọn loại quân để xem nâng cấp"
        if purchased:
            card.add_theme_stylebox_override("disabled", _compact_style(Color("282b31"), Color("4b4c53")))
        elif kind == ChessPiece.Kind.QUEEN:
            var queen_fill: Color = Color("59452a") if kind == selected_kind else Color("443725")
            card.add_theme_stylebox_override("normal", _compact_style(queen_fill, UIFactory.GOLD))
        elif kind == selected_kind:
            card.add_theme_stylebox_override("normal", _compact_style(Color("394558"), UIFactory.GOLD))
        else:
            card.add_theme_stylebox_override("normal", _compact_style(Color("242b3b"), Color("46516a")))
    for child in branch_box.get_children():
        branch_box.remove_child(child)
        child.queue_free()
    if selected_kind < 0:
        detail_title.text = "CHỌN MỘT LOẠI QUÂN"
        detail_body.text = "Nhấn biểu tượng để xem chi tiết hai hướng nâng cấp."
        return
    detail_title.text = "NÂNG CẤP %s" % TITLES[selected_kind]
    if game.upgrade_by_kind.has(selected_kind):
        var branch: String = String(game.upgrade_by_kind[selected_kind])
        detail_body.text = "ĐÃ NÂNG CẤP: %s · Không thể đổi nhánh." % NAMES[branch]
        return
    detail_body.text = "Nâng cấp áp dụng cho mọi quân cùng loại trong run."
    var chosen_kind: int = selected_kind
    for branch in BRANCHES[chosen_kind]:
        var branch_id: String = String(branch)
        var cost: int = int(GameManager.UPGRADE_COSTS[branch_id])
        var enabled: bool = (not game.merchant_bought or game.familiarization_run) and game.tokens >= cost
        var card := Button.new()
        card.text = ""
        card.custom_minimum_size = Vector2(258, 192)
        card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        card.add_theme_stylebox_override("normal", _compact_style(Color("242b3b"), Color("46516a")))
        card.add_theme_stylebox_override("hover", _compact_style(Color("343e52"), UIFactory.GOLD))
        card.add_theme_stylebox_override("pressed", _compact_style(Color("725630"), UIFactory.GOLD))
        card.add_theme_stylebox_override("disabled", _compact_style(Color("191d27"), Color("303746")))
        card.disabled = not enabled
        card.pressed.connect(func() -> void: _purchase(chosen_kind, branch_id))
        branch_box.add_child(card)
        card.tooltip_text = "%s · %d token" % [NAMES[branch_id], cost]
        # Decorative icon at the top-right, while heading/price remain aligned left.
        var branch_art := TextureRect.new()
        branch_art.texture = UpgradeIcons.get_icon(branch_id)
        branch_art.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
        branch_art.offset_left = -77.0
        branch_art.offset_top = 8.0
        branch_art.offset_right = -12.0
        branch_art.offset_bottom = 73.0
        branch_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        branch_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        branch_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
        card.add_child(branch_art)
        var body := MarginContainer.new()
        body.mouse_filter = Control.MOUSE_FILTER_IGNORE
        body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        body.add_theme_constant_override("margin_left", 12)
        body.add_theme_constant_override("margin_right", 12)
        body.add_theme_constant_override("margin_top", 8)
        body.add_theme_constant_override("margin_bottom", 6)
        card.add_child(body)
        var contents := VBoxContainer.new()
        contents.mouse_filter = Control.MOUSE_FILTER_IGNORE
        contents.add_theme_constant_override("separation", 2)
        body.add_child(contents)
        var heading := _fit_label(NAMES[branch_id], 18, UIFactory.TEXT if enabled else UIFactory.MUTED)
        heading.add_theme_font_override("font", UIFactory.medieval_font())
        heading.mouse_filter = Control.MOUSE_FILTER_IGNORE
        contents.add_child(heading)
        var price := _fit_label("%d TOKEN" % cost, 15, UIFactory.GOLD if enabled else UIFactory.MUTED)
        price.mouse_filter = Control.MOUSE_FILTER_IGNORE
        contents.add_child(price)
        var gap := Control.new()
        gap.custom_minimum_size.y = 6
        gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
        contents.add_child(gap)
        var description := _fit_label(DESCRIPTIONS[branch_id], 13, UIFactory.TEXT if enabled else UIFactory.MUTED)
        description.mouse_filter = Control.MOUSE_FILTER_IGNORE
        description.size_flags_vertical = Control.SIZE_EXPAND_FILL
        contents.add_child(description)

func _purchase(kind: int, branch: String) -> void:
    if game.buy_upgrade(Vector2i(-1, -1), kind, branch):
        selected_kind = -1
        _refresh()
        _set_npc_speech("Đa tạ hiệp sĩ! Trong phòng luyện tập, ngài có thể chọn thêm nâng cấp cho những loại quân khác, hoặc chuyển sang chuẩn bị đội hình." if game.familiarization_run else "Đa tạ hiệp sĩ! Chúc ngài chiến thắng. Hãy chuẩn bị đội hình thật tốt cho trận tới!")
        npc_button.text = "ĐẾN CỬA HÀNG QUÂN"
        npc_button.pressed.connect(_go_after_purchase, CONNECT_ONE_SHOT)
        continue_button.text = "ĐẾN CỬA HÀNG QUÂN"

func _go_after_purchase() -> void:
    if game.level == 10:
        app.show_screen("menu")
    else:
        app.show_screen("preparation")
