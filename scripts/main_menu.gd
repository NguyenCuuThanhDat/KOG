extends Control

const CAMP_BACKGROUND: Texture2D = preload("res://assets/branding/main_menu_knight_camp.png")
const BRAND_ICON: Texture2D = preload("res://assets/branding/kog_icon_royal.png")
const GOLD := Color("f6c45c")
var shade: ColorRect
var logo: TextureRect
var game_name: Label
var subtitle: Label
var tagline: Label
var footer: Label
var buttons: Array[Button] = []

func setup(app: Control, _game: GameManager) -> void:
    var backdrop := TextureRect.new()
    backdrop.name = "CampfireBackground"
    backdrop.texture = CAMP_BACKGROUND
    backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(backdrop)
    backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    shade = ColorRect.new()
    shade.name = "NavigationShade"
    shade.color = Color(0.035, 0.048, 0.085, 0.76)
    shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(shade)

    logo = TextureRect.new()
    logo.texture = BRAND_ICON
    logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(logo)

    game_name = _text("KOG", 64, GOLD)
    game_name.add_theme_font_override("font", UIFactory.medieval_font())
    UIFactory.decorate_title(game_name)
    subtitle = _text("KING OF MERCENARY", 19, Color("e7c78c"))
    subtitle.add_theme_font_override("font", UIFactory.medieval_font())
    tagline = _text("VƯƠNG MIỆN KHÔNG DÀNH CHO KẺ YẾU", 14, Color("c4b6a0"))
    tagline.add_theme_font_override("font", UIFactory.medieval_font())

    _menu_button("CHƠI", func(): app.show_screen("modes"))
    _menu_button("KỶ LỤC", func(): app.show_screen("history"))
    _menu_button("CÀI ĐẶT", func(): app.show_screen("settings"))
    _menu_button("HƯỚNG DẪN", func(): app.show_tutorial())

    footer = _text("KOG  ·  V1.0.3  ·  MEDIEVAL FANTASY", 12, Color("a9a7a7"))
    resized.connect(_layout)
    _layout()

func _text(value: String, font_size: int, tint: Color) -> Label:
    var label := Label.new()
    label.text = value
    label.clip_text = true
    label.autowrap_mode = TextServer.AUTOWRAP_OFF
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_color", tint)
    add_child(label)
    return label

func _menu_button(caption: String, action: Callable) -> void:
    var button := Button.new()
    button.text = "✦   %s   ✦" % caption
    button.alignment = HORIZONTAL_ALIGNMENT_CENTER
    button.add_theme_font_override("font", UIFactory.medieval_font())
    button.add_theme_constant_override("outline_size", 1)
    button.add_theme_color_override("font_outline_color", Color("20140d"))
    button.add_theme_color_override("font_color", Color("f1e8d8"))
    button.add_theme_color_override("font_hover_color", GOLD)
    button.add_theme_color_override("font_pressed_color", Color("ffd987"))
    button.add_theme_color_override("font_focus_color", GOLD)
    button.add_theme_color_override("font_hover_pressed_color", GOLD)
    button.add_theme_stylebox_override("normal", _button_style(Color("201a1b", 0.95), Color("947044")))
    button.add_theme_stylebox_override("hover", _button_style(Color("50321f", 0.98), GOLD))
    button.add_theme_stylebox_override("pressed", _button_style(Color(0.22, 0.17, 0.10, 0.9), GOLD))
    button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
    button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    button.pressed.connect(action)
    add_child(button)
    buttons.append(button)

func _layout() -> void:
    var w: float = size.x
    var h: float = size.y
    if w < 1.0 or h < 1.0:
        return
    var compact: bool = w < 950.0 or h < 650.0
    var left_width: float = clampf(w * (0.42 if compact else 0.385), 275.0, 525.0)
    left_width = minf(left_width, w * 0.65)
    shade.position = Vector2.ZERO
    shade.size = Vector2(left_width + 20.0, h)
    var inset: float = clampf(w * 0.035, 20.0, 52.0)
    var logo_size: float = clampf(h * 0.12, 54.0, 94.0)
    var header_y: float = clampf(h * 0.085, 24.0, 80.0)
    logo.position = Vector2(inset, header_y)
    logo.size = Vector2(logo_size, logo_size)
    var text_x: float = inset + logo_size + 13.0
    var available: float = maxf(115.0, left_width - text_x - 13.0)
    game_name.position = Vector2(text_x, header_y)
    game_name.size = Vector2(available, logo_size * 0.64)
    game_name.add_theme_font_size_override("font_size", 43 if compact else 60)
    subtitle.position = Vector2(text_x, header_y + logo_size * 0.59)
    subtitle.size = Vector2(available, logo_size * 0.35)
    subtitle.add_theme_font_size_override("font_size", 10 if compact else 14)
    tagline.position = Vector2(inset, header_y + logo_size + 15.0)
    tagline.size = Vector2(left_width - inset - 12.0, 28.0)
    tagline.add_theme_font_size_override("font_size", 10 if compact else 13)
    var button_h: float = clampf(h * 0.073, 42.0, 60.0)
    var gap: float = clampf(h * 0.021, 9.0, 18.0)
    var button_y: float = maxf(header_y + logo_size + 72.0, h * 0.38)
    var max_bottom: float = h - 42.0
    if button_y + buttons.size() * button_h + (buttons.size() - 1) * gap > max_bottom:
        button_y = maxf(header_y + logo_size + 34.0, max_bottom - buttons.size() * button_h - (buttons.size() - 1) * gap)
    for i in range(buttons.size()):
        var button: Button = buttons[i]
        button.position = Vector2(inset, button_y + i * (button_h + gap))
        button.size = Vector2(maxf(190.0, left_width - inset - 22.0), button_h)
        button.add_theme_font_size_override("font_size", 17 if compact else 22)
    footer.position = Vector2(inset, h - 30.0)
    footer.size = Vector2(left_width - inset - 10.0, 22.0)
    footer.add_theme_font_size_override("font_size", 10 if compact else 12)

func _button_style(fill: Color, outline: Color) -> StyleBoxFlat:
    var style_box := StyleBoxFlat.new()
    style_box.bg_color = fill
    style_box.border_color = outline
    style_box.set_border_width_all(2)
    style_box.shadow_color = Color(0, 0, 0, 0.45)
    style_box.shadow_size = 4
    style_box.set_corner_radius_all(6)
    style_box.content_margin_left = 18.0
    style_box.content_margin_right = 18.0
    style_box.content_margin_top = 6.0
    style_box.content_margin_bottom = 6.0
    return style_box
