# KOG V1.0.3 — Hotfix 01 (GDScript parser)

- Đã sửa lỗi `Parser Error: Expected "else" after ternary operator condition` tại `scripts/battle.gd`, dòng 290 cũ.
- Nguyên nhân: biểu thức ghép `endgame_status()` thiếu nhánh `else` trong toán tử ba ngôi.
- Cách sửa: tách nội dung HUD thành `Array[String]`, chỉ nối các trạng thái không rỗng bằng dấu xuống dòng.
- Không thay đổi cơ chế sự kiện hoặc dữ liệu gameplay.
- Cần mở lại project trong Godot 4.7.2, xóa lỗi Debugger cũ, chạy F5 để xác minh.
