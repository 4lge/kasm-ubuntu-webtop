import os
import re
import json
import urllib.request

DOCKERFILE = "Dockerfile"
GITHUB_TOKEN = os.environ.get("GITHUB_TOKEN", "")


def fetch(url, is_json=False):
    req = urllib.request.Request(url, headers={"User-Agent": "Dockerfile-Updater"})
    if GITHUB_TOKEN and "api.github.com" in url:
        req.add_header("Authorization", f"Bearer {GITHUB_TOKEN}")
    with urllib.request.urlopen(req, timeout=20) as resp:
        data = resp.read().decode("utf-8", errors="ignore")
        return json.loads(data) if is_json else data


def get_github_asset_path(repo, regex_pattern):
    data = fetch(f"https://api.github.com/repos/{repo}/releases/latest", is_json=True)
    for asset in data.get("assets", []):
        url = asset["browser_download_url"]
        if re.search(regex_pattern, url):
            return url.split("https://github.com/", 1)[1]
    return None


def get_updates():
    updates = {}

    # 1. GitHub Releases
    gh_targets = {
        "QUARTO_PATH": ("quarto-dev/quarto-cli", r"quarto-[\d]+.[]-linux-amd64\.deb$"),
        "CURA_PATH": ("Ultimaker/Cura", r"UltiMaker-Cura-[\d]+.]+-linux-X64\.AppImage$"),
        "FREECAD_PATH": ("FreeCAD/FreeCAD", r"FreeCAD_[\d.]+-Linux-x86_64.*\.AppImage$"),
        "HELIUM_PATH": ("imputnet/helium-linux", r"helium-bin_[\d]+.[]-\d+_amd64\.deb$"),
    }
    for var, (repo, pattern) in gh_targets.items():
        try:
            path = get_github_asset_path(repo, pattern)
            if path:
                updates[var] = path
        except Exception as e:
            print(f"Warnung bei {var}: {e}")

    # 2. RStudio (Posit Download-Seite)
    try:
        html = fetch("https://docs.posit.co/ide/user/download.html")
        m = re.search(r"download1\.rstudio\.org/(electron/jammy/amd64/rstudio-[\d.-]+-amd64\.deb)", html, re.IGNORECASE)
        if m:
            updates["RSTUDIO_PATH"] = m.group(1)
    except Exception as e:
        print(f"Warnung bei RSTUDIO_PATH: {e}")

    # 3. Vivaldi (Archiv-Seite mit allen Debian-Paketen)
    try:
        html = fetch("https://vivaldi.com/de/download/archive/?platform=linux")
        m = re.search(r"(vivaldi-stable_[\d.-]+_amd64\.deb)", html)
        if m:
            updates["VIVALDI_PATH"] = f"stable/{m.group(1)}"
    except Exception as e:
        print(f"Warnung bei VIVALDI_PATH: {e}")

    # 4. KiCad (Offizielle Linux-Download-Seite)
    try:
        html = fetch("https://www.kicad.org/download/linux/")
        m = re.search(r"downloads\.kicad\.org/(kicad/linux/explore/stable/download/kicad-[\d.]+-x86_64\.AppImage\.tar)", html)
        if m:
            updates["KICAD_PATH"] = m.group(1)
    except Exception as e:
        print(f"Warnung bei KICAD_PATH: {e}")

    return updates


def main():
    with open(DOCKERFILE, "r", encoding="utf-8") as f:
        content = f.read()

    updates = get_updates()
    new_content = content

    for var, new_path in updates.items():
        pattern = rf'^(ARG {var}=")([^"]+)(")'
        replacement = rf'\g<1>{new_path}\g<3>'
        new_content, count = re.subn(pattern, replacement, new_content, flags=re.MULTILINE)
        if count:
            print(f"Geprüft: {var} -> {new_path}")

    if new_content != content:
        with open(DOCKERFILE, "w", encoding="utf-8") as f:
            f.write(new_content)
        print("Dockerfile wurde aktualisiert.")
    else:
        print("Keine neuen Versionen gefunden.")


if __name__ == "__main__":
    main()
