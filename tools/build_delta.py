from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "src" / "ReplicatedStorage" / "LunorHub"
OUTPUT = ROOT / "LunorHub.delta.lua"

MODULES = {
    "Theme": "Theme.luau",
    "Icons": "Icons.luau",
    "Templates": "Templates.luau",
    "Model": "Model.luau",
    "SyntaxHighlighter": "SyntaxHighlighter.luau",
    "Systems.FileManager": "Systems/FileManager.luau",
    "Systems.ProjectManager": "Systems/ProjectManager.luau",
    "Systems.ImportExport": "Systems/ImportExport.luau",
    "Systems.LocalRuntime": "Systems/LocalRuntime.luau",
    "UI.Components": "UI/Components.luau",
    "UI.Dialogs": "UI/Dialogs.luau",
    "UI.PremiumCard": "UI/PremiumCard.luau",
    "UI.Sidebar": "UI/Sidebar.luau",
    "Pages.Common": "Pages/Common.luau",
    "Pages.Dashboard": "Pages/Dashboard.luau",
    "Pages.Library": "Pages/Library.luau",
    "Pages.Editor": "Pages/Editor.luau",
    "Pages.Analytics": "Pages/Analytics.luau",
    "Pages.Templates": "Pages/Templates.luau",
    "Pages.Projects": "Pages/Projects.luau",
    "Pages.Integrations": "Pages/Integrations.luau",
    "Pages.Settings": "Pages/Settings.luau",
    "Core.Router": "Core/Router.luau",
    "Core.Bridge": "Core/Bridge.luau",
    "Core.Init": "Core/Init.luau",
}


def luau_string(source: str) -> str:
    equals = ""
    while f"]{equals}]" in source:
        equals += "="
    return f"[{equals}[\n{source.rstrip()}\n]{equals}]"


def build_tree(lines, node, parent_expr="__root", path=()):
    folders = {}
    modules = []
    for key, value in node.items():
        if isinstance(value, dict):
            folders[key] = value
        else:
            modules.append((key, value))
    for name, key in modules:
        module_var = "__module_" + "_".join((*path, name))
        lines.append(f'local {module_var} = __makeModule("{name}", "{key}", {parent_expr})')
        lines.append(f'{parent_expr}._children["{name}"] = {module_var}')
    for name, child in folders.items():
        folder_var = "__folder_" + "_".join((*path, name))
        lines.append(f'local {folder_var} = __makeFolder("{name}", {parent_expr})')
        lines.append(f'{parent_expr}._children["{name}"] = {folder_var}')
        build_tree(lines, child, folder_var, (*path, name))


def main():
    chunks = []
    tree = {}
    for key, relative_path in MODULES.items():
        source_path = SOURCE / relative_path
        text = source_path.read_text(encoding="utf-8")
        chunks.append(f'["{key}"] = function(script, require)\n{text.rstrip()}\nend,')
        parts = key.split(".")
        current = tree
        for part in parts[:-1]:
            current = current.setdefault(part, {})
        current[parts[-1]] = key

    lines = [
        "-- Lunor Hub client-only bundle. Source modules remain separate under src/.",
        "-- This bundle edits and stores code as text; it does not execute saved files.",
        "local __cache = {}",
        "local __chunks = {",
        *chunks,
        "}",
        "local function __makeNode(name, parent)",
        "\tlocal node = { Name = name, Parent = parent, _children = {} }",
        "\treturn setmetatable(node, { __index = function(self, key)",
        "\t\tif key == \"WaitForChild\" then",
        "\t\t\treturn function(_, childName) return self._children[childName] end",
        "\t\tend",
        "\t\treturn self._children[key] or rawget(self, key)",
        "\tend })",
        "end",
        "local function __makeFolder(name, parent)",
        "\treturn __makeNode(name, parent)",
        "end",
        "local function __makeModule(name, key, parent)",
        "\tlocal module = __makeNode(name, parent)",
        "\tmodule._moduleKey = key",
        "\treturn module",
        "end",
        "local __root = __makeFolder(\"LunorHub\", nil)",
    ]
    build_tree(lines, tree)
    lines.extend([
        "local function __require(module)",
        "\tlocal key = module._moduleKey",
        "\tif __cache[key] ~= nil then return __cache[key] end",
        "\tlocal chunk = __chunks[key]",
        "\tassert(chunk, \"Lunor Hub module missing from bundle: \" .. tostring(key))",
        "\tlocal result = chunk(module, __require)",
        "\t__cache[key] = result",
        "\treturn result",
        "end",
        "__require(__root.Core.Init).Start()",
        "",
    ])
    OUTPUT.write_text("\n".join(lines), encoding="utf-8")
    print(f"Wrote {OUTPUT.name} ({OUTPUT.stat().st_size} bytes; {len(MODULES)} modules).")


if __name__ == "__main__":
    main()
