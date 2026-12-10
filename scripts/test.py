"""Run pure Luau gameplay tests with minimal deterministic Roblox API stand-ins."""
from pathlib import Path
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parents[1]
src = root / "src/shared"
prelude = """
local Color3 = {}
function Color3.fromRGB(r,g,b) return {r,g,b} end
function Color3.fromHSV(h,s,v) return {h,s,v} end
local Random = {}
function Random.new(seed)
 local state = (seed or 1) % 2147483647
 if state <= 0 then state = 1 end
 local obj = {}
 function obj:NextInteger(lo,hi)
  state = (state*16807) % 2147483647
  return lo + state % (hi-lo+1)
 end
 return obj
end
"""
def module(name, alias, replace=None):
    text = (src / (name + ".luau")).read_text(encoding="utf-8")
    if replace:
        old, new = replace
        assert old in text
        text = text.replace(old, new)
    return f"\nlocal {alias} = (function()\n{text}\nend)()\n"
test = (root / "tests/StudioTests.server.luau").read_text(encoding="utf-8")
test = test[test.index("local weights=0"):]
code = prelude + module("Config","C") + module("Maze","M") + module("Economy","E",('local C=require(script.Parent.Config)', 'local C=C')) + test
with tempfile.TemporaryDirectory() as tmp:
    target = Path(tmp) / "tests.luau"
    target.write_text(code, encoding="utf-8")
    subprocess.run([sys.argv[1] if len(sys.argv)>1 else "luau", str(target)], check=True)
