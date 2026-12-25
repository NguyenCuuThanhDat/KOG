# KOG V1.0.0 – Chuẩn bị xuất Windows EXE và Android APK

## Windows (.exe)
1. Cài **Godot 4.x** và **Export Templates** đúng phiên bản đang dùng (`Editor > Manage Export Templates`).
2. Mở project, chọn `Project > Export... > Add... > Windows Desktop`.
3. Đặt đường dẫn xuất, ví dụ `builds/windows/KOG_V1.0.0.exe` (tạo thư mục trước).
4. Chọn **Export Project** và ưu tiên **Debug** cho bản thử nghiệm.
5. Chép cả file `.exe` và file `.pck` nếu Godot xuất tách biệt; thử trên PC khác.

## Android (.apk), không cần cài đầy đủ Android Studio
1. Cài **OpenJDK 17**.
2. Tải và giải nén **Android SDK Command-line Tools** từ Google. Bố trí `cmdline-tools/latest/bin/sdkmanager.bat` trong thư mục SDK.
3. Chạy `sdkmanager.bat --licenses`, sau đó cài platform-tools, build-tools và Android API/NDK mà **Godot phiên bản bạn đang dùng yêu cầu** (xem tài liệu tương ứng phiên bản, không tự chọn các bộ công cụ không tương thích).
4. Trong Godot, cấu hình Java SDK Path và Android SDK Path trong `Editor > Editor Settings > Export > Android`.
5. Cài Export Templates; vào `Project > Export... > Add... > Android`.
6. Chọn package id duy nhất, ví dụ `com.yourstudio.kog`, và ký **debug** theo hướng dẫn Godot.
7. Xuất `builds/android/KOG_V1.0.0_debug.apk` và cài lên thiết bị Android để thử màn hình ngang và thao tác cảm ứng.

## CLI sau khi đã tạo export presets trong Godot
```bat
Godot_v4.x-stable_win64_console.exe --headless --path . --export-debug "Windows Desktop" "builds/windows/KOG_V1.0.0.exe"
Godot_v4.x-stable_win64_console.exe --headless --path . --export-debug "Android" "builds/android/KOG_V1.0.0_debug.apk"
```
**Lưu ý:** Đây là lệnh mẫu, không chạy ngay nếu máy chưa có đúng tên executable, export preset và SDK. Chưa có EXE/APK được tạo trong gói này.

Nguồn Godot:
- https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_windows.html
- https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html
