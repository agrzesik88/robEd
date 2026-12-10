"""Build a text Roblox place without external dependencies."""
from pathlib import Path
import xml.etree.ElementTree as ET
import argparse

ROOT = Path(__file__).resolve().parents[1]
def build(output):
    root = ET.Element("roblox", {"version": "4", "xmlns:xmime": "http://www.w3.org/2005/05/xmlmime", "xmlns:xsi": "http://www.w3.org/2001/XMLSchema-instance"})
    ET.SubElement(root, "External").text = "null"
    ET.SubElement(root, "External").text = "nil"
    counter = 0
    def item(parent, cls, name, source=None):
        nonlocal counter
        counter += 1
        node = ET.SubElement(parent, "Item", {"class": cls, "referent": f"RBX{counter:032X}"})
        props = ET.SubElement(node, "Properties")
        ET.SubElement(props, "string", {"name": "Name"}).text = name
        if source is not None:
            if cls != "ModuleScript":
                ET.SubElement(props, "bool", {"name": "Disabled"}).text = "false"
            ET.SubElement(props, "ProtectedString", {"name": "Source"}).text = source
        return node
    def scripts(parent, directory):
        for f in sorted(directory.glob("*.luau")):
            name = f.stem
            cls = "ModuleScript"
            if name.endswith(".server"):
                cls, name = "Script", name[:-7]
            elif name.endswith(".client"):
                cls, name = "LocalScript", name[:-7]
            item(parent, cls, name, f.read_text(encoding="utf-8"))
    item(root, "Workspace", "Workspace")
    item(root, "Lighting", "Lighting")
    replicated = item(root, "ReplicatedStorage", "ReplicatedStorage")
    scripts(item(replicated, "Folder", "NeonShared"), ROOT / "src/shared")
    server = item(root, "ServerScriptService", "ServerScriptService")
    scripts(item(server, "Folder", "NeonServer"), ROOT / "src/server")
    starter = item(root, "StarterPlayer", "StarterPlayer")
    scripts(item(item(starter, "StarterPlayerScripts", "StarterPlayerScripts"), "Folder", "NeonClient"), ROOT / "src/client")
    item(root, "StarterGui", "StarterGui")
    ET.indent(root)
    output.parent.mkdir(parents=True, exist_ok=True)
    ET.ElementTree(root).write(output, encoding="utf-8", xml_declaration=True)
    parsed = ET.parse(output)
    sources = parsed.findall(".//ProtectedString")
    expected = list((ROOT / "src").rglob("*.luau"))
    assert len(sources) == len(expected), (len(sources),len(expected))
    assert sorted(s.text for s in sources) == sorted(p.read_text(encoding="utf-8") for p in expected)
    print(f"Built {output} ({len(sources)} scripts; XML round-trip verified)")

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", type=Path, default=ROOT / "dist/NeonMaze.rbxlx")
    build(parser.parse_args().output)
