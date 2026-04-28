# Way of Pi Terminal - UI Components

## Overview

This directory contains migrated Phoenix LiveView components for the Way of Pi Terminal UI.

## Components

### Core UI Components (Phoenix LiveView)

| File | Purpose |
|------|---------|
| `lib/my_app_web/router.ex` | LiveView routes and session management |
| `lib/my_app_web/view.ex` | Base LiveView module with utilities |
| `lib/my_app_web/layout/root.ex` | Root layout with header/footer |
| `lib/my_app_web/layout/dock.ex` | Dock panel component |
| `lib/my_app_web/live/file_explorer.ex` | File explorer / directory tree |
| `lib/my_app_web/live/file_tree.ex` | Individual file tree nodes |
| `lib/my_app_web/live/chat_panel.ex` | Chat interface component |
| `lib/my_app_web/live/agent_team_pulse.ex` | Agent roster visualization |
| `lib/my_app_web/live/explorer_sidebar.ex` | Explorer sidebar UI |
| `lib/my_app_web/live/editor_panel.ex` | Code editor panel |
| `lib/my_app_web/live/dock_panel.ex` | Dock and panel management |
| `lib/my_app_web/live/layout.ex` | Main layout container |

### File Operations (Ash)

| File | Purpose |
|------|---------|
| `lib/my_app/sh/ash_resources.ex` | Ash schema definitions for file operations |
| `lib/my_app/sh/resources/files.ex` | Ash resources for file management |
| `lib/repo/file.ex` | File repository with operations |

## Building

```bash
# Initialize
just init

# Build
just terminal:ui_server build

# Start UI server
just terminal:ui_server start
```

## Running

```bash
# Terminal server
just terminal:server

# UI server
just terminal:ui_server start

# Both together
just terminal:server ui
```

## API

The UI connects to the terminal server via:
- Websockets at `/ws` for real-time updates
- REST API at `/api` for file operations and sessions

## License

MIT License.
