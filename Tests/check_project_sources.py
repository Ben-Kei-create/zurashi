"""Verify every Swift file is compiled by both checked-in app projects."""
from pathlib import Path
import json
import re

root = Path(__file__).resolve().parents[1]
expected = {str(p.relative_to(root / "zurashi")) for p in (root / "zurashi").rglob("*.swift")}

# The newer Xcode project uses a synchronized source folder.
# Its JSON-like format allows trailing commas, unlike strict JSON.
normal = (root / "zurashi.xcodeproj/project.xcproj").read_text()
project = json.loads(re.sub(r",(?=\s*[}\]])", "", normal))
folders = [f for f in project["files"] if f.get("kind") == "folder" and f.get("path") == "zurashi" and "zurashi" in f.get("target-membership", [])]
if len(folders) != 1:
    raise SystemExit("Normal target no longer includes the synchronized Swift source folder")

# Ads uses explicit OpenStep project references. Match top-level objects
# (not nested build settings) and resolve source phase IDs to file paths.
ads = (root / "ZurashiAds.xcodeproj/project.pbxproj").read_text()
objects = dict(re.findall(r"^\t\t([0-9A-F]{24}) = \{\n(.*?)^\t\t\};", ads, re.M | re.S))
refs = {}
build_files = {}
phases = []
for key, body in objects.items():
    if 'isa = "PBXFileReference";' in body:
        match = re.search(r'path = "([^"]+\.swift)";', body)
        if match:
            refs[key] = match.group(1)
    elif 'isa = "PBXBuildFile";' in body:
        match = re.search(r'fileRef = ([0-9A-F]{24});', body)
        if match:
            build_files[key] = match.group(1)
    elif 'isa = "PBXSourcesBuildPhase";' in body:
        match = re.search(r"files = \((.*?)\);", body, re.S)
        if not match:
            raise SystemExit("Missing source phase files")
        phases.append(re.findall(r"[0-9A-F]{24}", match.group(1)))
if len(phases) != 1:
    raise SystemExit("Expected one Ads source phase")
actual = [refs[build_files[key]] for key in phases[0] if key in build_files and build_files[key] in refs]
missing = expected - set(actual)
stale = set(actual) - expected
if missing or stale or len(actual) != len(set(actual)):
    raise SystemExit(f"Ads source membership mismatch: missing={sorted(missing)} stale={sorted(stale)} duplicates={len(actual)-len(set(actual))}")
print(f"Both Xcode targets include all {len(expected)} Swift sources")

# Every charm, including undiscovered secret rewards, needs distinct artwork.
catalog = (root / "zurashi/Game.swift").read_text()
ids = re.findall(r'\.init\(id:"(charm\.[^"]+)"', catalog)
icons = set()
for reward in ids:
    folder = root / "zurashi/Assets.xcassets" / (reward.replace(".", "-") + ".imageset")
    images = json.loads((folder / "Contents.json").read_text())["images"]
    png = (folder / next(img["filename"] for img in images if img.get("filename"))).read_bytes()
    if png[:8] != b"\x89PNG\r\n\x1a\n" or png[25] != 6 or png in icons:
        raise SystemExit(f"Expected unique RGBA artwork for {reward}")
    icons.add(png)
if not icons:
    raise SystemExit("Missing charm catalog")
print(f"Verified {len(icons)} charm icons")

# Each saved theme ID must resolve to the same full-bleed paper in play and previews.
themes = re.findall(r'\.init\(id:"background\.([^"]+)"', catalog)
papers = set()
for theme in themes:
    folder = root / "zurashi/Assets.xcassets" / (theme.replace(".", "-") + "-wall.imageset")
    images = json.loads((folder / "Contents.json").read_text())["images"]
    paper = (folder / next(img["filename"] for img in images if img.get("filename"))).read_bytes()
    if not paper.startswith(b"\xff\xd8") or paper in papers:
        raise SystemExit(f"Expected a distinct JPEG for {theme}")
    papers.add(paper)
if "original" not in themes:
    raise SystemExit("Missing default background")
print(f"Verified {len(papers)} battle backgrounds")
