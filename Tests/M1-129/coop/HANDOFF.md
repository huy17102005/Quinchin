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

20 · Gói nguồn gồm hai thư mục, API.md, runner và cảnh thử. Kiểm tra đường dẫn hoa thường, đồng hồ giả, lỗi lưu và schema tương lai. Không chốt PLAY.

## Bằng chứng và giới hạn

Mac Intel, Python 3.12, Godot 4.8.stable.official.6b1d9928d. Các kết quả
này chỉ áp dụng cho bản thử và dữ liệu mẫu. Chi tiết điểm nối ở [API.md](API.md).

| Ca | Đã chạy | Phần còn thiếu |
| --- | --- | --- |
| T01 | Hai tiến trình thật, đổi chủ giữa hai lượt, mỗi lượt 32 trạng thái so sánh không sai khác. Hai vùng, hai túi, 30/60/144 bước mỗi giây mô phỏng | Truyền bản tin qua tệp cục bộ. Chưa thử hai máy, Xbox, tốc độ render và ENet |
| T02 | 1.000 hoán vị, phát lại sau lưu, 10.000 lệnh so hai lõi với 10.000 lần gửi lại, sai khác 0. Lượt đo seed 129 mất 1.830 ms cho bài lõi | Chưa đo tải mạng thật |
| T03 | Ngủ riêng, sát giao năm, bước nhiều ngày. Mẻ nung và tiền thùng chỉ ghi một lần | Dữ liệu thu nhỏ, không phải M2 |
| T04 | Kiểm tra chuyển quyền hai chiều và rớt ở từng bước qua hàng đợi RAM. Kiểm tra 100 vòng ghép/rời bằng adapter RAM, node trước/sau 1/1, socket mở 0. Chọn từng nhánh và giữ bản khác | Chưa cắt LAN thật. Đã bổ sung 4 ca dừng chủ giữa giao dịch qua tệp |
| T05 | Runner dừng tiến trình con trước khi đổi con trỏ, tiến trình mới đọc lại và không cấp trùng. Tệp cắt, 16 lần lưu, 10 dự phòng, mốc ghim. Mô phỏng lỗi quyền và hết chỗ | Chưa thử mất điện, nâng bản Windows portable hoặc đầy ổ đĩa thật |

### Khôi phục thủ công · phần 13 và T05

Nhấn F10 khi chơi riêng để xem bản dự phòng và mốc ghim. Dùng ↑ hoặc ↓
để chọn. Nhấn Enter hai lần để xác nhận, Esc để hủy. Đổi lựa chọn sẽ
hủy lần xác nhận đầu. Đồng hồ vẫn chạy. Sau khi khôi phục, mở F10 và
chọn mốc Hoàn tác để trở lại cả tiến độ chưa lưu. Mỗi lượt chạy --play
dùng thư mục tạm riêng, không tự nạp dữ liệu từ lượt chạy trước.

Chạy bài 13. Hai tiến trình Godot liên tiếp dùng cùng slot thử. Tiến trình
đầu thử hủy, chặn phím chơi và khôi phục từ ngày 2 về ngày 1. Tiến trình
sau nạp lại, chọn mốc hoàn tác và lấy lại cả bước nhiệm vụ chưa lưu của
ngày 2. Kiểm tra thông báo PASS restore preview và PASS undo after restart.
Bài lõi kiểm tra sai thế giới, sai đường dẫn, bản bị thay sau khi xem,
lỗi ghi con trỏ, định dạng mới và chặn khôi phục khi đang ghép phòng.
Đã sửa vòng xoay để tệp hỏng hoặc schema mới không chiếm chỗ của bản tốt.
Cần xem lại hiển thị, phím và kích thước chữ ở cửa sổ thật.

### Kiểm tra bổ sung cho phần 16 và 17

Ở phần 16, chạy riêng bằng --failover hoặc cùng bài 16. Lần lượt để
Poppy và Fern làm khách mua hạt cuối. Sau khi xử lý lệnh, runner dừng
tiến trình chủ trước khi gửi trạng thái hoặc sau khi gửi trạng thái nhưng
chưa trả kết quả. Khách nhận thông báo mất kết nối mô phỏng. Nếu chưa
nhận trạng thái, lệnh cũ bị từ chối và khách gửi lại cùng mã đơn trong
phiên mới. Nếu đã nhận trạng thái, khách không cần mua lại.

Cả 4 ca khởi động lại hai tiến trình, chọn bản khách và giữ mốc của chủ
còn 30 đồng. Cả hai bản lưu có đúng một đơn, một hạt ở túi người mua,
quỹ và kho đều bằng 0. Gửi lại mã đơn không đổi trạng thái. So toàn bộ
hai bản trước và sau khi gửi lại, sai khác 0. Dùng tệp tạm cho truyền tin,
không đo thời gian phát hiện mất kết nối của ENet.

Ở phần 17, thử lại lỗi chủ vẫn đồng bộ với khách mang bản lưu không
liên quan. Đã sửa và kiểm tra từ chối cả thế giới khác và schema sai.
Phòng vẫn mở, trạng thái chủ không đổi. Tiếp theo cần thử trên ENet.

Đầu ra cần có PASS suite 20, PASS restart, 4 PASS failover, 8 PASS rejoin
và PASS pair cho mỗi vai ở cả hai lượt. Runner
đọc và ghi trong thư mục tạm riêng, đặt timeout, chỉ dừng tiến trình con của
nó. Mỗi lượt tạo project mới, không tự dùng lại slot của lượt trước.
Không dùng thông tin đăng nhập hoặc dữ liệu gia đình.

Trên máy hiện tại, bind UDP localhost bị PermissionError (Errno 1), ENet
create_server trả 20. --enet không thể khởi động kiểm thử socket. --play
dừng với SIGABRT (-6). Vì vậy chưa có ảnh chụp renderer, chưa xác minh
phòng LAN, thông báo UDP, từ chối người thứ ba qua mạng, cửa sổ chơi,
100 vòng ENet hoặc chuyển chủ qua mạng. Không đổi quyền hoặc firewall.

## Chạy từ gốc sau khi giải nén

Python 3.10+ và Godot 4.8 bản tiêu chuẩn. Đặt biến GODOT trỏ tới executable
hoặc để godot trên PATH. Trên Windows PowerShell có thể dùng
`$env:GODOT = (Get-Command godot).Source` nếu có trong PATH và thay
python3 bằng py -3. Dùng bản console để thu nhật ký.

```sh
python3 Tests/M1-129/coop/run.py
python3 Tests/M1-129/coop/run.py 13
python3 Tests/M1-129/coop/run.py 16
python3 Tests/M1-129/coop/run.py --failover
python3 Tests/M1-129/coop/run.py --pack
python3 Tests/M1-129/coop/run.py --enet
python3 Tests/M1-129/coop/run.py --enet-stress
```

--pack ghi Quinchin-Coop.zip trong thư mục tạm in trên dòng đầu.
--enet thử UDP loopback, hai vai và khách thứ ba, cổng do hệ điều hành
chọn. --enet-stress thử 100 lượt phòng trên localhost, tách theo lượt.
Chỉ thực hiện các lệnh mạng tại môi trường cho phép loopback.
Không dùng kết quả files thay cho kiểm thử ENet.

Hai cửa sổ localhost, chạy từng lệnh trong một terminal riêng, cùng cổng
trống. Chủ nhấn Y khi thấy lời mời, N để từ chối. Lệnh join là xác nhận
của khách. Không mở cổng router. Để thử một mình dùng --play không tham số.

```sh
python3 Tests/M1-129/coop/run.py --play host 42129
python3 Tests/M1-129/coop/run.py --play join 42129
```

Trong cảnh thử, đi bằng phím mũi tên. E để ngủ/thức, mua, lấy đồ hoặc
qua cổng. V quan sát bạn khi ngủ. Q tăng cờ phụ. F5 lưu, F9 nạp bản của
slot trong cùng lần chạy riêng, H rời hoặc chuyển chủ. Khi được hỏi,
1 giữ bản chủ, 2 giữ bản đến. Để thử LAN có chủ đích từ hai phiên solo,
F8 tìm, nhập IP nội bộ vào ô và nhấn Enter, F6 tạo hoặc F7 tham gia.
Máy chủ nhập IP của chính máy chủ. Chỉ dùng thiết bị do người thử quản lý.

Bước tiếp cho Acc 1 là chạy --enet và --play trên máy có quyền, đối chiếu
T01–T05 và kiểm tra đóng cửa sổ lúc bàn giao. Chỉ tích hợp module khi
đã duyệt. Không có thay đổi sổ, nhạc, menu, ao, logo hoặc dự án chính.
