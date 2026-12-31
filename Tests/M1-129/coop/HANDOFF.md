# M1-129 · Hai người, một nông trại

Đối chiếu Quinchin_240.md tại c9326b8, các mục 040/042/044/045, 128–133, 212 và T01–T05.
Chạy python3 Tests/M1-129/coop/run.py [số phần] với GODOT trỏ tới Godot 4.8.
Seed 129. Mỗi lần chạy dựng Game tạm. Không dùng dữ liệu chơi thật.
01 · Nạp Farm.tscn, tách hai túi, thiết lập, bản sao và thư mục thử. Tiếp theo kiểm lệnh.

02 · Lệnh theo actor, session, seq và revision. Phát lại chuỗi, sai kiểu và vượt biên.

03 · Ngày 1.800 giây, ba nhịp khung, bước dài, đổi mùa và năm.

04 · Ngủ và thức độc lập, ngủ sát cuối Đông, cảnh chung dừng giờ.

05 · Chặng A · 1.000 hoán vị seed 129, hai chủ thể tranh món cuối, kiểm gửi lại sau tuần tự hóa. Tiếp đến thử phòng. Socket UDP localhost bị từ chối, ENet trả 20 ở bước thăm dò.

06 · Ghép cặp và ENet · Phải xác nhận hai phía, kiểm phiên bản, hồ sơ và từ chối người thứ ba ở lớp logic. Chưa xác nhận socket thật.

07 · Tìm phòng UDP chỉ khi chủ động. Mô phỏng mất thông báo, loại trùng và hết hạn sau 3,5 giây.

08 · Đồng bộ R, ACK, xếp thay đổi, thiếu revision thì lấy lại ảnh. Đã so toàn bộ hai bản sau khi bỏ một gói.

09 · Kênh tin cậy cho trạng thái, không tin cậy có thứ tự cho vị trí. Thử xếp hàng trễ, trùng, đảo và mất gói. Chỉ dự đoán vị trí.

10 · Chặng B · Mũi tên di chuyển, E tương tác, V theo dõi bạn khi ngủ. Đã thử tách vùng, vật cản, rương không cấp lại. Tiếp theo lưu bền. Chưa đo LAN thật.

11 · Saves dưới user://coop-lab. Ghi theo yêu cầu và khi ngủ, không ghi theo phút. Nạp lại bằng instance mới.

12 · Ghi tạm, đóng, kiểm tra rồi đổi con trỏ. Đã thử tệp cắt, mô phỏng hết chỗ, thiếu quyền và gián đoạn.

13 · 16 lượt lưu, giữ 10 bản sao, ghim mốc riêng, quay lại bản cũ. Schema 1 nâng trên bản sao, từ chối schema mới.

14 · Khách rời nghỉ ở nhà. Khôi phục trước cảnh, chặn 5 cờ hai người, vẫn làm nhiệm vụ phụ.

15 · Chặng C · Hai chiều chuyển chủ, chặn lệnh khi đang bàn giao, cắt tại từng bước bằng hàng đợi thử. Khi bất định tách nhánh. Tiếp theo phục hồi mất chủ.

16 · Khôi phục từ RAM đã chốt hoặc bản bền. Runner dừng tiến trình do chính nó mở sau ghi tạm, nạp lại và thử gửi lại giao dịch đã lưu.

17 · So sánh tip và tổ tiên, thử riêng cả hai lựa chọn trên hai slot. Ghim bản còn lại trước khi đổi.

18 · Hai tiến trình qua hàng đợi tệp tạm. Đã sửa ID lệnh trùng sau khi mua thất bại. Hai vai so 32 trạng thái mỗi lượt, chuyển ngày một lần, kết toán và nạp lại. Chưa xác nhận ENet.

19 · T01–T05 tự động một phần. Hai Godot đổi vai qua tệp, thêm 100 chu kỳ adapter RAM và 10.000 lệnh lõi. Không suy ra độ bền ENet từ các kết quả này.
