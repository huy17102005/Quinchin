# Vùng đất Quinchin • Điều phối sản xuất 1.0

Ngày 31/12/2026 · Godot 4.8 stable, GDScript, GL Compatibility, Windows x64. Chat này là nơi Huy trao đổi và duyệt thay đổi. Acc 1 Cloud giữ sổ và bản tích hợp duy nhất. Đích là game hai người qua LAN, có thể chơi riêng, ưu tiên hành trình chính dài, vui và có chiều sâu. Giữ bí mật lễ hội, cách đoàn tụ, nút thắt và kết thúc.

## Bắt đầu trong một phút

1. Đọc START của vai ở gốc nhánh hoặc [acc 1](ACC1.md), [acc 2](ACC2.md), [acc 3](ACC3.md). Tìm gói gần nhất trong HANDOFF của chính nhánh. Không suy đoán từ giờ chạy.
2. Từ thư mục chứa tệp này, chạy `python3 -B plan.py B` để xem tuyến B hoặc `python3 -B plan.py B01` để chỉ đọc quyết định liên quan. Trên Windows dùng python. Tra một câu bằng `python -B plan.py 243`. Không có Python thì đọc [bảng công việc](work.tsv) và tìm mã trong [261 quyết định](Quinchin_261.md). Cuối tài liệu có đủ hồ sơ, mốc và ca thử.
3. Đọc hợp đồng bên dưới, kiểm tra diff và công việc dở, làm một phần chạy được, kiểm thử, lưu tiến độ rồi tiếp tục. Không hỏi Huy sau từng gói. Nếu hết việc khả thi thì kết thúc lượt. Không tự đổi tài khoản theo hạn mức.
4. [Các bản đã có](BASES.md) là điểm tham chiếu, chưa phải kết luận đã nhập hay đã đạt. Kiểm tra lại commit trước khi ghép. Các nhánh nguồn khởi đầu chỉ chứa tài liệu. Không thay cây game bằng một nhánh giao việc.

## Quyền quyết định

| Chủ trì | Nhánh độc lập | Phạm vi |
|---|---|---|
| A · Acc 1 | `ai/acc1/M0-240/production-v1` | Tài liệu chuẩn. Code chính chỉ trong Cloud hiện có. Sở hữu điều khiển, camera, đồng bộ, lưu, thời gian, thế giới, truyện, điểm nối, tích hợp và Windows. |
| B · Acc 2 | `ai/acc2/M0-240/life-v1` | Chỉ thêm Game/features/life/, Tests/life/ và Delivery/B/. Mỹ thuật, gia đình, NPC, trồng trọt, vật nuôi, cá, món ăn, kỹ năng sống. |
| C · Acc 3 | `ai/acc3/M2-085/adventure-v1` | Chỉ thêm Game/features/adventure/, Tests/adventure/ và Delivery/C/. Túi, chợ, máy, mỏ, combat, boss, kinh tế, bảo tàng, thành tựu. |

Các đường dẫn tính từ gốc kho, phân biệt hoa thường. Trong Godot, Game là res://. B và C dùng dự án thử tạm bên ngoài cây giao, đóng gói runner dựng lại từ mã nguồn. Không sửa project.godot chung, InputMap, autoload, sổ .p0, lịch, nhánh người khác hay main. Không tạo class_name toàn cục gây trùng. Không dùng nhánh qc/board-v1 đang khóa hay danh sách chia đôi cũ để nhận việc. Một người viết mỗi nhánh. Nếu không có quyền GitHub thì giữ ZIP đúng thư mục và báo SHA cơ sở, không chia sẻ tài khoản.

Phân theo khối lượng chứ không đếm câu. A có nhiều quyết định về truyện, B có số biến thể hình rất lớn, C có nhiều trạng thái và tình huống lỗi. Không cam kết tỷ lệ giờ khi chưa đo. Nếu lệch tải, điều phối viên chuyển một gói chưa khởi công kèm biên bản, không để hai bên sửa cùng tệp.

## Lộ trình và phụ thuộc

| Mốc chính | A | B | C | Kiểm tra khi ghép |
|---|---|---|---|---|
| M0 | A01 | B01–02 | Có thể làm mẫu C01 độc lập | Chạy menu, tạo người, cài đặt và Xbox. T15 |
| M1 | A02, tiếp quản co-op | Chuẩn hóa hình và bộ mẫu B03 | Mẫu túi C01 | Hai máy đổi vai, hai vùng, giữ dữ liệu. T01, T04, T05 |
| M2 | A03 | B03 | C01–03 | Một ngày trọn vẹn, tranh đồ và chuyển mùa. T02, T03 |
| M3 | A04–06 | B04–06 | C04 | Đoàn tụ mẫu, cứu hộ, phòng chung, hủy cảnh. T07 |
| M4 | A07 | Cung cấp điểm neo và cử động người | C05–10 | Đủ bốn vũ khí, ba quái, boss, mỏ. T10, T11, T16 |
| M5 | A08 | B07–08 | C11 | Nông sản, nghề, câu và hàng đợi. T06, T12 |
| M6 | A09 | B09 | C12 | Làng, quan hệ, bản đồ, bảo tàng và năm mô phỏng |
| M7 | A10 | B10 | C13 | Đủ nội dung chính và cưới. T08, T09, T13 |
| M8 | A11 | B11 | C14 | T14, toàn bộ T01–T16 và 261 quyết định |

B và C có thể làm trước trên dữ liệu giả có cùng giao diện. Thứ tự gói là mặc định. Nếu phụ thuộc chưa có thì ghép qua adapter giả trong Tests, ghi rõ và làm tiếp phần độc lập. Chỉ A mới áp dụng điều kiện chuyển mốc trong Cloud theo chỉ đạo đang hiệu lực. Mỗi mốc cần bản chạy, báo cáo, ảnh, log và danh sách phần còn chờ. Phân biệt kỹ thuật với PLAY, phần thủ công của mixed, hai máy LAN, Xbox thật, FPS đích và xác nhận hình của Huy. Không tự điền đạt. Không phát hành khi chưa có phép.

## Hợp đồng chung v1

Hợp đồng sau là quy ước trao đổi mới cho mô-đun độc lập. Acc 1 viết adapter tới API.md của CoopSession hiện có. Không thay giao thức hoặc bản lưu thực một cách ngầm định.

- B và C cung cấp tệp tương ứng `res://features/life/Life.gd`, `res://features/adventure/Adventure.gd` kế thừa RefCounted. Tạo bằng preload và new. Có `describe() -> Dictionary`, `plan(command: Dictionary, view: Dictionary) -> Dictionary`. Không sửa trực tiếp tham số, snapshot, tiền, túi hay thời gian. Đầu vào giống nhau và cùng seed phải cho cùng đầu ra. Không gọi mạng, RNG toàn cục hay ghi file trong plan.
- Lệnh chứa schema=1, session_id, command_id, actor_id, expected_revision, kind và payload. ID là chuỗi bền vững, ví dụ player.1, child.12, item.seed. Không dùng tên hiển thị hay peer_id. Số tiền và số lượng là số nguyên. Thời gian là ngày tuyệt đối từ 0 và giây trong ngày game từ 0 đến dưới 86400. A chuyển đổi từ đồng hồ thực. Tọa độ vùng dùng zone_id và tile [x,y] nguyên, không dùng pixel hiển thị để lưu.
- View do A dựng gồm revision, day, second, seed, players, wallet, life và adventure. Trả về `{ok, reason, effects, events}`. Mỗi effect có op, target_id, data. Mỗi event có id, kind, data. Khi lỗi, ok=false, reason là mã ổn định, cả hai danh sách rỗng. Không gửi Resource, Node hoặc mã thực thi qua mạng. Đặc tả chi tiết và ví dụ chạy được đặt trong API.md từng nhánh.
- A xác thực phiên, hồ sơ, cự ly, revision và quyền tại máy chủ, chặn lệnh lặp rồi áp dụng cả nhóm thay đổi một lần hoặc không thay đổi gì. Gửi lại cùng command_id cùng nội dung phải trả kết quả cũ kể cả sau tải lại. Cùng ID nhưng nội dung khác phải từ chối. C kiểm tra vật phẩm, chỗ trống, số dư và lập đề xuất inventory.take, inventory.give, wallet.delta. B đề xuất life.patch và nhu cầu nguyên liệu. A nối B với C trên cùng bản trạng thái tạm. Không cấp tiền hoặc vật phẩm từ UI. Không tự hòa hai nhánh lưu.
- Ví dụ thu hoạch khi túi đầy, B đề nghị thu cây, C tính phần có thể cất và phần rơi theo 140, A chỉ chốt cây, túi và vật rơi cùng một lượt. Ví dụ mua, hai người mua món cuối ở cùng revision thì chỉ một giao dịch thành công. Thử lỗi giữa từng bước và phát lại lệnh. Mốc qua ngày, thưởng boss, ký ức và phòng chung đều có ID chống lặp.
- C giữ ID và thuộc tính vật phẩm chuẩn. B gửi đề xuất qua Delivery/B/items.tsv và cung cấp hình theo ID. C sở hữu hệ máy chung và quy tắc nhận nguyên liệu, B cung cấp công thức nông sản. C giữ hiệu ứng chiến đấu và tính sức mạnh, B giữ hình người, dáng và thời trang. A giữ xử lý phím, áp dụng trang bị, đồng bộ và HUD. B cho lịch NPC và phản ứng, A viết thoại, C tính giờ tiệm theo lịch. Không bên nào tự phát thưởng truyện.
- Sprite dùng Node2D tại chân, `drive(velocity, look)`, Marker2D HatAnchor và tùy chọn Shadow. Godot Y dương xuống. Tám hướng S, SE, E, NE, N, NW, W, SW. Chiều cao từng bé tùy dáng, không ép tất cả vào ô của Capy. B xuất offset tay, nón và thế cầm theo khung. C dùng điểm tay để gắn vũ khí, hitbox tách ảnh. Node cha của A quyết định vị trí và va chạm. Xem [mẫu kiểm tra](contract.json).
- Thay đổi không tương thích cần ví dụ lỗi, phiên bản mới, cách chuyển dữ liệu cũ và phương án quay lui. A xét trước khi đổi hợp đồng. Nếu cần Huy quyết định thì chỉ gửi một câu ngắn kèm phương án mặc định. Không đưa nội dung bí mật vào báo cáo.

## Các điểm đã đối chiếu

- Câu 241 là nguồn tài nguyên. Câu 257 chính thức là kỷ niệm đời thật. Câu từng hỏi về chuyển vùng đã rút, không phải quyết định. Các mục 108 và 153 giữ nguyên. Chỉ các câu 001–240 là mã của sổ cũ. Không đổi hash catalog, không viết lại resume. Theo dõi 241–261 trong báo cáo bổ sung với nguồn minh chứng từng câu.
- 029, 136 và 250 dùng vật đang chọn, cất thì thôi hiện, tôn trọng ẩn chủ động. 121 không yêu cầu cử chỉ ngẫu nhiên, 243 và 246 thêm nhịp thở, chớp mắt. 249 giữ nhân vật sạch, không bỏ hiệu ứng môi trường. 252 bổ sung chuyển động, giữ 146. 254 mở rộng hình, không lấn nền 151. 257 không xóa nhật ký game. 258 không ấn định tỷ lệ. 261 giữ 071 và các nội dung chưa xong. 062 chỉ mua, không sinh sản. 160 chỉ một cặp NPC có con.
- Không ghi hình riêng tư vào Git. Huy gửi ảnh trực tiếp cho B khi cần, chỉ đưa sprite được phép sử dụng lên nhánh Private. Không yêu cầu gửi lại nếu đã đủ. Không sao chép asset trả phí khi thiếu quyền. Ghi nguồn, tác giả, điều khoản, bản sửa, ghi công và giấy phép kèm theo từng lô, kể cả tài sản tự làm. Tạm loại tài nguyên chưa rõ quyền.

## Bàn giao, kiểm thử và tiết kiệm

Mỗi phiên đọc HANDOFF gần nhất, log và diff đúng phạm vi, chỉ đọc nhóm quyết định đang làm. Dùng High cho code gameplay, sprite, hoạt ảnh, kiến trúc và lỗi khó. Ưu tiên script cục bộ cho kiểm kê, sinh bảng và kiểm thử. Không tự hạ model đã khóa. Chỉ dùng hạn mức trong gói, không mua credit, API trả phí hay Actions. Không tạo thêm lịch, không tự chuyển tài khoản. Không cần điều khiển màn hình khi có thể đọc tệp hoặc GitHub.

Tạo Delivery/B/HANDOFF.md hoặc Delivery/C/HANDOFF.md khi bắt đầu nhánh. Mỗi gói chia thành phần chạy được, kiểm thử cả đúng, sai và hồi quy. Ghi chú trước rủi ro, ít nhất mỗi 15 phút và trước khi gián đoạn. Sau ba lần lỗi cùng nguyên nhân giữ ca lỗi, ghi BLOCKED và chuyển phần độc lập. Khi dừng đột ngột, lần sau đối chiếu commit và thay đổi dở trước khi chạy lại. Dừng ngay theo lệnh Huy.

Mỗi checkpoint ghi gói, bước đã làm, quyết định áp dụng, SHA cơ sở, tệp đổi, API, lệnh test, kết quả thật, phần chưa thử, lỗi, cách quay lui và bước kế. SHA bàn giao là đầu nhánh đọc lại sau commit. Ghi có điều kiện expected_sha đúng đầu nhánh, force=false. Không có công cụ hoặc lệch SHA thì giữ bản local và báo. Không gửi khóa phiên hay bí mật. Không mở PR, không sửa main.

Trạng thái dùng chung là TODO → DOING → READY → INTEGRATED → VERIFIED, có thể BLOCKED. B và C dừng xác nhận ở READY, rồi lấy phần kế. A lấy đúng SHA đã đọc, so diff từ mốc đã nhận trước, rà đường dẫn, mã và quyền sử dụng, thử trong bản cô lập, checkpoint trước khi nhập, chỉ lấy tệp đã duyệt, không merge cả nhánh. Chạy lại ca giao nhau và hồi quy, ghi revision và minh chứng. Có lỗi thì giữ bản tốt và trả một lỗi tái hiện được. Chỉ Huy xác nhận trải nghiệm thật.

Khi báo cáo chỉ cần gói, kết quả, SHA, bước kế và vướng mắc nếu có. Huy chỉ cần chuyển lời lần đầu, gửi ảnh, duyệt phần cá nhân và chơi thử trên máy thật khi cần. Không cần sao chép log hằng lượt.
