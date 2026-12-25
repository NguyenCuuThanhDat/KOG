# KOG V1.0.3 – Hotfix 02 (Token / Truy nã)

## Lỗi đã xử lý

- `BattleEvents.capture_reward()` từng gọi `game._reward_for_enemy()` khi `game == null` ở màn đầu tiên, dẫn tới `Invalid call. Nonexistent function '_reward_for_enemy' in base 'Nil'`.
- Sửa `reset_game()` để gắn `BattleEvents` vào `GameManager` cả khi không có sự kiện.
- Tách rõ hai hệ thống thưởng: `GameManager._reward_for_enemy()` tính token thông thường, còn `BattleEvents.register_bounty_capture()` chỉ ghi nhận mục tiêu Truy nã. `GameManager._capture_token_reward()` trả `0` cho mục tiêu Truy nã hợp lệ và trả giá trị thường cho các quân khác.
- Thêm bảo vệ `audit_paid` để thưởng kiểm toán không bị cấp lặp và chặn `_finish()` bị gọi hai lần.
- Thông báo kết thúc hiển thị tổng token sau khi tính kiểm toán.

## Quy tắc cần kiểm thử

1. Chơi Cơ bản màn 1, bắt Tốt địch: +5 TOKEN ngay, không lỗi Nil.
2. Nâng cao không có Truy nã: Tốt thường +5, Mã/Tượng thường +15, Xe +25, Hậu +45, tinh nhuệ x2.
3. Truy nã: bắt mục tiêu trong thời hạn: chưa cộng ngay, chỉ ghi nhận.
4. Truy nã: bắt quân không bị truy nã: nhận thưởng bình thường ngay.
5. Kết thúc nhiệm vụ đủ mục tiêu trong hạn: kiểm toán thưởng tổng giá gốc x5, hoặc x30 nếu danh sách truy nã có quân tinh nhuệ.
6. Chưa đủ mục tiêu: kiểm toán thưởng tổng giá gốc đã hạ x2; mục tiêu còn lại sau khi hết hạn trở thành quân thường và có thưởng thường khi bị bắt.
7. Giao diện kết quả: popup kiểm toán xuất hiện đúng một lần, token tổng hiển thị đúng.
8. Thử các kiểu bắt quân: di chuyển trực tiếp, Mã giẫm đạp, Xe xuyên phá, Tượng bắn tỉa.

Ghi chú: chưa thể chạy Godot 4.7.2 trong môi trường tạo gói; cần test gameplay trên Godot Editor.
