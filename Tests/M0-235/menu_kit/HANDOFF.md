# Quinchin · Bộ giao diện Acc 2

Mọi đường dẫn scene bên dưới tính từ res://features/M0-235/menu_kit/.
Bước 1 gồm Quilt.tres và Kit.gd. Gọi Kit.skin(large) để tạo theme riêng.
Kit.button, toggle, slider, hint và PanelContainer dùng chung theme.
Nhãn điều khiển truyền qua hint(id, binding, title). ID gồm accept, back, move.
Vòng viền và mũi tên nhận diện focus. Màu chữ kiểm theo ngưỡng 4,5:1.

## 2 · MainMenu.tscn

configure nhận has_save, can_continue, large_ui và bindings tùy chọn (move, accept).
action_requested(id) trả continue, new_game, load_game, coop, settings hoặc quit.
Thiếu bản lưu khóa continue và load_game. Nếu chỉ thiếu quyền tiếp tục thì vẫn có thể tải.
Menu không tác động dữ liệu, mạng hay tiến trình.

## 3 · ConfirmDialog.tscn

Gắn cuối cây UI phủ toàn màn hình. ask(câu_hỏi, nút_đồng_ý, nút_gốc)
đặt focus vào Quay lại. resolved(bool) chỉ phát một lần. ui_cancel trả false.
Truyền nút gốc nếu mở từ chuột để trả focus chính xác.

## 4 · DisplayPanel.tscn

configure(state) nhận resolutions (Array các Vector2i), resolution, mode
(0 cửa sổ, 1 không viền, 2 toàn màn hình), ui_scale (75/100/125/150/200),
integer_scale, large_ui và timeout (giây, mặc định 12). Danh sách trống
khóa hàng tương ứng và không gửi khóa resolution. Dùng trái/phải hoặc nhấn
để chuyển giá trị. Giữ chỉ duyệt xem trước, Áp dụng mới xác nhận.
Các signal gồm preview_requested(values), apply_requested(values),
cancelled và lock_changed(bool). Chủ cảnh nhận lại bản cũ khi hết giờ.

## 5 · GraphicsPanel.tscn

configure nhận fps (30, 60, 90, 120, 144, 0 không giới hạn), quality
(low/medium/high/custom), effects (mảng {id, label, enabled?, levels?}),
enabled (bảng id → bool). Mặc định high và 60. levels là bảng tùy chọn
do bên ghép cung cấp, ví dụ {"low": false, "high": true}. Không tự suy
diễn hiệu ứng theo phần cứng. Một hàng chọn hiệu ứng và một hàng bật/tắt
để số hàng không tăng theo danh sách. Sửa tay chuyển sang custom.
preview_requested và apply_requested phát {fps, quality, enabled}. Hủy
khôi phục bản gần nhất đã áp dụng rồi phát cancelled.

## 6 · SettingsMenu.tscn và cảnh thử

Chỉ lấy Game/features/M0-235/menu_kit/ vào Game của Acc 1. Không merge
toàn nhánh. Các scene gốc Control phủ vùng cha, hai panel kế thừa
VBoxContainer. Tạo instance khi cha đã vào cây. Demo.gd và Demo.tscn ở
thư mục thử, được run.py chép vào gốc dự án tạm. Không cần logo hoặc ao.
Menu nằm bên trái, nhường 640 × 192 phía dưới phải. Hai tab giữ cùng
chiều cao. Hành động trái/phải chỉnh giá trị, lên/xuống chuyển mục,
xác nhận chọn mục, quay lại để hủy. Chọn tab bằng chuột hoặc focus
và xác nhận. Nút Xem trước của đồ họa không gửi chế độ màn hình chưa duyệt.

| Scene | Khóa configure | Tín hiệu cho Acc 1 |
| --- | --- | --- |
| MainMenu.tscn | has_save, can_continue, bindings, large_ui | action_requested(id) |
| ConfirmDialog.tscn | Dùng ask thay cho configure | resolved(accepted) |
| DisplayPanel.tscn | resolutions, resolution, mode, ui_scale, integer_scale, timeout, large_ui | preview_requested, apply_requested, cancelled, lock_changed |
| GraphicsPanel.tscn | fps, quality, effects, enabled, large_ui | preview_requested, apply_requested, cancelled |
| SettingsMenu.tscn | display và graphics chứa khóa như hai panel, large_ui ở cấp ngoài | preview_requested(bản đầy đủ), apply_requested(chỉ khóa thay đổi theo nhóm), cancelled |

large_ui chọn chữ 22 hoặc 27 px. ui_scale là giá trị mô hình chuyển
cho Acc 1, không tự đổi scale thật. Truyền nhãn ngắn vừa khung. Nút
Giữ xác nhận bản xem thử. Dùng Áp dụng để gửi thay đổi cho chủ cảnh.
Khi bỏ thay đổi, nếu từng xem thử sẽ phát lại cấu hình gốc trước cancelled.
Mọi dữ liệu cấu hình đều được sao chép sâu. Acc 1 giữ xử lý thiết bị,
lưu và áp dụng thật, mở/tắt cảnh, ghép nền, logo và thông báo chức năng.

Ví dụ trong một Control của Acc 1, sau khi thêm scene làm con.

```gdscript
var settings = preload("res://features/M0-235/menu_kit/SettingsMenu.tscn").instantiate()
add_child(settings)
settings.configure({
    "display": {"resolutions": [Vector2i(1280,720), Vector2i(1920,1080)]},
    "graphics": {"fps": 60, "effects": [{"id":"sun", "label":"Nắng sớm"}]}
})
settings.apply_requested.connect(func(delta): print(delta))
settings.preview_requested.connect(func(trial): print(trial))
settings.cancelled.connect(settings.hide)
```

## Chạy lại

Tại gốc nhánh với Python 3.10+ và Godot 4.8 trên PATH hoặc đặt biến GODOT
trỏ tới executable. Mỗi lần chạy tạo Game ở thư mục tạm được in ra.
Không cần cài gói ngoài. Cấu hình GL Compatibility, âm thanh Dummy.

```sh
python3 Tests/M0-235/menu_kit/run.py
python3 Tests/M0-235/menu_kit/run.py 6
python3 Tests/M0-235/menu_kit/run.py --demo
python3 Tests/M0-235/menu_kit/run.py --render
```

Ngày 31/12/2026 trên macOS Intel, Godot 4.8.stable.official.6b1d9928d.
Lệnh đầu và các lần chạy với từng số 1–6 đều trả 0. Đã chạy hồi quy
sau mỗi phần. Có kiểm tra font tiếng Việt, tương phản, khóa bản lưu,
hủy hộp thoại và trả focus, nhấp xuyên, độ phân giải trống và 1357 × 733,
hết hạn thật sau 1 giây, sáu mức FPS, hiệu ứng, mặc định và bản thay đổi.
Sau 100 lượt mở đóng vẫn 66 node và 2 kết nối apply_requested
(một của demo, một của bài thử). Đã đo khung và chữ của menu, hộp thoại,
hai tab ở 1280 × 720, 1366 × 768, 1920 × 1080 với cả hai cỡ chữ, không
phát hiện vượt biên với dữ liệu thử. Sự kiện chuột, phím và các hành động
A/B/D-pad giả lập đi qua viewport. Dự án tạm chỉ ánh xạ bàn phím cho
ui_accept, sự kiện A thô không kích hoạt. Không đổi InputMap.

Lệnh --render trả -6 (SIGABRT) khi mở cửa sổ macOS. Chưa chạy --demo
với giao diện thật. Trên Cloud có đồ họa, dùng --render để chụp bốn
ảnh GL-*.png trong Game tạm rồi chạy --demo để kiểm tra trực quan.
Chưa kiểm tra tay cầm thật, LAN, Windows, GPU hoặc FPS. Không ghi PLAY.
Acc 1 cần thử lại với nền và ánh xạ thật, quyết định thao tác khi nhận
tín hiệu và kiểm tra độ dài tên hiệu ứng của game.

### Ảnh dựng thử từ số đo headless

Các ảnh bên dưới dùng tọa độ và nhãn trích từ bài 6, cắt quanh giao diện.
Phông chữ và họa tiết là mô phỏng, chưa phải ảnh chụp renderer Godot.

![Menu](Main.png)
![Xác nhận](Confirm.png)
![Màn hình](Display.png)
![Đồ họa](Graphics.png)
