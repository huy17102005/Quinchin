# Quinchin • Acc 2 • Hai người, một nông trại

Huy giao acc 2 làm trọn 20 phần dưới đây theo thứ tự phụ thuộc. Đích là hai tiến trình Godot 4.8 có thể cùng vào nông trại, tách vùng, mua và nhặt đồ, ngủ, lưu và chơi tiếp khi một bên rời. Dùng mã GDScript thật và một bản chơi thử tích hợp. Không dừng ở đề cương, giao diện, mock hoặc sau phần đầu tiên. Mỗi lần trở lại đọc HANDOFF.md, log commit và chạy bài thử gần nhất trước khi tiếp tục. Khi còn điều kiện và hạn mức thì tự làm phần kế, không chờ Huy duyệt từng phần.

## Ranh giới bàn giao

- Repo Private huy17102005/Quinchin. Dùng thư mục mới cho ai/acc2/M1-129/coop-v1. Giữ nguyên các nhánh ao, logo, menu. Đọc Quinchin_240.md tại main c9326b8e9bf3392a9f822b2d63bdb7a974766583 nếu có, nhất là 040, 042, 044–045, 128–133, 212, phần III mục 02–03, T01–T05. Các yêu cầu chính đã được tóm tắt bên dưới. Nếu thấy khác biệt, giữ nguyên 240 quyết định, ghi rõ để acc 1 đối chiếu.
- Đây là mô-đun thử riêng chuẩn bị cho M1. Không mở, chuyển, tự nhận hay chốt mốc trong sổ chính. Acc 1 giữ bản chính, gắn vào game, giao diện thật, cấu hình máy, bản Windows, kiểm thử và nghiệm thu. Không sửa menu đã bàn giao. Không merge cả nhánh.
- Chỉ thêm Game/features/M1-129/coop/ và Tests/M1-129/coop/. Mã dùng lại nằm trong thư mục Game, runner, test, cảnh mẫu, dữ liệu giả, tài liệu trong Tests. Thử trong thư mục tạm sạch với Game làm gốc res://. Runner sao chép vào dự án tạm, tạo project.godot tạm và chạy được bằng Python 3 chuẩn + Godot 4.8 GL Compatibility. Không thay project.godot thật, autoload, InputMap, class_name toàn cục, sổ, ảnh gia đình, dữ liệu người chơi, lịch hoặc thanh toán. Không cần tải asset. Dùng hình pixel tự dựng làm cảnh thử. Không phát hành.
- Dùng trong gói sẵn có. Không dùng API trả phí, mua credit, Actions, tạo lịch, đổi tài khoản hoặc tự cài dịch vụ. Test tự động chỉ trên localhost, cổng tạm, thư mục thử tách biệt. Chế độ LAN thật chỉ bật sau thao tác chủ động trong game. Không quét mạng, không mở cổng router, không chỉnh firewall, không gửi dữ liệu Internet. Không tự tham gia máy khác.
- Mỗi phần có test và checkpoint riêng. Ghi rõ số phần, lỗi, bước kế, lệnh chạy và bằng chứng thật trong Tests/M1-129/coop/HANDOFF.md. Lưu trước thay đổi lớn và ghi chú tối đa 15 phút một lần. Sau ba lần lỗi cùng nguyên nhân, giữ test và lỗi, chuyển việc độc lập. Không miễn kiểm thử. Nếu bị ngắt, lần tiếp theo khôi phục đúng phần dở. Không cam kết chạy ngoài phiên đang mở.
- Đối chiếu diff, giữ đúng hai thư mục. Chỉ ghi nhánh được giao bằng expected_sha đúng HEAD vừa đọc, force=false. Đọc lại sau mỗi cập nhật. Nếu SHA lệch, dừng ghi và đối chiếu. Nếu không có quyền ghi thì giữ checkpoint riêng trên máy và trả lại hai thư mục. Không PR, không sửa main. Loại khỏi bản giao mọi tệp .godot, cache, bản lưu thật, IP thật, log chứa dữ liệu cá nhân, thông tin kết nối và tệp thực thi. Không tự xác nhận PLAY.

## Điểm nối với acc 1

Cung cấp CoopSession.gd kế thừa Node, không phụ thuộc đường dẫn bên ngoài mô-đun. Có thể khởi tạo và giải phóng nhiều lần trong một tiến trình. Tách lõi trạng thái có thể chạy không cần mạng, adapter ENet, lưu bền và màn thử. Mỗi phiên dùng một nguồn thời gian do chủ điều khiển, cho phép thay đồng hồ giả trong test. Không dùng tên hiển thị hoặc peer_id để nhận diện nhân vật lâu dài.

API tối thiểu gồm start_solo(profile, world), host_room(profile, world, options), join_room(profile, endpoint), submit(command), request_save(reason), request_handoff(), leave(), get_snapshot(). Các tín hiệu gồm phase_changed, snapshot_ready, command_result, branch_choice_required, recovery_notice. Ghi rõ kiểu, mọi giá trị trả về, thời điểm phản hồi, lỗi, ví dụ ghép và cách giải phóng trong API.md. Kết quả đọc phải là bản sao, bên ngoài không thể sửa trực tiếp trạng thái đã chốt. ID phiên bản giao thức, schema, thế giới, nhánh, phiên, số thứ tự, hai hồ sơ và ID lệnh phải rõ ràng.

## Chặng A • Một ngày chơi được

01. Tạo dự án thử tái lập và runner một lệnh. Nạp một scene nhỏ chơi được ngay. Tạo hai hồ sơ cố định khác nhau, túi và thiết lập riêng. Lưu seed để tái lập lỗi. Test hai phiên không dùng chung bộ nhớ hay thư mục.

02. Viết lõi trạng thái có phiên bản và thao tác nguyên tử. Kiểm tra schema, kiểu, miền số và tham chiếu. Lệnh sai không làm thay đổi revision hoặc thế giới. Test chuỗi lệnh cho cùng kết quả khi chạy lại.

03. M1-042/045. Đồng hồ chung mặc định 1.800 giây thực mỗi ngày, thay đổi tốc độ được. Lịch Xuân, Hạ, Thu, Đông mỗi mùa 30 ngày, năm 120 ngày, đếm ngày tuyệt đối từ 0. Hiện “Ngày 12 – Mùa Xuân – Năm 1”. Thử tốc độ khung hình khác nhau, qua mùa, năm và bước thời gian dài.

04. M1-044/133. Một người ngủ có thể xem người kia và tự thức dậy. Không tua khi người đang chơi còn thức. Qua ngày đúng một lần khi mọi người hoạt động ngủ hoặc chạm mốc ngày. Túi, bản đồ, menu thông tin không dừng giờ. Cảnh chung mới tạm dừng. Thử hai lệnh ngủ sát nửa đêm ngày 30 Đông.

05. M1-040. Quỹ chung, hai túi riêng. Chủ xử lý cả lệnh của mình qua cùng đường kiểm tra với khách. Giao dịch mua hoặc lấy món cuối cùng cập nhật đồ và tiền cùng lúc. Gửi trùng, đảo thứ tự, thiếu tiền, sai chủ thể, sai khoảng cách, sai số lượng hay phiên bản cũ đều không cấp trùng. Test ít nhất 1.000 hoán vị có seed. Thử gửi lại sau lưu và tải.

## Chặng B • Hai tiến trình co-op thực

06. M1-129. Tạo phòng ENet trên một trong hai máy. Bắt tay kiểm tra phiên bản game và giao thức, ghép cặp lần đầu cần cả hai bên xác nhận. Giới hạn hai người. Từ chối hồ sơ đã có chủ hoặc người thứ ba. Test tự động bằng hai tiến trình Godot thực và một lượt khách thứ ba riêng.

07. Danh sách phòng LAN qua thông báo UDP giới hạn ở mạng nội bộ khi người chơi bật tìm phòng. Có nhập IP nội bộ thủ công. Chỉ thông báo tên phòng thử, số chỗ, phiên bản. Lọc trùng, bỏ phòng hết hạn, đóng socket khi rời. Test loopback và giả lập mất thông báo. Không tự quét địa chỉ.

08. Gửi bản chụp tại revision R, chờ khách xác nhận trước khi bật điều khiển. Xếp phần thay đổi sau R, phát hiện thiếu số và đồng bộ lại. Kiểm tra đồng hồ, quỹ, túi, khu vực, gia đình giả lập. Không phát lại thưởng khi kết nối lại.

09. Tách sự kiện tin cậy khỏi chuyển động có số thứ tự. Dự đoán di chuyển tại máy mình, nội suy người kia, bỏ gói cũ và chỉnh sai lệch. Không dự đoán tiền hoặc đồ đã lấy. Thử mô phỏng trễ, trùng, đảo gói, rớt gói trong adapter kiểm thử, không tác động mạng hệ thống.

10. Dựng cảnh pixel thử có sân trại và làng nối bằng cổng, va chạm cơ bản, điểm mua, một rương và hai giường. Hai người có thể đi hai vùng, camera độc lập, không kéo người kia. Gắn đủ tương tác vào lõi thật. Khi cả hai quay lại, đồ đã nhặt không hiện lại. Có hướng dẫn điều khiển tiếng Việt.

## Chặng C • Lưu và cứu tiến độ

11. M1-128. Tách settings, profiles, worlds, backups, milestones dưới user:// với namespace thử riêng. Chỉ lưu bền theo yêu cầu, ngủ, thoát có kiểm soát. Không lưu theo phút. Một người ngủ chưa làm sang ngày vẫn có thể lưu. Không ghi đè dữ liệu game thật. Test qua khởi động lại tiến trình.

12. Ghi tệp tạm cùng thư mục, đóng, đọc lại và xác minh trước khi thay con trỏ bản hiện hành. Giữ bản trước hợp lệ. Test dừng giữa từng bước, dữ liệu bị cắt, hết chỗ mô phỏng, không đủ quyền mô phỏng và khởi động lại. Không phá bản tốt, không tự xóa dữ liệu gốc.

13. Xoay 10 bản dự phòng gần nhất, bảo toàn mốc ghim riêng. Thử ít nhất 15 lượt lưu, khôi phục khi bản mới hỏng, nâng schema trên bản sao và quay lại phiên bản trước. Không đọc hoặc sửa định dạng tương lai chưa hỗ trợ.

14. M1-130/131. Khách rời thì chủ tiếp tục, người vắng nghỉ ở nhà, không tự tiêu tiền, làm việc, thay đồ hay quyết định. Chơi riêng vẫn sinh hoạt và làm nhiệm vụ phụ. Dùng cờ giả để chặn truyện chính, đoàn tụ, lễ hội lớn, boss chính lần đầu và cưới khi thiếu người. Không tạo tình tiết cốt truyện. Giữa cảnh quan trọng bị mất mạng thì quay về trước cảnh, không phát thưởng dở.

15. M1-132. Chủ thoát có chủ ý thì đóng nhận lệnh mới, chuyển trạng thái nhất quán cuối cùng, chờ xác nhận tiếp quản, không để hai bên cùng ghi một phiên. Kiểm tra cả hai chiều và mất kết nối giữa các bước. Khi không thể biết chắc bên kia đã dừng phải tách nhánh an toàn.

## Chặng D • Chơi tiếp sau sự cố

16. Khi mất chủ đột ngột, khôi phục từ bản đã xác nhận trong RAM, loại lệnh chưa chốt, đổi mã phiên. Nếu thiếu dữ liệu thì dùng bản bền hợp lệ gần nhất. Cho biết phần có thể mất. Thử dừng tiến trình thử do chính runner tạo trong lúc giao dịch, khởi động lại và gửi lại cùng lệnh.

17. Hai máy cùng tiếp tục ngoại tuyến rồi gặp lại. Phân biệt cùng bản, bản nối tiếp và lịch sử rẽ nhánh bằng tổ tiên chung. Giao diện so sánh giờ game, ngày, quỹ, tiến độ và bản gần nhất. Người chơi chọn một bản và vẫn phục hồi được bản còn lại. Không tự hòa hoặc ghi đè. Kiểm tra cả hai lựa chọn trên hai bộ dữ liệu mới.

18. Tạo một vòng chơi kết nối đủ các phần. Vào phòng, mua đồ, tranh món cuối, tách vùng, một người ngủ, cả hai ngủ, đóng và mở lại. Dùng mẻ nung và thùng giao hàng giả lập để kiểm chứng chuyển ngày chỉ xử lý một lần, không xây cả hệ M2. Cung cấp hai lệnh mở hai cửa sổ chơi thử tại localhost và một lệnh chạy tự động headless.

19. Chạy hồi quy T01–T05 phần có thể tự động hóa. Hai tiến trình thật đổi vai, so trạng thái tại cùng revision sau mỗi lần ổn định. Chạy 100 lần kết nối và rời, thử lặp 10.000 lệnh trên lõi. Ghi kết quả đo, seed, chênh lệch, số node, socket và lỗi. Đặt timeout và chỉ dọn tài nguyên do runner tạo. Không nhận kiểm thử giả lập là hai máy thật.

20. Đóng gói bản bàn giao nguồn. Chạy lại từ thư mục sạch, kiểm tra đường dẫn hoa thường, không phụ thuộc đường dẫn tuyệt đối của máy. Ghi API.md, HANDOFF.md, hướng dẫn ghép từng bước, cách quay lui, bảng test, phần chưa đạt và cách thử trên Windows. Mac lỗi render vẫn phải hoàn thiện các phần headless khả thi. Không báo xong toàn bộ nếu còn phần thiếu.

Sau các phần 05, 10, 15 và 20 ghi kết quả vào HANDOFF.md rồi tiếp tục khi còn điều kiện. Các mốc này là điểm bàn giao, không phải yêu cầu chờ duyệt.