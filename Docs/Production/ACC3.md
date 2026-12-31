# Acc 3 • Phiêu lưu, chiến đấu và kinh tế

Nhánh ai/acc3/M2-085/adventure-v1. Đây là dự án Godot 4.8 co-op hai người cùng LAN, pixel fantasy châu Âu pha Việt Nam. Không cần sổ hay thư mục game của acc 1. Lấy nhánh vào thư mục mới. Đọc README.md, contract.json và chạy python3 -B plan.py C01 trong Docs/Production. Làm từ C01 tới C14, mỗi gói có bản thử chơi được và kiểm thử tự động, làm tiếp khi đủ điều kiện.

1. Tạo runner dựng dự án Godot tạm từ Game/features/adventure/ và Tests/adventure/. Khởi động bằng hai hồ sơ giả, một rương và một món cuối. Cho nhặt, bỏ, chuyển, chia, cất nhanh bằng bàn phím và hành động Xbox mô phỏng. Hoàn thiện Adventure.gd và API.md trước khi mở rộng giao diện.
2. Chứng minh gửi trùng, cùng mua, tranh món cuối, đầy túi, đổi đồ hai tay và lỗi giữa giao dịch không nhân đôi hay mất đồ. Đo tổng tiền, đồ và phiên bản ở đầu và cuối. Cung cấp seed và lệnh tái hiện. Đóng checkpoint đầu, ghi Delivery/C/HANDOFF.md và tiếp tục C02–C04.
3. Dựng sân thử chiến đấu bằng nhân vật mẫu. Hoàn thiện trước một kiếm, một kiểu né, một quái báo đòn, một tầng mỏ rồi mở rộng đủ work.tsv. Tự làm sprite quái, boss, vũ khí và hiệu ứng, dùng điểm tay của B. Giao bản chơi để Huy cảm nhận nhịp đánh. Không quyết định hộ Huy đã hài lòng hoặc tự thay đổi mức khó.
4. Giữ ID vật phẩm chuẩn, hành vi máy, rương, quy tắc giá và phần thưởng. Nhận bảng nguyên liệu và hình từ B. A thực hiện xác nhận và ghi tiền, lưu và kết nối. Dùng dữ liệu thử trong Tests, không mở mạng, không thay mã co-op hoặc tạo tác vụ nền.
5. Chưa cần Huy nghĩ thêm cốt truyện. Boss dùng mã nội bộ và cảnh trung tính, A giữ danh tính, vai trò truyện và bí mật. Hỏi qua chat điều phối khi quyết định ảnh hưởng luật game hoặc cần Huy chơi thử.
