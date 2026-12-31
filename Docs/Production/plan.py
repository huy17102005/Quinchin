"""Offline design index. No access to game state, accounts or the network."""
from pathlib import Path
from collections import Counter
from hashlib import sha256
import re, sys
D = Path(__file__).resolve().parent
def read(name):
    return (D/name).read_text(encoding="utf-8-sig")
def require(ok,msg):
    if not ok:
        raise ValueError(msg)
def cells(line):
    return [v.strip() for v in line.strip("|").split("|")]
def table(title,head,items):
    return "\n".join(["## "+title,"","| "+" | ".join(head)+" |","|"+"---|"*len(head)]+["| "+" | ".join(row)+" |" for row in items]+["",""])
work = [row.split("\t") for row in read("work.tsv").splitlines() if row]
owner = {}
jobs = {}
for code,m,ids,title,test in work:
    require(code not in jobs and re.fullmatch("[ABC][0-9]{2}",code) and m in "012345678" and test,code)
    jobs[code]=(m,title,test)
    if ids == "-": continue
    for part in ids.split(","):
        ends = list(map(int,part.split("-")))
        for n in range(ends[0],ends[-1]+1):
            require(n not in owner, f"Duplicate {n}")
            owner[n] = code
require(set(owner)==set(range(1,262)),str(set(range(1,262))^set(owner)))
def generate():
    original = D.parents[1]/"Quinchin_240.md"
    require(sha256(original.read_bytes()).hexdigest()=="237b3340a05b4f675e9b1e666e967894a3c55952629dcb83b42b67bd1c23ca86","Original 240 changed. Review before regenerating")
    s = original.read_text(encoding="utf8")
    # Preserve every literal character of the source text.
    rows = re.findall(r"^\*\*(\d{3}) · (.*?)\*\*\s*\x60(M\d)\x60[ \t]*\n([^\n]+)",s,re.M)
    require(len(rows)==240,"missing source")
    rows += [(i,t,m,v) for i,m,t,v in (l.split("\t") for l in read("supplement.tsv").splitlines())]
    rows.sort()
    require([int(i) for i,*_ in rows]==list(range(1,262)),"IDs")
    out="# Vùng đất Quinchin · 261 quyết định\n\nBản điều phối 1.0 · 31/12/2026. Mã 001–240 giữ nguyên nội dung gốc. 241–261 là bổ sung đã chốt trong chat. Mốc ở phần bổ sung là nơi bắt đầu áp dụng, không thêm ID vào sổ qc. Cột Gói chỉ người chủ trì. A = acc 1, B = acc 2, C = acc 3. Xem README.md để xử lý các điểm giao nhau.\n\n"
    for start in range(1,262,30):
        block=rows[start-1:start+29]
        out+=table(block[0][0]+"–"+block[-1][0],["ID","Mốc","Gói","Chủ đề","Quyết định"],[(i,m,owner[int(i)],t,v) for i,t,m,v in block])
    for title,pat in [("Hồ sơ gia đình · hướng nghề là đề xuất",r"^\| \d\d \|"),("Mốc nghiệm thu gốc",r"^\| M\d • "),("Ca thử gốc",r"^\| T\d\d \|")]:
        lines=[line for line in s.splitlines() if re.match(pat,line)]
        first=s.splitlines().index(lines[0])
        out+="## "+title+"\n\n"+"\n".join(s.splitlines()[first-2:first]+lines)+"\n\n"
    return out
def check(out):
    lines=[cells(l) for l in out.splitlines() if re.match(r"^\| \d{3} \|",l)]
    require(len(lines)==261,"count")
    for n,(i,m,code,t,v) in enumerate(lines,1):
        require(int(i)==n and code==owner[n] and m=="M"+jobs[code][0] and t and v, str((i,m,code)))
    for pattern,count in [(r"^\| T\d\d \|",16),(r"^\| \d\d \|",13),(r"^\| M\d • ",9)]:
        require(len(re.findall(pattern,out,re.M))==count,pattern)
    return lines
if __name__ == "__main__":
    arg=sys.argv[1].upper() if len(sys.argv)>1 else "CHECK"
    if arg in ("BUILD","VERIFY"):
        out=generate()
        check(out)
        if arg=="BUILD":
            (D/"Quinchin_261.md").write_text(out,encoding="utf8",newline="\n")
        require(out==read("Quinchin_261.md"),"source mismatch")
    out=read("Quinchin_261.md")
    lines=check(out)
    if arg in ("BUILD","VERIFY","CHECK"):
        print("PASS",len(lines),"decisions",len(jobs),"packages, 13 profiles, 9 stages, 16 tests",dict(Counter(c[0] for c in owner.values())))
    elif arg in jobs or arg in ["A","B","C"]:
        for code,m,ids,title,test in work:
            if code.startswith(arg):
                print(code,"M"+m,title,"|",ids,"|",test)
                if arg==code:
                    for row in lines:
                        if row[2]==code: print(row[0],row[3],row[4])
    elif arg.isdigit() and 1<=int(arg)<=261:
        print(*lines[int(arg)-1])
    else:
        raise SystemExit("Use A, B, C, B01, 243 or check")
