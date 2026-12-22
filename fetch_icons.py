import json, os, struct, time, urllib.parse, urllib.request

ICONS = {
    "tux":       ["Tux.svg", "Tux_Flat_Look.svg"],
    "beastie":   ["Daemon-phk.svg", "BSD_Daemon.svg", "FreeBSD_logo.svg"],
    "puffy":     ["OpenBSD_Logo_-_High_Res_SVG.svg", "OpenBSD_Logo.svg", "Puffy.png"],
    "arch":      ["Archlinux-icon-crystal-64.svg", "Arch_Linux_icon.svg", "Archlinux-logo-standard-version.svg"],
    "voidLinux": ["Void_Linux_logo.svg"],
    "debian":    ["Debian-OpenLogo.svg", "Openlogo-debianV2.svg"],
    "nixos":     ["Nix_snowflake.svg", "Nix_snowflake_colours.svg"],
    "gentoo":    ["Gentoo_Linux_logo_matte.svg", "Gentoo_logo_mark.svg"],
    "fedora":    ["Fedora_icon_(2021).svg", "Fedora_icon.svg", "Fedora-logo.svg"],
}

HEADERS = {"User-Agent": "IslandPetIconFetcher/1.0 (https://github.com/iusedevuanbtw/island-pet)"}
ASSETS_DIR = "Shared/Assets.xcassets"

os.makedirs(ASSETS_DIR, exist_ok=True)
with open(os.path.join(ASSETS_DIR, "Contents.json"), "w") as f:
    json.dump({"info": {"author": "xcode", "version": 1}}, f, indent=2)

def fetch_url(url):
    req = urllib.request.Request(url, headers=HEADERS)
    with urllib.request.urlopen(req, timeout=20) as r:
        return r.read()

def save_imageset(name, data):
    iset = os.path.join(ASSETS_DIR, f"{name}.imageset")
    os.makedirs(iset, exist_ok=True)
    with open(os.path.join(iset, f"{name}.png"), "wb") as f:
        f.write(data)
    with open(os.path.join(iset, "Contents.json"), "w") as f:
        json.dump({
            "images": [{"filename": f"{name}.png", "idiom": "universal", "scale": "1x"}],
            "info": {"author": "xcode", "version": 1},
        }, f, indent=2)

def get_commons_png(candidates):
    for title in candidates:
        api = (
            "https://commons.wikimedia.org/w/api.php?action=query&format=json"
            f"&titles=File:{urllib.parse.quote(title)}&prop=imageinfo&iiprop=url&iiurlwidth=256"
        )
        try:
            payload = json.loads(fetch_url(api))
            pages = payload.get("query", {}).get("pages", {})
            for page in pages.values():
                info = (page.get("imageinfo") or [{}])[0]
                img_url = info.get("thumburl") or info.get("url")
                if not img_url:
                    continue
                data = fetch_url(img_url)
                if data[:8] == b"\x89PNG\r\n\x1a\n":
                    return data, title
        except Exception:
            pass
        time.sleep(0.3)
    return None, None

for name, candidates in ICONS.items():
    local_path = os.path.join("raw-icons", f"{name}.png")
    if os.path.exists(local_path):
        data = open(local_path, "rb").read()
        src = "raw-icons"
    else:
        data, src = get_commons_png(candidates)

    if data and data[:8] == b"\x89PNG\r\n\x1a\n":
        w, h = struct.unpack(">II", data[16:24])
        warn = "  [!] ЖИРНЫЙ PNG, ужми до <=256px!" if max(w, h) > 512 else ""
        save_imageset(name, data)
        print(f"[OK]   {name:<10} {w}x{h}  {len(data)//1024}KB  ({src}){warn}")
    else:
        print(f"[MISS] {name:<10} — закинь PNG руками в raw-icons/{name}.png и прогони ещё раз")
