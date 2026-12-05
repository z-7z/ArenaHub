# LUNOR HUB

Lunor Hub is a public client-side library workspace for organizing editable Luau files, nested folders, and independent projects. It supports a server-backed Roblox Studio mode and a client-only bundle for Delta Executor. The client UI follows the supplied reference: a charcoal rounded window, fixed left rail, subtle borders, monochrome Roblox image-atlas icons, and content cards. It starts with an empty workspace—no sample projects or files are injected.

## Project map

```text
src/
├── ReplicatedStorage/LunorHub/
│   ├── Core/                 -- client bootstrap, network bridge, router
│   ├── Pages/                -- Dashboard, Library, Editor, Projects, Templates, Analytics, Integrations, Settings
│   ├── UI/                   -- cards, dialogs, sidebar, premium card
│   ├── Systems/              -- shared local/runtime file, project, and import/export operations
│   ├── Icons.luau            -- Roblox image-atlas URLs and icon cropping
│   ├── Model.luau            -- workspace tree queries and counts
│   ├── SyntaxHighlighter.luau
│   ├── Templates.luau        -- six editable starter-file templates
│   └── Theme.luau
├── ServerScriptService/
│   ├── LunorHubServer.server.lua
│   └── Systems/              -- DataStore, file/project managers, import/export
└── StarterPlayer/StarterPlayerScripts/LunorHub.client.lua
```

`default.project.json` is the Rojo project mapping. UI and application logic are split into ModuleScripts; the client entry point is only a bootstrap. In Studio, project operations and persistence are server-owned. The executor build is generated from the same separated source modules; the generated single file is only a packaging format for runtimes that cannot install a ModuleScript tree.

## Run in Roblox Studio

1. Install [Rojo](https://rojo.space/) and open this repository as a Rojo project.
2. Build with `rojo build default.project.json -o LunorHub.rbxlx`, or serve and sync it to a Studio session.
3. Publish the experience before expecting live DataStore persistence. For Studio testing, enable **Game Settings → Security → Enable Studio Access to API Services**.
4. Start a play session. The server creates the `LunorHubNetwork` remotes; the client builds the GUI and loads the current player's workspace.

The build needs a Roblox Studio session for visual and interaction testing. This repository's code was syntax-checked in the sandbox; it has not been run by the Roblox engine here.

## Client-only bundle

For a client-only runtime, generate `LunorHub.delta.lua` from the modular sources:

```bash
python3 tools/build_delta.py
```

After `Example.lua` and `LunorHub.delta.lua` are published on the repository's `main` branch, paste this into Delta's run box:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/z-7z/ArenaHub/main/Example.lua"))()
```

`Example.lua` fetches the generated bundle and starts it. Until those files are published on `main`, this URL cannot load this workspace's latest changes. The source remains split across ModuleScripts; the generated file embeds them because a client executor cannot install the Rojo tree or run ServerScriptService scripts. This mode does **not** use a server and does **not** execute scripts saved in the library. It uses the runtime's `readfile`/`writefile` APIs when available; otherwise it falls back to session memory. Only run code from a repository and branch you trust.

## Storage and import/export limits

Roblox Luau experiences do not have general-purpose access to a player's local filesystem. Studio mode stores a versioned project tree in the server-side `DataStoreService` under a per-user key. DataStore access can fail in unpublished experiences, when Studio API access is disabled, or during service outages; in those cases the app reports **session-only** storage rather than claiming that data is durable. Data is saved after edits with a server-side debounce and can also be saved explicitly. The workspace key is capped below Roblox's 4 MB per-key limit; an individual file is limited to 180 KB and a project to 1,000 nodes.

The client-only bundle is a separate compatibility path: when the executor exposes local file functions, it stores one JSON workspace at `LunorHub/workspace.json`. Those functions are not part of Roblox's standard Luau API, so that mode falls back to session memory if they are missing or fail.

Import and export use Lunor Hub's validated JSON format. Exported JSON is shown in a selectable text box for manual copying; import accepts that same format and assigns fresh IDs in the active runtime. This is intentional: Roblox runtime code cannot browse local files or silently write downloaded files. Use Roblox-published `rbxassetid://` image assets for UI art; arbitrary external image URLs are not directly loadable by a Roblox experience unless first uploaded/authorized as Roblox assets.

## Included functionality

- Dashboard counts and recent activity computed from the loaded project data.
- Multiple projects with create, rename, open, duplicate, delete, and JSON export/import.
- Nested folders and files with create, rename, duplicate, delete, and in-project move operations.
- Search by name or saved source text, alphabetical/recent sorting, and project scope selection.
- Multiple editor tabs, Luau keyword/string/comment highlighting, line numbers, Tab indentation, literal find/replace, native clipboard shortcuts, dirty state, manual save, and debounced auto-save.
- Six templates that create actual editable files.
- Analytics derived from real file names and timestamps.
- A premium card whose button explicitly explains that checkout is not implemented; it never claims a payment or entitlement exists.

Client-side editor display preferences are session-only. No external services or payment providers are configured.
