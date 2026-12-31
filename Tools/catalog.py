"""Derive the acceptance matrix directly from the approved design."""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
STAGES = ['P0'] + ['M'+str(i) for i in range(9)]
# First milestone where the full scenario can be tested. Replay all at M8.
CASES = [1, 2, 2, 1, 1, 5, 3, 7, 7, 4, 4, 5, 7, 8, 0, 4]
P0 = [
    ("Giữ nguyên bản M0", "Đối chiếu cây Git với mốc baseline-m0."),
    ("Danh sách công việc", "Đủ 240 mã quyết định và 16 ca nghiệm thu."),
    ("Tiếp tục công việc", "Phiên mới đọc đúng việc dở, chỉ một phiên được viết."),
    ("Kiểm thử và Git", "Chặn kết quả lỗi, khôi phục độc lập và kiểm tra lại."),
    ("Chi phí và phạm vi", "Chặn khi chưa rõ chi phí, khi tạm dừng và khi chờ duyệt.")
]

def catalog():
    text = (ROOT / 'Quinchin_240.md').read_text(encoding='utf-8-sig')
    stage_rows = [line.strip('|').split('|') for line in text.splitlines()
                  if re.match(r'^\| M\d • ', line)]
    if len(stage_rows) != 9:
        raise ValueError("Lộ trình cần đủ M0–M8")
    rows = []
    def add(stage, code, name, test, kind='auto'):
        rows.append(dict(stage=stage, id=code, title=name.strip(),
                         acceptance=test.strip(), kind=kind))
    for i, (name, test) in enumerate(P0, 1):
        add('P0', f'P0-{i:03}', name, test, 'system')
    decisions = re.findall(r'^\*\*(\d{3}) · (.+?)\*\*\s*`(M\d)`[ \t]*\n([^\n]+)', text, re.M)
    scenarios = [list(map(str.strip, line.strip('|').split('|'))) for line in text.splitlines()
                 if re.match(r'^\| T\d\d \|', line)]
    if [int(d[0]) for d in decisions] != list(range(1,241)):
        raise ValueError('Thiếu hoặc trùng quyết định')
    if [s[0] for s in scenarios] != [f'T{i:02}' for i in range(1,17)]:
        raise ValueError('Thiếu hoặc trùng ca thử')
    for n, stage_row in enumerate(stage_rows):
        stage = 'M'+str(n)
        if not stage_row[0].strip().startswith(stage+' '):
            raise ValueError('Sai thứ tự mốc')
        for code, title, owner, test in decisions:
            if stage == owner:
                add(stage, stage+'-'+code, title, test)
        for index, (code, action, result) in enumerate(scenarios):
            if CASES[index] == n:
                add(stage, code, action, result, 'mixed')
        add(stage, stage+'-BUILD', 'Bản Windows và kiểm thử hồi quy', stage_row[3])
        add(stage, stage+'-PLAY', 'Chơi thử trên hai máy và duyệt hình ảnh',
            'Huy xác nhận bản chạy, ảnh, hiệu năng và các thao tác phần cứng liên quan. '+stage_row[3].strip(), 'human')
    if len(rows)!=279 or len({r['id'] for r in rows})!=279:
        raise ValueError("Ma trận không hợp lệ")
    return rows
