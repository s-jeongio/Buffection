"""Run from the source directory with Python 3 and texlua installed."""
from pathlib import Path
import re, struct, subprocess, sys, zipfile

dev = Path(__file__).resolve().parent
root = dev.parent
addon = root / "Buffection"
toc = (addon / "Buffection_Forever.toc").read_text(encoding="utf-8")
version = re.search(r"## Version: ([^\s]+)", toc).group(1)
assert "## Interface: 16001" in toc and "## SavedVariables: BuffectionDB" in toc
manifest = [line.strip() for line in toc.splitlines() if line.endswith(".lua")]
assert sorted(manifest) == sorted(p.name for p in addon.glob("*.lua"))
for module in ("Pages.lua", "Buffection.lua"):
    assert version.split("-")[0] in (addon / module).read_text(encoding="utf-8")
media = addon / "Media"
for f in media.glob("*.tga"):
    data = f.read_bytes()
    w, h = struct.unpack_from("<HH", data, 12)
    assert w and h and not w & (w-1) and not h & (h-1), f
    assert data[2]==2 and data[16]==32 and len(data)==18+w*h*4, f
for prefix, total in [("Rank",10), ("Award",25)]:
    for i in range(1,total+1):
        assert (media / f"{prefix}{i}.tga").is_file()
for font in ("CormorantGaramond_700Bold.ttf", "DMSans_400Regular.ttf", "CormorantGaramond_400Regular.ttf", "dm-sans-OFL.txt", "cormorant-garamond-OFL.txt"):
    assert (media / font).is_file()
if len(sys.argv)>1:
    files={p.relative_to(root).as_posix():p for p in addon.rglob("*") if p.is_file()}
    with zipfile.ZipFile(sys.argv[1]) as z:
        assert not z.testzip()
        names=[n for n in z.namelist() if not n.endswith("/")]
        assert sorted(names)==sorted(files)
        for name, path in files.items():
            assert z.read(name)==path.read_bytes(), name
    print("Installation ZIP matches source")
checks=0
for suite in ["test.lua","test-back.lua","test-journal.lua"]:
    result=subprocess.run(["texlua",str(dev / suite)],cwd=root,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
    print(result.stdout,end="")
    result.check_returncode()
    checks+=result.stdout.count("PASS:")
print(f"{version} | {checks} simulated test groups passed | {len(list(media.glob('*.tga')))} textures checked")
