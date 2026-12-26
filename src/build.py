"""把 src 裡的檔案組合成 index.html。用法：python3 src/build.py"""
from pathlib import Path

SRC = Path(__file__).resolve().parent
read = lambda name: (SRC / name).read_text(encoding="utf-8")

code = "".join(read(n) for n in ("core.js", "battle.js", "menu.js", "story.js"))
data = "const DATA=" + read("data.json").strip().replace("<", "\\u003c") + ";"
page = read("page.html").replace("/*DATA*/", data).replace("/*CODE*/", "{\n" + code + "\n}")
(SRC.parent / "index.html").write_text(page, encoding="utf-8")
print("index.html 已更新")
