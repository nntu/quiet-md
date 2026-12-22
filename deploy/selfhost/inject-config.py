from pathlib import Path
import sys

page = Path(sys.argv[1])
html = page.read_text()
marker = "</head>"
if marker not in html:
    raise SystemExit(f"{page}: missing </head>")
html = html.replace(marker, '<script src="/selfhost-config.js"></script></head>', 1)
html = html.replace('href="https://quiet.md/icon.png"', 'href="/icon.png"')
page.write_text(html)
