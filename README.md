# Quinchin · Bảng việc hai tài khoản

Nhánh qc/board-v1 chỉ chứa công cụ và trạng thái. Không merge nhánh này vào game. Không dùng bản P0 ở main để làm M0. Không tự đổi tài khoản theo hạn mức, bật dịch vụ trả phí, đổi lịch hay ghi vào main.

## Đọc trước khi làm

Acc 1 giữ sổ Cloud, tích hợp và chạy quy trình qc chính thức. Acc 2 làm thủ công trên máy riêng. Cả hai đọc board.json tại SHA đầu nhánh mới nhất. Nếu locked, checking, verified hoặc integrating thì không nhận việc. Không được xem việc hết giờ là trả khóa. Nếu đã có việc working, kiểm tra phiên cũ đã ngừng, đối chiếu nhánh và checkpoint rồi tiếp tục đúng việc đó. Không giành việc dở của người khác.

## Đồng bộ

1. Acc 1 kiểm tra lệnh dừng, probe READY, không lease/current/pending, cây sạch, bản sao riêng và rà soát dữ liệu. Tạo nhánh bất biến sync/acc1-<UTC>-<tree8> từ main đã đối chiếu, giữ nguyên tree Cloud. Không tải .p0, bundle hay dữ liệu riêng. Không chạy cloud_setup trên M0.
2. Hai bên tải riêng cây tại cùng commit, đối chiếu Git tree với Cloud, danh sách và byte tệp, revision, done, technical, errors, minh chứng và 240 quyết định. Xuất ra thư mục sạch chỉ chứa tệp thường 100644. Chạy python -B test_board.py. Lần lượt gửi verify bằng {"root":"đường dẫn bản xuất","commit":"SHA nhánh đồng bộ","tree":"tree Cloud"}. Đường dẫn chỉ dùng cục bộ. Acc 2 kiểm tra quyền và thử ghi có điều kiện trên qc/test-* riêng trước khi xác minh.
3. Acc 1 chỉ gửi open với cùng tham số sau khi xác nhận Cloud chưa đổi, cả hai phiên tuân thủ khóa chung trước mọi lượt viết và lịch hiện tại không nhận trùng. Nếu khác, giữ khóa và đối chiếu lại. Không dùng bảng này thay thế điều kiện chi phí, Goal, claim --scheduled hoặc khóa sổ.

## Mỗi lần ghi

Với save và submit, bổ sung ba trường bắt buộc vào ví dụ bên dưới. `base_root` và `work_root` là hai thư mục xuất sạch từ bản đồng bộ và commit việc. `work_tree` là SHA cây Git của commit việc đã kiểm tra. Công cụ tự tính lại cả hai cây, chặn tệp bị xóa và thay đổi không kê khai. Chỉ đăng JSON kết quả, không đăng request.json. Kiểm tra riêng mối liên hệ commit và tree trên GitHub. Nếu thay đổi cần xóa tệp, chuyển acc 1 xử lý trong lúc tích hợp.

Chạy `python -B board.py board.json acc2 next` để xem ID khả dụng. WAIT nghĩa là chưa có việc mới đủ điều kiện. Đã submit thì ID vẫn được giữ chờ tích hợp và chủ việc có thể lấy việc độc lập khác. Nếu bản gốc thay đổi trước lượt claim đầu, acc 1 dùng invalidate với {} rồi xác minh lại. Khi có việc dở, dừng và đối chiếu thủ công, không xóa quyền sở hữu.

Chạy python -B board.py board.json acc2 claim request.json (thay vai và thao tác tương ứng). Kết quả chỉ là đề xuất. Tạo commit chỉ thay board.json, giữ nguyên các tệp khác, parent đúng SHA đã đọc. Gọi GitHub update_ref trên qc/board-v1 với expected_sha đúng SHA đó, force=false. Đọc lại đầu nhánh và so nội dung. Nếu lỗi hoặc khác, dừng, tải lại và tính lại. Không sửa game trước khi kiểm tra quyền sở hữu đã ghi thành công. Công cụ không tự gọi mạng hay xác thực danh tính.

- claim dùng {"id":"M0-231","session":"run001"} với mã phiên mới. Chọn ID đầu tiên đủ điều kiện trong snapshot.queue theo DEPS. ID ngoài DEPS chỉ acc 1 làm riêng. Việc dùng chung hoặc thiếu phụ thuộc phải chờ rà soát. Không chia cố định theo số thứ tự.
- Tạo nhánh đúng jobs[actor].branch từ snapshot.commit. Đọc AGENTS.md, TASKS.json, Quinchin_240.md và tiêu chí ID. Chỉ sửa Game/features/<ID>/ và Tests/<ID>/. Cấu hình, scene chung, sổ, build và kiểm thử tích hợp do acc 1 xử lý riêng. Không đăng bí mật hay ảnh gốc.
- save và submit dùng {"branch":"ai/acc2/M0-231/run001","previous":"SHA đã ghi trên bảng","commit":"SHA việc","files":["Game/features/M0-231/start.gd","Tests/M0-231/test.gd"]}. Đối chiếu toàn bộ diff thực từ bản đồng bộ, kể cả đổi tên, từ chối liên kết và tệp ngoài phạm vi. Cập nhật nhánh việc có điều kiện trước. Nếu gián đoạn giữa hai lần ghi, đối chiếu lịch sử trước khi tiếp tục. Lưu trước thay đổi lớn và mỗi 15 phút. Chỉ submit sau kiểm thử có minh chứng.
- Khi tất cả việc đã nộp, acc 1 gửi seal với {}. Kiểm tra lại diff, phụ thuộc và bài thử, tích hợp từng việc theo sổ chính thức. Chỉ archive với {"report_commit":"SHA báo cáo đã đối chiếu"} sau khi lưu đầy đủ kết quả, lỗi và việc còn dở. Vòng sau phải có bản đồng bộ mới. Không tự ghi PLAY, phần thủ công của mixed, ảnh hoặc số đo máy thật. Không bỏ tiêu chí nghiệm thu.
