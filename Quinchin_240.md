# Vùng đất Quinchin

**Hồ sơ thiết kế · 1.0 · 31/12/2026**  
240 mục · 13 nhân vật gia đình · 9 mốc dự kiến · 16 ca nghiệm thu

## Tra cứu


**Tổng quan**

- [Bắt đầu từ đây](#s0)

**I · 240 quyết định**

- [001–016 · Gia đình và vùng đất](#s1)
- [017–030 · Chiến đấu và trang bị](#s2)
- [031–051 · Gia đình và lịch sinh hoạt](#s3)
- [052–068 · Đất, vật nuôi và câu cá](#s4)
- [069–084 · Hầm mỏ và chiến lợi phẩm](#s5)
- [085–095 · Túi đồ, sản xuất và buôn bán](#s6)
- [096–107 · Làng, tình bạn và nhiệm vụ](#s7)
- [108–127 · Khám phá và mỹ thuật](#s8)
- [128–142 · Lưu thế giới, LAN và điều khiển](#s9)
- [143–154 · Nhà và nội thất](#s10)
- [155–170 · Phát triển làng và lễ hội](#s11)
- [171–190 · Kỹ năng và thử thách](#s12)
- [191–213 · Khởi đầu, lời thoại và cảnh chung](#s13)
- [214–230 · Thành tựu và sưu tầm](#s14)
- [231–240 · Màn hình chính và phát hành](#s15)

**II · Gia đình**

- [13 đứa con của Huy và Quyên](#s16)

**III · Đối chiếu**

- [Điểm đã sửa và tình huống cần xử lý](#s17)

**IV · Kiến trúc đề xuất**

- [Kiến trúc Godot và trách nhiệm](#s18)
- [Mạng LAN và phục hồi](#s19)
- [Lưu, thời gian và giao dịch](#s20)
- [Cảnh chung, AI và trình bày](#s21)

**V · Lộ trình và nghiệm thu**

- [Các mốc có thể kiểm chứng](#s22)
- [Bộ thử nghiệm thu](#s23)
- [Những việc còn để mở](#s24)

## Tổng quan

<a id="s0"></a>

### 00 · Bắt đầu từ đây

Vùng đất Quinchin là game pixel 2D dành riêng cho Huy và Quyên. Hai người có thể tách nhau đi làm việc, cùng sống trong một căn nhà và tìm lại 13 đứa con thú bông. Điểm hẹn lớn nhất của cả nhà là ngày đoàn tụ đủ 13 con. Khi ấy, bố mẹ tự quyết định thời điểm tổ chức đám cưới.

#### Một ngày ở Quinchin

Buổi sáng, một người chăm ruộng, người kia sang làng nhận cuốc. Buổi trưa có thể rủ các con xuống mỏ hoặc tách ra câu cá. Nếu một người bắt gặp sự kiện gia đình khi người kia còn bận, cảnh đợi cả hai an toàn. Tối về, cả nhà ăn cùng nhau. Một người ngủ trước có thể xem người kia chơi. Khi cả hai ngủ, máy xử lý những mẻ hàng đang chờ và tổng kết ngày.

#### Chỉ cần nhớ bốn điều

- Chơi đôi qua LAN trên hai máy Windows. Cả Huy và Quyên đều có thể mở thế giới. Khi một người vắng, nhân vật ấy nghỉ ở nhà.
- Quỹ, nhà, khám phá và mốc gia đình dùng chung. Túi, tình bạn với NPC, kỹ năng và điều khiển là riêng. Chơi đơn không bỏ lỡ vĩnh viễn cuộc đoàn tụ.
- Không có cấp nhân vật tổng. Sức mạnh từ vũ khí, chuyên môn, khám phá, kỹ năng và gia đình. Cốt truyện không chạy đua theo lịch.
- Vẻ ngoài và tính cách các con lấy từ gia đình. Bí mật đoàn tụ và lễ hội chưa công bố được giữ ngoài tài liệu. Mục tiêu là có bất ngờ ngay cả với người đặt làm game.

#### Cách đọc và tiếp tục dự án

Phần I ghi lại lựa chọn theo số gốc và ưu tiên lời chỉnh sau cùng. Phần II giữ hồ sơ, tách sự thật gia đình khỏi đề xuất nghề. Phần III dành cho những quyết định dễ hiểu sai. Phần IV và V là phương án kỹ thuật, mốc triển khai và ca thử đề xuất, chưa phải tính năng đã chạy.

Mục 241 chọn C. Phạm vi hiện tại là tài liệu, rà soát, kiến trúc và lộ trình. Chưa tạo game, kịch bản bí mật hay tài nguyên. Khi tiếp tục, dùng bản Markdown làm nguồn chỉnh sửa, cập nhật lại bản tra cứu sau khi đổi nội dung.

#### Hai máy dự kiến

| Người chơi | Phần cứng đã cung cấp | Vai trò |
| --- | --- | --- |
| Huy | Acer Aspire 7, Ryzen 5 5500U theo mô tả, GTX 1650, RAM 16 GB | Mốc hiệu năng chính. Kiểm cả vai chủ lẫn khách. |
| Quyên | PC Core i3-10100F, GTX 1660 Super, RAM 16 GB | Kiểm độc lập thiết lập, màn hình và FPS. Đổi vai chủ trong cùng thế giới. |


## I · 240 quyết định

<a id="s1"></a>

### 01 · Gia đình và vùng đất

**001 · Bối cảnh**　`M3`  
Thung lũng châu Âu trung cổ pha fantasy. Việt hóa có chọn lọc qua món ăn, lễ hội, lời ăn tiếng nói và vài chi tiết kiến trúc.

**002 · Thất lạc**　`M3`  
Bố mẹ và các con vốn là gia đình ngoài đời. Sau biến cố, hai người xuyên đến thế giới nơi thú bông có sự sống. Các con bị phân tán, có đứa nhận ra bố mẹ ngay, có đứa cần gợi nhớ.

**003 · Cư dân**　`M3`  
Huy và Quyên là hai con người duy nhất. Có sinh linh bằng vải và bông, kể cả hình trái cây hay đồ vật, động vật nhân hóa sống và làm nghề, vật nuôi bình thường. Áp dụng giới hạn ở 64–65.

**004 · Ngày đến làng**　`M3`  
Làng đang suy tàn, nhiều công trình bỏ hoang. Khởi đầu với 7 cư dân ở mục 158.

**005 · Quy hoạch**　`M3`  
Mốc truyện và công trình quan trọng có vị trí cố định. Cho tự đặt công trình mới, hàng rào, đường và đồ trang trí theo vùng hợp lệ.

**006 · Một mái nhà**　`M3`  
Cả 13 con sống cùng bố mẹ. Có thể ra ngoài làm việc, vui chơi và về nhà. Nơi làm việc riêng không thay thế phòng ngủ.

**007 · Tuổi và ngoại hình**　`M3`  
Từng đứa có độ tuổi, tính cách riêng. Giữ dáng thú bông khi lớn lên về năng lực và nghề nghiệp.

**008 · Vai trò**　`M3`  
Tùy sở trường, con tham gia sinh hoạt, phụ nông trại, làm nghề, khám phá hoặc chiến đấu. Không đồng nhất năng lực cả 13 đứa.

**009 · Quyền tự chủ**　`M3`  
Con tự chọn hoạt động theo tâm trạng và sở thích. Có thể đồng ý, mè nheo hoặc từ chối khi bố mẹ nhờ việc, rủ chơi hay đi cùng.

**010 · Đoàn tụ**　`M3`  
Kết hợp khám phá tự do, truyện chính, tin đồn, thư, nhiệm vụ và tình huống hiếm. Mỗi đứa có hành trình riêng. Giữ kín danh tính và cách gặp.

**011 · Phe phản diện**　`M3`  
Hướng tạm chọn gồm một thú bông từng bị bỏ rơi, tổ chức lấy ký ức và biến đổi sinh linh bông, thế lực cổ đại lợi dụng nỗi đau. Chưa khóa kịch bản hay kết cục.

**012 · Sắc thái**　`M3`  
Đời thường bình yên xen bí mật, phản bội, hy sinh và hòa giải. Không mất vĩnh viễn con của gia đình.

**013 · Bị thương**　`M3`  
Cùng cơ chế điều trị. Thú bông được khâu vá, nhồi bông. Con người và động vật được cấp cứu. Bỏ cơ chế trái tim bông.

**014 · Cứu đồng đội**　`M3`  
Người còn trụ được có thể cứu tại chỗ. Cả đội gục thì về làng, mất tiền và thời gian, giữ đồ và trang bị. Xem quy ước đội tách ở phần III.

**015 · Đội hình**　`M3`  
Ban đầu mỗi người dẫn 1 con, nâng lên 2. Hai nhóm tách bản đồ được, khi hội quân tối đa 2 bố mẹ và 4 con.

**016 · Điều khiển đồng hành**　`M3`  
AI tự hành động theo thiết lập. Người chơi ra lệnh tấn công, phòng thủ, rút lui, tập trung hoặc chủ động kích hoạt kỹ năng từng con.

<a id="s2"></a>

### 02 · Chiến đấu và trang bị

**017 · Nhịp chiến đấu**　`M4`  
Hành động pixel thời gian thực. Di chuyển 8 hướng, chuỗi 3 đòn, giữ đánh mạnh, lướt né, kỹ năng vũ khí và 2 kỹ năng chủ động. Quái báo đòn, có phản hồi trúng đòn và số sát thương.

**018 · Phát triển nhân vật**　`M4`  
Tự do đổi loại vũ khí. Thành thạo riêng từng loại kết hợp một cây kỹ năng chung. Không chọn lớp nghề chiến đấu cố định.

**019 · Công cụ và chiến đấu**　`M4`  
Hai thanh thao tác theo ngữ cảnh. Chỉ một vũ khí chính đang trang bị, không có ô đổi nhanh vũ khí thứ hai. Rút, cất theo mục 136.

**020 · Bốn nhóm vũ khí**　`M4`  
Kiếm đơn hoặc kèm khiên, song đao, cung, trượng phép. Khiên là trang bị tay phụ. Trượng có thể hỗ trợ hoặc hồi máu.

**021 · Thuộc tính trang bị**　`M4`  
Có cấp nguyên liệu, độ hiếm, thuộc tính ngẫu nhiên. Trang bị độc nhất có tên, hình dạng, kỹ năng và chuyện riêng.

**022 · Ba cách nâng cấp**　`M4`  
Cường hóa tăng chỉ số, phù phép thay hiệu ứng, tiến hóa mở hình dạng và năng lực mới. Không khảm ngọc.

**023 · Cường hóa**　`M4`  
Mọi lần đều cần tiền và nguyên liệu. +1 đến +5 chắc chắn, +6 đến +10 có thể trượt. Trượt mất nguyên liệu, tăng cơ hội lần sau, không tụt cấp hoặc vỡ đồ.

**024 · Phù phép**　`M4`  
Chọn 1 trong 3 hiệu ứng ngẫu nhiên tại pháp sư hoặc dùng sách phép hiếm cho đúng thuộc tính mong muốn.

**025 · Tiến hóa**　`M4`  
Có nhánh công khai và bí mật theo nguyên liệu, điều kiện. Giữ mức cường hóa và phù phép khi đổi hình dạng, hiệu ứng, kỹ năng.

**026 · Độ bền**　`M4`  
Hao mòn khi sử dụng. Về 0 chỉ giảm sức mạnh. Tự sửa bằng nguyên liệu hoặc trả phí thợ rèn.

**027 · 11 ô trang bị**　`M4`  
1 vũ khí, 1 tay phụ, mũ, áo, quần, giày, găng, dây chuyền, 2 nhẫn, 1 bùa. Không có áo choàng. Thời trang tách chỉ số chiến đấu.

**028 · Tay phụ**　`M4`  
Kiếm hoặc trượng có thể dùng tay phụ, xét tương thích từng món như khiên, đuốc, đèn, sách, cầu phép, la bàn. Song đao và cung chiếm hai tay. Có đèn đeo hông hoặc mũ gắn đèn.

**029 · Hiển thị trang bị**　`M4`  
Trên bản đồ thấy mũ, áo, quần, giày, vũ khí và tay phụ. Cho ẩn từng món, nhuộm và phủ thời trang lên trang bị.

**030 · Nón của các con**　`M3`  
Mỗi con chỉ có 1 ô nón trang trí, không chỉ số, không nâng cấp chiến đấu. Không áo, quần, giày, găng, balo hay phụ kiện rời. Giữ chi tiết vốn có của thú thật.

<a id="s3"></a>

### 03 · Gia đình và lịch sinh hoạt

**031 · Học nghề của con**　`M7`  
Mỗi con có đúng một đường kỹ năng tuyến tính riêng, thiên về nghề. Tăng qua việc làm, sở thích, gắn kết hoặc đồng hành, kể cả khi thường ở nhà.

**032 · Ước mơ**　`M7`  
Năng khiếu và nghề được viết riêng theo tính cách. Các con khám phá đam mê qua chuỗi sự kiện và sự hỗ trợ của gia đình.

**033 · Nơi làm việc**　`M7`  
Có thể giúp việc nhà, học việc tại cửa hàng NPC rồi tự mở cơ sở riêng nếu phù hợp. Vẫn trở về nhà chung.

**034 · Tình cảm gia đình**　`M3`  
Quan hệ riêng với bố, với mẹ và giữa anh chị em. Ghi nhớ sự kiện, cách đối xử, mâu thuẫn, quan tâm. Không tự mất tình cảm vì bận.

**035 · Cá tính**　`M3`  
Mỗi đứa có thói quen, nỗi sợ, món thích, tâm trạng và hành vi. Giữ cả nét vụng về, lười hay cọc cằn đã được mô tả.

**036 · Tương tác với con**　`M3`  
Trò chuyện, tặng quà, mời ăn, ôm, hôn má, xoa đầu, bế, cõng, ru ngủ, tắm, đọc sách, câu cá, nấu và chơi cùng. Con chủ động làm nũng, kể chuyện, xin giúp đỡ.

**037 · Đám cưới**　`M3`  
Đã là vợ chồng ngoài đời. Có thể cầu hôn lại và tổ chức cưới fantasy, sau đó kỷ niệm hằng năm và tiếp tục chơi.

**038 · Điều kiện cưới**　`M3`  
Duy nhất về tiến trình là đoàn tụ đủ 13 con. Không cần hạ boss cuối, phục hồi làng hoặc nâng nhà. Cả hai chọn thời điểm, địa điểm, lễ phục, nhẫn, trang trí và khách.

**039 · Đời sống đôi lứa**　`M3`  
Ôm, hôn, nắm tay đi cùng và buông tùy ý, cõng, bế, tựa vai, hẹn hò, khiêu vũ, picnic, suối nóng, ngắm cảnh, thư và quà bất ngờ. Phần ảnh thay bằng 124 và 213.

**040 · Tiền của bố mẹ**　`M1`  
Dùng một quỹ chung, cả hai tự do thu chi. Ghi từng giao dịch một lần.

**041 · Tiền của các con**　`M6`  
Có ví riêng, tiêu, tiết kiệm, đóng góp hoặc mua quà theo tính cách. Bố mẹ có thể cho tiền tiêu vặt.

**042 · Độ dài ngày**　`M1`  
Tùy chỉnh tốc độ, mặc định 30 phút thực cho một ngày đầy đủ. Cả hai ngủ thì chuyển sang sáng.

**043 · Thức khuya**　`M2`  
Thức xuyên đêm được. Buồn ngủ tăng dần làm giảm thể lực và sức chiến đấu. Ngủ đủ để hồi phục, có ngủ trưa và lều.

**044 · Ngủ độc lập**　`M1`  
Một người ngủ có thể theo dõi người kia và tự thức dậy. Không tua sáng khi còn người đang chơi thức.

**045 · Lịch**　`M1`  
Xuân, Hạ, Thu, Đông, mỗi mùa 30 ngày. Một năm 120 ngày, không chia tháng. Hiển thị Ngày 12 – Mùa Xuân – Năm 1.

**046 · Thời tiết**　`M2`  
Nắng, mưa, mưa phùn, giông, sương, gió, nóng, tuyết, cầu vồng. Ảnh hưởng cây, cá, động vật, NPC, quái và sinh hoạt. Có dự báo, không thêm thời tiết kỳ ảo.

**047 · Lễ hội**　`M7`  
Tối thiểu 2 sự kiện mỗi mùa. Áp dụng nhịp ở 169 và giữ bí mật toàn bộ nội dung như 170.

**048 · Đói**　`M2`  
Bố mẹ có đói, không có khát. Bỏ bữa giảm thể lực, không chết. Ăn đủ có lợi. Ăn chung tăng gắn bó và hỗ trợ thể lực.

**049 · Nấu ăn**　`M2`  
Đủ nguyên liệu và biết công thức là nấu ngay. Không minigame, không xác suất hỏng.

**050 · Học món**　`M5`  
Mua sách, học từ NPC, lên kỹ năng, khám phá, câu cá, rương, nhiệm vụ và công thức riêng của con. Thực đơn Âu và Việt.

**051 · Ăn cùng con**　`M5`  
Các con không có thanh đói. Ăn khi được tặng hoặc mời dự bữa cơm gia đình, món yêu thích tăng thêm tình cảm.

<a id="s4"></a>

### 04 · Đất, vật nuôi và câu cá

**052 · Nông trại**　`M2`  
Đồi nhỏ, sông suối, ao hồ, rừng cây. Được dùng toàn bộ diện tích từ đầu, không mua thêm đất. Phải tự dọn vật cản.

**053 · Cải tạo**　`M2`  
Chặt cây, phá đá, dọn cỏ, lát đường, làm cầu, hàng rào, đặt công trình, đào ao, lấp đất, làm kênh. Không nâng hạ địa hình.

**054 · Cây trồng**　`M2`  
Cuốc đất, gieo hạt, tưới, bón phân, thu hoạch. Cây theo mùa, có chất lượng. Không thêm sâu bệnh hay lai giống.

**055 · Tưới tiêu**　`M2`  
Nâng bình tưới và chế tạo vòi phun tự động nhiều cấp. Trời mưa không cần tưới ngoài trời. Kênh chỉ để trang trí, không tự tưới.

**056 · Giao mùa**　`M2`  
Từng loài định nghĩa các mùa sống được, có cây đa mùa. Nhà kính trồng quanh năm.

**057 · Chất lượng**　`M2`  
Nông sản có đúng 1, 2 hoặc 3 sao. Phân biệt sao khi xếp đồ, nấu ăn và tính giá.

**058 · Chế biến**　`M5`  
Máy làm phô mai, mayonnaise, mứt, ép nước, thùng ủ và các máy tương ứng có thể nâng tốc độ và sản lượng. Không có dây chuyền tự vận chuyển.

**059 · 11 loài**　`M5`  
Gà cho trứng, thịt. Vịt cho trứng, lông, thịt. Bò và dê cho sữa, thịt. Cừu chỉ cho len. Heo cho thịt và tìm truffle. Thỏ chỉ cho thịt. Alpaca cho len cao cấp. Ong cho mật, sáp. Ngựa để cưỡi. Trâu cày, kéo xe.

**060 · Chế biến thịt**　`M5`  
Tự xây khu chế biến hoặc gửi đúng loài vật nuôi đến lò mổ trong làng, trả tiền và nhận sau một ngày. Hình ảnh giản dị, không máu me.

**061 · Chăm nuôi**　`M5`  
Cho ăn, vuốt ve, thả đồng, dọn chuồng. Không bệnh tật, không tự động hóa cả chuồng.

**062 · Mua vật nuôi**　`M5`  
Mua tại cửa hàng. Không sinh sản, ấp trứng hay lai giống.

**063 · Chuồng trại**　`M5`  
Chuồng gia cầm, gia súc, ngựa, thỏ và tổ ong. Đặt tự do, trang trí và nâng sức chứa để mở thêm loài.

**064 · Thú cưng**　`M5`  
Bỏ hệ thống thú cưng riêng. Phân biệt các con, vật nuôi và nhân vật trong làng.

**065 · Hoang dã**　`M5`  
Bỏ hệ động vật hoang dã, săn bắn và thuần hóa. Không ảnh hưởng cá, quái, cư dân hay âm thanh thiên nhiên.

**066 · Câu cá**　`M5`  
Giữ thanh điều khiển bám theo cá để tích tiến độ bắt. Cá hiếm di chuyển khó đoán hơn. Không dùng cơ chế giằng dây.

**067 · Nâng cấp câu cá**　`M5`  
Nâng cần, trang bị mồi và phụ kiện, tăng cấp kỹ năng. Nâng cần giúp dễ theo cá.

**068 · Bộ sưu tập cá**　`M5`  
Khoảng 40 loài theo nơi, mùa, thời tiết và giờ. Cá huyền thoại, kích thước, cân nặng, kỷ lục cá nhân, sổ, bể trang trí và thưởng bộ sưu tập.

<a id="s5"></a>

### 05 · Hầm mỏ và chiến lợi phẩm

**069 · Hệ thống mỏ**　`M4`  
Một mỏ chính nhiều tầng và các mỏ phụ có môi trường, quái, boss và bí mật riêng. Khác tỷ lệ tài nguyên, không độc quyền quặng.

**070 · Sinh tầng**　`M4`  
Tầng thường đổi bản đồ mỗi ngày, thống nhất giữa hai máy. Các tầng boss, di tích, khu vực truyện, phòng bí mật quan trọng dùng thiết kế cố định.

**071 · Độ sâu**　`M4`  
100 tầng chính. Mỗi 10 tầng có miniboss, mỗi 25 tầng có boss lớn thay miniboss khi trùng. Qua tầng 100 mở mỏ vô tận tăng dần độ khó và thưởng.

**072 · Lối xuống**　`M4`  
Chủ yếu tìm thang bằng khai thác hoặc khám phá, đôi lúc cần dọn quái, tìm chìa, giải đố hoặc bật công tắc.

**073 · Thang máy**　`M4`  
Tự mở khóa chung khi đến mỗi mốc 10 tầng, không tốn vật liệu sửa.

**074 · Đào mỏ**　`M4`  
Dùng cuốc chim đập đá và quặng trên mặt đất. Không đào xuyên tường, không đổi địa hình trong mỏ.

**075 · Cấp công cụ**　`M2`  
Nâng theo nguyên liệu, có cả Mithril và Adamantite. Tăng tốc độ, hiệu suất, phạm vi hoặc tiết kiệm thể lực tùy công cụ. Không phù phép công cụ.

**076 · Thợ rèn**　`M2`  
Nộp công cụ, tiền, vật liệu. Nhận lại sau 1–2 ngày game. Có thể mượn công cụ của nhau trong lúc chờ.

**077 · Luyện kim**　`M4`  
Lò dùng quặng và than để ra thỏi, nâng được tốc độ và số lượng. Có thời gian nung.

**078 · Phân bố**　`M4`  
Xuống sâu tăng cơ hội gặp quặng quý, vẫn có quặng thường. Kim loại, đá quý và nguyên liệu như than, đất sét, tinh thể. Không khóa quặng riêng cho mỏ phụ.

**079 · Ba quái thường**　`M4`  
Chuột nhanh, áp sát cắn theo đàn. Lợn rừng lấy đà húc, có thể choáng khi đâm tường. Quạ bay tự do vượt vật cản, sà xuống mổ rồi rút. Biến thể theo độ sâu. Boss thiết kế riêng.

**080 · Phong cách boss**　`M4`  
Động vật nhân hóa, có danh xưng, vũ khí, dáng riêng, hoạt ảnh, kỹ năng, đấu trường và thưởng riêng. Mục hỏi trước về nguồn gốc phe địch chưa có lựa chọn riêng.

**081 · Giao chiến boss**　`M4`  
2–3 giai đoạn theo máu, hành vi và kỹ năng thay đổi. Có cơ chế riêng như phá khiên, né bẫy, tác động vật thể.

**082 · Tái đấu**　`M4`  
Boss đã hạ không tự hồi sinh. Muốn đấu lại phải chế vật phẩm triệu hồi đúng boss. Phân biệt thử lại sau thất bại ở 189.

**083 · Phần thưởng**　`M4`  
Tiền, trang bị theo tỷ lệ, luôn có nguyên liệu đặc trưng, vật phẩm hiếm, trang phục hoặc kỷ vật trang trí. Không hứa mỗi lần đều có trang bị hiếm.

**084 · Chia đồ**　`M2`  
Vật phẩm rơi xuống đất, ai nhặt được thì giữ, trao đổi tự do. Không sinh rương thưởng riêng mỗi người.

<a id="s6"></a>

### 06 · Túi đồ, sản xuất và buôn bán

**085 · Sức chứa**　`M2`  
Mỗi người 12 ô, nâng lần lượt lên 24, 36, 48. Món đang trang bị không chiếm ô túi.

**086 · Xếp chồng**　`M2`  
Tối đa 999 cho đồ đồng nhất. Vũ khí, công cụ và món có chỉ số riêng là từng cá thể.

**087 · Rương**　`M2`  
Rương chung 36 ô, đặt tự do. Tự sắp, phân loại, cất nhanh món cùng loại đã có. Bếp, bàn và máy được dùng vật liệu trong rương gần. Không có kho liên kết toàn bản đồ.

**088 · Chế tạo**　`M2`  
Đồ đơn giản làm trong túi, đồ phức tạp cần bàn chuyên dụng. Nâng bàn mở thêm công thức.

**089 · Bản thiết kế**　`M2`  
Công thức chế tạo dùng chung, học qua bàn, kỹ năng, bản vẽ, NPC, rương, boss, nhiệm vụ và sự kiện.

**090 · Thời gian**　`M2`  
Chế tạo kể cả máy và nội thất, nấu ăn hoàn tất ngay. Nung, ép, ủ và chế biến cần thời gian. Thợ rèn và xây dựng có lịch riêng.

**091 · Máy**　`M2`  
Nạp nhiều nguyên liệu, xử lý lần lượt cả lúc đi xa hoặc ngủ. Gửi thành phẩm vào rương đầu ra riêng. Đầy thì dừng, giữ nguyên mẻ.

**092 · Bán hàng**　`M2`  
Bán ngay tại tiệm hoặc gửi thùng ở nông trại để nhận tiền sáng hôm sau. Không mở sạp riêng.

**093 · Giá**　`M5`  
Phụ thuộc mùa và chất lượng. Nông sản trái mùa có giá cao hơn. Tin thị trường có thể tăng hoặc giảm giá tạm thời. Không phạt bán nhiều.

**094 · Cửa hàng**　`M5`  
Mỗi chủ tiệm có chuyên môn. Hàng mở dần theo thân thiết và phát triển làng. Không có thương nhân lưu động.

**095 · Đóng mở**　`M5`  
Giờ, ngày nghỉ, lễ, thời tiết và việc riêng chi phối hoạt động. Có thông báo lý do trước cửa, bản đồ hiện trạng thái.

<a id="s7"></a>

### 07 · Làng, tình bạn và nhiệm vụ

**096 · Lịch NPC**　`M6`  
Giờ, thứ, mùa, thời tiết và sự kiện quyết định lịch. Có ghé thăm, mua sắm, tụ tập, tương tác tự phát cả khi người chơi vắng mặt.

**097 · Quan hệ**　`M6`  
NPC có mức thân và ấn tượng riêng với từng người. Danh tiếng gia đình dùng chung.

**098 · 10 tim**　`M6`  
Sự kiện ở 2, 4, 6, 8, 10 tim. Có nhiệm vụ riêng, chuyện quá khứ, quà độc quyền và NPC giúp đỡ gia đình.

**099 · Hội thoại**　`M6`  
Theo bối cảnh và ký ức, có lựa chọn, phản hồi về hành động hoặc chuyện của người khác.

**100 · Nhiệm vụ**　`M6`  
Việc nhỏ xen giao hàng, tìm kiếm, hộ tống, điều tra, giải đố, chiến đấu. Chuỗi nhiều NPC có nhánh ảnh hưởng quan hệ và diện mạo làng.

**101 · Phạm vi tiến trình**　`M3`  
Truyện chính chung. Việc cá nhân và tình bạn riêng, được mời người kia giúp. Quyết định quan trọng cần cả hai đồng ý.

**102 · Mời xem**　`M3`  
Sự kiện chính chờ cả hai sẵn sàng. Cá nhân xem riêng hoặc mời. Cảnh gia đình áp dụng riêng 205–207.

**103 · Trình diễn**　`M3`  
Hoạt ảnh pixel, biểu cảm, ánh sáng, âm thanh, camera, tranh minh họa và tương tác trong cảnh quan trọng. Mở đầu theo 191.

**104 · Kết thúc**　`M3`  
Gia đình có kết thúc viên mãn. Lựa chọn ảnh hưởng số phận nhân vật, phản diện và khu vực, có cảnh kết bí mật. Sau truyện vẫn chơi được.

**105 · Tiến độ chính**　`M3`  
Chủ động nhận và làm nhiệm vụ, mở điều kiện qua khám phá. Không hạn chót hay mất tuyến chính vì dành ngày làm nông.

**106 · Việc có hạn**　`M6`  
Đơn hàng, việc nhỏ, nhiệm vụ mùa và lễ hội có thời hạn. Dịp theo mùa trở lại năm sau. Không mất vĩnh viễn nội dung quan trọng.

**107 · Dẫn đường**　`M6`  
Nhật ký, tiến độ, đánh dấu NPC và nhiệm vụ thường. Chuyện bí mật, câu đố và tìm con chỉ đưa manh mối.

<a id="s8"></a>

### 08 · Khám phá và mỹ thuật

**108 · Bản đồ**　`M6`  
Nhiều vùng lớn chứa các điểm nhỏ, lối ẩn, đường tắt và khu vực mở theo điều kiện.

**109 · Mây che**　`M6`  
Vẫn thấy viền địa hình, đường đi dưới mây. Mở theo bán kính, khám phá đủ đường thì xóa phần mây sót. Không tái che, không mua bản đồ. Chia sẻ mốc, ghi chú và vùng đã đi.

**110 · Đi nhanh**　`M6`  
Xe ngựa tính phí kết nối khu dân cư. Cổng cổ đại nối nơi xa, nguy hiểm. Phải khám phá, kích hoạt trước.

**111 · Ngựa**　`M6`  
Chỉ tăng tốc, gọi bằng còi, 2 chỗ cho vợ chồng. Người trước lái, người sau được xuống. Không nâng cấp hoặc trang bị ngựa.

**112 · Con đi cùng**　`M6`  
Khi cưỡi ngựa, các con đồng hành thu nhỏ ló đầu từ balo của bố mẹ. Xuống ngựa thì trở lại bình thường. Đây là hoạt ảnh.

**113 · Di chuyển**　`M6`  
8 hướng, analog quyết định tốc độ đi hoặc chạy không tốn thể lực. Lướt né có hồi chiêu.

**114 · Camera**　`M6`  
Riêng từng máy, không buộc hai người đi gần. Bám mượt, chỉnh zoom, theo bối cảnh trong nhà, ngoài trời, boss và phân cảnh.

**115 · Minimap**　`M6`  
Hiện địa hình, đường, công trình, cửa hàng, hai người, NPC, nhiệm vụ và các con đã tìm được. Không lộ vật ẩn, lối bí mật và con thất lạc.

**116 · Hướng mỹ thuật**　`M0`  
Pixel 2D chi tiết, mềm, ấm và cổ tích. Tham chiếu kiến trúc và sinh hoạt của Travellers Rest, cây cỏ và ánh sáng của Little Witch in the Woods. Cỡ ô và khung hình chưa khóa.

**117 · Tỉ lệ**　`M0`  
Bố mẹ và cư dân đầu hơi lớn, thân đủ dài để thấy đồ và động tác. Từng con theo dáng thật, không ép khung người.

**118 · Tạo nhân vật**　`M0`  
Tùy chỉnh ngoại hình bằng trình tạo nhân vật. Nhìn rõ tóc, mắt, da, nét mặt và trang phục. Phong cách đáng yêu, dễ đọc ở kích thước chơi.

**119 · Chân dung**　`M0`  
Pixel chi tiết, nhiều trạng thái cảm xúc dạng ảnh tĩnh.

**120 · Ánh sáng**　`M8`  
Ngày đêm, thời tiết, bóng mặt trời, tia xuyên lá, phản chiếu nước, nguồn sáng động, sương nhiều lớp, bụi sáng, trăng và lửa. Giữ nét pixel.

**121 · Hoạt ảnh**　`M8`  
Đi, chạy, chiến đấu, làm việc, câu cá, nấu, ăn, ngủ, ngồi, ôm, hôn, nắm tay, bế, xoa đầu, cõng. Không cần bộ cử động tự phát khi đứng yên.

**122 · Giao diện**　`M0`  
Gỗ, giấy da, vải, đường chỉ, cúc áo và tông ấm. Dùng tay cầm cho mọi thao tác.

**123 · HUD**　`M0`  
Thích ứng hoạt động, chỉnh cỡ, độ trong suốt, ẩn từng phần hoặc toàn bộ theo thiết lập riêng.

**124 · Tranh kỷ niệm**　`M3`  
Tự mở tranh pixel theo cột mốc, có thể treo nhà hoặc xem trong sổ. Bỏ máy ảnh, tự chụp, tạo dáng và xuất ảnh.

**125 · Nhạc**　`M8`  
Nhạc gốc acoustic pha fantasy trung cổ, thay theo bối cảnh, mùa, giờ, thời tiết, truyện và boss.

**126 · Môi trường âm thanh**　`M8`  
Thay đổi theo khoảng cách, mặt đất, trong nhà, hang, ngoài trời, thời tiết. Có tiếng nghề nghiệp, gia đình và thiên nhiên.

**127 · Giọng nói**　`M8`  
Âm tiết giả lập có cao độ và nhịp riêng, kết hợp âm biểu cảm. Không lồng tiếng trọn thoại.

<a id="s9"></a>

### 09 · Lưu thế giới, LAN và điều khiển

**128 · Lưu**　`M1`  
Lưu thủ công, khi ngủ và khi thoát có kiểm soát. Giữ 10 bản sao gần nhất và mốc riêng không ghi đè. Không lưu định kỳ theo phút.

**129 · Hai máy ngang quyền tạo phòng**　`M1`  
Mỗi máy đều có thể làm chủ, chơi riêng, tự tìm phòng và đồng bộ qua LAN. Nếu có hai nhánh thì cho chọn và giữ nhánh còn lại.

**130 · Vắng mặt**　`M1`  
Nhân vật vắng nghỉ ở nhà. Không AI tự làm việc, tiêu tiền, thay đồ hay quyết định.

**131 · Chơi một mình**　`M1`  
Tự do sinh hoạt, xây, khám phá, đánh quái, làm nhiệm vụ phụ. Chờ đủ hai người cho truyện chính, đoàn tụ, lễ hội lớn, lần đầu đánh boss chính và cưới.

**132 · Mất kết nối**　`M1`  
Ưu tiên người còn lại tiếp tục. Máy khách rời thì chủ tiếp tục. Mất chủ thì cố chuyển quyền, có phương án khôi phục nêu ở phần III. Cảnh quan trọng theo 212.

**133 · Mở menu**　`M1`  
Túi, bản đồ, menu thông tin vẫn trôi thời gian, cả khi chơi riêng. Cảnh chung là ngoại lệ.

**134 · Ngắm**　`M0`  
Analog trái di chuyển, phải ngắm, nhấn để khóa. Hỗ trợ chọn mục tiêu và viền ô tác động, có thể ngắm tay.

**135 · Chọn công cụ**　`M0`  
LB/RB chuyển nhanh, giữ LT và dùng analog phải mở vòng chọn. X dùng, có giữ liên tục, A tương tác hoặc thu hoạch. Không tự đổi công cụ.

**136 · Rút vũ khí**　`M0`  
Có thể rút hoặc cất bất kỳ lúc nào. Tự rút khi bị tấn công, không vì quái ở gần.

**137 · Xbox mặc định**　`M0`  
Trái đi, phải ngắm, nhấn phải khóa. X đánh hoặc giữ tích lực, A tương tác hoặc cứu, B lướt, Y rút/cất. RT chiêu vũ khí, LT đỡ hoặc ngắm cung. LB/RB kỹ năng. D-pad lên thuốc, xuống lệnh, trái/phải chiêu con 1/2. View bản đồ, Menu túi. Đổi và khôi phục nút theo máy.

**138 · Thiết bị**　`M0`  
Xbox và bàn phím chuột, đổi nóng theo thiết bị vừa dùng, cập nhật chú thích nút, chỉnh rung độc lập.

**139 · Túi bằng tay cầm**　`M2`  
D-pad hoặc analog di chuyển từng ô. Có chuyển nhanh, chia số lượng, sắp xếp, cất nhanh, đánh dấu yêu thích để chặn bán, vứt và cất nhầm.

**140 · Nhặt đồ**　`M2`  
Tự hút trong bán kính nhỏ, hiệu ứng bay. Hết chỗ thì phần còn lại ở trên đất để người kia nhặt.

**141 · Qua ngày**　`M2`  
Đồ thường còn trên đất biến mất. Đồ quý hiếm và vật phẩm nhiệm vụ chuyển vào rương thất lạc tại nhà.

**142 · Trao đổi**　`M2`  
Thả, đưa trực tiếp theo số lượng, gói quà và gửi thư riêng. Người vừa thả tạm không hút lại món đó.

<a id="s10"></a>

### 10 · Nhà và nội thất

**143 · Mở rộng**　`M3`  
Nâng cấp nhà chính, thêm phòng theo module, chọn vị trí và công năng. Kiểm tra lối đi cho người và con.

**144 · Danh sách phòng**　`M3`  
Phòng khách, phòng bố mẹ, phòng các con, bếp và phòng ăn, phòng tắm, phòng chơi, phòng đọc sách, hầm rượu, phòng trống tùy biến. Bàn may, bàn chế tạo, rương, bể và cúp là đồ đặt tự do. Không phòng chuyên biệt cho chúng, không ban công hay sân thượng.

**145 · Trang trí**　`M3`  
Lưới nhỏ, xoay, lấy lại và đổi màu đồ, sửa tường, sàn, rèm, cửa sổ. Có mặt đỡ và lớp cho đồ trên bàn, thảm, tranh và đèn treo.

**146 · Tương tác**　`M3`  
Dùng ghế, giường, đèn, tủ, lò sưởi, bồn tắm. Con tự dùng theo sở thích. Có hoạt động chung, ưu tiên hoạt ảnh đồ quan trọng.

**147 · 8 phòng cho 13 con**　`M3`  
Một phòng 5, một phòng 2 và 6 phòng đơn. Mỗi đứa một giường, tự trang trí cơ bản rồi bố mẹ có thể sửa. Danh sách chính xác ở 200. Có thể ngủ cùng người thân.

**148 · Khi con về**　`M3`  
Ngủ tạm cùng bố mẹ, mở quyền xây phòng miễn phí. Xây tốn tiền và vật liệu, con tự trang trí ban đầu miễn phí. Phòng chung chỉ xây một lần.

**149 · Thời gian xây**　`M3`  
Đủ tiền và vật liệu thì phòng nhỏ xong ngay, nâng nhà chính mất 2 ngày. Gia đình vẫn sinh hoạt bình thường.

**150 · Ngoại thất**　`M7`  
Đổi kiến trúc, mái, tường, cửa, màu, dây đèn, giàn hoa, bảng tên, hòm thư và đồ trang trí theo mùa.

**151 · Diện tích**　`M3`  
Dấu chân công trình trên đất cố định. Ngoại hình thay theo cấp, bên trong mở rộng độc lập.

**152 · Các tầng nhà**　`M3`  
Tầng trệt, hai, ba, gác mái và hầm mở theo nâng cấp. Bản đồ nhà hiện từng phòng và vị trí thành viên.

**153 · Chuyển cảnh**　`M3`  
Một bản đồ liền mạch mỗi tầng, kể cả phòng con. Chuyển khi lên xuống tầng hoặc ra vào nhà.

**154 · Che khuất**　`M3`  
Phòng đang đứng sáng, phòng khác tối nhẹ. Mờ một phần tường, mái, cây và vật cao che người chơi theo camera riêng.

<a id="s11"></a>

### 11 · Phát triển làng và lễ hội

**155 · Phát triển làng**　`M6`  
Tiền, vật liệu và nhiệm vụ mở cấp làng, công trình, cư dân, dịch vụ, cửa hàng và thay đổi đường phố.

**156 · Quy mô**　`M6`  
20–25 NPC chính có chiều sâu, thêm khách và người qua đường. Không tính bố mẹ và 13 con vào số này.

**157 · Cư dân mới**　`M6`  
Có người tự đến, có người cần kết bạn, giải cứu, mời hoặc giúp chuẩn bị nhà và nơi làm việc.

**158 · 7 cư dân đầu**　`M6`  
Cú mèo già làm trưởng làng, Gấu nâu thợ rèn, Thỏ trắng bác sĩ kiêm khâu vá, Sóc bán tạp hóa và hạt, Hải ly thợ mộc, Cáo đỏ chủ quán trọ, Gấu trúc bán vật nuôi.

**159 · Chuyện giữa NPC**　`M6`  
Tình bạn, mâu thuẫn, hòa giải, yêu, cưới. Hai người chơi có thể giúp, mai mối, tác động qua nhiệm vụ.

**160 · Gia đình NPC**　`M6`  
Các cặp có thể về sống chung. Chỉ một cặp có con trong tuyến riêng, không sinh ngẫu nhiên thêm.

**161 · Tuổi NPC**　`M6`  
Có sinh nhật và tăng tuổi, giữ ngoại hình. Chỉ em bé NPC lớn dần đến trẻ nhỏ rồi dừng.

**162 · Sinh nhật**　`M6`  
Lịch, quà, lời thoại, trang trí, tổ chức tiệc và bất ngờ. Tự đặt sinh nhật gia đình theo mùa và ngày trong game.

**163 · Quà**　`M6`  
Từ rất thích đến ghét có 5 mức. Khám phá qua chuyện trò, quan sát và thử tặng. Sổ sở thích chia sẻ giữa bố mẹ.

**164 · Giới hạn**　`M6`  
Mỗi người được tặng mỗi NPC 1 món mỗi ngày. Tách hai lượt của Huy và Quyên. Không tự thêm ngoại lệ sinh nhật.

**165 · Suy giảm**　`M6`  
Không giảm tình bạn theo thời gian. Chỉ giảm khi có hành động tiêu cực như thất hứa, lời tổn thương hoặc tặng món ghét.

**166 · Danh tiếng**　`M6`  
Người mới đến → Hàng xóm thân thiện → Gia đình được quý mến → Trụ cột ngôi làng → Huyền thoại thung lũng. Ảnh hưởng giá, dịch vụ, nhiệm vụ, công trình, cách cư dân giúp đỡ.

**167 · Bảng tin**　`M6`  
Ở quảng trường có việc, đơn, giá, lịch, thời tiết, xây dựng, cư dân, chuyện làng và manh mối. Lưu tin đã đọc trong nhật ký.

**168 · Đa dạng sự kiện**　`M7`  
Mỗi lễ hội có hình thức riêng. Có thể chỉ kể chuyện, ngắm cảnh, sinh hoạt gia đình, giao lưu, nghi thức, hội chợ, thi đấu hoặc minigame. Không bắt buộc tất cả đều thi đấu.

**169 · Tần suất**　`M7`  
Mỗi mùa có 2–3 lễ hội cố định, 8–12 mỗi năm, cộng sự kiện nhỏ thay đổi theo năm. Không ghi trước phần bất ngờ vào lịch.

**170 · Bí mật lễ hội**　`M7`  
Người thiết kế được tự quyết cả bốn mùa. Giữ kín ngày cụ thể, tên, thử thách, tình huống và phần thưởng chưa khám phá. Các ví dụ từng gợi ý không phải lịch chính thức.

<a id="s12"></a>

### 12 · Kỹ năng và thử thách

**171 · 12 kỹ năng sống**　`M5`  
Trồng trọt, chăn nuôi, câu cá, khai thác, đốn gỗ, hái lượm, nấu ăn, chế tạo, may vá, giả kim, thương mại, giao tiếp. Mỗi người tiến bộ riêng.

**172 · Chuyên môn**　`M5`  
Mỗi kỹ năng 10 cấp, tăng qua hoạt động, có lợi ích tự động. Cấp 5 và 10 chọn giữa hai hướng chuyên môn ở mỗi mốc.

**173 · Đổi chuyên môn**　`M5`  
Trả phí NPC đặc biệt để chọn lại. Giữ cấp và kinh nghiệm.

**174 · Không cấp nhân vật**　`M4`  
Không có cấp tổng thể, điểm kinh nghiệm tổng hoặc nhánh cộng chỉ số theo cấp tổng.

**175 · Chỉ số tối đa**　`M4`  
Máu, mana, thể lực tăng từ đồ mặc và thưởng vĩnh viễn có trần qua vật phẩm, nhiệm vụ lớn, thắng boss lần đầu, khám phá bí mật.

**176 · Điểm chiến đấu**　`M4`  
Nguồn hữu hạn từ thành thạo vũ khí, boss, nhiệm vụ, sách và cổ vật. Theo dõi thưởng đã nhận để tránh cày vô hạn.

**177 · Một cây mỗi người**　`M4`  
Bốn nhánh tấn công, phòng thủ, phép thuật, hỗ trợ. Không cây riêng cho từng vũ khí.

**178 · Thành thạo**　`M4`  
Mỗi loại vũ khí 10 cấp, tăng sát thương, tốc độ và hiệu suất. Tự mở chiêu đặc trưng theo mốc, không tốn điểm học chiêu này.

**179 · Bộ chiêu**　`M4`  
RT chọn 1 chiêu vũ khí, LB/RB là 2 kỹ năng chủ động chung. Bị động luôn có hiệu lực. Đổi ngoài giao tranh.

**180 · Chi phí**　`M4`  
Vật lý chủ yếu chờ hồi chiêu. Phép, hồi máu dùng thêm mana. Đánh thường và lướt không tốn mana hay thể lực.

**181 · Hồi phục**　`M2`  
Mana hồi liên tục, máu hồi chậm ngoài giao tranh, thể lực nhờ ăn và nghỉ. Chưa chốt giới hạn phần trăm hồi tự nhiên.

**182 · Cạn thể lực**　`M2`  
Khóa thao tác lao động cần thể lực. Vẫn đi lại, đánh, giao tiếp, trang trí và làm việc nhẹ.

**183 · Hiệu ứng món**　`M2`  
Chất lượng nguyên liệu ảnh hưởng độ mạnh và thời lượng. Duy trì hiệu ứng 1 món ăn và 1 đồ uống đồng thời.

**184 · Thuốc**　`M4`  
Hồi máu, mana, thể lực, giải hoặc kháng hiệu ứng bất lợi. Không thuốc tăng sức mạnh hay năng lực kỳ lạ.

**185 · Sáu trạng thái**　`M4`  
Độc, bỏng, chậm, đóng băng, choáng, chảy máu. Kháng lạnh liên quan đóng băng, không thêm trạng thái thứ bảy.

**186 · Đấu tập**　`M4`  
Mặc định không sát thương đồng đội. Bố mẹ cùng đồng ý mới đấu tập. Không mất tiền, độ bền, vật phẩm.

**187 · Độ khó**　`M4`  
Một độ khó cố định, không có nút chọn cấp dễ hoặc khó. Không đồng nghĩa mọi quái có cùng sức mạnh.

**188 · Mục tiêu cân bằng**　`M4`  
Quái thường vừa sức, miniboss cần tập trung, boss chính cần học quy luật và có thể thử vài lần.

**189 · Thử lại**　`M4`  
Mở lối tắt khi phát hiện phòng boss. Chuẩn bị lại đội, bỏ đoạn giới thiệu theo 209. Thua vẫn mất tiền, thời gian. Không tốn vật phẩm gọi boss vì thua.

**190 · Học cách chơi**　`M3`  
Nhiệm vụ ban đầu, gợi ý lần đầu và sổ tay tra cứu. Bỏ qua được, hiển thị thiết bị và nút đang dùng.

<a id="s13"></a>

### 13 · Khởi đầu, lời thoại và cảnh chung

**191 · Mở đầu**　`M3`  
Tranh pixel toàn màn hình, chữ, nhạc và âm thanh nhẹ. Chuyển cảnh êm, A tiếp tục. Không gameplay hay lồng tiếng trong phần này.

**192 · Ngôi kể**　`M3`  
Huy và Quyên cùng hồi tưởng, tự nhiên, gần gũi, có chút hoài niệm và hài hước.

**193 · Bắt đầu điều khiển**　`M2`  
Hai người tỉnh dậy trong căn nhà gỗ cũ tại nông trại.

**194 · Khu đất ban đầu**　`M2`  
Nhà còn dùng được, ít đất trống, giếng, hàng rào mục, kho cũ, chuồng hỏng, vật cản và dấu vết chủ cũ.

**195 · Vật dụng đầu**　`M2`  
Tìm trong nhà, kho, rương hoặc nhận từ dân. Mỗi người có cuốc đất, cuốc chim, rìu, bình tưới, lưỡi hái. Có ít tiền, hạt giống và thức ăn.

**196 · Lần đoàn tụ đầu**　`M3`  
Phụ thuộc khám phá, tạo cơ hội tương đối sớm, không khóa ngày. Không tiết lộ trước đứa nào, ở đâu.

**197 · Quy mô gia đình**　`M3`  
13 con thú bông. Thứ tự trong hồ sơ là vai vế, không phải thứ tự phải đi tìm.

**198 · Chuyển thành nhân vật**　`M3`  
Giữ tên, dáng, tính cách, thói quen, quan hệ ngoài đời. Người thiết kế được phát triển nghề, kỹ năng, tình huống và truyện riêng. Hình ảnh dựa trên ảnh người dùng cung cấp sau.

**199 · Hồ sơ gốc**　`M3`  
Lê, Dưa Hấu, Gấu Chuối, Cóc, Hổ Phú Quốc, Thỏ Anh, Pochita, Dudu, Thỏ Em, Chupachup, Capy Móc Khóa, Capy, Capy C2. Xem phần II để tránh nhầm ba Capy.

**200 · Xếp phòng**　`M3`  
Phòng 5 gồm Pochita, Capy Móc Khóa, Capy C2, Hổ Phú Quốc, Cóc. Phòng đôi là Thỏ Anh và Thỏ Em. Phòng đơn của Lê, Dưa Hấu, Gấu Chuối, Dudu, Chupachup, Capy.

**201 · Xưng hô trong nhà**　`M3`  
Bố – Mẹ – Con. Anh, chị, em theo thứ tự mục 199.

**202 · Giới tính**　`M3`  
Lê là chị cả và con gái duy nhất. 12 đứa còn lại là con trai.

**203 · Biệt danh**　`M3`  
Huy gọi Quyên “vợ iu”. Quyên gọi Huy “chòng iu”. Không sửa chính tả hai cách gọi này.

**204 · Lời thoại**　`M3`  
Tự nhiên, thay theo nhân vật. Gia đình nhí nhố, cư dân có giọng riêng, phân cảnh nghiêm túc giữ chiều sâu. Tránh lời sáo rỗng.

**205 · Chuyện tự phát**　`M3`  
Dựng thành cutscene đồng bộ có diễn xuất, chân dung, âm thanh. Không bong bóng chat. Cảnh đặc biệt đã hoàn thành không tự lặp.

**206 · Điều kiện**　`M3`  
Giờ, vùng, người có mặt, quan hệ, thói quen và sự kiện đã trải qua. Có cảnh hiếm theo tổ hợp riêng.

**207 · Chờ an toàn**　`M3`  
Chơi riêng thì không kích hoạt hay xếp hàng cảnh gia đình. Chơi đôi chỉ một người cần phát hiện. Nếu ai đang câu, chơi minigame, giao chiến hoặc có nguy hiểm gần, chờ cả hai an toàn. Không dịch chuyển thật.

**208 · Điều khiển cảnh**　`M3`  
Người kích hoạt chuyển lời thoại bằng A. Hai máy theo cùng một dòng. Đồng hồ thế giới dừng trong cảnh chung.

**209 · Bỏ qua**　`M3`  
Cả hai phải giữ nút xác nhận 2 giây. Người dẫn không có quyền bỏ qua một mình.

**210 · Chọn câu trả lời**　`M3`  
Người được hỏi tự trả lời. Có lúc hai người trả lời độc lập. NPC phản ứng theo cặp đáp án. Lựa chọn quan trọng cần thống nhất.

**211 · Bất đồng**　`M3`  
Hai lựa chọn khác nhau thì chọn lại không giới hạn. Chủ phòng không có quyền vượt quyết định.

**212 · Rớt mạng giữa cảnh**　`M3`  
Hủy cảnh quan trọng và cho kích hoạt lại từ đầu khi đủ hai người. Không mất tiến trình trước cảnh, không phát thưởng nửa chừng.

**213 · Sổ kỷ niệm**　`M3`  
Tranh, ngày và đoạn nhật ký ngắn cho từng cột mốc. Không phát lại cutscene.

<a id="s14"></a>

### 14 · Thành tựu và sưu tầm

**214 · Thành tựu**　`M7`  
Danh sách, thông báo hoàn thành, danh hiệu, đồ trang trí và phần thưởng đặc biệt.

**215 · Quyền sở hữu**　`M7`  
Nông trại, gia đình, khám phá, truyện dùng chung. Kỹ năng, chiến đấu và kỷ lục tính riêng.

**216 · Thống kê**　`M7`  
Tổng và riêng từng người về thời gian, kinh tế, trồng, câu, khai thác, chiến đấu, nấu ăn. Cuối năm tổng kết cột mốc, thành tích và thống kê vui.

**217 · Cuối ngày**　`M2`  
Một màn hình có thể bỏ qua. Thu, chi, lãi, tăng cấp, công thức, việc của con, thông tin đã công bố cho ngày mai và dự báo.

**218 · Lịch hiển thị**　`M2`  
Ngày, mùa, năm, sinh nhật, lễ và sự kiện đã biết. Không ghi chú hay nhắc việc tự động trên lịch.

**219 · Thư**　`M6`  
Hòm thư riêng nhận thông báo, quà, lời mời, thư NPC, manh mối, thư các con và thư của nhau. Đánh dấu thư yêu thích.

**220 · Bảo tàng**　`M6`  
Cùng phục hồi bảo tàng bỏ hoang, mở khu trưng bày khoáng sản, đá quý, cổ vật, hóa thạch, cá, thực vật, di vật. Có bảng mô tả, NPC tham quan, thưởng theo mốc.

**221 · Nguồn cổ vật**　`M6`  
Chỉ tìm trong rương và hầm mỏ. Không đào khảo cổ, ghép bản đồ kho báu hoặc giám định.

**222 · Quyên góp**　`M6`  
Đem trực tiếp đến bảo tàng. Đánh dấu trong túi các vật phẩm thuộc bộ sưu tập chưa hiến. Theo dõi chung.

**223 · Thời trang**　`M7`  
Mua, may, nhận qua nhiệm vụ, lễ, có đồ đôi, đồ ngủ, cưới, nghề, đồ vui, theo mùa. Lưu nhiều bộ. Chỉ bố mẹ có hệ này.

**224 · Tủ đồ**　`M7`  
Mở khóa vĩnh viễn theo từng người, không chiếm túi sau mở. Gương xem trước, phối màu, lưu bộ và thay nhanh. Nón của con là sưu tập chung.

**225 · Phí nhuộm**　`M7`  
Tự do, miễn phí, không cần thuốc hay công thức.

**226 · Vùng màu**　`M7`  
2–3 vùng màu riêng cho từng món. Chọn RGB, nhập HEX và lưu màu yêu thích.

**227 · Chỉnh ngoại hình**　`M7`  
Dùng gương tại nhà để sửa toàn bộ ngoại hình nhân vật miễn phí.

**228 · Thay đồ**　`M7`  
Chỉ đổi thủ công. Không tự thay đồ ngủ, đi mưa, khi làm việc, đánh nhau hay dự lễ.

**229 · Nón**　`M7`  
Mở mẫu một lần, cả 13 có thể đội đồng thời. Đổi màu riêng, căn vị trí theo dáng từng đứa, có mẫu riêng theo con.

**230 · Khớp chân dung**　`M7`  
Đồng bộ tóc, màu tóc, da, khuôn mặt. Trang phục và phụ kiện của chân dung cố định. Không phải vẽ mọi bộ đồ cho mọi cảm xúc.

<a id="s15"></a>

### 15 · Màn hình chính và phát hành

**231 · Khung cảnh mở**　`M0`  
Khung cảnh pixel thiết kế riêng, chuyển động nhẹ của cây, mây, nước, khói và nhạc nền. Không đổi theo bản lưu.

**232 · Tên**　`M0`  
Vùng đất Quinchin. Giữ đúng tên trên màn hình, tài liệu và bản portable.

**233 · Logo**　`M0`  
Chữ pixel nghệ thuật đơn giản và nhiều màu, dễ nhận diện.

**234 · Bảng màu logo**　`M0`  
Giao người thiết kế quyết định khi có nền màn hình thật. Ưu tiên hài hòa và tương phản.

**235 · Menu**　`M0`  
Giao bố cục cho người thiết kế, thoáng và dễ dùng bằng Xbox. Đề xuất Tiếp tục, Hành trình mới, Tải bản lưu, Chơi cùng nhau, Cài đặt, Thoát game.

**236 · Nền tảng**　`M0`  
Godot 4, Windows độc lập. Mỗi máy chạy một bản, cùng router, không cần Internet, không thuê server.

**237 · Hiển thị**　`M0`  
Thích ứng độ phân giải, toàn màn hình, cửa sổ, không viền, chỉnh cỡ UI và tùy chọn phóng theo bội số nguyên.

**238 · Hiệu năng**　`M0`  
Mặc định cao, 60 FPS. Chọn 30, 60, 90, 120, 144 hoặc không giới hạn, mức thấp, vừa, cao và hiệu ứng tùy chỉnh. Lấy laptop GTX 1650 làm chuẩn. Đây là mục tiêu.

**239 · Đóng gói**　`M0`  
Bản portable Quinchin.exe, cập nhật thủ công bằng công cụ riêng. Dữ liệu, thiết lập nằm ngoài thư mục bản chạy.

**240 · Tài nguyên**　`M0`  
Kết hợp kho có giấy phép phù hợp, AI và chỉnh tay để đồng bộ. Huy gửi ảnh và tên các con, duyệt hoặc yêu cầu chỉnh. Ưu tiên thiết kế riêng gia đình, boss và địa điểm đặc trưng.


## II · Gia đình

<a id="s16"></a>

### 13 đứa con của Huy và Quyên

Cột nét riêng theo lời gia đình. Nghề nghiệp, tình huống và mốc kỹ năng là đề xuất sáng tác để thử, có thể điều chỉnh khi xem ảnh. Lê là chị cả, 12 đứa còn lại là con trai. Hai phòng chung chứa 7 đứa và 6 phòng còn lại mỗi phòng một đứa.

| Thứ tự | Tên | Phòng | Nét riêng cần giữ | Hướng phát triển đề xuất |
| --- | --- | --- | --- | --- |
| 01 | Lê | Đơn 1 | Chị cả hình quả lê vàng. Mắt cũng cười, nhẹ nhàng, bao dung, kiên nhẫn, hơi cụ non. Hay đứng ra hòa giải. | Dược sĩ. Nhận biết thảo mộc → pha thuốc → chăm cả nhóm. Cho chị có lúc được các em chăm lại. |
| 02 | Dưa Hấu | Đơn 2 | Dưa hấu bông vui vẻ, vô tư, nhìn gì cũng có thể biến thành đáng yêu. | Họa sĩ. Phác đồ vật → phối màu → thiết kế đồ trang trí. Thích làm những thứ nghiêm nghị trông ngộ nghĩnh. |
| 03 | Gấu Chuối | Đơn 3 | Dáng trái chuối, chỉ lộ khuôn mặt gấu nâu ở giữa. Lười, thích ngủ. | Trồng nấm. Chọn chỗ râm → chăm luống → thu nấm theo lứa. Thạo tìm cách làm ít mà hiệu quả. |
| 04 | Cóc | Nhóm 5 | Chàng trai chân tay dài thượt, tràn năng lượng. Giữ tỉ lệ đặc trưng khi chạy. | Giao hàng. Chạy việc → nhớ đường → chuyển hàng nhiều điểm. Thường đã chạy trước khi nghe hết câu. |
| 05 | Hổ Phú Quốc | Nhóm 5 | Hổ nhỏ bé, đáng yêu, cố ra vẻ ngầu. | Vệ binh. Canh gác → báo nguy → che cho người thân. Hay lựa góc đứng trông cao hơn. |
| 06 | Thỏ Anh | Đôi | Thỏ trắng, giỏi boxing, mê luyện tập, lớn tiếng, khép mình, nhiều gánh nặng. Rất thương các em. Gắn với phản diện và chiến đấu. | Huấn luyện viên. Thế thủ → phản công → bảo vệ đồng đội. Thể hiện quan tâm qua hành động vụng về. |
| 07 | Pochita | Nhóm 5 | Tên gia đình gọi chú chó bông cam tròn có chi tiết cưa. Lém lỉnh, dễ thương, mê công nghệ và máy móc. | Kỹ sư. Nhận biết bộ phận → sửa → cải tiến máy. Khi tạo hình sẽ dựa trên ảnh thú bông do gia đình cung cấp. |
| 08 | Dudu | Đơn 4 | Gấu mèo xanh da trời, đẹp trai mà không bận tâm. Mê phép thuật, thích bày trò với Thỏ Em. | Pháp sư. Cảm nhận phép → điều khiển nguyên tố → bảo vệ bạn. Bạn thân của Thỏ Em, có phòng riêng. |
| 09 | Thỏ Em | Đôi | Thỏ trắng giống hệt anh nhưng nhỏ và nhẹ hơn nhiều. Cởi mở, hay vấp, ham chơi, nhí nhố, yếu và hơi sợ anh. Thích tìm hiểu mọi thứ. Hai anh em thương nhau, sẽ hòa giải. | Học giả. Quan sát → chú giải → giải mã. Là giọng kể của sổ tay. Có thể biết hết lý thuyết mà vẫn hấp tấp thực hành. |
| 10 | Chupachup | Đơn 5 | Gấu nâu tròn ủm, hòa đồng, giỏi việc nhà, thích giúp mọi người kể cả khi chưa được nhờ. | Quản gia. Sắp xếp → phụ bếp → chuẩn bị bữa chung. Đôi lúc nhận nhiều việc vì sợ ai đó phải chờ. |
| 11 | Capy Móc Khóa | Nhóm 5 | Capybara tí hon có đuôi móc khóa, ít nói, thẳng thắn, câu nào cũng trúng điểm yếu. | Thám tử. Để ý → đối chiếu → gợi manh mối. Móc vào balo khi đi cùng, đưa gợi ý ngắn trong cảnh, không lộ tọa độ bí mật. |
| 12 | Capy | Đơn 6 | Capybara nâu to, dáng em út. Ham giao du, ăn uống, kết bạn, hay cảm lạnh và có giọt nước mũi đặc trưng. | Ngoại giao. Bắt chuyện → kết nối cư dân → thu xếp gặp mặt. Có thể nhớ món thích trước khi nhớ tên quán. |
| 13 | Capy C2 | Nhóm 5 | Capybara có đuôi móc khóa như anh, nói nhiều và hài hước hơn. Là em nhỏ nhất theo thứ tự, khác với nét em út của Capy. | Nghệ sĩ hài. Kể chuyện → diễn cặp → khuấy động cả nhà. Hợp tung hứng với Capy Móc Khóa. |


## III · Đối chiếu

<a id="s17"></a>

### Điểm đã sửa và tình huống cần xử lý

Ưu tiên chỉnh sửa trực tiếp của Huy, sau đó lựa chọn đã xác nhận. Ví dụ minh họa, tên tạm, ý tưởng chưa được chọn và cách xử lý kỹ thuật không tự trở thành cam kết.

| Trạng thái | Mục liên quan | Quy tắc dùng khi viết đặc tả và kiểm thử |
| --- | --- | --- |
| Đã chốt | 06, 147–149, 197–200 | Ở chung nhà. 5 + 2 + 6 = 13 người con, 1 + 1 + 6 = 8 phòng. Có 13 giường cá nhân. Không tách Dudu sang phòng đôi. Dùng thứ tự gia đình cho xưng hô, không áp đặt thứ tự mở khóa. |
| Đã chốt | 30, 36, 112, 223–230 | Bỏ hệ mặc đồ cho con. Balo thuộc bố mẹ, đuôi móc khóa là tạo hình, nón là ô trang trí duy nhất. Tặng đồ cho phòng vẫn được. |
| Áp dụng | 19–20, 27–28, 137 | Bỏ vũ khí thứ hai và áo choàng. Đổi sang đồ hai tay phải xử lý cả ô phụ. Đề xuất báo hết chỗ và giữ nguyên bộ cũ nếu chưa cất được món tay phụ. |
| Đã chốt | 37–38, 105, 131 | Đủ 13 con mở quyền cưới dù làng và boss cuối chưa xong. Có mặt cả hai là điều kiện thực hiện cảnh, không thêm điểm tình cảm hoặc tiền vào điều kiện mở khóa. |
| Đã chốt | 39, 124, 205, 213 | Không chế độ máy ảnh, ảnh tự chụp hay chiếu lại cảnh. Kỷ niệm là tranh minh họa, ngày và nhật ký ngắn. Đối thoại gia đình đặc biệt là cảnh chung, không bong bóng. |
| Đã chốt | 45, 47, 162, 169–170, 218 | 4 mùa × 30 ngày. Không tháng. Các gợi ý mùa Xuân trước đây không mặc nhiên thành nội dung. Sổ, hướng dẫn và tài liệu công khai không lộ bất ngờ. |
| Đã chốt | 52–55, 59, 64–65, 79 | Kênh không tưới. Không săn, thuần hóa hay thú cưng. Thỏ nuôi chỉ cho thịt, cừu chỉ cho len. Thỏ Anh, Thỏ Em và bác sĩ là nhân vật, tuyệt đối không xuất hiện trong danh sách vật nuôi. |
| Đã chốt | 71, 73, 79–82, 189 | Mốc 10, 20, 30, 40, 60, 70, 80, 90 là miniboss. Mốc 25, 50, 75, 100 là boss lớn. Tầng 50 và 100 vẫn có thang máy. Quạ mổ rồi rút, không phải pháp sư. |
| Đã chốt | 17, 18, 174–181 | Không cấp người chơi tổng. Mỗi người có 12 kỹ năng sống, 4 loại vũ khí với tiến trình thành thạo độc lập, 1 cây chiến đấu 4 nhánh. Mỗi con 1 tuyến riêng. Không tự áp mốc hồi máu 50% từng được gợi ý. |
| Đã chốt | 128–133, 207–212 | Không tự lưu theo phút. Mở menu vẫn trôi giờ. Chỉ dừng đồng hồ khi bắt đầu cảnh chung. Rớt giữa cảnh thì hủy cảnh, không ghi lựa chọn hay thưởng. Chơi đơn không xếp hàng cảnh gia đình. |
| Đề xuất | 14, 15, 131–132, 189 | Xét gục theo nhóm đang cùng trận, không để người đang ở nhà chặn việc cấp cứu. Nếu rớt khi gặp boss chính lần đầu, hủy lượt chưa hoàn tất, trở lại điểm an toàn, giữ quyền thử lại. Cần thử hai trường hợp. |
| Đề xuất | 28, 135–137, 179 | Chuyển trạng thái khi đang giữ LT cần chờ nhả rồi mới nhận đỡ hoặc ngắm. Dùng hành động thay vì gán nút cứng. Chưa gán riêng chức năng LT cho song đao, trượng hoặc kiếm không khiên. |
| Đề xuất | 40, 84, 92, 141, 217 | Tiền đi vào quỹ một lần, vật phẩm thuộc người nhặt. Sáng mới ghi khoản thùng bán, cuối ngày hiển thị dự thu riêng. Rương thất lạc đầy thì giữ danh sách chờ nhận. |
| Đề xuất | 42, 44, 106, 131, 169 | Đang chơi riêng vẫn chuyển ngày khi người đang chơi ngủ. Cho phép hoãn dịp lớn đến kỳ tiếp theo, không đánh dấu dự lễ khi thiếu người, không khóa vĩnh viễn một điều kiện đoàn tụ. |
| Đề xuất | 87, 90–91 | Nạp theo lệnh, lấy từ túi hoặc rương đủ gần. Máy tiêu thụ theo hàng đợi, đầu ra gắn với máy, không lấy ngược đầu ra. Không tự động nạp vô hạn. Đầy đầu ra thì giữ đúng một mẻ đã hoàn thành. |
| Đề xuất | 96–102, 163–164, 206–207 | Phần quà NPC theo khóa người tặng, NPC và ngày. Không áp giới hạn đó cho vợ chồng. Con có tình cảm và tặng đồ riêng, quy tắc giới hạn quà cho con cần xác nhận khi cân bằng. |
| Đề xuất | 128–132, 212 | Đồng bộ khi cả hai máy có mặt. Khôi phục mạng tạm thời trong RAM khác với bản lưu bền. Khi lỗi chia mạng, không tự hòa hai thế giới đã chơi riêng. |
| Còn mở | 05, 80, 116, 148, 178, 202 | Bố cục từng vùng, nguồn gốc phe địch ngoài boss, độ phân giải sprite, chi phí phòng, mốc mở chiêu và chi tiết hình dáng cần thử hoặc đợi ảnh. Chưa đặt giá, tỷ lệ rơi hay tên boss thành quy định. |


## IV · Kiến trúc đề xuất

<a id="s18"></a>

### 01 · Kiến trúc Godot và trách nhiệm

Phương án đề xuất cho bản Windows. Chọn một bản Godot 4 ổn định và khóa phiên bản cùng bộ xuất Windows sau khi thử trên hai máy. Dùng GDScript có kiểu, cảnh 2D, một chương trình có thể đóng vai trò chủ hoặc khách. Không xây hai game riêng và không cần dịch vụ Internet.

#### Bản đồ mô-đun

| Thư mục dự kiến | Sở hữu và nhiệm vụ | Dữ liệu được trả ra |
| --- | --- | --- |
| app/ và input/ | Khởi động, hồ sơ, phòng LAN, InputMap, ưu tiên ngữ cảnh. Chỉ một ngữ cảnh tiêu thụ cùng một lần bấm. | Ý định có tên, thay nút không đổi luật. |
| content/ và locale/ | Định nghĩa bất biến cho vật phẩm, nhân vật, nghề, kỹ năng, nhiệm vụ, khu vực. Mỗi bản ghi có ID ổn định, khóa chữ tiếng Việt và đường dẫn tài nguyên. | Danh mục dùng chung theo phiên bản nội dung. |
| simulation/ | Trạng thái chuẩn, hàng lệnh, ngày giờ, lịch mùa, dự báo và bộ sinh số ngẫu nhiên theo mục đích. Không lệ thuộc tốc độ khung hình. | Kết quả thay đổi có số thứ tự. |
| world/ và housing/ | Khu đang hoạt động, vật cản, cổng, độ che, thang máy, ô đất, phòng, giường và bố trí nội thất. | Tình trạng vùng, đường đi và điểm tương tác hợp lệ. |
| economy/ và farm/ | Túi, rương, giao dịch, quỹ, cây, chuồng, máy, bán hàng, rèn, thời hạn và bảo tàng. | Thay đổi vật phẩm và sổ thu chi trong cùng giao dịch. |
| combat/ và progression/ | Đội, kỹ năng, trạng thái, đòn đánh, AI, sát thương, boss, phần thưởng lần đầu, kinh nghiệm nghề và thành thạo. | Kết quả giao tranh, điểm kỹ năng và vật phẩm rơi. |
| family/ và village/ | Vai vế, phòng, quan hệ hai chiều, thói quen, nghề và lịch cư dân. Chỉ mô phỏng di chuyển chi tiết ở vùng có người. | Sự kiện sinh hoạt và điều kiện kể chuyện. |
| story/ | Điều kiện, hàng chờ, lựa chọn, nhánh truyện, cờ đã xem, nhật ký. Tách dữ liệu bí mật khỏi bản tra cứu người chơi. | Cảnh đã hoàn tất hoặc hủy, không có thưởng dang dở. |
| network/ và saves/ | Tìm phòng, kết nối, truyền lệnh, bản chụp trạng thái, chuyển chủ, ghi và nâng phiên bản dữ liệu. | Một giao diện tương tự cho chơi riêng và chơi đôi. |
| presentation/ và audio/ | Camera, nhân vật nhiều lớp, hoạt ảnh, âm thanh, rung, HUD, bản đồ và phụ đề. | Đọc sự kiện để trình bày. Không tự tính sát thương, phát thưởng hay trừ đồ. |
| tests/ | Kịch bản có dữ liệu cố định để lặp lại trận, chuyển ngày, đồng bộ và khôi phục. | So sánh trạng thái chủ và khách cùng số thứ tự. |

#### Mẫu dữ liệu tối thiểu

| Phạm vi | Khóa và nội dung cần lưu |
| --- | --- |
| Máy | device_settings với ánh xạ nút, rung, âm lượng, màn hình và HUD. Không chép đè giữa hai máy. |
| Bản lưu | world_id, schema_version, content_version, save_id, parent_save_id, branch_id, revision, seed, thời điểm game và phiên chủ. Lưu quan hệ cha đủ dài kể cả khi xoay 10 bản. |
| Thế giới | Mùa, ngày tuyệt đối, giờ, thời tiết, khu vực, quỹ, công trình, cửa hàng, lịch, máy, cây, chuồng, thang, khám phá, công thức, danh tiếng, bảo tàng và truyện chính. |
| Cá nhân | player_id bền qua đổi máy, ngoại hình, vị trí an toàn, túi, 11 ô, sức khỏe, nghề, thành thạo, cây chung, thư, nhiệm vụ cá nhân, quan hệ và kỷ lục. |
| Gia đình | child_id, thứ bậc, pronoun, room_id, bed_id, hat_id, màu, trạng thái đoàn tụ, ví, tâm trạng, nghề, mốc kỹ năng, người dẫn và quan hệ theo cặp. Sự kiện gia đình và tranh dùng chung. |
| Đồ và tiến trình | item_def_id cho mẫu, instance_id cho từng món có độ bền. Chồng hàng theo mẫu, sao và biến thể. Mốc thưởng có reward_id kèm world_id hoặc player_id theo đúng phạm vi. |
| Tạm thời | Vị trí hiển thị nội suy, giao diện, cảnh đang chiếu, quyền giữ nút, danh sách chờ khi cả hai có mặt. Không coi lựa chọn chưa đồng thuận là dữ liệu hoàn tất. |

Không gắn Huy với vai trò máy chủ. ID nhân vật tách khỏi ID kết nối. Không dùng tên hiển thị làm khóa. Nếu ID nội dung thay đổi cần bảng chuyển đổi cho bản lưu cũ.

<a id="s19"></a>

### 02 · Mạng LAN và phục hồi

#### Tạo và vào phòng

1. Máy mở thế giới đọc bản lưu hợp lệ rồi quảng bá phiên LAN bằng UDP. Chỉ giới thiệu tên phòng, số chỗ, phiên bản giao thức và nội dung. Có nhập IP nội bộ nếu router chặn phát hiện tự động.
2. Máy vào so phiên bản, chọn đúng hồ sơ còn trống và so quan hệ giữa hai bản lưu. Khác phiên bản thì hướng dẫn cập nhật thủ công. Chỉ nhận tối đa 2 người. Xác nhận ghép cặp lần đầu trên cả hai thiết bị.
3. Dùng ENet cho phiên chơi. Chủ gửi bản chụp tại revision R, khách xác nhận rồi nhận các thay đổi sau R. Chỉ mở điều khiển khi vùng, túi, gia đình và đồng hồ khớp. Gặp khoảng trống thì xin đồng bộ lại.
4. Mọi hành động quan trọng đi qua chủ, kể cả lệnh từ người ngồi tại máy chủ. Khách gửi mã lệnh, ID người, đối tượng, số lượng và phiên bản dự kiến. Chủ kiểm tra chủ thể, cự ly, số lượng, thời hạn và số dư, rồi áp dụng toàn bộ một lần hoặc từ chối kèm lý do. Gửi lại cùng mã không được phát thưởng lần hai.
5. Tách thông điệp đáng tin cậy cho tiền, đồ, nhiệm vụ, tạo thực thể, chọn thoại và đổi vùng khỏi luồng chuyển động thường xuyên có đánh số. Dự đoán chuyển động cục bộ, nội suy người kia. Bỏ vị trí cũ. Không dùng dự đoán để xác nhận đã nhặt đồ.

#### Hai người ở hai bản đồ

Máy chủ mô phỏng các vùng có người, mỗi máy chỉ dựng cảnh của mình. Cây, máy, lịch NPC và xây dựng vùng trống tính theo mốc thời gian. Khi chuyển vùng, lưu thay đổi trước khi gỡ cảnh. Quái địa phương không tự chạy sang khu bên kia. Các hệ dùng cùng giờ, quỹ và tiến độ đã mở.

Mỏ thường có khóa gồm seed, ngày game, mỏ, tầng và phiên bản thuật toán. Hai người vào lệch giờ vẫn thấy cùng đá đã đập và đồ đã lấy. Qua ngày, giữ bản cũ nếu còn người trong tầng, dọn vật rơi theo mục 141 và đổi sơ đồ khi tầng trống. Không đổi bản đồ dưới chân người chơi.

#### Mất mạng và hai lịch sử khác nhau

| Tình huống | Hành vi đề xuất |
| --- | --- |
| Khách ngắt | Chủ tiếp tục. Gỡ người vắng khỏi nhóm hoạt động, đưa về trạng thái nghỉ. Hủy cảnh quan trọng chưa cam kết. Khách quay lại nhận trạng thái hiện tại. |
| Thoát chủ có chủ ý | Bàn giao số thứ tự cuối và dữ liệu đầy đủ, khách xác nhận nhận quyền trước khi chủ cũ đóng. Không để hai máy cùng ghi vào một phiên. |
| Mất chủ đột ngột | Khách chỉ tiếp quản từ trạng thái đã xác nhận đầy đủ, bỏ lệnh chưa xác nhận, đổi mã phiên. Nếu không biết máy kia đã dừng hay chỉ mất LAN, tiếp tục thành nhánh riêng. Thiếu dữ liệu thì mở bản bền hợp lệ gần nhất và thông báo phần có thể bị mất. |
| Hai máy gặp lại | So tổ tiên bản lưu. Cùng gốc và một bên đi trước thì sao lưu trước, cập nhật bên cũ. Hai nhánh khác nhau thì hiển thị người chơi, mùa, ngày, mốc truyện và số con để chọn. Giữ cả hai. Không cộng quỹ, gộp đồ hoặc chọn chỉ vì đồng hồ Windows mới hơn. |
| Giới hạn thực tế | Hai máy mất liên lạc không thể tự biết chắc máy còn lại đã tắt. Không hứa tiếp quản tức thời và không mất dữ liệu khi cả hai cùng sập. Chuyển chủ là hạng mục cần thử riêng trước khi mở rộng nội dung. |

<a id="s20"></a>

### 03 · Lưu, thời gian và giao dịch

#### Lưu an toàn

Đặt hồ sơ và thế giới trong user://, tách khỏi thư mục portable. Phân vùng settings, profiles, worlds, backups, milestones. Lưu khi yêu cầu, ngủ hoặc thoát có kiểm soát. Dữ liệu đồng bộ trong RAM giúp phục hồi phiên, không phải tự ghi đĩa theo phút. Không dựa vào việc hệ điều hành luôn kịp gọi thao tác thoát.

Ghi bản mới vào tệp tạm cùng thư mục, đóng và kiểm tra đọc lại, kiểm tra phiên bản, tính toàn vẹn và ID tham chiếu. Chỉ khi hợp lệ mới chuyển con trỏ bản hiện tại, giữ bản trước để phục hồi và xoay tối đa 10 bản dự phòng tự động. Mốc người dùng giữ riêng. Nếu hết dung lượng không được xóa bản tốt. Nâng schema trên bản sao, kiểm tra và có thể quay lại.

Lưu khi thao tác nhạy cảm thì lấy mốc nhất quán gần nhất đã hoàn tất. Giữa cutscene dùng trạng thái trước cảnh. Một người ngủ lưu được mà không đổi ngày. Thoát riêng khi đang cùng chơi không được nhân đôi báo cáo hay đẩy cả thế giới qua đêm.

#### Ranh giới một ngày

1. Dùng số ngày tuyệt đối từ 0. Ngày trong mùa là phần dư chia 30 cộng 1. Chỉ số mùa là phần nguyên của số ngày chia 30 rồi lấy dư 4. Năm là phần nguyên của số ngày chia 120 cộng 1.
2. Chuyển ngày đúng một lần cho mỗi mốc dù đồng hồ tự tới sáng hay tất cả người hoạt động ngủ. Hai yêu cầu ngủ đồng thời cùng trỏ một lần xử lý. Tính quãng thời gian tua cho máy và đơn chờ.
3. Xử lý đáo hạn, chuyển đồ rơi, cây và mùa, chuồng, cửa hàng, sinh nhật, giao hàng, dự báo. Lưu dấu ngày đã xử lý. Gửi tổng kết từ sổ giao dịch, không cộng tiền lần nữa khi mở bảng.
4. Cập nhật thang, chỗ trống và vị trí an toàn, ghi bản sau giấc ngủ rồi phát trạng thái mới. Xử lý ngày thường không đi ngủ không tạo lịch lưu tự động ngoài mục 128.

#### Ba tình huống dễ mất đồ

| Tranh chấp | Kết quả bắt buộc |
| --- | --- |
| Hai người cùng chạm một món | Chỉ một giao dịch nhận thành công. Túi còn 1 chỗ cho chồng 998 thì chỉ lấy 1, số dư ở đất. Không chồng hai mức sao. |
| Cùng chế từ một rương | Chủ lập kế hoạch lấy vật liệu theo thứ tự ổn định, kiểm tra chỗ chứa sản phẩm rồi mới trừ. Không đủ thì không trừ một phần. Tôn trọng đồ đã khóa và kiểm tra khoảng cách. |
| Hoàn thành mẻ lúc rương đầy | Mỗi mẻ có ID, số lượng đã nạp, giờ kết thúc và trạng thái đang làm, chờ chỗ, đã giao. Mở chỗ sau khi tải lại chỉ giao đúng một lần. |

<a id="s21"></a>

### 04 · Cảnh chung, AI và trình bày

#### Trạng thái cảnh gia đình

1. Chỉ xét cảnh gia đình khi cả hai đang kết nối. Chơi riêng không tạo yêu cầu để dành. Sự kiện cá nhân và truyện chính dùng cổng riêng theo 102, 131.
2. Người đầu tiên thỏa điều kiện là người dẫn. Gộp hai lần phát hiện cùng ID. Nếu một trong hai bận hoặc bị đe dọa, giữ chờ trong phiên, thế giới vẫn chạy. Khi nguy hiểm qua, kiểm tra lại điều kiện, xác nhận sẵn sàng, giữ vị trí gốc và tạm dừng đồng hồ.
3. Hai máy dựng cảnh tạm từ cùng ID và dòng. Người dẫn chuyển lời, nhân vật được hỏi tự trả lời. Quyết định lớn chỉ chấp nhận khi hai đáp án trùng. Hai người cùng giữ 2 giây mới bỏ qua. Nếu còn lựa chọn bắt buộc thì dừng tại lựa chọn đó.
4. Thành công mới ghi một lần cờ đã xem, hệ quả và tranh nếu có. Tháo cảnh, trả camera và quyền điều khiển. Rớt mạng hủy phần chưa ghi nhận, bỏ hàng chờ chung khi còn một người, cho phép kích hoạt lại từ đầu.

#### Sinh hoạt và nhà

Lịch ưu tiên an toàn và cảnh bắt buộc, sau đó đến ngủ, việc theo giờ, lời mời, sinh hoạt tự do. Những đứa không đi mỏ cũng lên nghề được. Không dùng AI để tự điều khiển nhân vật bố mẹ vắng mặt. Lời thoại viết sẵn theo ID, điều kiện và ký ức, hoạt động ngoại tuyến.

Mỗi phòng có ID cố định và các vị trí giường dự trữ. Khi người thứ hai về cùng phòng, chỉ bổ sung góc mới, không xóa đồ người chơi. Kiểm tra đường đi từ cửa đến giường và cầu thang trước khi đặt đồ. Nhấc bàn mang theo đồ đặt trên bàn hoặc yêu cầu dọn trước. Không tạo đồ trùng trên hai máy.

#### Điều khiển, đồ họa và tài nguyên

Ưu tiên xử lý nút của cảnh chung, giao diện hoặc minigame, sau đó mới tới chiến đấu và sinh hoạt. Không xuyên nút từ menu vào giao tranh. Kiểm tra chữ ă, â, ê, ô, ơ, ư, đ và đủ dấu tiếng Việt ở cỡ nhỏ. Cho phép nhập mã màu HEX không cần bàn phím vật lý.

Thử khung cảnh 640 × 360 phóng 3 lần ở Full HD trước khi khóa cỡ sprite. Dùng lấy mẫu điểm cho pixel art và tách UI theo độ phân giải màn hình. Khi kích thước không chia hết, thử viền hoặc chế độ thích ứng do người chơi chọn. Ánh sáng, sương và vật mờ do từng máy dựng cục bộ.

Mỗi con cần bảng màu, bóng dáng, các hướng thấy được, mốc gắn nón, khuôn mặt, chân dung biểu cảm và hoạt ảnh theo tình huống. Thử trước trên một dáng quả, một dáng có tai và một dáng móc khóa. Duyệt mẫu trong cảnh chơi rồi mới nhân rộng. Không tự gán quần áo cho con. Chỉ dùng tư liệu có quyền phù hợp, ghi tác giả, nguồn, giấy phép, chỉnh sửa và yêu cầu ghi công. Ảnh gốc gia đình giữ ngoài gói phát hành.

#### Tài liệu kỹ thuật tham chiếu

Các thành phần thiết kế riêng như chuyển chủ, đồng bộ hai nhánh, chống nhận đồ lặp và phục hồi cutscene phải được xây dựng, kiểm thử trong dự án. Năm đường dẫn sau dùng tra cứu API Godot, không phải kết quả chạy thử.

- [Multiplayer và kênh truyền](https://docs.godotengine.org/en/stable/tutorials/networking/high_level_multiplayer.html)
- [PacketPeerUDP và phát hiện phòng](https://docs.godotengine.org/en/stable/classes/class_packetpeerudp.html)
- [Đường dẫn lưu user://](https://docs.godotengine.org/en/stable/tutorials/io/data_paths.html)
- [InputMap và xử lý nút](https://docs.godotengine.org/en/stable/tutorials/inputs/input_examples.html)
- [Độ phân giải và phóng đại số nguyên](https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html)


## V · Lộ trình và nghiệm thu

<a id="s22"></a>

### 01 · Các mốc có thể kiểm chứng

Đây là thứ tự đề xuất, chưa triển khai. Mỗi mục 001–240 có một mốc chịu trách nhiệm chính, có thể thử sớm ở mốc khác. Không ước lượng ngày hoàn thành trước khi đo khối lượng một lát cắt chơi được. Mốc thử có nội dung giới hạn, vẫn giữ mục tiêu của bản đầy đủ.

| Mốc | Phụ thuộc | Phạm vi chịu trách nhiệm | Điều kiện để đi tiếp |
| --- | --- | --- | --- |
| M0 • Khung dự án | Sau khi bắt đầu triển khai | 116–119, 122–123, 134–138, 231–240 | Khóa bản Godot, quy ước ID và giấy phép. Hai máy tự chạy bản portable, thử 1 nhân vật đi 8 hướng, Xbox và chuột phím, chữ Việt, phóng đại và đổi nút. Ghi tốc độ khung hình mẫu. |
| M1 • Hai người, một thế giới | M0 | 40, 42, 44–45, 128–133 | Tạo phòng cả hai chiều, chạy ở hai vùng, lưu và trả quyền chủ. Mô phỏng giao dịch quỹ, lỗi giữa ghi và tình huống phân nhánh. |
| M2 • Một ngày tại nông trại | M1 | 43, 46, 48–49, 52–57, 75–76, 84–92, 139–142, 181–183, 193–195, 217–218 | Hai người nhận công cụ, cùng trồng, thu hoạch, bán, nấu ăn, bỏ đồ vào rương, ngủ lệch giờ. Mở lại hôm sau cho đúng tiền, đúng cây, vật phẩm, công cụ đang rèn và lịch. |
| M3 • Một lần đoàn tụ | M1, M2 | 01–16, 30, 34–39, 101–105, 124, 143–149, 151–154, 190–192, 196–213 | Dùng nhân vật và cảnh thử không tiết lộ truyện. Chờ người kia an toàn, hủy khi rớt mạng, chọn lại, hoàn tất một lần. Đón con, tạo phòng, ngủ, xem tranh. Thử đủ điều kiện cưới bằng dữ liệu giả lập. |
| M4 • Mỏ và chiến đấu | M1–M3 | 17–29, 69–74, 77–83, 174–180, 184–189 | Thử 1 tầng thường, 1 boss, sau đó đủ 4 vũ khí và 3 loại quái. Đội tối đa 6 thành viên, cứu nhau, thử lại, triệu hồi, giải quyết vật rơi, kiểm tra các mốc 10, 25, 50, 75, 100 và vô tận. |
| M5 • Nghề và sản xuất | M2, M4 | 50–51, 58–68, 93–95, 171–173 | Hoàn tất 11 loài, chuồng trại, thời gian chế biến, chức năng cửa hàng, giá, một lượt câu cá đồng bộ với sự kiện chờ. Kiểm đủ 12 nghề, chuyên môn và giới hạn nguyên liệu. |
| M6 • Làng và bản đồ | M2–M5 | 41, 96–100, 106–115, 155–167, 219–222 | Làng mẫu 7 cư dân với lịch, quà, thư, gia nhập, nhiệm vụ cá nhân, bảo tàng. Thử hai người khác vùng, đi chung ngựa và đường mở mây. Mô phỏng một năm qua ranh giới ngày 120. |
| M7 • Gia đình và nội dung đầy đủ | M3–M6 | 31–33, 47, 150, 168–170, 214–216, 223–230 | Hoàn thiện 13 hồ sơ, 8 phòng, các chương, sự kiện, nghề con, thời trang và phần còn lại của mỏ, làng, cá. Kiểm điều kiện đoàn tụ, đám cưới, một cặp NPC sinh con, kết thúc và tiếp tục chơi. Giữ kín sự kiện chưa gặp. |
| M8 • Hình, tiếng và kiểm thử phát hành | M0–M7 | 120–121, 125–127 và hồi quy 001–240 | Hoàn thiện ánh sáng, hoạt ảnh, âm thanh. Kiểm hai cấu hình thật, mất LAN, chuyển chủ, cập nhật giữ bản lưu, gỡ phiên bản lỗi. Chỉ phát hành sau khi kiểm hết các điều kiện bắt buộc bên dưới. |

#### Thứ tự thực hiện khi mở giai đoạn lập trình

1. Khóa quy tắc định danh và quyền sở hữu dữ liệu. Tạo bộ thế giới thử, hai hồ sơ và hai phiên bản bản lưu không chứa ảnh riêng tư.
2. Thử điều khiển, một phòng LAN và hai bản đồ nhỏ. Làm chuyển ngày, nhặt đúng một vật, dùng một quỹ rồi ngắt mạng. Ưu tiên rủi ro đồng bộ trước khi vẽ hàng loạt.
3. Mở rộng thành một ngày hoạt động đầy đủ với một cây, một rương, một bếp, một đơn bán, một lần ngủ. Tải lại từ phía máy kia và so sánh.
4. Lắp một cảnh gia đình tạm. Kiểm chờ, bỏ qua, hủy, xuất hiện con ở nhà, phòng và giường. Chỉ triển khai toàn bộ nội dung khi khung này ổn định.

<a id="s23"></a>

### 02 · Bộ thử nghiệm thu

Đây là ca thử cho tương lai, chưa có kết quả chạy game. Với mỗi ca, ghi phiên bản, vai trò máy, bước tái hiện, số thứ tự trước và sau, kết quả, lỗi và bản lưu mẫu.

| ID | Thao tác | Điều kiện đạt |
| --- | --- | --- |
| T01 | Đảo máy chủ, mỗi người ở một khu, một máy dùng Xbox, máy kia dùng chuột phím. Đổi FPS và mở menu. | Nhân vật, thiết lập và túi không đổi chủ. Giờ chung vẫn chạy, không ép hai camera gần nhau. |
| T02 | Hai người cùng lấy chồng cuối, cùng mua khi quỹ chỉ đủ một lần, gửi lại yêu cầu cũ. | Tổng tiền và đồ khớp, không âm, không cấp trùng. Không ghi nhận hai lần cùng ID. |
| T03 | Ngủ một người, cả hai cùng ngủ sát nửa đêm, sau đó lặp tại ngày 30 mùa Đông. | Một lượt chuyển ngày, không mất lô nung, không nhận tiền thùng hai lần. Qua Ngày 1 mùa Xuân năm tiếp. |
| T04 | Tắt khách, tắt chủ, chia mạng cho hai bên tiếp tục độc lập, sau đó nối lại. | Chủ còn sống tiếp tục. Tiếp quản hoặc phục hồi có thông báo. Không ghi đè hai nhánh. Chọn bản nào cũng có thể khôi phục bản kia. |
| T05 | Dừng lúc ghi, làm hỏng bản mới trong thư mục thử, lưu hơn 10 lần, cập nhật portable. | Luôn còn bản đọc hợp lệ, 10 bản xoay và mốc ghim còn nguyên. Không tự sinh bản lưu theo phút. |
| T06 | Chơi đơn gặp điểm cảnh. Sau đó chơi đôi, một người câu cá hoặc có quạ ở gần. | Đơn không lưu yêu cầu. Đôi chỉ chiếu một lần sau khi an toàn. Không đổi vị trí thực, người dẫn điều khiển dòng. |
| T07 | Bất đồng đáp án, một người giữ bỏ qua, rớt mạng ở câu cuối, sau đó cùng vào lại. | Không tự chọn thay, không bỏ qua một phía, không thưởng dở. Xem lại từ đầu và ghi đúng một kết quả. |
| T08 | Đoàn tụ theo thứ tự đảo, hai anh em về cách nhau nhiều ngày, đã đặt đồ mới trong phòng. | Đủ 13 con, 8 phòng, mỗi con một giường. Không mất nội thất, không nhân phòng, lối đi thông. Mỗi con chỉ một nón. |
| T09 | Thử 12 rồi 13 con khi nhà chưa nâng, làng chưa xong, boss cuối còn sống. | Chưa đủ thì khóa, đủ thì mở quyền tổ chức cưới. Không buộc cưới để tiếp tục chơi. |
| T10 | Túi đầy, đổi kiếm kèm khiên sang cung, thử đeo đèn, thay trang phục, tải lại. | Không mất vật phẩm, đúng 11 ô, không kẹt tay phụ, đồ thời trang không cộng sức mạnh. |
| T11 | Đánh quái, thua boss, tái thử rồi thắng và triệu hồi lại. Cả hai chạm cùng một phần thưởng. | Không gây sát thương người nhà, không thu thêm vật triệu hồi khi thua. Chỉ nhận điểm lần đầu một lần. Đúng mốc thang và boss. |
| T12 | Rương đầy khi hoàn tất mẻ, tháo bớt đồ sau ngủ. Cuối ngày để một món quý dưới đất. | Không mất hay nhân đôi thành phẩm. Vật quý về rương thất lạc. Đồ thường đã dọn. |
| T13 | Hai người tặng cùng một NPC, chuyển mùa, tiệm đóng việc riêng, bỏ lỡ lễ khi chơi đơn. | Giới hạn 1 lần mỗi người mỗi ngày. Không giảm tình bạn vì bận. Có biển trước cửa. Không lộ nội dung hoặc khóa truyện chính. |
| T14 | Thử cùng lúc 13 con trong nhà, làng đông người trời mưa, boss đủ đội, hai máy ở hai khu. Đảo chủ và đo lại. | Đo thời gian khung hình trung vị và p95, bộ nhớ và độ trễ thao tác. Mục tiêu thử Full HD, mức cao, 60 FPS tương đương khoảng 16,7 ms mỗi khung. Ghi số đo thật trước khi kết luận. |
| T15 | Duyệt bằng tay cầm sau đổi nút, rút tay cầm giữa cảnh, mở menu khi cầm công cụ, cắm lại. | Không mất quyền điều khiển. Biểu tượng đúng thiết bị. Không đập đá hay dùng thuốc khi thao tác túi. |
| T16 | Thử hai máy vào cùng tầng hai thời điểm, để người thứ nhất còn trong mỏ qua đêm, tải bản lưu cũ. | Cùng một phiên tầng có chung vật thể và lối xuống. Không tạo tường dưới chân người chơi. Không làm mới phần thưởng cố định. |

<a id="s24"></a>

### 03 · Những việc còn để mở

Bản vẽ và ảnh thật 13 con chưa được cung cấp. Chưa có phiên bản Godot khóa, độ lớn ô, công thức giá, thời lượng hồi chiêu, tỷ lệ rơi, trần tăng chỉ số hay ngân sách GPU đã kiểm chứng. Các tên NPC mới, nội dung lễ hội, nút thắt và điều kiện hiếm thuộc phần sáng tác sau này. Các giá trị cân bằng cần thử bằng dữ liệu mẫu trước khi đưa vào bản chính.

Khi thay đổi một quyết định, sửa mục gốc, bảng đối chiếu và ca thử liên quan. Không đánh số lại 001–240. Mục 241 là quyết định về phạm vi công việc. Phiên bản tài liệu này kết thúc trước bước tạo dự án Godot.
