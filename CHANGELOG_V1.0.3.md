# KOG – King of Mercenary V1.0.3

## Giao diện mua quân
- Thẻ quân hàng ngang: hình quân và tên bên trái, giá token bên phải.
- Bỏ nút “Quân đã mua”; giữ “Hoàn tác” cho giao dịch mới nhất của lượt chuẩn bị.
- Nút “Trở về thương nhân” được đưa xuống cùng hàng với “Hoàn tác” trong chế độ Nâng cao.

## Sự kiện ngẫu nhiên – Nâng cao
- Từ màn 4 trở đi, mỗi màn có 40% khả năng có một trong bốn sự kiện.
- Ngập lụt: hai hàng A4–H4/A5–H5 trở thành sông; mọi loại quân phải di chuyển từng ô khi vào/vượt sông.
- Núi lửa: 4–7 ô nham thạch ở những ô không có quân khi trận bắt đầu. Tốt chết khi vào nham thạch lần thứ hai; quân khác lần thứ ba; đứng tại chỗ qua hai lượt của chính phe đó cũng chết.
- Truy nã: chọn 1–3 quân địch, gắn ống ngắm đỏ và $. Giới hạn 9–20 lượt Trắng theo số lượng và khoảng cách mục tiêu. Token của mục tiêu truy nã chỉ được kiểm toán sau trận. Hoàn thành: tổng giá gốc ×5, hoặc ×30 khi danh sách có quân tinh nhuệ; thất bại/thiếu: tổng giá gốc đã bắt ×2. Sau hạn, quân chưa bắt trở lại bình thường và cho tiền ăn quân bình thường.
- Sao băng: cảnh báo ngẫu nhiên sau 4–8 lượt tổng hợp, khoanh vùng 3×3 và tâm tím; mỗi phe có 2 lượt để di tản, sau đó tất cả quân trong vùng bị tiêu diệt. Tối đa ba đợt; tính lại khoảng chờ sau mỗi lần rơi.

## Âm thanh và luyện tập
- Thêm 4 BGM sự kiện OGG nguyên bản, chỉ phát trong màn trận đấu có sự kiện.
- Chế độ Làm quen cơ chế: công tắc sự kiện và lựa chọn Ngẫu nhiên/Ngập lụt/Núi lửa/Truy nã/Sao băng.

## Giới hạn kiểm thử
- Đã kiểm tra cấu trúc mã nguồn, tài nguyên và ZIP; cần thử trong Godot 4.7.2 để xác nhận tương tác runtime, UI, AI và âm thanh.
