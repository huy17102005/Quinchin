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
