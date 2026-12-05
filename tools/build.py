import pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
ORDER = ["Theme", "State", "Utils", "Icons", "Widgets", "Pages", "Tabs", "Window"]


def chunk(name, source):
    return f'["{name}"] = function(script, require)\n{source.rstrip()}\nend,'


def main():
    chunks = {}
    for name in ORDER:
        chunks[name] = (ROOT / "Modules" / f"{name}.luau").read_text(encoding="utf-8")
    chunks["Main"] = (ROOT / "Main.lua").read_text(encoding="utf-8")

    lines = []
    lines.append("local __cache = {}")
    lines.append("local __chunks = {")
    for name in ORDER + ["Main"]:
        lines.append(chunk(name, chunks[name]))
    lines.append("}")
    lines.append("local function __folder(name, children)")
    lines.append("\tlocal f = { Name = name, _children = children }")
    lines.append("\tfunction f.WaitForChild(self, childName)")
    lines.append("\t\treturn self._children[childName]")
    lines.append("\tend")
    lines.append("\treturn f")
    lines.append("end")
    lines.append('local __modulesFolder = __folder("Modules", {})')
    lines.append('local __libFolder = __folder("TabsBarGUI", { Modules = __modulesFolder })')
    lines.append('local __instances = { Main = { Name = "Main", Parent = __libFolder } }')
    lines.append("__libFolder._children.Main = __instances.Main")
    lines.append('for _, name in ipairs({ "Theme", "State", "Utils", "Icons", "Widgets", "Pages", "Tabs", "Window" }) do')
    lines.append("\tlocal inst = { Name = name, Parent = __modulesFolder }")
    lines.append("\t__instances[name] = inst")
    lines.append("\t__modulesFolder._children[name] = inst")
    lines.append("end")
    lines.append("local function __require(inst)")
    lines.append("\tlocal name = inst.Name")
    lines.append("\tif __cache[name] then")
    lines.append("\t\treturn __cache[name]")
    lines.append("\tend")
    lines.append("\tlocal result = __chunks[name](inst, __require)")
    lines.append("\t__cache[name] = result")
    lines.append("\treturn result")
    lines.append("end")
    lines.append("return __require(__instances.Main)")

    out = "\n".join(lines) + "\n"
    (ROOT / "TabsBarGUI.lua").write_text(out, encoding="utf-8")
    print("TabsBarGUI.lua written:", len(out), "bytes")


if __name__ == "__main__":
    main()
