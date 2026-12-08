"""Fetch the pinned 21 CFR sections used by food-law-lean and record SHA-256 digests.

Usage: python tools/fetch_ecfr.py   (run from the repository root)
"""
import gzip
import hashlib
import json
import pathlib
import urllib.request

DATE = "2026-12-03"
SECTIONS = ["113.3", "114.3", "117.3", "117.5", "117.201"]
URL = "https://www.ecfr.gov/api/versioner/v1/full/{date}/title-21.xml?section={sec}"
OUT = pathlib.Path(__file__).resolve().parent.parent / "data" / "ecfr"


def fetch(sec):
    req = urllib.request.Request(
        URL.format(date=DATE, sec=sec),
        headers={"Accept-Encoding": "gzip", "User-Agent": "food-law-lean/0.1"},
    )
    with urllib.request.urlopen(req, timeout=60) as r:
        body = r.read()
        if r.headers.get("Content-Encoding") == "gzip":
            body = gzip.decompress(body)
    if b'TYPE="SECTION"' not in body:
        raise SystemExit(f"{sec}: response does not look like an eCFR section")
    return body


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    manifest = {"source": "eCFR versioner API", "title": 21, "date": DATE, "sections": {}}
    for sec in SECTIONS:
        body = fetch(sec)
        path = OUT / f"{sec}.xml"
        path.write_bytes(body)
        digest = hashlib.sha256(body).hexdigest()
        manifest["sections"][sec] = {
            "file": path.name,
            "url": URL.format(date=DATE, sec=sec),
            "bytes": len(body),
            "sha256": digest,
        }
        print(f"{sec}: {len(body)} bytes sha256={digest}")
    (OUT / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
