# Capy C2 và Capy Móc Khóa · Godot 4.8

Mở project.godot trong thư mục này rồi nhấn F5. Bên trái là C2, bên phải là Móc Khóa. Hai bé lần lượt đứng, đi và chạy theo tám hướng. Dùng phím mũi tên để điều khiển, giữ Shift để chạy, thả phím để dừng. Space trở lại chế độ xem tự động. Bản xem phóng to cả hai bé lên 3×.

## Đưa vào bản thử của Acc 1

Chép nguyên thư mục MiniCapy vào gốc dự án Godot đích để có res://MiniCapy/. Chỉ cần thư mục đó. Giữ nguyên project.godot của game, cấu hình, atlas gia đình và dữ liệu lưu hiện có. Các cảnh dùng chung MiniCapy.gd và có bảng ảnh riêng.

| Chỉ số thành viên | Nhân vật | Cảnh |
| --- | --- | --- |
| 10 | Capy Móc Khóa · vòng nâu sau đầu, lưng liền màu | res://MiniCapy/CapyMocKhoa.tscn |
| 12 | Capy C2 · quai vải, chữ C2 trên bụng | res://MiniCapy/CapyC2.tscn |

Đối chiếu với [danh sách M0-240 của Acc 1](https://github.com/huy17102005/Quinchin/blob/513c8a8da2da09568c874712a586f7f0f585960c/Game/features/M0-240/family/plush.gd). Số 11 dành cho Capy lớn. Nếu danh sách thay đổi, kiểm tra lại tên khi ánh xạ.

Ví dụ trong Node2D của bản thử, với hàm cập nhật nhận vận tốc thực sau va chạm và hướng nhìn tùy chọn.

```gdscript
const MINI = {
    10: preload("res://MiniCapy/CapyMocKhoa.tscn"),
    12: preload("res://MiniCapy/CapyC2.tscn")
}
var visual

func use_mini(index: int):
    assert(MINI.has(index))
    if is_instance_valid(visual):
        visual.queue_free()
    visual = MINI[index].instantiate()
    add_child(visual)

func update_mini(velocity: Vector2, look := Vector2.ZERO):
    visual.drive(velocity, look)
```

Gọi use_mini một lần khi chọn bé, sau đó gọi update_mini mỗi khung hình. Node cha xử lý di chuyển, AI và va chạm. Đổi cảnh khi đổi thành viên. Cảnh chỉ thực hiện phần hiển thị, không thay toàn bộ bộ điều khiển show_member của gia đình. Gốc (0,0) nằm giữa hai chân. Ẩn Shadow nếu game đã vẽ bóng. HatAnchor bám đỉnh đầu, cần kiểm tra vị trí khi có nón.

Hai bé cùng tỉ lệ mặc định 0,5×, thân chính diện khoảng 38 px khi đứng. Nếu cần khớp TOP 23 của bản M0-240, thử cùng tỉ lệ 23.0 / 76.0 cho cả hai rồi xem trên bản đồ. C2 có quai cao hơn đỉnh đầu. drive nhận vận tốc theo đơn vị của node cha mỗi giây và tự tính nhịp theo tỉ lệ. Dùng face(hướng) để đứng hoặc set_motion(hướng, chạy, tốc_độ_phát) để chọn nhịp thủ công.

## Dữ liệu và kiểm thử

Mỗi bé có 24 hoạt ảnh và 200 khung. Ô 96 × 112 px, chân tại (48, 98), hàng s, se, e, ne, n, nw, w, sw. idle có một khung mỗi hướng. walk và run đều có 12 khung mỗi hướng, lần lượt 12 và 20 hình/giây.

Chạy từ thư mục chứa project.godot với Godot 4.8.

```sh
godot --headless --path . --import
godot --headless --path . --fixed-fps 60 --quit-after 160 -s res://Tests/verify.gd
```

Kiểm tra đủ bốn dòng PASS và không có lỗi script. Bản thử độc lập chưa nghiệm thu trên bản đồ game chính.
