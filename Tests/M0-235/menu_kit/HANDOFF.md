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
