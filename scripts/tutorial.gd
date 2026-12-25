extends Control

# A sandbox: no live run, tokens, history, or AI state is modified.
var app_ref: Control
var stage: int = 0
var board: KOGTutorialBoard
var title_label: Label
var instruction: Label
var status: Label
var counter: Label
var token_label: Label
var action_button: Button
var next_button: Button
var selected: Vector2i = Vector2i(-1, -1)
var completed: bool = false
var tokens: int = 0
var upgraded: bool = false
var ability_armed: bool = false

const TITLES := ["1 · DI CHUYỂN", "2 · BẮT QUÂN & TOKEN", "3 · MUA QUÂN & TRIỂN KHAI", "4 · NÂNG CAO: LÍNH GIÁO", "5 · NÂNG CAO: BẮN TỈA"]
const GUIDES := [
    "Nhấn Hậu trắng, sau đó nhấn ô có dấu xanh để di chuyển. Đây là bàn cờ luyện tập, không có AI phản công.",
    "Chọn Xe trắng và bắt Tốt đen trên cùng cột. Bắt Tốt nhận 5 token. Trong trận thật, AI sẽ đi sau bạn.",
    "Sau khi thắng màn, token dùng để mua quân. Nhấn MUA TỐT (10 token), rồi chọn ô xuất phát được tô sáng.",
    "Thương nhân chỉ xuất hiện trong chế độ Nâng cao. Minh họa nhánh Lính giáo: chọn Tốt chưa đi rồi nhấn KỸ NĂNG để chuyển đổi. Lính giáo ăn thẳng hoặc chéo, tối đa 2 Tốt mỗi trận.",
    "Minh họa nhánh Tượng bắn tỉa: chọn Tượng, nhấn KỸ NĂNG, rồi chọn quân địch đầu tiên trên đường chéo. Tượng không rời ô và mỗi Tượng chỉ bắn một lần mỗi trận."
]

func setup(app: Control, _game: GameManager) -> void:
    app_ref = app
    UIFactory.background(self)
    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 20)
    margin.add_theme_constant_override("margin_right", 20)
    margin.add_theme_constant_override("margin_top", 16)
    margin.add_theme_constant_override("margin_bottom", 16)
    add_child(margin)

    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 7)
    margin.add_child(column)
    var header := HBoxContainer.new()
    header.add_theme_constant_override("separation", 12)
    column.add_child(header)
    var heading := UIFactory.label("KOG · HỌC VIỆN CHIẾN THUẬT", 23)
    heading.autowrap_mode = TextServer.AUTOWRAP_OFF
    heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    header.add_child(heading)
    counter = UIFactory.label("", 16)
    counter.autowrap_mode = TextServer.AUTOWRAP_OFF
    header.add_child(counter)

    var content := HBoxContainer.new()
    content.add_theme_constant_override("separation", 18)
    content.size_flags_vertical = Control.SIZE_EXPAND_FILL
    column.add_child(content)
    board = KOGTutorialBoard.new()
    content.add_child(board)
    board.cell_pressed.connect(_on_cell)

    var sidebar := PanelContainer.new()
    sidebar.custom_minimum_size.x = 475
    sidebar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sidebar.add_theme_stylebox_override("panel", UIFactory.style(Color("211d20"), Color("98703e"), 6))
    content.add_child(sidebar)
    var m := MarginContainer.new()
    for side in ["margin_left", "margin_right"]:
        m.add_theme_constant_override(side, 15)
    m.add_theme_constant_override("margin_top", 14)
    m.add_theme_constant_override("margin_bottom", 14)
    sidebar.add_child(m)
    var right := VBoxContainer.new()
    right.add_theme_constant_override("separation", 12)
    m.add_child(right)
    title_label = UIFactory.label("", 23)
    title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    right.add_child(title_label)
    right.add_child(HSeparator.new())
    var section := UIFactory.label("MỤC TIÊU TRONG TRẬN", 13)
    section.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    section.add_theme_color_override("font_color", UIFactory.GOLD)
    right.add_child(section)
    instruction = UIFactory.label("", 16)
    instruction.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    instruction.custom_minimum_size.y = 125
    right.add_child(instruction)
    token_label = UIFactory.label("", 19)
    token_label.autowrap_mode = TextServer.AUTOWRAP_OFF
    token_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    token_label.add_theme_color_override("font_color", UIFactory.GOLD)
    right.add_child(token_label)
    action_button = UIFactory.button(right, "", func(): _on_action())
    status = UIFactory.label("", 16)
    status.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    status.custom_minimum_size.y = 85
    right.add_child(status)
    var spacer := Control.new()
    spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
    right.add_child(spacer)
    var bottom_caption := UIFactory.label("BÀN CỜ HUẤN LUYỆN · 8×8 · KHÔNG TÍNH KỶ LỤC", 12)
    right.add_child(bottom_caption)
    var nav := HBoxContainer.new()
    nav.add_theme_constant_override("separation", 8)
    right.add_child(nav)
    var back := UIFactory.button(nav, "BÀI TRƯỚC", func(): _change_stage(-1))
    back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    next_button = UIFactory.button(nav, "", func(): _change_stage(1))
    next_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    UIFactory.button(right, "RỜI HỌC VIỆN · VỀ SẢNH", func(): app_ref.show_screen("menu"))
    _load_stage()

func _load_stage() -> void:
    selected = Vector2i(-1, -1)
    completed = false
    ability_armed = false
    upgraded = false
    tokens = 15 if stage == 2 else 0
    board.selected = selected
    board.hints.clear()
    board.focus = Vector2i(-1, -1)
    match stage:
        0: board.pieces = {Vector2i(2, 5): "Q", Vector2i(5, 0): "k"}
        1: board.pieces = {Vector2i(2, 5): "R", Vector2i(2, 2): "p", Vector2i(5, 0): "k"}
        2: board.pieces = {Vector2i(4, 7): "K", Vector2i(3, 7): "Q"}
        3: board.pieces = {Vector2i(2, 6): "P", Vector2i(2, 5): "p"}
        4: board.pieces = {Vector2i(1, 6): "B", Vector2i(3, 4): "p", Vector2i(5, 2): "p"}
    title_label.text = TITLES[stage]
    instruction.text = GUIDES[stage]
    counter.text = "BÀI THỰC HÀNH %d / %d   ·   CƠ BẢN → NÂNG CAO" % [stage + 1, TITLES.size()]
    status.text = "Hãy làm theo chỉ dẫn để mở bài tiếp theo."
    action_button.visible = stage >= 2
    action_button.text = "MUA TỐT · 10 TOKEN" if stage == 2 else "KỸ NĂNG"
    _refresh()

func _refresh() -> void:
    board.queue_redraw()
    token_label.text = "NGÂN KHỐ · %d TOKEN" % tokens if stage <= 2 else "THỬ NÂNG CẤP · KHÔNG TỐN TOKEN"
    action_button.disabled = completed or (stage == 2 and tokens < 10) or (stage >= 3 and selected == Vector2i(-1, -1)) or (stage == 3 and upgraded) or (stage == 4 and ability_armed) or (stage == 2 and tokens == 5)
    next_button.disabled = not completed
    next_button.text = "HOÀN TẤT · VỀ SẢNH" if stage == TITLES.size() - 1 else "BÀI TIẾP THEO →"

func _on_cell(cell: Vector2i) -> void:
    if completed:
        return
    if stage == 0:
        if cell == Vector2i(2, 5):
            _select(cell, [Vector2i(2, 3), Vector2i(4, 5)])
            status.text = "Tốt! Bây giờ chọn một ô xanh."
        elif selected == Vector2i(2, 5) and cell in board.hints:
            board.pieces.erase(selected)
            board.pieces[cell] = "Q"
            _finish("Bạn đã di chuyển Hậu thành công!")
    elif stage == 1:
        if cell == Vector2i(2, 5):
            _select(cell, [Vector2i(2, 2)])
            status.text = "Nhấn Tốt đen ở cùng cột để bắt."
        elif selected == Vector2i(2, 5) and cell == Vector2i(2, 2):
            board.pieces.erase(selected)
            board.pieces[cell] = "R"
            tokens += 5
            _finish("Bắt quân thành công! +5 token.")
    elif stage == 2:
        if tokens == 5 and cell == Vector2i(0, 6):
            board.pieces[cell] = "P"
            _finish("Đã triển khai Tốt vào ô được đánh dấu trên bàn cờ huấn luyện.")
    elif stage == 3:
        if cell == Vector2i(2, 6):
            _select(cell, [])
            status.text = "Nhấn KỸ NĂNG để hóa Lính giáo."
        elif upgraded and cell == Vector2i(2, 5):
            board.pieces.erase(cell)
            board.pieces.erase(Vector2i(2, 6))
            board.pieces[cell] = "S"
            _finish("Lính giáo đã bắt quân ngay phía trước!")
    elif stage == 4:
        if cell == Vector2i(1, 6):
            _select(cell, [])
            status.text = "Nhấn KỸ NĂNG để ngắm bắn."
        elif ability_armed and cell == Vector2i(3, 4):
            board.pieces.erase(cell)
            _finish("Bắn trúng quân đầu tiên trên đường chéo! Tượng vẫn ở nguyên vị trí.")
        elif ability_armed and cell == Vector2i(5, 2):
            status.text = "Không thể bắn xuyên quân! Hãy chọn Tốt ở D4."
    _refresh()

func _select(cell: Vector2i, moves: Array[Vector2i]) -> void:
    selected = cell
    board.selected = cell
    board.hints = moves

func _on_action() -> void:
    if stage == 2 and tokens >= 10:
        tokens -= 10
        board.focus = Vector2i(0, 6)
        board.hints = [Vector2i(0, 6)]
        action_button.disabled = true
        status.text = "Đã mua Tốt. Nhấn ô xanh ở cột A, hàng 2 để đặt quân."
    elif stage == 3 and selected == Vector2i(2, 6):
        upgraded = true
        board.pieces[selected] = "S"
        board.hints = [Vector2i(2, 5)]
        action_button.disabled = true
        status.text = "Đã hóa Lính giáo. Nhấn quân địch ngay phía trước."
    elif stage == 4 and selected == Vector2i(1, 6):
        ability_armed = true
        board.hints = [Vector2i(3, 4)]
        action_button.disabled = true
        status.text = "Đã ngắm bắn. Chọn Tốt đen gần nhất trên đường chéo."
    _refresh()

func _finish(message: String) -> void:
    completed = true
    selected = Vector2i(-1, -1)
    board.selected = selected
    board.hints.clear()
    board.focus = Vector2i(-1, -1)
    status.text = "✓ " + message + "\nNhấn BÀI TIẾP THEO để tiếp tục."

func _change_stage(delta: int) -> void:
    if delta > 0 and not completed:
        return
    if stage == TITLES.size() - 1 and delta > 0:
        app_ref.show_screen("menu")
        return
    stage = clampi(stage + delta, 0, TITLES.size() - 1)
    _load_stage()
