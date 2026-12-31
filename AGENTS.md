# Quinchin · phân bổ suy luận v1.1

Đọc START.md đúng tuyến và giữ toàn bộ giới hạn ở Docs/Production/README.md. Chỉ một phiên ghi. Không sửa lịch, tài khoản, quyền, model chính hay ngân sách. Dừng theo lệnh Huy. Tệp này áp dụng cho bộ bàn giao, không chép đè AGENTS.md của Cloud.

Đầu mỗi phần việc, tự chọn nhãn theo sản phẩm và rủi ro, dùng python -B Docs/Production/route.py kèm một hoặc nhiều nhãn cách nhau bằng khoảng trắng. Không cần gọi lại cho từng lệnh. Ưu tiên cao nhất thắng.

- script cho chạy test sẵn có, git status, tra quyết định, kiểm kê, sinh bảng. Chạy lệnh trực tiếp, chỉ đọc phần lỗi hoặc tóm tắt.
- low cho docs, progress, git-review đơn giản. Gom phần đọc dài cần tóm tắt thành một yêu cầu qc_low.
- medium cho test-design, simple-fix, log-analysis. Dùng qc_medium để đề xuất ca thử hoặc bản sửa nhỏ có nguyên nhân rõ.
- high cho gameplay, sprite, animation, art, story, map, ai, lan, save, integration, architecture, security, hard-bug, nghiệm thu, việc giao nhau hoặc chưa rõ. Giữ GPT-6.3 Astra High ở phiên chính. Lỗi lặp hoặc phát hiện rủi ro thì dừng phần phụ và trả về High.

Khi môi trường cho phép ủy nhiệm và chọn mức riêng, giao một tác vụ phụ chỉ đọc, ngữ cảnh riêng tối thiểu, cùng GPT-6.3 Astra với reasoning_effort do route trả về. Dùng profile tương ứng nếu có. Chờ xong mới làm tiếp. Không dùng cho việc vài dòng, không tạo phiên ghi hay lịch khác. Phiên chính kiểm tra, sửa, chạy thử và checkpoint. Nếu không hỗ trợ, bị khóa quyền, không đủ hạn mức hoặc chi phí chưa rõ, bỏ qua tác vụ phụ. Giữ điều kiện dừng của dự án. Không gọi API trả phí. Chỉ ghi mức thực tế nếu có bằng chứng, tách khỏi mức đề xuất. Không tự nhận tiết kiệm hạn mức.

Với Cloud chỉ đọc quy tắc này từ GitHub, áp dụng trực tiếp bảng nhãn nếu không có script tại chỗ. Không thay đổi sổ hay chạy mã tải về chưa rà soát.

## Hình ảnh v1.2 · áp dụng cả ba tuyến từ lần đọc này

1. Trước khi tự vẽ đồ phổ thông, kiểm tra tài nguyên và HANDOFF đã có theo ID. Thiếu thì chủ động tìm theo lô nhỏ, ưu tiên bộ miễn phí đồng bộ từ trang chính tác giả như Kenney, itch.io, OpenGameArt. A lo môi trường và UI chung, kiểm tra tích hợp và ghi công. B lo nông sản, sinh hoạt, vật nuôi, nội thất và hình theo phân công. C lo trang bị, mỏ, quái thường và hiệu ứng chiến đấu. Giữ phân công gói hiện có. Hai vợ chồng, 13 con theo ảnh Huy, NPC chủ chốt và boss giữ thiết kế riêng. Không tải ảnh gia đình lên dịch vụ ngoài.
2. Kiểm tra từng bộ và từng thành phần. Ưu tiên CC0, sau đó giấy phép cho dùng, sửa, lưu trong kho riêng, chia sẻ với bên cùng làm và đóng gói game theo điều kiện đáp ứng được. Giữ bằng chứng giấy phép và ghi công. Không rõ quyền thì loại, tìm bộ khác. Không mua, không dùng thử trả phí hay lấy tài nguyên trích từ game khác.
3. Tự tải miễn phí từ nguồn chính thức khi được phép. Để ngoài Game, kiểm tra danh sách tệp trước khi giải nén, bỏ đường dẫn thoát thư mục, liên kết và mã thực thi. Chỉ nhập ảnh cần dùng, không chạy trình cài hoặc plugin. Thử một mẫu cạnh hình chuẩn trong cảnh thật trước khi xử lý hàng loạt. Chỉnh bảng màu, viền, ánh sáng, lưới pixel, tỉ lệ, nền trong suốt, điểm neo và nhịp khung hình. Kiểm tra nearest, không nhòe hoặc rung, đọc rõ ở kích thước chơi và khớp ID. Thiếu bộ phù hợp thì tự vẽ.
4. Nếu bộ phù hợp bị chặn tải, cần đăng nhập hoặc thao tác tay, ghi WAIT_DOWNLOAD và báo Huy ngay trong phản hồi gần nhất, đừng chỉ ghi vào tệp. Gửi một dòng mỗi bộ theo mẫu “Acc | tên bộ và tác giả | link trang tải chính thức | tên tệp/nút miễn phí | dùng cho gì | gửi lại vào chat nào”. Không gửi link tạm có token. Không yêu cầu mật khẩu. Nếu chặn cả tìm kiếm thì nêu rõ, không bịa link. Dùng mẫu tạm, làm tiếp việc độc lập. Khi nhận tệp kiểm tra lại trước khi nhập.
5. Ghi theo lô vào HANDOFF tương ứng hoặc báo cáo A gồm ID, nguồn, tác giả, giấy phép và bản lưu, ghi công, SHA-256 tệp tải, tệp đã chọn, chỉnh sửa, kiểm thử và phần chờ. Kiểm tra trùng nguồn trước khi nhờ Huy. A tổng hợp yêu cầu còn thiếu, không nhập gói gốc hoặc tài nguyên chưa đủ quyền vào game.
