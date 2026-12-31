# Acc 2 · M0-233 · Logo pixel cho Vùng đất Quinchin

Huy giao acc 2 thực hiện trọn phần logo nguyên bản, có thể ghép thẳng vào Godot. Acc 1 lo cảnh nền, ao, tên trong game, bố cục menu và tích hợp. Đây là nhánh giao việc riêng. Không merge cả nhánh vào game. Bảng tự nhận việc đang khóa, không sửa sổ Cloud.

## Bắt đầu trên máy acc 2

Giữ nguyên bản ao đã giao tại cf934b51e81c857a1ba6505eaa13ca31dee9e80f. Dùng thư mục mới, không ghi đè, reset hay dọn thư mục ao. Đọc START.md tại đầu nhánh ai/acc2/M0-233/logo-v1. Dùng Godot 4.8 GL Compatibility, công cụ miễn phí và dự án thử tạm ngoài thư mục giao. Không thêm dịch vụ tính tiền, plugin hoặc tài nguyên bên ngoài.

## Thiết kế

- Chữ hiển thị chính xác “Vùng đất Quinchin”. Vẽ chữ pixel riêng, đầy đủ dấu tiếng Việt, kể cả dấu trên chữ ấ. Dòng nhỏ “Vùng đất” và dòng chính “Quinchin” có thể tách để dễ đọc ở kích thước nhỏ.
- Game nông trại fantasy châu Âu pha chút làng Việt. Thế giới thú bông và động vật thật. Thử hai phác thảo khác nét chữ, ví dụ đường chỉ thêu trên vải và chữ gỗ chạm lá non. Chọn bản dễ nhận diện nhất, tinh chỉnh đến khi dùng được. Hạn chế trang trí lấn chữ, giữ lòng chữ và dấu thoáng.
- Logo nhiều màu, bóng và viền rõ. Nền trong suốt, pixel sắc nét, không răng cưa do co giãn lẻ. Bảng màu chỉ là đề xuất đến khi acc 1 kiểm tra trên nền thật theo M0-234. Không vẽ lại cảnh hay menu.

## Phạm vi và giao diện ghép

Chỉ thêm tệp dưới Game/features/M0-233/logo/ và Tests/M0-233/logo/. Không sửa project.godot, thư mục ao, sổ, cấu hình chung hoặc tệp START.md. Không đưa cache, tệp .import, khóa hay dữ liệu cá nhân vào Git.

- Game/features/M0-233/logo/Logo.png dạng RGBA 320 × 96 pixel trong suốt, không cắt viền hoặc dấu. Kích thước này là khung thử để acc 1 đặt ở giữa phía trên, scale nguyên 1× hoặc 2× trên 1280 × 720.
- Game/features/M0-233/logo/Logo.tscn, gốc Node2D, tọa độ (0,0) là góc trái trên, Sprite2D centered=false, lọc nearest, không autoload hay script toàn cục. Ảnh tĩnh là đủ. Không âm thanh.
- Trong Tests/M0-233/logo/ lưu nguồn chỉnh sửa được, bảng màu, hai phác thảo, preview 1× và 2× trên nền sáng và tối, bài kiểm tra, README.md tiếng Việt có lệnh chạy, kết quả thật, cách ghép và phần chưa kiểm tra.

## Nghiệm thu và bàn giao

Kiểm tra PNG, alpha, khoảng trống viền, kích thước hiển thị và đường dẫn phân biệt hoa thường. Import trong dự án tạm có Game là gốc, test nạp scene và render nếu khả dụng. Tự xem ảnh thật để soát chính tả, dấu, độ tương phản và nét pixel. Ghi rõ phần không chạy được. Không tự chốt PLAY hay đánh dấu đạt trong sổ chính thức.

Kiểm tra toàn bộ diff. Chỉ cập nhật nhánh ai/acc2/M0-233/logo-v1 bằng expected_sha đúng đầu nhánh vừa đọc, force=false. Nếu trạng thái khác, dừng đối chiếu. Không sửa main, mở PR hoặc đổi lịch. Đọc lại commit sau khi ghi. Báo Huy SHA đầy đủ, ảnh xem trước, kết quả thử và cách ghép. Nếu không có quyền ghi thì giữ bản local, trả hai thư mục cho Huy.
