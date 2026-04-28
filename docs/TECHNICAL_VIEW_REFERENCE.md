# Technical View Architecture - Critical Reference

## 🎯 Overview

The **Technical View** is the Phoenix/Way-of-Pi API layer that enables the browser UI to interact with the backend server. It's CRITICAL for making the build work correctly.

## 🏗️ Core Concept

```
┌──────────────────────────────────────────────────────────────┐
│                     Browser (React)                          │
│                    ─────────────────                         │
│                  Components (Phoenix)                         │
│                  ───────────────                         │
│              (my_app_web/components/*)                        │
│                  ───────────────                         │
│              LiveView Controllers (my_app_web/live/*)        │
│                  ───────────────                         │
│                    ─────────────────                         │
│                    API Layer (Ash Resources)                   │
│                  ───────────────                         │
│                    Backend (Elixir/Erlang)                    │
└──────────────────────────────────────────────────────────────┘
```

## 📋 Key Technical Types

### 1. TechnicalActivity
Actions managed by the sidebar/activity bar:

```elixir
type TechnicalActivity = "explorer" | "search" | "scm" | "extensions" | "planning" | "settings"
```

**Mapping to Phoenix:**
- `:explorer` → File explorer panel
- `:search` → File search functionality
- `:scm` → Git/scm operations
- `:extensions` → Extensions/runner panel
- `:planning` → Pi planner / agent planning
- `:settings` → Application settings

### 2. BottomPanelTab
Terminal/bottom panel tabs:
```elixir
type BottomPanelTab = 
  "problems" | "output" | "tool_log" | "agent_log" | 
  "terminal" | "agent_team" | "agent_chat"
```

### 3. EditorLayoutPreset
Layout configurations:
```elixir
type EditorLayoutPreset = 
  "single" | "two_columns" | "two_rows" | "two_rows_right" |
  "two_columns_bottom" | "grid_2x2" | "focus_terminal" |
  "workspace_grid_*" (3x1, 1x3, 2x2, 3x4)
```

## 🛠️ Workspace Editor API

### WorkspaceEditorRef (Editor Operations API)

The Desk API exposes these operations:

```elixir
@doc false
defimpl MyAppWeb.WorkspaceEditor do
  def interface do
    %{
      undo: &handle_undo/1,
      redo: &handle_redo/1,
      cut: &handle_cut/1,
      copy: &handle_copy/1,
      paste: &handle_paste/1,
      toggle_line_comment: &handle_toggle_line_comment/1,
      select_all: &handle_select_all/1,
      go_to_line_column: &handle_go_to_line/2,
      get_selected_text: &handle_get_selected_text/1,
      # ... more operations
    }
  end
end
```

### Operations Breakdown:

#### File Operations
- `undo/0`, `redo/0` - Undo/redo operations
- `cut/0`, `copy/0`, `paste/0` - Clipboard
- `select_all/0` - Select all in active buffer
- `get_selected_text/0` - Get current selection

#### Navigation
- `go_to_line_column(line, column)` - Jump to position
- `go_to_matching_bracket/0` - Bracket matching
- `add_next_occurrence/0` - Go to next symbol occurrence

#### Search/Replace
- `find/0` - Open find dialog (Ctrl+F)
- `replace/0` - Open replace dialog (Ctrl+H)
- `toggle_line_comment/0` - Comment lines

## 🎨 View Menu API Categories

### 1. ViewMenuTechnicalOptions
Appearance bindings (technical chrome):

```elixir
@type ViewMenuTechnicalOptions :: %{
  status_bar_visible: boolean,
  on_toggle_status_bar: (0 -> void),
  menu_bar_visible: boolean,
  on_toggle_menu_bar: (0 -> void),
  zen_mode: boolean,
  on_enter zen: (0 -> void),
  on_exit_zen: (0 -> void),
  on_toggle_full_screen: (0 -> void),
  centered_layout: boolean,
  on_toggle_centered_layout: (0 -> void),
  on_normal_view: (0 -> void),  # Exit fullscreen/Zen
  word_wrap: boolean,
  on_toggle_word_wrap: (0 -> void),
  breadcrumbs_visible: boolean,
  on_toggle_breadcrumbs: (0 -> void),
  ui_zoom_percent: number,
  on_zoom_in: (0 -> void),
  on_zoom_out: (0 -> void),
  on_zoom_reset: (0 -> void),
  on_flip_layout: (0 -> void),
  on_apply_layout_preset: (EditorLayoutPreset -> void)
}
```

### 2. ViewMenuSimpleOptions
Simple UI (catalog) bindings:

```elixir
@type ViewMenuSimpleOptions :: %{
  on_open_appearance_settings: (0 -> void),
  on_toggle_full_screen: (0 -> void),
  on_seed_views_catalog: (0 -> (void|promise)),
  catalog: UiViewCatalogEntry[],
  catalog_loading: boolean,
  catalog_error: string | nil,
  catalog_parse_warning: string | nil,
  catalog_source: "workspace" | "default",
  catalog_rel_path: string,
  on_activate_entry: (UiViewCatalogEntry -> void),
  on_edit_catalog: (0 -> void),
  on_open_schema_doc: (0 -> void)
}
```

## 📦 UI Views Catalog

### UiViewCatalogEntry Structure

```elixir
export type UiViewCatalogEntry {
  id: string,                    # Unique identifier
  label: string,                 # User-friendly label
  kind: UiViewCatalogKind,       # "simpleTab" | "openFile" | "technicalActivity"
  target: string,                # Resolution: tab id | file path | activity id
  hint?: string,                 # Tooltip hint
}
```

```elixir
export type UiViewCatalogKind = 
  "simpleTab" |   # Nav to simple settings tab
  "openFile" |    # Open workspace file path
  "deskActivity"  # Activity bar action
```

### UiViewsCatalogResponse

```elixir
export type UiViewsCatalogResponse {
  version: number,                    # Version for cache invalidation
  entries: UiViewCatalogEntry[],      # All catalog entries
  source: "workspace" | "default",    # Origin source
  catalog_rel_path: string,           # Path to .desk/ui-views.json
  schema_doc_rel_path: string,        # Path to schema documentation
  parse_error?: string,               # Error if JSON parsing fails
}
```

## 🚧 Workspace Editor API Reference

### Go Menu Handlers (Navigation)

```elixir
@type GoMenuHandlers :: %{
  can_go_back: boolean,
  can_go_forward: boolean,
  on_back: (0 -> void),
  on_forward: (0 -> void),
  can_last_edit_location: boolean,
  on_last_edit_location: (0 -> void),
  can_switch_editor_previous: boolean,
  on_switch_editor_previous: (0 -> void),
  can_switch_editor_next: boolean,
  on_switch_editor_next: (0 -> void),
  on_go_to_file: (0 -> void),
  on_go_to_symbol_in_workspace: (0 -> void),
  can_go_to_line: boolean,
  on_go_to_line_column: (0 -> void),
  can_go_to_bracket: boolean,
  on_go_to_bracket: (0 -> void),
  can_language_features: boolean,
  on_go_to_symbol_in_editor: (0 -> void),
  on_go_to_definition: (0 -> void),
  on_go_to_declaration: (0 -> void),
  on_go_to_type_definition: (0 -> void),
  on_go_to_implementations: (0 -> void),
  on_go_to_references: (0 -> void),
  can_add_symbol_to_chat: boolean,
  on_add_symbol_to_current_chat: (0 -> void),
  on_add_symbol_to_new_chat: (0 -> void),
  can_navigate_problems: boolean,
  on_next_problem: (0 -> void),
  on_previous_problem: (0 -> void),
  can_navigate_changes: boolean,
  on_next_change: (0 -> void),
  on_previous_change: (0 -> void)
}
```

### Run Menu Handlers (Debugging)

```elixir
@type RunMenuHandlers :: %{
  debug_session_active: boolean,
  can_start_debugging: boolean,
  debug_repl_session: boolean,
  terminal_server_enabled: boolean,
  can_toggle_breakpoint: boolean,
  has_breakpoints: boolean,
  on_start_debugging: (0 -> void),
  on_run_without_debugging: (0 -> void),
  on_stop_debugging: (0 -> void),
  on_restart_debugging: (0 -> void),
  on_open_configurations: (0 -> void),
  on_add_configuration: (0 -> void),
  on_step_over: (0 -> void),
  on_step_into: (0 -> void),
  on_step_out: (0 -> void),
  on_continue: (0 -> void),
  on_toggle_breakpoint: (0 -> void),
  # ... more breakpoint operations
}
```

### Settings Menu Handlers

```elixir
@type SettingsMenuHandlers :: %{
  on_open_simple_app_settings: (0 -> void),
  on_open_ai_brains: (0 -> void),
  on_open_projects: (0 -> void),
  on_open_indexing_docs: (0 -> void),
  on_open_honcho_settings: (0 -> void),
  on_open_ngrok_settings: (0 -> void),
  on_edit_workspace_views_catalog: (0 -> void) | nil,
  on_restart_server: (0 -> promise | void)
}
```

### Help Menu Handlers

```elixir
@type HelpMenuHandlers :: %{
  on_show_all_commands: (0 -> void),
  on_how_to_use: (0 -> void),
  on_open_host_doctor: (0 -> void)
}
```

## 📁 File Explorer Sidebar API

### ExplorerSidebar Props & Operations

```elixir
defmodule MyAppWeb.ExplorerSidebar do
  def interface do
    %{
      nodes: list(TreeNode),
      root_label: String,
      selected_path: String | nil,
      secondary_selected_path: String | nil | undefined,
      open_in_main_editor_paths: list(String) | undefined,
      
      # File selection
      on_select_file: (path, event -> void),
      on_select_directory: (dir_path -> void) | undefined,
      
      # Drag & Drop
      on_move_file_to_directory: 
        (from_path, to_dir_path -> void | promise) | undefined,
      allow_drop_to_workspace_root: boolean,
      
      # Rename/Delete operations
      on_rename_explorer_node: (path, kind, current_name -> void | promise) | undefined,
      on_delete_explorer_node: (path, kind -> void | promise) | undefined,
      on_copy_explorer_path: (path -> void) | undefined,
      
      # Create operations
      on_new_file: (0 -> void) | undefined,
      on_new_folder: (0 -> void) | undefined,
      
      # Loading state
      loading: boolean,
      error: String | nil,
      
      # Git/revision controls
      expand_revision: number | undefined,
      paths_to_expand: list(String) | undefined,
      on_explorer_git_mutated: (0 -> void) | undefined,
      
      # Sidebar visibility
      on_close_primary_sidebar: (0 -> void) | undefined,
      
      # UI state
      outline_open: boolean,
      timeline_open: boolean,
      workspace_tree_open: boolean,
      explorer_search_query: String
    }
  end
end
```

## 🎯 FileTree Component Pattern

### TreeNode Structure

```elixir
@type TreeNode :: %{
  id: String | Integer,
  label: String,
  is_folder: boolean,
  path: String,
  children: list(TreeNode) | nil,
  # ... more properties
}
```

### ExplorerState Pattern

```elixir
@type ExplorerState :: %{
  file_tree_view_mode: :classic,  # Classic VS Code tree
  is_explorer_sidebar_visible: boolean,  # Secondary sidebar visible
  explorer_git_status: ExplorerGitStatus,
  explorer_git_status_text: String,
  explorer_nodes: list(TreeNode),
  explorer_selected_node_node_id: 
    {TreeNode, {Integer, Integer}} | nil,
  explorer_paths_opened_in_main_editor: list(String) | nil,
  explorer_search_query: String | "",
  explorer_search_query_changed: boolean,
  explorer_search_active: boolean,
  explorer_sorting_order: :ascending,
  explorer_sorting_order_changed: boolean,
  explorer_paths_collapsed: map(String, boolean),
  explorer_paths_expanded: map(String, boolean)
}
```

## 🔌 Drag & Drop Handling

### Explorer File Drag Operations

```elixir
@type ExplorerDragState :: %{
  root_drop_active: boolean,
  on_root_drag_over: (DragEvent -> void),
  on_root_drag_leave: (DragEvent -> void),
  on_root_drop: (DragEvent -> promise) | undefined
}

@type ExplorerRenameState :: %{
  explorer_nodes_renaming: TreeNode | nil,
  explorer_paths_to_renew: list(String) | nil
}
```

## 📦 WorkspaceIndex Reference Types

### WorkspaceIndex

```elixir
export type WorkspaceIndex = {
  filesByPath: {path: string; data: WorkspaceFilePath}[];
  symbols: {path: string; name: string; symbol: string}[];
}
```

### WorkspaceFilePath

```elixir
export type WorkspaceFilePath = {
  kind: "file" | "folder",
  name: string,
  uri: string,
  sizeBytes,
  sizeFormatted,
  dateAdded,
  dateModified,
  dateAccessed,
  isFolder: boolean,
  hasChildren: boolean,
  children?: WorkspaceFilePath[],
  isExpanded: boolean,
  path: string,  # Workspace relative path (e.g., "src/utils")
  # ... more properties
}
```

## 🔧 Key Implementation Requirements

### 1. Component Structure

```elixir
defmodule MyAppWeb.ActivityBar do
  # Phoenix Component (not LiveView directly)
  # Uses EEx templates or LiveComponent rendering
  use Phoenix.Component  # or use LiveComponent if needed
  
  # Props interface
  @type t :: %__MODULE__{
    active: TechnicalActivity,
    on_select: (TechnicalActivity -> void)
  }
end
```

### 2. Data Flow Pattern

```
User Action ──► LiveView/Component ──► Ash Resource 
                    ▼
                 Business Logic
                    ▼
              Database/Filesystem
                    ▼
                 Response Back
```

### 3. LiveView Controller Pattern

```elixir
defmodule MyAppWeb.WorkspaceLive do
  use Phoenix.LiveView
  
  # State for Explorer Sidebar
  subscribe_to("explorer", &handle_explorer_event/2)
  subscribe_to("terminal", &handle_terminal_event/2)
  
  # Component rendering
  def render(assigns) do
    ~H"""
    <div class="layout">
      <%= render(MyAppWeb.ActivityBar, active: @active_action, 
                              on_select: &handle_activity_select/2) %>
      <%= render(MyAppWeb.FilesLive, id: :files) %>
      <%= render(MyAppWeb.EditableText, [
            text: @content, 
            on_input: &handle_input/2,
            mode: @editable_mode
          ]) %>
    </div>
    """
  end
end
```

## 🎨 Styling Reference

### Tailwind Classes Used

```css
/* Activity Bar */
z-10 flex w-12 shrink-0 flex-col items-center 
gap-1 border-r border-[#252526] bg-[#333333] py-2

/* Status indicator */
absolute bottom-1 left-0 top-1 w-0.5 rounded-r bg-[#ea580c]

/* File tree item */
tree-item <%= if selected do %>selected<% end %> 
tree-folder folder
tree-file file
tree-file.selected

/* Status colors */
idle: "text-[#858585]"
running: "text-[#fb923c]"
done: "text-[#4ade80]"
error: "text-[#f87171]"
```

## 🚀 Critical Build Notes

### DO for Phoenix Implementation:

1. **Use Phoenix Components** (`use Phoenix.Component`) for UI components
2. **Use LiveView Controllers** (`use Phoenix.LiveView`) for page controllers
3. **Use Ash Resources** for backend data access
4. **Keep component boundaries clear** - don't mix business logic too much in views
5. **Follow TypeScript types** - map TS types to Elixir type specs
6. **Use LiveComponent** for component-based UI updates

### DON'T:

1. Don't create too many new files at once (ONE FILE AT A TIME)
2. Don't duplicate logic between components
3. Don't ignore the TypeScript type references
4. Don't mix UI concerns with business logic in LiveView actions

## 📚 Component Examples

### Example: Activity Bar

```elixir
defmodule MyAppWeb.ActivityBar do
  use Phoenix.Component
  
  @activity_bar_items [
    {"explorer", "Explorer", 📁},
    {"search", "Search", 🔍},
    {"scm", "Source Control", 🌿},
    {"extensions", "Extensions", 🔌},
    {"planning", "Planning", 📋},
    {"settings", "Settings", ⚙️}
  ]
  
  def render(assigns) do
    ~H"""
    <div class="z-10 flex w-12 shrink-0 flex-col items-center gap-1 bg-[#333333] py-2">
      <%= for {id, label, icon} <- @activity_bar_items do %>
        <%= button(
            id: id,
            onclick: fn _ -> send(self(), {:select, id}) end,
            class: "h-11 w-11 items-center justify-center rounded-sm #{
              if @active_action == id do
                "text-white"
              else
                "text-[#858585] hover:text-white"
              end
            }"
          ) do %>
          <%= icon %>
        <% end %>
      <% end %>
    </div>
    """
  end
end
```

## 📖 Related Documentation

- `docs/DESK_MULTI_AGENT_WEBSOCKET.md` - Agent streaming
- `docs/DESK_UI_VIEWS.md` - Views catalog
- `docs/PXAPI.md` - Phoenix API patterns
- `docs/TECHNICAL_VIEW_CONCEPTS.md` - Core concepts

---

## 📝 Architecture Philosophy

This document describes the **Desk** implementation pattern, which is a Phoenix/Way-of-Pi API layer pattern that enables the browser UI to interact with backend services.

```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│   Browser    │    │   Server    │    │   Database   │
│   (React)    │    │  (Phoenix)  │    │ (PostgreSQL) │
│              │    │   │  │      │    │  │            │
│  ┌─────────┐ │    │  │  │      │    │  │            │
│  │  UI     │ │    │  │  │      │    │  │            │
│  │Component│ │    │  │  │      │    │  │            │
│  │  Layer  │ │    │  │  │      │    │  │            │
│  └─────────┘ │    │  │  │      │    │  │            │
│              │    │  │  │      │    │  │            │
│              │    │  └─────────┘    │  │            │
│              │    │                    │            │
│              │    │  ┌─────────────┐    │            │
│              │    │  │  Business   │    │            │
│              │    │  │  Logic      │    │            │
│              │    │  └─────────────┘    │            │
│              │    │                    │            │
│              │    │  ┌─────────────┐    │            │
│              │    │  │   API Layer │    │            │
│              │    │  └─────────────┘    │            │
│              │    │                    │            │
│              │    │  ┌─────────────┐    │            │
│              │    │  │  Web Socket │    │            │
│              │    │  └─────────────┘    │            │
│              │    └──────────────────────┘           │
│              │                   │                   │
│  User Input  ──────────────────►  User Feedback     │
└─────────────┘    └───────────────┴───────────────────┘
```

The Desk Architecture ensures:
- User actions are captured via WebSocket subscriptions
- Business logic is centralized and reusable
- UI component rendering is separated
- Type safety via TypeScript types