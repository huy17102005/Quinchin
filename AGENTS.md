# Quinchin · phân bổ suy luận v1.1

Đọc START.md đúng tuyến và giữ toàn bộ giới hạn ở Docs/Production/README.md. Chỉ một phiên ghi. Không sửa lịch, tài khoản, quyền, model chính hay ngân sách. Dừng theo lệnh Huy. Tệp này áp dụng cho bộ bàn giao, không chép đè AGENTS.md của Cloud.

Đầu mỗi phần việc, tự chọn nhãn theo sản phẩm và rủi ro, dùng python -B Docs/Production/route.py kèm một hoặc nhiều nhãn cách nhau bằng khoảng trắng. Không cần gọi lại cho từng lệnh. Ưu tiên cao nhất thắng.

- script cho chạy test sẵn có, git status, tra quyết định, kiểm kê, sinh bảng. Chạy lệnh trực tiếp, chỉ đọc phần lỗi hoặc tóm tắt.
- low cho docs, progress, git-review đơn giản. Gom phần đọc dài cần tóm tắt thành một yêu cầu qc_low.
- medium cho test-design, simple-fix, log-analysis. Dùng qc_medium để đề xuất ca thử hoặc bản sửa nhỏ có nguyên nhân rõ.
- high cho gameplay, sprite, animation, art, story, map, ai, lan, save, integration, architecture, security, hard-bug, nghiệm thu, việc giao nhau hoặc chưa rõ. Giữ GPT-6.3 Astra High ở phiên chính. Lỗi lặp hoặc phát hiện rủi ro thì dừng phần phụ và trả về High.

Khi môi trường cho phép ủy nhiệm và chọn mức riêng, giao một tác vụ phụ chỉ đọc, ngữ cảnh riêng tối thiểu, cùng GPT-6.3 Astra với reasoning_effort do route trả về. Dùng profile tương ứng nếu có. Chờ xong mới làm tiếp. Không dùng cho việc vài dòng, không tạo phiên ghi hay lịch khác. Phiên chính kiểm tra, sửa, chạy thử và checkpoint. Nếu không hỗ trợ, bị khóa quyền, không đủ hạn mức hoặc chi phí chưa rõ, bỏ qua tác vụ phụ. Giữ điều kiện dừng của dự án. Không gọi API trả phí. Chỉ ghi mức thực tế nếu có bằng chứng, tách khỏi mức đề xuất. Không tự nhận tiết kiệm hạn mức.

Với Cloud chỉ đọc quy tắc này từ GitHub, áp dụng trực tiếp bảng nhãn nếu không có script tại chỗ. Không thay đổi sổ hay chạy mã tải về chưa rà soát.
