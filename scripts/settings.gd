extends Control

func setup(app: Control, _game: GameManager) -> void:
    UIFactory.background(self)
    var scroll := ScrollContainer.new()
    add_child(scroll)
    scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    var center := CenterContainer.new()
    center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    center.size_flags_vertical = Control.SIZE_EXPAND_FILL
    scroll.add_child(center)
    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2(540, 0)
    panel.add_theme_stylebox_override("panel", UIFactory.style(UIFactory.PANEL, UIFactory.GOLD, 8))
    center.add_child(panel)
    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 12)
    panel.add_child(col)
    col.add_child(UIFactory.label("CÀI ĐẶT", 30))
    UIFactory.royal_divider(col)

    var music: MusicManager = app.music
    var volume_caption := UIFactory.label("NHẠC NỀN (BGM) · %d%%" % int(music.music_percent), 18)
    col.add_child(volume_caption)
    var music_slider := HSlider.new()
    music_slider.min_value = 0.0
    music_slider.max_value = 100.0
    music_slider.step = 1.0
    music_slider.value = music.music_percent
    col.add_child(music_slider)
    music_slider.value_changed.connect(func(v: float) -> void:
        music.set_music_volume(v)
        volume_caption.text = "NHẠC NỀN (BGM) · %d%%" % int(v)
    )

    var effect_caption := UIFactory.label("HIỆU ỨNG (SFX) · %d%%" % int(music.effects_percent), 18)
    col.add_child(effect_caption)
    var sfx_slider := HSlider.new()
    sfx_slider.min_value = 0.0
    sfx_slider.max_value = 100.0
    sfx_slider.step = 1.0
    sfx_slider.value = music.effects_percent
    col.add_child(sfx_slider)
    sfx_slider.value_changed.connect(func(v: float) -> void:
        music.set_sfx_volume(v)
        effect_caption.text = "HIỆU ỨNG (SFX) · %d%%" % int(v)
    )

    var diagnostic := UIFactory.label("", 13)
    diagnostic.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    col.add_child(diagnostic)
    var refresh := func() -> void:
        diagnostic.text = music.diagnostics()
    UIFactory.button(col, "PHÁT LẠI NHẠC SẢNH", func() -> void:
        music.current_track = ""
        music.play_track("menu")
        refresh.call()
    )
    UIFactory.button(col, "NGHE THỬ ÂM SẮC SẮC LỆNH", func() -> void:
        music.play_sfx("royal_decree")
        refresh.call()
    )
    UIFactory.button(col, "NGHE THỬ ÂM THANH CHIẾN THẮNG", func() -> void:
        music.play_sfx("victory_fanfare")
        refresh.call()
    )
    UIFactory.button(col, "NGHE THỬ ÂM THANH THẤT BẠI", func() -> void:
        music.play_sfx("defeat_sting")
        refresh.call()
    )
    UIFactory.button(col, "NGHE THỬ SFX", func() -> void:
        music.play_sfx("capture")
        refresh.call()
    )
    UIFactory.button(col, "KIỂM TRA TRẠNG THÁI ÂM THANH", func() -> void: refresh.call())
    refresh.call()
    var note := UIFactory.label("Nếu Playing=true nhưng vẫn im lặng, kiểm tra nút loa trong Godot (góc trên Game), Windows Volume Mixer, thiết bị đầu ra, rồi thử chạy bản EXE ngoài Editor.", 13)
    col.add_child(note)

    UIFactory.royal_divider(col)
    col.add_child(UIFactory.label("Chế độ hiển thị", 18))
    var mode := OptionButton.new()
    mode.add_item("Cửa sổ (Windowed)", 0)
    mode.add_item("Toàn màn hình (Fullscreen)", 1)
    mode.select(1 if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else 0)
    col.add_child(mode)
    col.add_child(UIFactory.label("Độ phân giải cửa sổ", 18))
    var resolution := OptionButton.new()
    var saved: Vector2i = DisplaySettings.saved_size()
    var selected_index := 2
    for i in range(DisplaySettings.RESOLUTIONS.size()):
        var r: Vector2i = DisplaySettings.RESOLUTIONS[i]
        resolution.add_item("%d × %d" % [r.x, r.y], i)
        if r == saved:
            selected_index = i
    resolution.select(selected_index)
    resolution.disabled = mode.selected == 1
    col.add_child(resolution)
    mode.item_selected.connect(func(index: int) -> void: resolution.disabled = index == 1)
    UIFactory.button(col, "ÁP DỤNG HIỂN THỊ", func() -> void:
        var selected_resolution: Vector2i = DisplaySettings.RESOLUTIONS[resolution.selected]
        DisplaySettings.apply(selected_resolution, mode.selected == 1)
    )
    UIFactory.button(col, "← TRỞ VỀ SẢNH", func() -> void: app.show_screen("menu"))
