# KOG – King of Mercenary v0.9.7 (DEV)

Project Godot 4.x, tiếp nối v0.9.6. Phiên bản này tập trung cân bằng quân tinh nhuệ, mua lại Hậu và chống trận kéo dài.

## Quân tinh nhuệ – chỉ chế độ Nâng cao

- Màn **1–4**: không có quân tinh nhuệ.
- Màn **5–7**: ngẫu nhiên đúng **1 quân địch** và **1 nâng cấp giá ≤65 token** có thể áp dụng cho loại quân đó.
- Màn **8–10**: chọn nhóm **giá >65 token với xác suất 60%**, hoặc **giá ≤65 token với xác suất 40%**. Sau đó bốc ngẫu nhiên 1 cặp quân–nâng cấp phù hợp trong nhóm. Nếu nhóm không có ứng viên, dùng nhóm còn lại.
- **Ranh giới 65**: nâng cấp **đúng 65 token** thuộc nhóm thấp; 70/75/85/100 thuộc nhóm cao.
- Mỗi trận chỉ một cá thể địch được nâng cấp. Nâng cấp không lan sang quân cùng loại, không giữ sang màn sau. Có thể trùng nhánh ngẫu nhiên giữa hai màn.
- Quân tinh nhuệ có tint đỏ và huy hiệu đỏ, có thể nhấn để xem kỹ năng, số lần sử dụng và token thưởng.
- Hạ quân tinh nhuệ được thưởng **gấp đôi giá trị tiêu diệt gốc**: Tốt 10, Mã 30, Tượng 30, Xe 50, Hậu 90 token. Kể cả khi bị hạ bởi kỹ năng xuyên phá, giẫm đạp, bắn tỉa. Hộ vệ địch tự hy sinh để chắn đòn cũng được tính là loại bỏ quân tinh nhuệ.
- Nhóm nâng cấp ≤65: Lính giáo (60), Mã giẫm đạp (65), Xe xuyên phá (60), Đánh đổi (45), Hoán đổi (65), Toàn năng (55).
- Nhóm nâng cấp >65: Hộ vệ (70), Chiến mã (75), Xe thiết giáp (100), Tượng bắn tỉa (85).
- Kỹ năng chủ động AI: Tượng bắn tỉa chọn mục tiêu trên đường chéo, Hậu hoán đổi khi bị đe dọa, Chiến mã tự đi thêm nếu bắt được quân; các nhánh còn lại tự có tác dụng trong luật di chuyển/phòng thủ. Kỹ năng không áp dụng lên toàn bộ đội hình.

## Mua lại Hậu

- Từ **màn chuẩn bị trước màn 6** (sau khi hoàn thành màn 5), người chơi được mua lại Hậu đã mất với giá **55 token**.
- Chỉ xuất hiện một Hậu gốc, tại **D1**. Nếu Hậu vẫn còn sống hoặc ô xuất phát đã bị chiếm, không thể mua thêm. Không được mua Hậu ở các màn trước.
- Nâng cấp Hậu đã mở khóa trong run vẫn áp dụng cho Hậu được mua lại.

## Giới hạn trận kéo dài (cả hai chế độ)

- Khi một phe chỉ còn **duy nhất 1 quân**, phe đó có **15 lượt hành động của chính mình** để giành chiến thắng hoặc thay đổi tình trạng. Nếu sau lượt thứ 15 vẫn còn một quân và đối phương còn quân, **phe đó thua**.
- AI bị hết nước hợp lệ thì bỏ lượt; lượt bỏ qua vẫn tính vào giới hạn 15 nếu địch chỉ còn một quân.
- Bộ đếm riêng cho hai phe; nếu số quân tăng trở lại hơn 1 (ví dụ hồi sinh của Vua đen), bộ đếm phe đó đặt lại 0. Sang trận khác cũng reset.
- Điều kiện thắng thông thường và boss Vua đen ưu tiên xử lý trước giới hạn này.
- Bảng trạng thái trận hiển thị tiến độ `Trắng/Đen một quân: x/15 nước`.

## Kiểm thử khuyến nghị

1. DEV chọn Nâng cao màn 4: không có đỏ; màn 5: một quân đỏ thuộc nhánh ≤65; màn 8: một quân đỏ bất kể nhánh cao/thấp.
2. Hạ một Tốt tinh nhuệ để nhận 10 thay vì 5; hạ Xe tinh nhuệ nhận 50 thay vì 25.
3. Thắng màn 5, vào chuẩn bị màn 6: nếu mất Hậu, có thể mua lại tại D1 giá 55; nếu Hậu còn sống thì không thể mua thêm.
4. Dùng test mô phỏng trận chỉ có 1 quân đen không thể di chuyển; sau 15 lần bỏ lượt, địch bị xử thua; kiểm tra reset khi sang màn khác.
5. Kiểm tra kỹ năng boss màn 10 sau nâng cấp đối phương và bốc lại nhánh giữa các màn.

**Tình trạng xác minh:** ZIP đã được kiểm tra cấu trúc và mã nguồn theo các điều kiện trên; chưa chạy Godot Editor trên môi trường đóng gói. Chế độ DEV chọn màn vẫn được giữ để phục vụ test, không nên đưa vào bản phát hành.


## v0.9.8
- Cửa hàng mua quân chuyển thành lưới 2 cột, icon quân cờ, giá kèm icon đồng vàng; vẫn chọn ô triển khai như cũ.
- Token được phóng to và có biểu tượng đồng tiền trong chiến đấu và chuẩn bị.
- Nhấn quân địch thường hoặc tinh nhuệ để xem loại quân, thưởng tiêu diệt, nâng cấp (Không nếu không có). Chuột phải cũng có thể xem.
- Thương nhân có chân dung NPC, giới thiệu trong lần gặp đầu (lưu user://kog_merchant_intro.cfg), và cảm ơn sau khi mua trước khi chuyển qua chuẩn bị.
- Gameplay, giá và AI giữ từ v0.9.7.


## v0.9.9
- Sửa giao diện Thương nhân lang thang bị giãn quá mức trên màn hình hẹp: khóa tỉ lệ ảnh NPC, tăng bề ngang nội dung, đặt NPC vào khung riêng.
- Thay hình tượng thương nhân bằng phiên bản du mục áo choàng xanh dựa trên hình mẫu, thêm hộp quân cờ, huy hiệu quân cờ, đồng xu và phụ kiện liên quan tới cờ vua.


## v0.9.9 — Tích hợp vá giao diện thương nhân
- Sử dụng ảnh NPC du mục `assets/ui/wandering_merchant_blue.png` trong quầy hàng và hộp thoại.
- Thay khung căn giữa cũ bằng ScrollContainer, giới hạn chiều rộng; giữ đúng tỉ lệ ảnh bằng `STRETCH_KEEP_ASPECT_CENTERED`.
- Giới hạn kích cỡ hộp thoại, đặt nội dung trong `AcceptDialog.get_vbox()` để tránh chữ bị dồn thành cột.
- Trên cửa sổ hẹp, hai nhánh nâng cấp xếp dọc để không tràn màn hình.
- Giữ nguyên chức năng chọn quân, nâng cấp, cảm ơn và chuyển sang chuẩn bị.


## v1.0.0 UI Preview: responsive shop panels
- Thương nhân: 2 cột cố định: NPC và hộp thoại phủ phần thân dưới bên trái, nâng cấp dấu cộng cùng 2 nhánh bên phải. Không sử dụng ScrollContainer trong kích thước chuẩn 1220×820.
- Mua quân: cố định nhãn tiền và giá mua ở hàng ngang, lưới 2 cột không chồng lên nhau, giữ giá và cơ chế triển khai như cũ.
- Khi mua nâng cấp, NPC cảm ơn trong khung thoại; bấm chuyển sang chuẩn bị.


## v1.0.1 – HUD và chuẩn bị xuất bản test
- Sửa nhãn TOKEN trong màn chiến đấu bị co hẹp theo chiều ngang; hiển thị ví token riêng với icon 49 px và giá trị lớn.
- Định kích thước cột HUD, chống xuống dòng tiêu đề, rút gọn nhóm hướng dẫn; giữ gameplay nguyên trạng.
- Xem `EXPORT_TEST_GUIDE.md` để xuất Windows (.exe) và Android (.apk).


## v1.0.2 – Menu, Làm quen cơ chế, Tutorial 8×8
- Menu chính: căn giữa chữ trên nút, nét viền vàng đồng, font serif cổ điển ưu tiên Cinzel/Georgia/Noto Serif. Font dùng từ máy, không đóng gói file font.
- Thay nút DEV/TEST bằng **LÀM QUEN CƠ CHẾ**: chọn màn 1–10, Cơ bản/Nâng cao, AI Dễ/Vừa/Khó/Rất khó.
- Luồng: chọn thiết lập → Thương nhân (500 token, có thể chọn một nâng cấp mỗi loại, nhưng giới hạn một giao dịch mỗi lần vào) → Cửa hàng mua quân → màn đã chọn. Không ghi kỷ lục.
- Tutorial: bàn cờ 8×8, sprite quân cờ thật, tọa độ A–H/1–8, sidebar mô tả nhiệm vụ và nút kỹ năng theo bố cục tương tự màn chiến đấu.
- Độ khó AI được áp dụng riêng cho luồng luyện tập, không ảnh hưởng chiến dịch.


## v1.0.3
- Thay popup Làm quen cơ chế bằng bảng tùy chỉnh phong cách medieval có viền, tiêu đề rõ ràng, nút đóng lớn và hai nút hành động ở chân popup.
- Bổ sung khung mô tả/lộ trình luyện tập và style rõ ràng cho các ô chọn Màn / Chế độ / Độ khó AI.
- Khắc phục tình trạng nút vào trận bị thiếu hoặc giãn lỗi trên giao diện cũ.


## v1.0.4
- Nâng cấp popup Làm quen cơ chế thành bảng medieval hoàn chỉnh hơn với viền, góc trang trí, các khối thông tin và nút hành động rõ ràng.
- Đồng bộ giao diện Thương nhân và Chuẩn bị đội hình theo cùng phong cách panel/khung medieval.
- Tối ưu lại bố cục các khu tiêu đề, ngân khố, thông tin và hành động để nhìn thống nhất hơn.


## KOG v1.0.5 – Medieval UI & Responsive Layout
- Đồng bộ phong cách bảng gỗ/đá tối, viền vàng đồng và điểm nhấn góc dạng huy hiệu trên màn Làm quen cơ chế, Thương nhân và Chuẩn bị đội hình.
- Hiệu ứng hover, focus, pressed được chuẩn hóa theo các nút mang phong cách medieval.
- Thêm cơ chế `UIFactory.fit_stage`: bố cục logic cố định được scale đồng nhất theo kích thước màn hình, tránh ô token, thẻ quân và mô tả xuống dòng từng ký tự.
- Giao diện vẫn ưu tiên màn hình ngang; trên điện thoại màn hình đứng có thể trở nên nhỏ, nên khóa ngang khi thử APK.
- Giữ nguyên luật cờ, AI, token và nâng cấp. Chưa có kiểm thử runtime trực tiếp bằng Godot Editor.


## v1.0.6 – Tâm ngắm Tượng bắn tỉa
- Khi chọn Tượng trắng đã có nâng cấp Bắn tỉa và nhấn KỸ NĂNG, mọi quân địch có thể bắn hợp lệ đều hiển thị tâm ngắm đỏ đè trực tiếp lên sprite.
- Danh sách mục tiêu dùng chung `MoveValidator.bishop_snipe_targets` với logic xử lý bắn: chỉ quân đầu tiên mỗi đường chéo; quân đồng minh ngăn đường; không nhắm Vua theo luật hiện tại.
- Tâm ngắm được gỡ ngay khi hủy kỹ năng, dùng kỹ năng, hoặc hết lượt.
- Bảng thiết kế 10 icon nâng cấp là tài liệu tham khảo **riêng**, chưa tích hợp vào `assets` hay giao diện.


## v1.0.7 – Tích hợp bộ icon nâng cấp
- Tách 10 hình minh họa từ bảng icon được duyệt thành file PNG riêng ở `assets/upgrades/icons/`.
- Thương nhân: mỗi nhánh có icon riêng, và huy hiệu nhỏ hiển thị trên loại quân đã nâng cấp.
- Bàn cờ: quân có nâng cấp hiện icon 23×23 ở góc dưới bên trái (không che khiên Xe hoặc tâm ngắm Tượng).
- Trong trận: nút kỹ năng chủ động hiển thị icon tương ứng của kỹ năng đang chọn.
- Không thay đổi giá, luật kỹ năng, token, AI hoặc việc phong cấp.


## v1.0.8 – Cốt truyện và sửa hệ thống âm thanh
- Cơ bản: sau khi nhấn Bắt đầu, xem tranh Vua lưu vong cầm đuốc tiến vào hầm ngục và ba đoạn thoại; có Bỏ qua.
- Trận đầu Cơ bản: thông báo mục tiêu tiêu diệt toàn bộ quân địch, nhận token, mua quân và bảo vệ Vua.
- Nâng cao và Làm quen cơ chế không chạy hoạt cảnh hay thông báo màn 1.
- MusicManager: cơ chế phát lại BGM, lặp nhạc, lưu âm lượng riêng BGM/SFX và trạng thái để chẩn đoán.
- Settings: nghe thử BGM/SFX, điều chỉnh âm lượng riêng, đọc trạng thái và gợi ý kiểm tra Godot/Volume Mixer.
- Tranh mở đầu: assets/story/fallen_king_dungeon.jpg.

**Lưu ý:** nếu `Playing: true` nhưng không nghe thấy nhạc, hãy kiểm tra biểu tượng âm thanh trên thanh chạy Game trong Godot, Windows Volume Mixer và thiết bị đầu ra. Môi trường đóng gói không có Godot để kiểm thử âm thanh trực tiếp.


## v1.0.9
- Làm lại bảng “Sắc lệnh đầu tiên” với popup tùy biến: nút đóng lớn, hoa văn, chữ lớn hơn và nhấn mạnh ý chính bằng màu sắc.
- Nâng chiều cao và cỡ chữ của khung thoại “Khúc dạo đầu” để đọc dễ hơn trên màn hình cảm ứng.
- Thiết kế lại bảng kết quả: Chiến thắng dùng bảng màu trắng/vàng/xanh dương, Thất bại dùng bảng màu đen/đỏ.


## v1.1.0 - Animation + âm thanh + Android CLI
- Sắc lệnh đầu tiên xuất hiện bằng hiệu ứng mờ/di chuyển nhẹ, có chuỗi âm thanh riêng.
- Khúc dạo đầu làm mờ hiện hộp thoại, phát âm thanh lật trang khi chuyển cảnh.
- Chiến thắng/Thất bại sử dụng chuyển động hiện bảng; SFX chiến thắng/thất bại thay thế cho SFX cũ (không phát chồng hai hiệu ứng kết quả).
- BGM chuyển từ WAV mono 16 kHz thành OGG/Vorbis stereo 44.1 kHz, bật loop và cơ chế tự phát lại. SFX dùng nhiều player để các âm thanh ngắn không chặn nhau.
- Cài đặt hiển thị driver, output device, trạng thái Master và các nút thử âm riêng. Nếu Godot hoặc Windows tắt tiếng, cần bật lại ở hệ thống.
- Có hướng dẫn `EXPORT_APK_KHONG_ANDROID_STUDIO.md` để xuất APK Debug bằng command-line tools mà không cần cài Android Studio.


## v1.1.1
- Rút gọn bảng Sắc lệnh đầu tiên để dễ đọc hơn.
- Sửa bảng Chiến thắng/Thất bại: thay ô thông tin dọc lỗi bằng 2 thẻ chỉ số ngang (Màn chơi, Token).
- Mở rộng khung kết quả để hiển thị ổn định hơn trước khi chuẩn bị xuất EXE/APK.


## v1.1.2
- Thêm khúc dạo đầu riêng cho chế độ Nâng cao.
- Ảnh mở đầu mới: thương nhân thần bí lang thang trên con đường dài, mang phong cách dark fantasy phù hợp game.
- Chế độ Nâng cao giờ sẽ đi qua phần mở đầu rồi mới vào trận.

## v1.1.2b
- Thay minh họa phần mở đầu Nâng cao bằng góc nhìn từ phía sau thương nhân, hướng tới con đường dài và lâu đài.
- Ảnh nền không còn chứa UI/hộp thoại giả; thoại được render bằng Godot như trước.


## Bản cập nhật giao diện cửa hàng (sau V1.0.0)
- Hai thẻ có minh họa: Mua quân / Nâng cấp quân, có thương nhân và hội thoại.
- Có thể quay về chọn dịch vụ mà không bỏ mất trạng thái mua hoặc nâng cấp.
- Chỉ hoàn tác các quân mua trong chính lượt chuẩn bị; hoàn lại token tương ứng.
- Nút Kỹ năng / Hủy kỹ năng / Đầu hàng bo tròn; Hủy kỹ năng chỉ hiện khi đang ngắm / kích hoạt kỹ năng có thể hủy.
- Các luật nâng cấp, giới hạn thương nhân, điều kiện mở lại Hậu được giữ nguyên.

**Phiên bản bản vá giao diện hiện tại: V1.0.1 (kế thừa đầy đủ V1.0.0).**


## V1.0.3
Xem `CHANGELOG_V1.0.3.md` để biết chi tiết hệ thống sự kiện, bản nhạc và sửa giao diện.
