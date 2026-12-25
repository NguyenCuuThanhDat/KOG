extends Control

func setup(app: Control, _game: GameManager) -> void:
    UIFactory.background(self)
    var col := UIFactory.center_column(self)
    col.add_child(UIFactory.label("LỊCH SỬ", 32))
    col.add_child(UIFactory.label("Màn cao nhất đã tới: %d" % app.best_level, 22))
    col.add_child(UIFactory.label("Số run kết thúc: %d" % app.run_count, 20))
    col.add_child(UIFactory.label("Lưu thành tích tổng hợp tại user://rogue_chess_history.json", 13))
    UIFactory.button(col, "← TRỞ VỀ SẢNH", func(): app.show_screen("menu"))
