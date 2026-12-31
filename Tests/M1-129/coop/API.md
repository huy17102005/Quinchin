# CoopSession · giao diện thử nghiệm

Gốc là Game, không cần autoload. Chỉ copy features/M1-129/coop từ Game
vào game đích khi Acc 1 đồng ý. Không dùng scene thử để thay menu.

```gdscript
const Session = preload("res://features/M1-129/coop/CoopSession.gd")
var room = Session.new()

func _ready():
    add_child(room)
    room.use_slot("test_host")
    room.phase_changed.connect(func(p): print(p))
    room.command_result.connect(func(id, outcome): print(id, outcome))
    room.pairing_requested.connect(show_pair_question)
    var err = room.start_solo("poppy", {})
    if err == OK:
        room.submit(room.core.command("poppy", "move", {"dx": 1}))
```

show_pair_question do bên ghép cung cấp. Chỉ gọi approve(true) sau xác nhận,
approve(false) để từ chối. Với phòng mới, thay start_solo bằng host_room.
Không dùng tên hiển thị hoặc số peer để xác định túi.

Trước khi gọi join_room, đặt joining_copy bằng bản lưu muốn đối chiếu
hoặc {} nếu tham gia lần đầu. Khi chủ duyệt, bản sai định dạng, khác
thế giới, khác seed hoặc không chung lịch sử sẽ bị từ chối trước khi
đồng bộ. Khách nhận recovery_notice("unrelated") rồi trở về idle.
Bản hợp lệ có lịch sử khác nhưng chung nguồn cần chọn qua approve_branch.

| Lời gọi | Giá trị và thời điểm |
| --- | --- |
| use_slot(slot: String) | void, chọn namespace thử bằng định danh đơn giản trước khi lưu |
| start_solo(profile: String, world: Dictionary) | int ngay, OK hoặc ERR_INVALID_PARAMETER, {} tạo mới |
| host_room(profile: String, world: Dictionary, options: Dictionary) | int ngay, OK khi tạo được máy chủ hoặc lỗi kiểm tra/ENet |
| join_room(profile: String, endpoint: Dictionary) | int ngay, OK chỉ khởi động kết nối, chờ playing mới điều khiển |
| approve(yes: bool) | void, chủ xử lý pairing_requested, có thể cần chọn lịch sử |
| approve_branch(index: int) | bool, chọn 0 tại chủ hoặc 1 từ khách, chỉ vào phòng nếu giữ được bản kia |
| submit(command: Dictionary) | String, chủ xử lý đồng bộ, khách trả queued rồi chờ command_result, inactive nếu chưa thể gửi |
| get_snapshot() | Dictionary sao chép sâu tại thời điểm gọi, trước playing chưa phải trạng thái chung |
| request_save(reason: String) | bool đồng bộ, chỉ chủ hoặc solo đã chọn slot. manual, sleep, exit, handoff, choice |
| can_restore() | bool, chỉ khi chủ đang chơi riêng, có slot thử và ngoài cảnh chung |
| restore_points() | Array các bản tóm tắt hợp lệ của cùng thế giới, rỗng khi không có lựa chọn |
| restore_point(point: Dictionary) | bool đồng bộ. Truyền một phần tử vừa xem. Chỉ trả true khi đã ghim và lưu thành công |
| request_handoff() | bool đã bắt đầu, giao tiếp bất đồng bộ, chỉ khi hai người chơi ngoài cảnh chung |
| graceful_exit() | bool đã bắt đầu thoát. Chờ idle. Khách đóng, chủ có khách chuyển quyền, solo lưu nếu có slot |
| leave() | void ngắt ngay và giải phóng kết nối, không tự lưu. Dùng queue_free sau khi kết thúc |
| recover() | bool có RAM đã nhận hoặc bản bền hợp lệ, tự tách nhánh khi chưa chắc quyền |
| compare(other), offer_choice(other) | String same, local, incoming, fork hoặc unrelated. Hàm sau có thể yêu cầu người chơi chọn |
| choose(index: int) | bool giữ bản còn lại trong milestones rồi chuyển sang bản đã chọn. Dùng cho so sánh ngoại tuyến |

options và endpoint dùng port kiểu int trong khoảng 1024–65535. Mặc định
loopback. IP mạng riêng cần ip, lan=true do người chơi bật. Khách phải
đặt confirm=true. Máy chủ bind IP nội bộ của chính máy chủ. Không công bố
qua Internet. Discovery.open(enabled,local_only,port,listener) trả mã lỗi,
announce(seats) phát thông báo, poll(now_ms) trả bản sao danh sách, close()
đóng UDP. Không xác thực danh tính mạnh, chỉ thử trên mạng tin cậy.

## Tín hiệu

- phase_changed(String) khi đổi idle, solo, hosting, joining, syncing, playing,
  offering, waiting hoặc released. Không coi queued là đã mua.
- pairing_requested(String) yêu cầu chủ duyệt hồ sơ khách.
- snapshot_ready(Dictionary) phát bản sao sau cập nhật tin cậy hoặc phục hồi.
  Đọc get_snapshot() khi cần giờ hiển thị giữa các cập nhật.
- command_result(String id, String result) phát cùng lượt xử lý tại chủ
  hoặc sau phản hồi ở khách. ok là lệnh đã chốt. Các lỗi actor, identity,
  stale, sequence, blocked, step, collision, distance, gate, bed,
  unavailable, empty, invalid, unknown và duplicate không cấp đồ.
- branch_choice_required(Array) mang hai bản tóm tắt gồm ngày, giờ, quỹ,
  tiến độ, revision, branch và tip. recovery_notice(String) báo rủi ro mất
  phần chưa chốt, nơi giữ bản kia hoặc lỗi ghi.

## Mô hình

Mã game lab-1, protocol 1, schema 2. World có seed, world, branch, tip,
history, session, revision, profiles.poppy và profiles.fern. Hồ sơ gồm id,
bag, settings, area, x, y, sleep, active và seq. Quỹ fund và kho dùng chung.
Gọi core.command(id,op,extra) để điền actor, id lệnh, seq, revision, session,
qty=1. Giữ nguyên lệnh khi gửi lại. Chỉ tạo lệnh mới từ bản cập nhật mới.
Các op gồm move (dx hoặc dy bằng ±1), gate, buy, take, sleep, wake và side.
API thử cho cờ cảnh chung là core.begin_scene(kind), không phát thưởng.
Không tự sửa core.data. Dùng core.speed để chỉnh tốc độ hoặc đặt
core.clock bằng Callable trả số giây delta thử. automatic=false khi runner
lái đồng hồ. Lõi không mô phỏng giờ ở khách.

Bản bền thử dùng user://coop-lab/<slot>/, tách settings, profiles, worlds,
backups, milestones. Đọc qua storage.load_world(). Mốc ghim đọc bằng
storage.fetch("milestones/"+tên_mốc) rồi xác minh State.valid trước
khi đưa vào phiên mới. Không dùng định dạng thử cho dữ liệu chính thức.
Lưu kiểu con trỏ bản mới, không đảm bảo chịu được mọi tình huống mất điện
hoặc hai tiến trình ghi chung slot. Luôn tách slot và thư mục giữa các máy.

## Khôi phục trong phiên chơi riêng

Mỗi phần tử của restore_points() cho biết folder, name, day (từ 1),
minutes (từ 0), fund, progress, revision và digest. Hiển thị bản tóm tắt
và yêu cầu người chơi xác nhận trước khi gọi restore_point. Dữ liệu
được đọc lại từ slot, kiểm tra định dạng, thế giới, seed và digest.
Không dùng số thứ tự làm định danh. Nếu bản đã đổi, lấy lại danh sách.

Khi thành công, mốc undo_ giữ trạng thái trước khi đổi, kể cả phần chưa
lưu. Bản được chọn nhận phiên và nhánh mới. Lệnh của phiên cũ hết hiệu lực.
Phiên gửi snapshot_ready và recovery_notice. Nếu ghi thất bại sau khi
ghim, mốc an toàn vẫn còn và phiên chơi tiếp tục với trạng thái cũ.
Mốc ghim nằm ngoài vòng xoay 10 bản dự phòng hợp lệ.

## Tích hợp và quay lui

1. Thử bằng runner sạch, kiểm tra cả hai máy và ánh xạ điều khiển thật.
2. Gắn riêng node phiên. Nối tín hiệu trước khi mở phòng, dùng slot thử.
3. Chuyển lệnh qua submit, cập nhật UI từ bản chụp. Hỏi lại khi chọn nhánh.
4. Khi rời có kiểm soát, đợi idle rồi giải phóng. Để quay lui, tháo node,
   bỏ điểm gọi và bỏ thư mục module khỏi bản thử. Giữ nguyên bản lưu và mốc
   thử để điều tra. Không merge nguyên nhánh vào bản chính.
