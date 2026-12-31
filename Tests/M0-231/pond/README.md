# M0-231 · Bản thử ao làng cho Huy

Chỉ lấy Game/features/M0-231/pond vào dự án có Game làm gốc. Không merge
cả nhánh. Tạo instance của res://features/M0-231/pond/Pond.tscn dưới
Node2D nền, phía sau cỏ và vật thể tiền cảnh. Không có phụ thuộc ngoài.
Dùng GL Compatibility và tọa độ nguyên. Điểm neo là góc trái trên.

| Tỉ lệ | Vị trí trong 1280 × 720 | Kích thước |
| --- | --- | --- |
| 1× | (960, 624) | 320 × 96 |
| 2× | (640, 528) | 640 × 192 |

Mặc định seed_value = 231, tự chạy và lặp sau 12 giây. Để xem chính xác
một khung, gọi pond.set_process(false) rồi pond.set_time(3.0). Bật lại
bằng pond.set_process(true). Nếu cảnh chính có đồng hồ riêng, giữ process
tắt và gọi set_time bằng số giây của cảnh chính.

## Kiểm thử ngày 31/12/2026

Đặt GODOT trỏ tới executable Godot 4.8, hoặc dùng godot trên PATH.
Chạy từ gốc nhánh. Mỗi lệnh tạo một dự án tạm riêng và in đường dẫn.

```sh
python3 Tests/M0-231/pond/run.py
python3 Tests/M0-231/pond/run.py --render
```

macOS Intel, Python 3.12.16, Godot 4.8.stable.official.6b1d9928d.
Headless trả 0, không có lỗi trong lần chạy cuối. Dự án tạm dùng bộ chứng
chỉ hệ thống /etc/ssl/cert.pem trên Mac khi có sẵn.

```text
PASS alpha mask 144 frames
PASS 720 phase pairs and 720 accumulated 60 Hz steps
PASS load, autoplay, seed, 0=12=1200, 0!=3, 100 cycles, nodes=2
PASS previews headless
```

So sánh byte RGBA, lấy mẫu mỗi 3 giây trong 100 vòng, kiểm tra mặt nạ
12 lần/giây trong một vòng. Hai node gồm viewport gốc và Pond. Đây là
kiểm tra tua thời gian. Chưa quan sát chuyển động liên tục trên màn hình.

Chạy --render trong môi trường này dừng với SIGABRT (-6) trước khi có
ảnh viewport. Các tệp frame là ảnh từ Image của Pond tại giây 0, phóng
nearest khi cần. Các tệp layout ghép chính ảnh này lên nền trong suốt
1280 × 720 bằng Image.blit_rect. Chưa xác nhận hiển thị GL trên máy thật.

## Chuyển động trong 12 giây

![Ao làng, 15 hình mỗi giây](pond.webp)

Kiểm tra ở 60 Hz phát hiện 21/720 cặp khung khác nhau tại t và t + 12.
Sau khi làm tròn thời điểm lấy mẫu đến micro giây, cả 720 cặp khớp
từng byte. Đồng hồ tự chạy vẫn giữ độ chính xác ban đầu. Sau 720 bước
1/60 giây, ảnh đầu và cuối giống nhau.

Bản WebP lấy mỗi khung thứ tư từ 720 khung headless, seed 231.
Đã giải mã và đối chiếu 180 khung, tổng thời lượng 12.000 ms.
Kênh alpha và màu của mọi pixel nhìn thấy đều khớp với ảnh nguồn.

![Ao 1x](frame_1x.png)

![Ao 2x](frame_2x.png)

[Bố cục 1×](layout_1x.png) · [Bố cục 2×](layout_2x.png)

Chờ Huy duyệt và acc 1 ghép thử. M0-231 vẫn mở.
