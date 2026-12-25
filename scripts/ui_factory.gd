class_name UIFactory
extends RefCounted

const BG := Color("0b0d13")
const PANEL := Color("272523")
const GOLD := Color("d6aa62")
const TEXT := Color("f5e9d2")
const MUTED := Color("b6a895")

static var _display_font: Font

static func medieval_font() -> Font:
    if _display_font == null:
        var font := SystemFont.new()
        # Use installed serif fonts; no external font assets required.
        font.font_names = PackedStringArray(["Cinzel", "Cormorant Garamond", "Palatino Linotype", "Georgia", "Noto Serif Display", "Noto Serif", "Liberation Serif", "DejaVu Serif"])
        _display_font = font
    return _display_font

static func decorate_title(label: Label) -> void:
    label.add_theme_font_override("font", medieval_font())
    label.add_theme_color_override("font_color", GOLD)
    label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
    label.add_theme_constant_override("shadow_offset_x", 2)
    label.add_theme_constant_override("shadow_offset_y", 3)
    label.add_theme_constant_override("outline_size", 1)
    label.add_theme_color_override("font_outline_color", Color("25170f"))

static func style(fill: Color, border: Color = Color("46516a"), radius: int = 5) -> StyleBoxFlat:
    var result := StyleBoxFlat.new()
    result.bg_color = fill
    result.border_color = border
    result.set_border_width_all(2)
    result.set_corner_radius_all(radius)
    result.content_margin_left = 20.0
    result.content_margin_right = 22.0
    result.content_margin_top = 16.0
    result.content_margin_bottom = 16.0
    return result

static func background(root: Control) -> void:
    # Reuse the same camp illustration as a dimmed, atmospheric backdrop.
    var bg := TextureRect.new()
    bg.texture = preload("res://assets/branding/main_menu_knight_camp.png")
    bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(bg)
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var veil := ColorRect.new()
    veil.color = Color(0.045, 0.043, 0.046, 0.91)
    veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(veil)
    veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var top := ColorRect.new()
    top.color = GOLD
    top.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(top)
    top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
    top.offset_bottom = 3.0
    var bottom := ColorRect.new()
    bottom.color = Color("7d5b36")
    bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(bottom)
    bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
    bottom.offset_top = -2.0

static func center_column(root: Control, width: float = 510.0) -> VBoxContainer:
    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.add_child(center)
    var panel := PanelContainer.new()
    panel.custom_minimum_size.x = width
    panel.add_theme_stylebox_override("panel", style(Color("211d20"), Color("98703e")))
    center.add_child(panel)
    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 15)
    panel.add_child(col)
    return col

static func label(text_value: String, font_size: int = 20) -> Label:
    var result := Label.new()
    result.text = text_value
    result.add_theme_font_size_override("font_size", font_size)
    if font_size >= 23:
        decorate_title(result)
    result.add_theme_color_override("font_color", TEXT)
    result.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    return result

static func button(parent: Node, caption: String, action: Callable, enabled: bool = true) -> Button:
    var result := Button.new()
    result.text = caption
    result.custom_minimum_size.y = 54
    result.add_theme_font_override("font", medieval_font())
    result.disabled = not enabled
    result.add_theme_stylebox_override("normal", style(Color("211d21"), Color("87683e")))
    result.add_theme_stylebox_override("hover", style(Color("453222"), GOLD))
    result.add_theme_stylebox_override("pressed", style(Color("684523"), GOLD))
    result.add_theme_stylebox_override("disabled", style(Color("18171b"), Color("49413a")))
    result.add_theme_color_override("font_color", TEXT)
    result.add_theme_color_override("font_hover_color", Color("ffd77e"))
    result.add_theme_color_override("font_focus_color", GOLD)
    result.add_theme_color_override("font_pressed_color", Color("ffe2a3"))
    result.add_theme_color_override("font_disabled_color", MUTED)
    result.add_theme_font_size_override("font_size", 17)
    result.pressed.connect(action)
    parent.add_child(result)
    return result


# Medieval skin shared by practice, merchant and deployment. Compact padding
# prevents StyleBox content margins from forcing controls off smaller screens.
static func royal_frame(fill: Color = Color("1e1b23"), accent: Color = GOLD) -> StyleBoxFlat:
    var frame := StyleBoxFlat.new()
    frame.bg_color = fill
    frame.border_color = accent
    frame.set_border_width_all(2)
    frame.set_corner_radius_all(7)
    frame.set_content_margin_all(3.0)
    frame.shadow_size = 5
    frame.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
    return frame

static func royal_button(button: Button, prominent: bool = false) -> void:
    button.add_theme_font_override("font", medieval_font())
    button.add_theme_font_size_override("font_size", 17)
    button.add_theme_color_override("font_color", Color("f3e3c7"))
    button.add_theme_color_override("font_hover_color", Color("ffda83"))
    button.add_theme_color_override("font_pressed_color", Color("fff1c9"))
    button.add_theme_color_override("font_focus_color", GOLD)
    button.add_theme_stylebox_override("normal", royal_frame(Color("3d2c1d") if prominent else Color("24212a"), GOLD if prominent else Color("967143")))
    button.add_theme_stylebox_override("hover", royal_frame(Color("674522") if prominent else Color("39303a"), Color("f0c878")))
    button.add_theme_stylebox_override("pressed", royal_frame(Color("775126"), Color("ffe2a0")))
    button.add_theme_stylebox_override("disabled", royal_frame(Color("25252a"), Color("62594c")))
    button.add_theme_stylebox_override("focus", royal_frame(Color.TRANSPARENT, Color("e9b65e")))

static func royal_divider(parent: Node) -> void:
    var line := HBoxContainer.new()
    line.add_theme_constant_override("separation", 8)
    parent.add_child(line)
    var first := HSeparator.new()
    first.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    first.modulate = GOLD
    line.add_child(first)
    var center_mark := Label.new()
    center_mark.text = "✦"
    center_mark.add_theme_color_override("font_color", GOLD)
    center_mark.add_theme_font_size_override("font_size", 17)
    line.add_child(center_mark)
    var second := HSeparator.new()
    second.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    second.modulate = GOLD
    line.add_child(second)

static func royal_corners(parent: Control, inset: float = 1.0) -> void:
    # Full-rect overlay anchors so ornaments follow their panels as resized.
    var overlay := Control.new()
    overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
    overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    parent.add_child(overlay)
    for corner in range(4):
        var mark := Label.new()
        mark.text = "◆"
        mark.custom_minimum_size = Vector2(18, 18)
        mark.add_theme_font_size_override("font_size", 15)
        mark.add_theme_color_override("font_color", Color("d7aa61"))
        mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
        overlay.add_child(mark)
        mark.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
        mark.anchor_left = 1.0 if corner % 2 == 1 else 0.0
        mark.anchor_right = mark.anchor_left
        mark.anchor_top = 1.0 if corner > 1 else 0.0
        mark.anchor_bottom = mark.anchor_top
        mark.offset_left = -18.0 - inset if corner % 2 == 1 else inset
        mark.offset_right = -inset if corner % 2 == 1 else 18.0 + inset
        mark.offset_top = -18.0 - inset if corner > 1 else inset
        mark.offset_bottom = -inset if corner > 1 else 18.0 + inset

static func fit_stage(root: Control, design_size: Vector2, padding: float = 12.0) -> Control:
    # Design at a stable logical size and scale the entire interface uniformly.
    # No layout is allowed to compress a price label to one character per line.
    var stage := Control.new()
    stage.size = design_size
    stage.mouse_filter = Control.MOUSE_FILTER_PASS
    root.add_child(stage)
    var relayout := func() -> void:
        if not is_instance_valid(root) or not is_instance_valid(stage):
            return
        var region := root.size - Vector2(padding * 2.0, padding * 2.0)
        var factor: float = minf(1.0, minf(region.x / design_size.x, region.y / design_size.y))
        factor = maxf(0.20, factor)
        stage.scale = Vector2(factor, factor)
        stage.position = (root.size - design_size * factor) / 2.0
    root.resized.connect(relayout)
    relayout.call_deferred()
    return stage
