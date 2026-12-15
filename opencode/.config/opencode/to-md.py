import glob
import os
import sys
import xml.etree.ElementTree as ET

src_root = "./arm-specs"
out_root = "./arm-specs-md"
release = "2026-09_md"
formats = {
    "reg_long_name": "**{}**\n",
    "docvar": "**{}**\n",
    "field_name": "\n### Field: {}",
    "field_msb": "- MSB: {}",
    "field_lsb": "- LSB: {}",
    "para": "{}",
    "ps": "{}",
}


def render_markdown(xml_path, name):
    root = ET.parse(xml_path).getroot()
    if root.tag not in ("register_page", "instructionsection"):
        return None

    lines = [f"# {name}\n"]
    for elem in root.iter():
        template = formats.get(elem.tag)
        if template is None:
            continue
        if elem.tag in ("reg_long_name", "docvar") and elem.get("key") != "instr-class":
            continue
        text = "".join(elem.itertext()).strip()
        if text:
            lines.append(template.format(text))

    if len(lines) <= 2:
        return None
    return "\n".join(lines) + "\n"


os.makedirs(out_root, exist_ok=True)
for xml_path in glob.iglob(f"{src_root}/*-{release}/**/*.xml", recursive=True):
    print(f"Processing {xml_path}", end="", flush=True)
    name = os.path.splitext(os.path.basename(xml_path))[0]
    try:
        markdown = render_markdown(xml_path, name)
    except (ET.ParseError, OSError) as error:
        print(" (failed)", flush=True)
        print(f"Error reading {xml_path}: {error}", file=sys.stderr)
        continue

    if markdown is None:
        print(" (skipped)")
        continue

    out_path = os.path.join(out_root, f"{name}.md")
    print(f" -> {out_path}", flush=True)
    try:
        with open(out_path, "w", encoding="utf-8") as f:
            f.write(markdown)
    except OSError as error:
        print(f"Error writing {out_path}: {error}", file=sys.stderr)

print(f"Done! Markdown files written to {out_root}")
