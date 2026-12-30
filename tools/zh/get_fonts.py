# 下载 bake.py 要用的字体到 tools/zh/fonts：缝合像素字体（npm 上的 fontsource 包）和思源黑体（Noto CJK 仓库）
# 两者都是 SIL OFL 1.1。需要 pip install fonttools brotli pillow
import io, os, tarfile, urllib.request
from fontTools.ttLib import TTFont
F = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'fonts')
V = '6.0.0'
def get(url):
    print(url)
    with urllib.request.urlopen(url) as r: return r.read()
for n in (10, 12):
    name = f'fusion-pixel-{n}px-proportional-sc'
    t = tarfile.open(fileobj=io.BytesIO(get(f'https://registry.npmjs.org/@fontsource/{name}/-/{name}-{V}.tgz')))
    for part in ('extra', 'greek'):
        out = os.path.join(F, f'p{n}', 'package', 'files', f'{name}-{part}-400-normal.woff2')
        os.makedirs(os.path.dirname(out), exist_ok=True)
        with open(out, 'wb') as f: f.write(t.extractfile(f'package/files/{name}-{part}-400-normal.woff2').read())
    font = TTFont(os.path.join(F, f'p{n}', 'package', 'files', f'{name}-extra-400-normal.woff2'))
    font.flavor = None
    font.save(os.path.join(F, f'fp{n}.ttf'))
out = os.path.join(F, 'nc', 'Sans', 'SubsetOTF', 'SC', 'NotoSansSC-Medium.otf')
os.makedirs(os.path.dirname(out), exist_ok=True)
with open(out, 'wb') as f: f.write(get('https://raw.githubusercontent.com/notofonts/noto-cjk/main/Sans/SubsetOTF/SC/NotoSansSC-Medium.otf'))
print('ok')
