# Roblox Studio MCP server

Studio has a built-in MCP server (2026). It runs locally over stdio and lets an agent read and change the open
place, run Luau, playtest, read the Output window and take screenshots. The older open-source
`Roblox/studio-rust-mcp-server` (tools `run_code`, `insert_model`, `get_studio_mode`...) is no longer developed;
do not run both, the agent would see two overlapping tool sets. Skills written for the old server or for
third-party servers (`studio_*`, `map_*` tools) need their tool names translated.

Source: https://create.roblox.com/docs/studio/mcp

## Connect it to Claude Code

Ask the user first: this changes their Claude config.

1. **Studio:** update Studio, open the place, then Assistant > "..." > Manage MCP Servers > turn on
   **Enable Studio as MCP server**. A green indicator counts connected clients. Studio's Quick connect list can
   also add Claude Code for them.
2. **Find the launcher:** Windows `%LOCALAPPDATA%\Roblox\mcp.bat` (it finds the current `StudioMCP.exe`);
   macOS `/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP`. Missing means Studio is too old.
3. **Check the config:** `~/.claude.json` > `mcpServers`. The Claude desktop app's Code tab reads the same file
   as the CLI, so a user-scope server reaches both.
4. **Add it** (user scope, so every project sees it). If the `claude` CLI is on PATH:
   ```
   claude mcp add --scope user --transport stdio Roblox_Studio -- cmd.exe /c %LOCALAPPDATA%\Roblox\mcp.bat
   ```
   macOS: `claude mcp add --scope user --transport stdio Roblox_Studio -- /Applications/RobloxStudio.app/Contents/MacOS/StudioMCP`.
   If `claude` is not on PATH (common inside the desktop app), edit the JSON instead:
   - Copy `~/.claude.json` to a backup first.
   - Write a small Node or Python script **to a file** and run it; do not pass the JSON through an inline shell
     command. Shell quoting ate the backslashes of `%LOCALAPPDATA%\Roblox\mcp.bat` twice in testing. In the
     script, build backslashes from a character code (`String.fromCharCode(92)` in Node) or a raw string.
   - The entry: `"Roblox_Studio": {"type": "stdio", "command": "cmd.exe", "args": ["/c", "%LOCALAPPDATA%\\Roblox\\mcp.bat"], "env": {}}`
     (in the JSON file the path has single backslashes escaped as `\\`). Add it inside the existing
     `mcpServers` object; keep every other key.
   - Read the file back and print the entry to confirm.
5. **Restart:** tell the user to fully quit and reopen the Claude app (or start a new session). Tools load
   at session start only. Keep Studio open.
6. **Confirm:** the tools appear; `list_roblox_studios` returns the place; Studio shows a connected client.

If it still fails: restart Studio and Claude, check the launcher path exists, check the JSON parses.

## Tools (check the live list; names move between releases)

Every call takes `studio_id` from `list_roblox_studios`. Read each tool's schema before its first use; the docs
do not publish most parameter names.

| Group | Tools |
|---|---|
| Studios | `list_roblox_studios`, `get_studio_state` (play state and which datamodels exist) |
| Code | `execute_luau` (needs `datamodel_type` Edit, Client or Server) |
| Scripts | `script_read`, `multi_edit` (Edit only; can create a script), `script_search`, `script_grep` |
| Explore | `search_game_tree` (filters, depth limit), `inspect_instance`, `subagent` (types `explore`, `playtest`) |
| Playtest | `start_stop_play`, `get_console_output`, `screen_capture` (optional camera position and look-at; can record video in a playtest) |
| Input | `character_navigation`, `user_keyboard_input`, `user_mouse_input` |
| Assets | `search_asset`, `insert_asset`, `generate_mesh`, `generate_material`, `generate_procedural_model` + `wait_job_finished`, `upload_image`, `store_image` |
| Other | `save_place` (never publishes; a never-saved place must be saved by hand once), `http_get` (Roblox docs), `skill`, `submit_feedback` |

## Reliable use

- **Stateless calls.** Each `execute_luau` is a fresh chunk: no locals, references, `_G` or loops survive.
  Start every call by finding the root by exact name; keep cross-call state in attributes; end with a short
  printed or returned summary. In Server/Client datamodels `require` returns a fresh, unstarted copy of a
  module, so read game state through instances and attributes.
- **Freezes.** A call blocks Studio until it yields. Work in chunks (about 1,000 items) with `task.wait()`
  between, build in a detached folder and parent once.
- **Errors.** A timeout or bare "Unknown error" may have run anyway: inspect before retrying, never blind-retry
  a change. Script `Source` over about 200,000 characters fails.
- **Undo.** Wrap changes in `ChangeHistoryService:TryBeginRecording` / `FinishRecording(id, Commit)` so the
  user can undo in Studio. Undo from MCP did not restore destroyed instances in field tests, so serialize
  (`SerializationService`) or duplicate anything before deleting it.
- **Edit vs Play.** Changes to keep happen in Edit. Edit changes do not reach a running playtest. Server and
  Client datamodels exist only while playing.
- **Screenshots.** `screen_capture` takes `capture_id` (any label), `camera_position` and `look_at_position`
  (`[x, y, z]` arrays) and works in Edit (checked 2026-12-01). Take **one capture at a time**: two sent in
  parallel moved the same camera and one timed out. Prefer the tool's camera arguments. Otherwise set
  `workspace.CurrentCamera.CFrame = CFrame.lookAt(eye, target)` in Edit (in a Client playtest, set
  `CameraType = Scriptable` first, restore after). Studio must be visible and rendering: a minimized or covered
  window gives black or stale frames, so never conclude something is missing from one picture.
- **Console.** `get_console_output` reads the Output window. In tests print clear markers (`TEST START`,
  `PASS name`, `FAIL name: reason`) and poll for them; print summaries, not per-frame spam.
- **Playtest loop.** `get_studio_state` > `start_stop_play` (start) > poll state until the datamodel you need
  exists > `execute_luau` there, drive input, read console, capture > `start_stop_play` (stop) > confirm it
  stopped (report if it did not) > delete temp scripts. Solo play runs server and client in one process; there
  is no multi-client tool, so replication needs Test > Server & Clients by hand.
- **Playtest subagent** (beta) returns Pass/Fail/Inconclusive with a report. It can pass things that are broken;
  never use it as the only check.
- **Etiquette.** Ask before pressing Play, sending input or saving. Leave things as found: stop sessions you
  started, restore the camera, remove test parts.
- **Security.** MCP clients can read and change open places. Open Cloud scopes are granted by the user in
  Studio, not by the agent.
