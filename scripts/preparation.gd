extends Control

var game: GameManager
var board_view: ChessBoard
var status_label: Label
var token_label: Label
var shop_buttons: Dictionary = {}
var undo_button: Button
var app_root: Control
const SHOP_ORDER: Array[int] = [ChessPiece.Kind.PAWN, ChessPiece.Kind.KNIGHT, ChessPiece.Kind.BISHOP, ChessPiece.Kind.ROOK, ChessPiece.Kind.QUEEN]
const NAMES := {ChessPiece.Kind.PAWN: "TỐT", ChessPiece.Kind.KNIGHT: "MÃ", ChessPiece.Kind.BISHOP: "TƯỢNG", ChessPiece.Kind.ROOK: "XE", ChessPiece.Kind.QUEEN: "HẬU"}
const FILENAMES := {ChessPiece.Kind.PAWN: "white_pawn.png", ChessPiece.Kind.KNIGHT: "white_knight.png", ChessPiece.Kind.BISHOP: "white_bishop.png", ChessPiece.Kind.ROOK: "white_rook.png", ChessPiece.Kind.QUEEN: "white_queen.png"}

func setup(app: Control, manager: GameManager) -> void:
    game = manager
    app_root = app
    UIFactory.background(self)
    var stage := UIFactory.fit_stage(self, Vector2(1180, 780), 8.0)
    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    stage.add_child(center)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 20)
    center.add_child(row)
    board_view = ChessBoard.new()
    board_view.game = game
    row.add_child(board_view)
    board_view.square_clicked.connect(game.click_square)

    var sidebar := PanelContainer.new()
    sidebar.custom_minimum_size.x = 350
    sidebar.add_theme_stylebox_override("panel", UIFactory.style(Color("1e1b20"), Color("98703e"), 8))
    row.add_child(sidebar)
    UIFactory.royal_corners(sidebar, 0.5)
    var sidebar_margin := MarginContainer.new()
    sidebar_margin.add_theme_constant_override("margin_left", 14)
    sidebar_margin.add_theme_constant_override("margin_right", 14)
    sidebar_margin.add_theme_constant_override("margin_top", 12)
    sidebar_margin.add_theme_constant_override("margin_bottom", 12)
    sidebar.add_child(sidebar_margin)
    var col := VBoxContainer.new()
    col.custom_minimum_size.x = 320
    col.add_theme_constant_override("separation", 5)
    sidebar_margin.add_child(col)

    var title_panel := PanelContainer.new()
    title_panel.add_theme_stylebox_override("panel", UIFactory.royal_frame(Color("17151a"), Color("8c683d")))
    col.add_child(title_panel)
    var title_margin := MarginContainer.new()
    title_margin.add_theme_constant_override("margin_left", 8)
    title_margin.add_theme_constant_override("margin_right", 8)
    title_margin.add_theme_constant_override("margin_top", 8)
    title_margin.add_theme_constant_override("margin_bottom", 8)
    title_panel.add_child(title_margin)
    var title_col := VBoxContainer.new()
    title_col.add_theme_constant_override("separation", 4)
    title_margin.add_child(title_col)
    var title := UIFactory.label("CHUẨN BỊ MÀN %d" % (game.level + 1), 21)
    title.autowrap_mode = TextServer.AUTOWRAP_OFF
    title_col.add_child(title)
    var round_label := UIFactory.label("MÀN %d → %d" % [game.level, game.level + 1], 15)
    round_label.autowrap_mode = TextServer.AUTOWRAP_OFF
    title_col.add_child(round_label)

    var wallet_panel := PanelContainer.new()
    wallet_panel.add_theme_stylebox_override("panel", UIFactory.royal_frame(Color("17151a"), Color("8c683d")))
    col.add_child(wallet_panel)
    var wallet_margin := MarginContainer.new()
    wallet_margin.add_theme_constant_override("margin_left", 8)
    wallet_margin.add_theme_constant_override("margin_right", 8)
    wallet_margin.add_theme_constant_override("margin_top", 8)
    wallet_margin.add_theme_constant_override("margin_bottom", 8)
    wallet_panel.add_child(wallet_margin)
    var wallet_col := VBoxContainer.new()
    wallet_col.add_theme_constant_override("separation", 3)
    wallet_margin.add_child(wallet_col)
    wallet_col.add_child(UIFactory.label("NGÂN KHỐ", 15))
    var wallet := HBoxContainer.new()
    wallet.alignment = BoxContainer.ALIGNMENT_CENTER
    wallet.add_theme_constant_override("separation", 10)
    wallet_col.add_child(wallet)
    var coin := TextureRect.new()
    coin.texture = preload("res://assets/ui/gold_token.png")
    coin.custom_minimum_size = Vector2(46, 46)
    coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    wallet.add_child(coin)
    token_label = UIFactory.label("", 25)
    token_label.autowrap_mode = TextServer.AUTOWRAP_OFF
    token_label.custom_minimum_size.x = 195
    token_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    token_label.add_theme_color_override("font_color", Color("f8cc73"))
    wallet.add_child(token_label)
    var shop_header := PanelContainer.new()
    shop_header.add_theme_stylebox_override("panel", UIFactory.royal_frame(Color("17151a"), Color("8c683d")))
    col.add_child(shop_header)
    var shop_head_margin := MarginContainer.new()
    shop_head_margin.add_theme_constant_override("margin_left", 8)
    shop_head_margin.add_theme_constant_override("margin_right", 8)
    shop_head_margin.add_theme_constant_override("margin_top", 7)
    shop_head_margin.add_theme_constant_override("margin_bottom", 7)
    shop_header.add_child(shop_head_margin)
    shop_head_margin.add_child(UIFactory.label("CHỌN QUÂN CẦN MUA", 15))

    UIFactory.royal_divider(col)
    var grid := GridContainer.new()
    grid.columns = 2
    grid.add_theme_constant_override("h_separation", 10)
    grid.add_theme_constant_override("v_separation", 8)
    grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    col.add_child(grid)
    for kind in SHOP_ORDER:
        _add_shop_card(grid, kind)

    var info_panel := PanelContainer.new()
    info_panel.add_theme_stylebox_override("panel", UIFactory.royal_frame(Color("17151a"), Color("8c683d")))
    col.add_child(info_panel)
    var info_margin := MarginContainer.new()
    info_margin.add_theme_constant_override("margin_left", 8)
    info_margin.add_theme_constant_override("margin_right", 8)
    info_margin.add_theme_constant_override("margin_top", 8)
    info_margin.add_theme_constant_override("margin_bottom", 8)
    info_panel.add_child(info_margin)
    var info_col := VBoxContainer.new()
    info_col.add_theme_constant_override("separation", 4)
    info_margin.add_child(info_col)
    status_label = UIFactory.label("", 13)
    status_label.custom_minimum_size.y = 40
    status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    info_col.add_child(status_label)
    var hint := UIFactory.label("Chọn quân rồi nhấp ô xanh trên bàn cờ.", 12)
    hint.autowrap_mode = TextServer.AUTOWRAP_OFF
    info_col.add_child(hint)
    var actions := HBoxContainer.new()
    actions.add_theme_constant_override("separation", 7)
    col.add_child(actions)
    undo_button = UIFactory.button(actions, "↶ HOÀN TÁC", func() -> void: game.undo_last_purchase())
    undo_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    undo_button.custom_minimum_size = Vector2(0, 42)
    UIFactory.royal_button(undo_button)
    if game.advanced:
        var return_hub := UIFactory.button(actions, "← THƯƠNG NHÂN", func() -> void:
            game.cancel_pending_purchase()
            app_root.show_screen("merchant_hub")
        )
        return_hub.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        return_hub.custom_minimum_size = Vector2(0, 42)
        UIFactory.royal_button(return_hub)
    var start_panel := PanelContainer.new()
    start_panel.add_theme_stylebox_override("panel", UIFactory.royal_frame(Color("17151a"), Color("8c683d")))
    col.add_child(start_panel)
    var start_margin := MarginContainer.new()
    start_margin.add_theme_constant_override("margin_left", 6)
    start_margin.add_theme_constant_override("margin_right", 6)
    start_margin.add_theme_constant_override("margin_top", 6)
    start_margin.add_theme_constant_override("margin_bottom", 6)
    start_panel.add_child(start_margin)
    var launch := UIFactory.button(start_margin, "BẮT ĐẦU MÀN TIẾP THEO", func():
        game.next_level()
        app.show_screen("battle")
    )
    UIFactory.royal_button(launch, true)
    game.state_changed.connect(_refresh)
    _refresh()

func _add_shop_card(grid: GridContainer, kind: int) -> void:
    var card := Button.new()
    card.text = ""
    card.custom_minimum_size = Vector2(151, 74)
    card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    card.add_theme_stylebox_override("normal", UIFactory.royal_frame(Color("24242a"), Color("967346")))
    card.add_theme_stylebox_override("hover", UIFactory.royal_frame(Color("493728"), Color("f4cb75")))
    card.add_theme_stylebox_override("pressed", UIFactory.royal_frame(Color("624522"), UIFactory.GOLD))
    card.add_theme_stylebox_override("disabled", UIFactory.royal_frame(Color("1b1b20"), Color("47403a")))
    card.pressed.connect(game.begin_purchase.bind(kind))
    grid.add_child(card)
    shop_buttons[kind] = card

    # True layout containers, not giant sprites or absolute offsets. The
    # contents always stay inside the clickable card at mobile/desktop scale.
    var padding := MarginContainer.new()
    padding.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    padding.add_theme_constant_override("margin_left", 5)
    padding.add_theme_constant_override("margin_right", 6)
    padding.add_theme_constant_override("margin_top", 6)
    padding.add_theme_constant_override("margin_bottom", 6)
    padding.mouse_filter = Control.MOUSE_FILTER_IGNORE
    card.add_child(padding)

    var line := HBoxContainer.new()
    line.add_theme_constant_override("separation", 3)
    line.mouse_filter = Control.MOUSE_FILTER_IGNORE
    padding.add_child(line)

    var art := TextureRect.new()
    art.texture = load("res://assets/pieces/" + FILENAMES[kind])
    art.custom_minimum_size = Vector2(38, 50)
    art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    art.mouse_filter = Control.MOUSE_FILTER_IGNORE
    line.add_child(art)

    var name := UIFactory.label(NAMES[kind], 12)
    name.autowrap_mode = TextServer.AUTOWRAP_OFF
    name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    name.mouse_filter = Control.MOUSE_FILTER_IGNORE
    line.add_child(name)

    var price_col := VBoxContainer.new()
    price_col.custom_minimum_size.x = 32
    price_col.add_theme_constant_override("separation", 0)
    price_col.alignment = BoxContainer.ALIGNMENT_CENTER
    price_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
    line.add_child(price_col)
    var coin := TextureRect.new()
    coin.texture = preload("res://assets/ui/gold_token.png")
    coin.custom_minimum_size = Vector2(20, 20)
    coin.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
    price_col.add_child(coin)
    var price := UIFactory.label(str(GameManager.PRICES[kind]), 14)
    price.autowrap_mode = TextServer.AUTOWRAP_OFF
    price.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    price.add_theme_color_override("font_color", Color("f3c875"))
    price.mouse_filter = Control.MOUSE_FILTER_IGNORE
    price_col.add_child(price)

func _refresh() -> void:
    undo_button.disabled = game.purchases_this_round.is_empty()
    token_label.text = "%d TOKEN" % game.tokens
    status_label.text = game.message
    for kind in SHOP_ORDER:
        var card: Button = shop_buttons[kind]
        var unlocked: bool = kind != ChessPiece.Kind.QUEEN or game.level + 1 >= 6
        var slots: Array[Vector2i] = []
        if unlocked:
            slots = game.available_purchase_squares(kind)
        card.disabled = not unlocked or slots.is_empty() or game.tokens < GameManager.PRICES[kind]
        card.tooltip_text = "%s · %d token%s" % [NAMES[kind], GameManager.PRICES[kind], " · Mở từ màn 6 nếu Hậu đã mất" if not unlocked else ""]
        if game.pending_kind == kind:
            card.add_theme_stylebox_override("normal", UIFactory.royal_frame(Color("514027"), Color("ffd384")))
        else:
            card.add_theme_stylebox_override("normal", UIFactory.royal_frame(Color("24242a"), Color("967346")))
    board_view.queue_redraw()
