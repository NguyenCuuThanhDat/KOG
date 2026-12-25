# Xuất APK KOG không cần Android Studio (Windows)

Có thể dùng **Godot 4.x + OpenJDK 17 + Android SDK Command-line Tools**. Không cần cài ứng dụng Android Studio. Để xuất APK, bạn vẫn cần Java, Android SDK và Godot Export Templates phù hợp với bản editor đang sử dụng.

1. Cài JDK 17 và kiểm tra bằng `java -version` / `keytool -help`.
2. Tải Android SDK **Command-line Tools** từ trang Android Developers. Giải nén sao cho `sdkmanager.bat` nằm ở `%LOCALAPPDATA%\Android\Sdk\cmdline-tools\latest\bin\sdkmanager.bat`.
3. Mở Command Prompt (CMD) và chạy (đường dẫn SDK ví dụ):

```bat
set "ANDROID_SDK_ROOT=%LOCALAPPDATA%\Android\Sdk"
"%ANDROID_SDK_ROOT%\cmdline-tools\latest\bin\sdkmanager.bat" --sdk_root="%ANDROID_SDK_ROOT%" "platform-tools" "build-tools;35.0.1" "platforms;android-35" "cmdline-tools;latest" "ndk;28.1.13356709" "cmake;3.10.2.4988404"
"%ANDROID_SDK_ROOT%\cmdline-tools\latest\bin\sdkmanager.bat" --licenses
```

Lưu ý: phiên bản package chính xác phụ thuộc vào phiên bản Godot đang dùng; nếu Godot yêu cầu gói khác, làm theo [tài liệu Android Export chính thức](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html).

4. Trong Godot mở **Editor > Manage Export Templates** và cài template trùng chính xác phiên bản Godot.
5. **Editor > Editor Settings > Export > Android**: trỏ `Java SDK Path` đến thư mục JDK 17 và `Android SDK Path` đến thư mục SDK ở trên (không phải `/bin`).
6. **Project > Export > Add > Android**. Tạo preset Android (tên `Android`), điền package/application ID duy nhất, ví dụ `org.kog.mercenary.test`, chỉnh Orientation `landscape` và các kiến trúc (ưu tiên arm64-v8a). Tạo/debug keystore khi Godot yêu cầu; không đưa khóa mật vào project ZIP.
7. Nhấn **Export Project** rồi chọn định dạng **APK**, bật Debug để cài thử. Xuất ra `builds/android/KOG_Test.apk` (tạo thư mục trước).
8. Cắm điện thoại Android đã bật USB Debugging rồi chạy:

```bat
"%ANDROID_SDK_ROOT%\platform-tools\adb.exe" devices
"%ANDROID_SDK_ROOT%\platform-tools\adb.exe" install -r "builds\android\KOG_Test.apk"
```

**Sau khi preset Android đã được thiết lập**, bạn cũng có thể xuất bằng CLI:

```bat
Godot_v4.x-stable_win64_console.exe --headless --path . --export-debug "Android" "builds/android/KOG_Test.apk"
```

Thay `Godot_v4.x-stable_win64_console.exe` bằng đường dẫn thực tế. Preset `Android` trong `export_presets.cfg` phải tồn tại, SDK/template phải cấu hình chính xác và build directory phải tồn tại. Đây là project Godot, **chưa phải APK đã biên dịch**.

Để kiểm thử trên máy cảm ứng, kiểm tra điều hướng UI, vùng chạm và độ phân giải ngang trước khi phát hành rộng rãi.
