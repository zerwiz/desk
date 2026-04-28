contiun# Way of Pi Terminal UI Migration Guide

## From React Components to Phoenix Ash Framework

### Overview

This guide documents the migration of the Way of Pi Terminal UI from React/TypeScript to:
- **Phoenix LiveView** (for interactive UI components)
- **Ash** (for data modeling and persistence)

### Components Migrated

#### From React to Phoenix/LiveView

| React Component | Phoenix Component |
|----------------|-------------------|
| `FileTree.tsx` | `FileExplorerLive` |
| `ChatPanel.tsx` | `ChatLive` |
| `AgentTeamPulseGrid` | `AgentTeamPulseLive` |
| `DockPanelFrame` | `DockPanelLive` |
| `ExplorerSidebar` | `ExplorerSidebarLive` |
| `EditorPanel` | `EditorPanelLive` |

### Key Migration Patterns

#### 1. File Explorer (was FileTree.tsx)

```elixir
# React: useState for expanded directories
# Phoenix: Use LiveView subscriptions instead
def mount(_params, _session, socket) do
  # Subscribe to file changes via GenServer
  file_nodes = Repo.all(FileNode)
  
  children = 
    Enum.reject(file_nodes, &(&1.type != "dir"))
    |> Enum.flat_map(&get_children/1)

  {:ok, %LiveView{
    socket: %LiveView.Socket
    |> assign(:children, children)
  }}
end
```

#### 2. Ash Resource for FileNodes

```elixir
defmodule Desk.Files do
  alias Ash
  
  @file_node_schema Ash.schema(:file_node)
  
  def schema do
    resource =
      Ash.resource(:file_node)
      |> Ash.change_set(:insert, [])
      |> Ash.change_set(:read, [:id, :name, :path, :type, :git_status])
      |> Ash.change_set(:update, [name: [type: :string], path: [type: :string]])
      |> Ash.change_set(:delete, [])
  
    resource
  end
end
```

#### 3. Agent Team Pulse

```elixir
# React: Hooks for agent state polling
# Phoenix: GenServer with periodic updates
def start_link(agents, pulse_interval_ms) do
  GenServer.start_link(__MODULE__, %{
    agents: agents,
    interval_ms: pulse_interval_ms
  })
end

defp update_pulse_gen_server do
  # Generate pulse members from roster
  # Update socket with new pulse data
end
```

### Running the Migrated UI

```bash
# Start the database
just db:init

# Start the terminal server
just terminal:server

# Start the UI server
just terminal:ui_server start
```

### Configuration

See `justfile` for build scripts and configuration.

## Building the Way of Pi UI

To build the Way of Pi Terminal interface:

1. Setup the project:
   ```bash
   just init
   ```

2. Run database migrations (for Ash resources):
   ```bash
   just db:migrate
   ```

3. Start the server:
   ```bash
   just terminal:server
   ```

4. Access the UI at:
   ```
   http://127.0.0.1:4000/file_explorer
   ```

## Component Examples

### File Explorer LiveView

```elixir
defmodule DeskWeb.FileExplorerLive do
  use DeskWeb, :live_view
  
  def mount(_params, _session, socket) do
    # Get files from database
    files = Repo.all(FileNode)
    
    children = Enum.reject(files, &(&1.type != "dir"))
    
    {:ok, assign(socket, children: children)}
  end
  
  def handle_event("expand_node", %{node: node}, socket) do
    # Toggle directory expansion
    {:noreply, assign(socket, expanded: MapSet.put(socket.assigns.expanded, node.path))}
  end
  
  def render(assigns) do
    ~H"""
    <div class="file-explorer">
      {for(node <- @children, do: render_node(node))}
    </div>
    """
  end
end
```

### Agent Team Pulse Grid

```elixir
defmodule DeskWeb.AgentTeamPulseLive do
  use DeskWeb, :live_view
  
  def mount(session_id, _session, socket) do
    # Fetch agent roster from database
    roster = Repo.get_by(AgentRoster, session_id: session_id)
    
    pulse_members = build_pulse_members_from_roster(roster)
    
    {:ok, assign(socket, pulse_members: pulse_members)}
  end
  
  def render(assigns) do
    ~H"""
    <div class="agent-team-pulse">
      {for(member <- @pulse_members, do: agent_pulse_member(member))}
    </div>
    """
  end
end
```

## Next Steps

1. Complete migration of remaining React components
2. Test all components in Phoenix LiveView
3. Migrate any custom React hooks to Phoenix GenServers
4. Update build configuration to use Phoenix mix tasks
