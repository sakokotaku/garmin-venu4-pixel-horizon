"""
Capture all 20 watchface canvases from preview/*.html via headless browser,
verify non-blank rendering, composite into 480x480 transparent-corner circular
bezels, and export PNGs to docs/screenshots/.
"""

import base64
import functools
import http.server
import io
import socketserver
import threading
import time
from pathlib import Path
from PIL import Image, ImageDraw
from selenium import webdriver
from selenium.webdriver.chrome.options import Options as ChromeOptions
from selenium.webdriver.edge.options import Options as EdgeOptions

ROOT = Path(__file__).resolve().parent.parent
PREVIEW_DIR = ROOT / "preview"
OUT_DIR = ROOT / "docs" / "screenshots"

PAGES = [
    ("index.html", "index", 4),
    ("pixel-soul.html", "pixel-soul", 4),
    ("bold.html", "bold", 6),
    ("textflow.html", "textflow", 6),
]


class QuietHandler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, format, *args):
        pass


def start_preview_server():
    handler = functools.partial(QuietHandler, directory=str(PREVIEW_DIR))
    httpd = socketserver.TCPServer(("127.0.0.1", 0), handler)
    port = httpd.server_address[1]
    thread = threading.Thread(target=httpd.serve_forever, daemon=True)
    thread.start()
    return httpd, port


def create_driver():
    chrome_opts = ChromeOptions()
    chrome_opts.add_argument("--headless=new")
    chrome_opts.add_argument("--window-size=1400,2400")
    chrome_opts.add_argument("--disable-gpu")
    chrome_opts.add_argument("--no-sandbox")
    chrome_opts.add_argument("--log-level=3")
    try:
        return webdriver.Chrome(options=chrome_opts)
    except Exception as chrome_err:
        print(f"Chrome fallback -> Edge ({chrome_err})")
        edge_opts = EdgeOptions()
        edge_opts.add_argument("--headless=new")
        edge_opts.add_argument("--window-size=1400,2400")
        edge_opts.add_argument("--disable-gpu")
        edge_opts.add_argument("--no-sandbox")
        edge_opts.add_argument("--log-level=3")
        return webdriver.Edge(options=edge_opts)


def build_circular_frame(canvas_img: Image.Image) -> Image.Image:
    """Composite a 454x454 watchface canvas into a 480x480 transparent-corner bezel."""
    face = canvas_img.convert("RGBA")
    if face.size != (454, 454):
        face = face.resize((454, 454), Image.Resampling.LANCZOS)

    # Verify non-blank watchface pixels inside 454x454 circle
    rgb = face.convert("RGB")
    px = rgb.load()
    non_black = 0
    total = 0
    cx = cy = 227
    r2 = 227 * 227
    for y in range(0, 454, 2):
        dy = y - cy
        for x in range(0, 454, 2):
            dx = x - cx
            if dx * dx + dy * dy <= r2:
                total += 1
                r, g, b = px[x, y]
                if r + g + b > 24:
                    non_black += 1
    ratio = non_black / max(total, 1)
    if ratio < 0.005:
        raise RuntimeError(f"Watchface rendered nearly blank (non-black ratio={ratio:.4f})")

    # Render bezel at 2x (960x960) then downsample for silky anti-aliased edges
    hi = 960
    bezel = Image.new("RGBA", (hi, hi), (0, 0, 0, 0))
    d = ImageDraw.Draw(bezel)
    d.ellipse([0, 0, hi - 1, hi - 1], fill=(36, 40, 51, 255))
    d.ellipse([10, 10, hi - 11, hi - 11], fill=(18, 21, 28, 255))
    d.ellipse([22, 22, hi - 23, hi - 23], fill=(0, 0, 0, 255))
    out = bezel.resize((480, 480), Image.Resampling.LANCZOS)

    # Circularly mask 454x454 watchface and paste at (13, 13)
    mask_hi = Image.new("L", (908, 908), 0)
    ImageDraw.Draw(mask_hi).ellipse([0, 0, 907, 907], fill=255)
    mask = mask_hi.resize((454, 454), Image.Resampling.LANCZOS)
    out.paste(face, (13, 13), mask)
    return out


def main():
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    httpd, port = start_preview_server()
    driver = create_driver()
    saved = []

    try:
        for filename, prefix, expected_count in PAGES:
            url = f"http://127.0.0.1:{port}/{filename}"
            driver.get(url)

            # Wait for expected canvases + web fonts ready
            deadline = time.time() + 15
            while time.time() < deadline:
                ready = driver.execute_script(
                    "return document.querySelectorAll('.gallery canvas').length >= arguments[0];",
                    expected_count,
                )
                if ready:
                    break
                time.sleep(0.2)

            driver.execute_async_script(
                "var cb = arguments[arguments.length - 1];"
                "if (document.fonts && document.fonts.ready) { document.fonts.ready.then(function(){ cb(true); }); }"
                "else { cb(true); }"
            )
            time.sleep(1.2)

            data_urls = driver.execute_script(
                "return Array.from(document.querySelectorAll('.gallery canvas')).map(c => c.toDataURL('image/png'));"
            )
            if len(data_urls) != expected_count:
                raise RuntimeError(f"{filename}: expected {expected_count} canvases, got {len(data_urls)}")

            for idx, durl in enumerate(data_urls, start=1):
                _, b64 = durl.split(",", 1)
                raw = Image.open(io.BytesIO(base64.b64decode(b64)))
                framed = build_circular_frame(raw)
                out_path = OUT_DIR / f"{prefix}-{idx:02d}.png"
                framed.save(out_path, format="PNG", optimize=True)
                saved.append(out_path)
                print(f"SAVED {out_path.name}: {framed.size[0]}x{framed.size[1]}, {out_path.stat().st_size} bytes")
    finally:
        driver.quit()
        httpd.shutdown()

    print(f"TOTAL_SCREENSHOTS={len(saved)}")


if __name__ == "__main__":
    main()
