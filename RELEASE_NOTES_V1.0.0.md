# KOG – KING OF MERCENARY – V1.0.0

**Bản đóng gói mã nguồn hoàn chỉnh để chuẩn bị xuất bản test Windows và Android.**

## Thay đổi chốt phiên bản
- Chế độ **Cơ bản** giữ nguyên khúc dạo đầu Vị vua lưu vong.
- Chế độ **Nâng cao** có khúc dạo đầu riêng gồm ba trang: Thương nhân thần bí lang thang trên con đường vô tận, vừa đi vừa huýt sáo; cuộc gặp trong tương lai; lựa chọn nâng cấp.
- Dùng **ảnh số 1** trong hai mẫu thương nhân nhìn từ sau lưng. File gốc được giữ trong `assets/story/mystic_merchant_image_1_original.png`. Ảnh nền dùng trong game đã được xử lý riêng để bỏ bảng thoại minh họa in sẵn, tránh bị lặp với UI thật của Godot.
- Nhấn **TIẾP THEO** hoặc **BỎ QUA** để vào màn chiến đấu chính.
- Đồng bộ tên project và dòng phiên bản của menu chính thành **V1.0.0**.

## Chạy trong Godot
1. Giải nén dự án và mở `project.godot` bằng Godot 4.x (ưu tiên 4.7.2 nếu đang dùng phiên bản đó).
2. Chờ Godot import hình ảnh/âm thanh rồi nhấn **F5**.
3. Vào **CHƠI → NÂNG CAO** để thử intro mới.
4. Kiểm tra **CHƠI → CƠ BẢN** để bảo đảm intro cũ không thay đổi.

## Trước khi xuất PC/Android
- Kiểm tra cả 2 chế độ, thưởng token, thương nhân, cửa hàng, phong cấp, nâng cấp và boss.
- Kiểm tra BGM/SFX bên ngoài Godot bằng bản EXE Debug.
- Kiểm tra giao diện cảm ứng và tỷ lệ khung hình trên thiết bị Android thực tế.
- Cài Export Templates đúng bản Godot. Muốn xuất APK không cần Android Studio đầy đủ, có thể dùng OpenJDK và Android SDK Command-line Tools.
- Xem `EXPORT_WINDOWS_ANDROID_V1.0.0.md` để thực hiện các bước export.

## Phạm vi kiểm chứng
Kiểm tra tài nguyên và cấu trúc gói ZIP tự động; chưa chạy trực tiếp Godot hoặc biên dịch EXE/APK trong môi trường hiện tại. Bản V1.0.0 là mốc phiên bản dự án, chưa phải chứng nhận đã thử nghiệm mọi chức năng hay bản phát hành lên cửa hàng ứng dụng.
