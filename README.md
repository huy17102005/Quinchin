# Quinchin · Gấu Chuối, Dudu, Dưa Hấu, Cóc, Chupachup và các bé Capy

**[Gấu Chuối · số 2](GauChuoi/README.md)** · [Tải ZIP Godot 4.8](GauChuoi/GauChuoi-Godot-4.8.zip) · [Cách tích hợp](GauChuoi/Kit/README.md)

**[Dudu · số 7](Dudu/README.md)** · [Tải ZIP Godot 4.8](Dudu/Dudu-Godot-4.8.zip) · [Cách tích hợp](Dudu/Kit/README.md)

**[Dưa Hấu · số 1](DuaHau/README.md)** · [Tải ZIP Godot 4.8](DuaHau/DuaHau-Godot-4.8.zip) · [Cách tích hợp](DuaHau/Kit/README.md)

**[Cóc · số 3](Coc/README.md)** · [Tải ZIP Godot 4.8](Coc/Coc-Godot-4.8.zip) · [Cách tích hợp](Coc/Kit/README.md)

**[Chupachup · số 9](Chupachup/README.md)** · [Tải ZIP Godot 4.8](Chupachup/Chupachup-Godot-4.8.zip) · [Cách tích hợp](Chupachup/Kit/README.md)

**[Mở bộ Capy C2 và Capy Móc Khóa](Mini/README.md)** · [Tải ZIP Godot 4.8](Mini/CapyMini-Godot-4.8.zip) · [Cách tích hợp](Mini/Kit/README.md)

Hai bé nhỏ nằm trọn trong Mini/. Phần dưới dành cho Capy lớn, số 11.

---

# Capy · Acc 2 bàn giao Acc 1

**V2 · Chân ngắn và bè.** Mỗi bàn chân rộng 17 px khi đứng chính diện, hai đầu ngón tròn ló ra 7 px dưới bụng. Capy vẫn cao 95 px và giữ nguyên điểm tiếp đất.

**Capy nâu to, thành viên số 12, chỉ số 11** trong [bộ gia đình](https://github.com/huy17102005/Quinchin/blob/513c8a8da2da09568c874712a586f7f0f585960c/Game/features/M0-240/family/plush.gd). Mắt nhỏ khép hờ, mõm nâu, giọt nước mũi xanh. Hai bé Capy Móc Khóa và Capy C2 giữ nguyên.

[Tải gói Godot 4.8](Capy-Quinchin-Godot-4.8.zip) · [Hướng dẫn](Kit/README.md) · [Xem 8 hướng](Preview/Capy-8-huong.gif) · [Tỉ lệ với Lê](Preview/Capy-Le.png)

![Capy và Lê chạy quanh ao](Preview/Capy-va-Le.gif)

## Thử riêng

Mở [Kit/project.godot](Kit/project.godot), nhấn F5. Dùng mũi tên, Shift và Space. GIF quanh ao dùng tài nguyên Capy, [Lê](https://github.com/huy17102005/Quinchin/tree/ai/acc2/le-preview-v1) và ao thử để so chuyển động. Cảnh Godot trong gói chỉ cần tài nguyên Capy.

## Ghi chú tích hợp

- Đứng chính diện ở tỉ lệ 1×, Capy cao 95 px, Lê cao 87 px. Cùng gốc tiếp đất (48, 100). Giữ cùng tỉ lệ khi đặt cạnh nhau.
- Chỉ lấy [Kit/Capy](Kit/Capy) trong bản thử. Không merge nguyên nhánh, không chép đè cấu hình và không thay atlas chung của 13 bé. Bộ này có tám hướng, ô 96 × 112. Bộ gia đình cũ có bốn hướng, ô 64 × 64.
- Capy.tscn hỗ trợ drive(velocity, look) với hướng nhìn tùy chọn và có HatAnchor. Bộ điều khiển bên ngoài vẫn chọn thành viên, xử lý di chuyển, va chạm và hành vi. Chỉ hiển thị một bóng.
- Bộ thử qua năm nhóm kiểm tra Godot 4.8 headless trên macOS. Trong lúc nhập tài nguyên, macOS báo lỗi đọc chứng chỉ hệ thống. Đã nạp được tài nguyên và chạy bài thử cục bộ. Chưa kiểm tra Windows, cửa sổ thật hoặc tích hợp. Không chốt mốc hoặc PLAY.

[Kiểm thử](Kit/Tests/verify.gd) · [Mã tạo hoạt ảnh](Kit/Source) · [SHA-256](SHA256SUMS)

![Đứng, đi bộ và chạy](Preview/Capy-8-huong.gif)
