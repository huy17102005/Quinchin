# Vùng đất Quinchin · Lộ trình B

P0 triển khai công cụ cục bộ và kiểm tra khôi phục. Mỗi mốc cần Huy duyệt trước khi sang mốc sau. Dòng phụ thuộc trong bảng gốc mô tả quan hệ kỹ thuật.

| Mốc | Phụ thuộc thiết kế | Quyết định | Điều kiện thử |
|---|---|---|---|
| M0 • Khung dự án | Sau khi bắt đầu triển khai | 116–119, 122–123, 134–138, 231–240 | Khóa bản Godot, quy ước ID và giấy phép. Hai máy tự chạy bản portable, thử 1 nhân vật đi 8 hướng, Xbox và chuột phím, chữ Việt, phóng đại và đổi nút. Ghi tốc độ khung hình mẫu. |
| M1 • Hai người, một thế giới | M0 | 40, 42, 44–45, 128–133 | Tạo phòng cả hai chiều, chạy ở hai vùng, lưu và trả quyền chủ. Mô phỏng giao dịch quỹ, lỗi giữa ghi và tình huống phân nhánh. |
| M2 • Một ngày tại nông trại | M1 | 43, 46, 48–49, 52–57, 75–76, 84–92, 139–142, 181–183, 193–195, 217–218 | Hai người nhận công cụ, cùng trồng, thu hoạch, bán, nấu ăn, bỏ đồ vào rương, ngủ lệch giờ. Mở lại hôm sau cho đúng tiền, đúng cây, vật phẩm, công cụ đang rèn và lịch. |
| M3 • Một lần đoàn tụ | M1, M2 | 01–16, 30, 34–39, 101–105, 124, 143–149, 151–154, 190–192, 196–213 | Dùng nhân vật và cảnh thử không tiết lộ truyện. Chờ người kia an toàn, hủy khi rớt mạng, chọn lại, hoàn tất một lần. Đón con, tạo phòng, ngủ, xem tranh. Thử đủ điều kiện cưới bằng dữ liệu giả lập. |
| M4 • Mỏ và chiến đấu | M1–M3 | 17–29, 69–74, 77–83, 174–180, 184–189 | Thử 1 tầng thường, 1 boss, sau đó đủ 4 vũ khí và 3 loại quái. Đội tối đa 6 thành viên, cứu nhau, thử lại, triệu hồi, giải quyết vật rơi, kiểm tra các mốc 10, 25, 50, 75, 100 và vô tận. |
| M5 • Nghề và sản xuất | M2, M4 | 50–51, 58–68, 93–95, 171–173 | Hoàn tất 11 loài, chuồng trại, thời gian chế biến, chức năng cửa hàng, giá, một lượt câu cá đồng bộ với sự kiện chờ. Kiểm đủ 12 nghề, chuyên môn và giới hạn nguyên liệu. |
| M6 • Làng và bản đồ | M2–M5 | 41, 96–100, 106–115, 155–167, 219–222 | Làng mẫu 7 cư dân với lịch, quà, thư, gia nhập, nhiệm vụ cá nhân, bảo tàng. Thử hai người khác vùng, đi chung ngựa và đường mở mây. Mô phỏng một năm qua ranh giới ngày 120. |
| M7 • Gia đình và nội dung đầy đủ | M3–M6 | 31–33, 47, 150, 168–170, 214–216, 223–230 | Hoàn thiện 13 hồ sơ, 8 phòng, các chương, sự kiện, nghề con, thời trang và phần còn lại của mỏ, làng, cá. Kiểm điều kiện đoàn tụ, đám cưới, một cặp NPC sinh con, kết thúc và tiếp tục chơi. Giữ kín sự kiện chưa gặp. |
| M8 • Hình, tiếng và kiểm thử phát hành | M0–M7 | 120–121, 125–127 và hồi quy 001–240 | Hoàn thiện ánh sáng, hoạt ảnh, âm thanh. Kiểm hai cấu hình thật, mất LAN, chuyển chủ, cập nhật giữ bản lưu, gỡ phiên bản lỗi. Chỉ phát hành sau khi kiểm hết các điều kiện bắt buộc bên dưới. |

Mỗi mốc từ M0 có bước BUILD kiểm tra bản Windows và hồi quy, sau đó PLAY để Huy xác nhận thiết bị và hình ảnh. Bộ quy tắc chi tiết nằm tại Docs/P0.md. Chưa đạt nếu thiếu minh chứng, còn lỗi làm hỏng bản lưu, treo game hoặc kẹt tiến trình.
