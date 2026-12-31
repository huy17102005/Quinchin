# Vùng đất Quinchin

Dự án Godot 4.8 riêng của hai vợ chồng. Mã đang ở giai đoạn chuẩn bị, chưa có bản game chơi được. Giữ nguyên trạng thái chờ duyệt cho đến khi Huy mở mốc.

## Thiết lập bản sao Cloud tại mốc P0.5

Ở thư mục gốc của bản sao sạch, dùng Python 3.10 trở lên và Git.

```sh
python3 -B Tools/cloud_setup.py
python3 -B Tools/qc.py status
python3 -B Tools/qc.py probe
```

Lần đầu, công cụ đối chiếu nội dung của hai mốc gốc rồi dựng sổ Git cục bộ riêng tại .p0/history.git. Lịch sử gốc đầy đủ vẫn ở máy chủ dự án. Công cụ giữ nguyên sổ đã có, không kết nối mạng, không mở mốc hay lên lịch. Kết quả ban đầu cần là P0 review và STOP_STAGE. Nếu nội dung không khớp, kiểm tra bản sao, các tệp ẩn và ký tự xuống dòng trước khi tiếp tục. Công cụ chỉ phục vụ nhập bản P0.5 đầu tiên.

## Kiểm tra

- Chạy `python3 -B Tests/test_cloud_setup.py -v` để thử khởi tạo lại và từ chối bản sao thiếu dữ liệu.
- Dùng Godot 4.8 stable và mẫu xuất Windows x64 khi chạy `python3 -B Tests/cloud_smoke.py /path/to/godot`. Đây là cảnh thử độc lập.
- Đọc AGENTS.md và Docs/P0.md để theo dõi nhiệm vụ. Không lưu chứng thực, ảnh riêng, bản lưu game, tệp chạy hay thư mục .p0 vào kho chia sẻ.
