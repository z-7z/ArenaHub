#!/usr/bin/env python3
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "src"
DIST = ROOT / "dist" / "ArenaGui.luau"

SHIM = """local Modules = {}
local Cache = {}

local function require(path)
	local cached = Cache[path]
	if cached ~= nil then
		return cached
	end
	local factory = Modules[path]
	if not factory then
		error("Arena Gui: module '" .. tostring(path) .. "' was not found", 2)
	end
	local result = factory()
	Cache[path] = result
	return result
end
"""


def module_name(path: pathlib.Path) -> str:
    relative = path.relative_to(SRC).with_suffix("")
    parts = list(relative.parts)
    if parts[-1] == "init":
        parts[-1] = "init"
    return ".".join(parts)


def collect_files():
    files = []
    for path in sorted(SRC.rglob("*.luau")):
        if path.name == "init.luau":
            continue
        files.append(path)
    entry = SRC / "init.luau"
    if entry.exists():
        files.append(entry)
    return files


def read_source(path: pathlib.Path) -> str:
    source = path.read_text(encoding="utf-8").strip("\n")
    lines = [line for line in source.splitlines() if line.strip()]
    if not lines or not lines[-1].lstrip().startswith("return"):
        raise SystemExit(f"module {path} must end with a return statement")
    return source


def build() -> pathlib.Path:
    files = collect_files()
    if not files:
        raise SystemExit("no source files found")
    modules = []
    for path in files:
        name = module_name(path)
        body = read_source(path)
        indented = "\n".join(("    " + line) if line.strip() else line for line in body.splitlines())
        modules.append(f'Modules["{name}"] = function()\n{indented}\nend')
    output = "\n".join(
        [
            SHIM,
            "\n".join(modules),
            "",
            'return require("init")',
            "",
        ]
    )
    DIST.parent.mkdir(parents=True, exist_ok=True)
    DIST.write_text(output, encoding="utf-8")
    return DIST


def main():
    path = build()
    size = path.stat().st_size
    print(f"built {path.relative_to(ROOT)} ({size} bytes, {len(collect_files())} modules)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
