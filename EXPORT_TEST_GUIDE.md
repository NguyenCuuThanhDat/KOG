# KOG – Hướng dẫn xuất bản test Windows và Android

## Chuẩn bị chung
1. Giải nén, mở `project.godot` bằng Godot 4.x.
2. Chạy F5 và kiểm thử màn chiến đấu, màn chuẩn bị, thương nhân, BGM/SFX, chuyển cửa sổ/fullscreen.
3. Trong menu **Editor → Manage Export Templates**, tải export templates khớp chính xác phiên bản Godot đang dùng.
4. Vào **Project → Export** để tạo preset cho từng nền tảng.

## Windows PC
1. Project → Export → Add → **Windows Desktop**.
2. Để chế độ debug khi thử nội bộ; chọn output `builds/windows/KOG_Test.exe` (tạo folder trước nếu cần).
3. Chọn **Export Project**. Nếu xuất ra file `.pck` riêng thì gửi cùng `.exe`.
4. Chạy file `.exe` trên máy không có Godot, kiểm tra điều khiển chuột, fullscreen, âm thanh, lưu dữ liệu.

## Android APK
1. Cài OpenJDK 17 và Android SDK (có thể qua Android Studio).
2. Editor → Editor Settings → Export → Android: chỉ đường dẫn **Java SDK Path** và **Android SDK Path**.
3. Project → Export → Add → **Android**. Thiết lập package ID ví dụ `com.example.kogtest` (đổi thành ID thuộc quyền quản lý của bạn), tên ứng dụng, icon và bản debug.
4. Chọn APK để test nội bộ và **Export Project**, tạo `KOG_Test.apk`.
5. Kết nối điện thoại Android, bật USB debugging và cài APK bằng `adb install -r KOG_Test.apk`, hoặc chuyển APK qua điện thoại để cài khi được cho phép.
6. Kiểm tra màn hình ngang, thao tác cảm ứng, cỡ chữ, FPS và nhạc/SFX trên thiết bị thật.

**Lưu ý quan trọng:** Giao diện dự án đang ưu tiên 1220×820 theo tỷ lệ ngang; Android portrait cần một đợt responsive riêng, đặc biệt bàn cờ 672px và HUD bên cạnh. Vẫn có thể xuất APK thử nghiệm nhưng chưa nên coi là tối ưu cho điện thoại.

Tài liệu chính thức: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_windows.html và https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html
