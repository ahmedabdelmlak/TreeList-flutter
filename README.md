# Super List (Flutter)

Hierarchical notes / outline editor ported from the original web app (`origin project/`). Now includes local persistence (Hive), autosave, export/import, styling, and search.

## What’s included

- Hierarchical notes with unlimited nesting
- Add child (Enter), delete, move to another parent, sort children A–Z
- Expand/Collapse a node and Expand All / Collapse All
- Code-block toggle per note (multi-line, monospace)
- Per-note styling (font size, bold/italic/underline, text and background colors)
- Search with live suggestions and in-line highlight
- Dark/Light mode and Focus mode (hides header/footer)
- Local persistence via Hive (auto‑save + manual save)
- JSON Export / Import (timestamped file names)

## Run it

From this folder:

```powershell
flutter run
```

Tip: on Web or Desktop, resize the window to enjoy the desktop-like layout.

## Persistence & Data Flow

The app stores the entire note tree as a JSON array of note objects. Persistence is handled by `NoteStorage` (Hive + `path_provider` + `file_picker`).

| Action | What it Does |
|--------|--------------|
| Auto‑save | After any change a 2s debounce writes JSON to a Hive box (`notes_box_v1`). |
| Save | Immediately writes current notes to the Hive box and clears the unsaved indicator. |
| Export JSON | Prompts for a directory (where supported) via File Picker. Falls back to app docs folder. Writes `super-list-notes_YYYY-MM-DD_HH-mm-ss.json` (or custom name if renamed). |
| Import JSON | Pick a JSON file; replaces the current in‑memory tree with imported notes (unsaved state set so autosave will persist). |

### File Naming
Exported files: `super-list-notes_<timestamp>.json` or `<customName>_<timestamp>.json` if you rename the document (tap title in AppBar).

### Autosave Details
Edits, structural operations (add/delete/move/sort), style changes, rename operations mark the document as “unsaved” and schedule a save. Multiple rapid edits collapse into one write after 2 seconds of inactivity.

### Import Behavior
Import fully replaces the current tree. If you imported accidentally, there is no undo yet—export before risky operations.

### JSON Shape
Each note:
```jsonc
{
	"id": 5,
	"text": "Example",
	"collapsed": false,
	"isCodeBlock": false,
	"style": {
		"bold": false,
		"italic": true,
		"underline": false,
		"fontSize": 16,
		"textColor": 4280427042,
		"backgroundColor": 4294967295
	},
	"children": [ /* recursive note objects */ ]
}
```

## UI / Usage Notes
- Tap a note’s chevron to expand/collapse its children.
- Long‑press (mobile) or right‑click (desktop) equivalent: bottom sheet with actions (move, sort, style, convert to code block, delete).
- Enter inside a note’s text field adds a child.
- Search (AppBar) provides suggestions; highlights matched substrings yellow.
- Focus Mode hides AppBar & footer for distraction‑free writing.
- Dark / Light toggle via menu.

## Keyboard Shortcuts (Desktop)
| Shortcut | Action |
|----------|--------|
| Enter | Add child to focused note |
| Ctrl+S / Cmd+S | Manual save (planned full shortcut binding) |
| Ctrl+Shift+F | Toggle Focus Mode |
| Ctrl+F | Open search |
| Ctrl+E | Export JSON |
| Ctrl+I | Import JSON |
| Ctrl+Shift+Up/Down | (Future) Move note |

Shortcuts list is also available via the menu.

## Next Steps / Roadmap
- Additional export formats: Graphviz DOT, Mermaid, adjacency list.
- Undo/Redo stack for edits and imports.
- Tagging + filtered views.
- Multi-selection & bulk operations.
- Cloud sync option (encrypted) as optional plugin.

## Testing
Widget tests cover add note action and (soon) autosave debounce. Storage tests verify round‑trip JSON integrity and export/import routines.

Run all tests:
```powershell
flutter test
```

