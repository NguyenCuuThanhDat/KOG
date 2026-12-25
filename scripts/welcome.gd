extends Control

func setup(app: Control, _game: GameManager) -> void:
    UIFactory.background(self)
    var col := UIFactory.center_column(self, 680.0)
    col.add_child(UIFactory.label("KOG", 49))
    col.add_child(UIFactory.label("KING OF MERCENARY", 23))
    col.add_child(UIFactory.label("CHIẾN THUẬT · LÍNH ĐÁNH THUÊ · SINH TỒN", 14))
    var logos := HBoxContainer.new()
    logos.alignment = BoxContainer.ALIGNMENT_CENTER
    logos.add_theme_constant_override("separation", 24)
    col.add_child(logos)
    for file_name in ["kog_icon_royal.png", "kog_icon_mercenary.png"]:
        var img := TextureRect.new()
        img.texture = load("res://assets/branding/" + file_name)
        img.custom_minimum_size = Vector2(170, 170)
        img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        logos.add_child(img)
    col.add_child(HSeparator.new())
    col.add_child(UIFactory.label("BẠN LÀ NGƯỜI MỚI HAY ĐÃ BIẾT CHƠI?", 21))
    col.add_child(UIFactory.label("Người mới sẽ được hướng dẫn từng cơ chế trước khi bắt đầu.\nBạn có thể xem lại hướng dẫn trong sảnh chính.", 15))
    UIFactory.button(col, "TÔI LÀ NGƯỜI MỚI · XEM HƯỚNG DẪN", func(): app.show_tutorial())
    UIFactory.button(col, "TÔI ĐÃ BIẾT CHƠI · VÀO SẢNH", func(): app.show_screen("menu"))
