# Technical View Implementation Guide

## 🎯 How It Works

The Technical View follows this architecture:

```
┌──────────────────────────────────────────────────────────┐
│                   Browser (React Components)              │
│                    (Reference Implementation)             │
└─────────────────────────┬────────────────────────────────┘
                          │
┌─────────────────────────▼────────────────────────────────┐
│                  Phoenix Components                       │
│              (wayofpi-ui/src/components)                  │
└─────────────────────────┬────────────────────────────────┘
                          │
┌─────────────────────────▼────────────────────────────────┐
│              Phoenix LiveView Controllers                 │
│              (wayofpi-ui/src/app/controllers)             │
└─────────────────────────┬────────────────────────────────┘
                          │
┌─────────────────────────▼────────────────────────────────┐
│                  Ash Resources                            │
│              (business logic + data access)                │
└─────────────────────────┬────────────────────────────────┘
                          │
┌─────────────────────────▼────────────────────────────────┐
│                      Database / Filer                      │
└───────────────────────────────────────────────────────────┘
```

## 🏗️ Implementation Patterns

### Pattern 1: Component + Ash Resource

```elixir
# 1. Define Ash Resource
defmodule MyAppWeb.ExplorerResource do
  use Ash.Resource, type: :data
  
  attributes do
    attribute(:path, :string)
    attribute(:name, :string)
    attribute(:is_folder, :boolean)
    attribute(:children, {:array, :file, required: false})
  end
  
  actions do
    action(:create, :create)
    action(:read, :read, returns: :single)
    action(:update, :update)
    action(:delete, :delete)
  end
end

# 2. Create Phoenix Component
defmodule MyAppWeb.FilesLive do
  use Phoenix.LiveView
  
  @impl Phoenix.LiveView
  def mount(_params, _session, socket) do
    # Get file tree from Ash Resource
    tree = MyAppWeb.ExplorerResource.create(%{
      path: "/workspace",
      name: "Workspace"
    })
    {:ok, socket |> assign(tree: tree)}
  end
end
```

### Pattern 2: LiveView Controller Pattern

```elixir
defmodule MyAppWeb.WorkspaceLive do
  use Phoenix.LiveView
  
  # Subscribe to channels or events
  subscribe_to("explorer", &handle_explorer_event/2)
  subscribe_to("terminal", &handle_terminal_event/2)
  subscribe_to("chat", &handle_chat_event/2)
  
  @impl Phoenix.LiveView
  def mount(_params, _session, socket) do
    # Fetch initial state
    socket = assign(socket, 
      explorer_view: ExplorerState.new(),
      terminal_view: TerminalState.new(),
      chat_view: ChatState.new()
    )
  end
  
  def handle_event("explorer_select_file", %{"path" => path}, socket) do
    # Handle file selection from explorer
    MyApp.OpenExplorer(path)
    {:noreply, socket}
  end
end
```

### Pattern 3: Component Composition

```elixir
defmodule MyAppWeb.WorkspaceLive do
  use Phoenix.LiveView
  use Phoenix.Component
  
  def render(assigns) do
    ~H"""
    <div class="flex h-full">
      <!-- Left panel: Activity bar + Explorer -->
      <div class="flex w-[250px] flex-col border-r">
        <%= MyAppWeb.ActivityBar.render(assigns) %>
        
        <div class="flex-1 overflow-auto p-2">
          <%= MyAppWeb.FilesLive.render(assigns) %>
        </div>
      </div>
      
      <!-- Main editor area -->
      <div class="flex-1 flex flex-col">
        <!-- Editor panel -->
        <div class="flex-1">
          <%= MyAppWeb.EditorLive.render(assigns) %>
        </div>
        
        <!-- Bottom panel -->
        <div class="h-[200px]">
          <%= MyAppWeb.TerminalLive.render(assigns) %>
        </div>
      </div>
    </div>
    """
  end
end
```

## 📋 Component Implementation Checklist

### ✅ When Creating a Component:

1. **Read TypeScript reference** - Understand the type definitions
2. **Identify UI concerns only** - Business logic in Ash resources
3. **Use simple Phoenix.Component** (not LiveView for UI)
4. **Keep props minimal** - Only what's needed for rendering
5. **Follow Tailwind classes** from reference

### ✅ When Creating a LiveView Controller:

1. **Read TypeScript controller reference**
2. **Identify all events to handle**
3. **Wire to Ash resources for business logic**
4. **Render components (not inline HTML)**
5. **Handle subscribe events properly**

### ✅ When Using Ash Resources:

1. **Read Ash documentation**
2. **Define attributes/types**
3. **Define actions (create/read/update/delete)**
4. **Keep resource pure** - No UI state in resource
5. **Use validations** where needed

## 🔧 Event Handling Pattern

```elixir
defmodule MyAppWeb.WorkspaceLive do
  def handle_event("explorer_new_file", %{} = params, socket) do
    # Call business logic
    case MyApp.Web.create_file(params["name"]) do
      {:ok, path} ->
        # Refresh file tree
        tree = MyAppWeb.ExplorerResource.get_tree(socket.assigns[:workspace_id])
        {:noreply, assign(socket, explorer_files: tree)}
      
      {:error, reason} ->
        {:noreply, socket |> put_flash(:error, "Failed to create file: #{inspect(reason)}")}
    end
  
  def handle_event("terminal_focus", _, socket) do
    # Terminal focus handling
    {:noreply, assign(socket, terminal_active: true)}
  end
end
```

## 🎨 Component API Design

### Define Component Props

```elixir
defmodule MyAppWeb.ActivityBar do
  use Phoenix.Component
  
  @type t :: %__MODULE__{
    active: String,               # e.g., "explorer" | "search"
    icon: atom,                   # e.g., :folder for files
    label: String
  }
  
  def render(assigns) do
    ~H"""
    <button class="h-11 w-11 items-center justify-center">
      <%= if @active == @do_id do %>
        active_state
      <% end %>
    </button>
    """
  end
end
```

### Component Composition

```elixir
# Components are composed, not nested
def render(assigns) do
  ~H"""
  <div class="layout">
    <%= MyAppWeb.ActivityBar.render(assigns) %>
    <%= MyAppWeb.ExplorerPane.render(assigns) %>
  </div>
  """
end
```

## 📦 State Management

### LiveView State vs Component Props

```elixir
# LiveView State (persistent, survives reconnects)
socket = assign(socket, %{}, tree: tree, active_action: :explorer)

# Component Props (passed explicitly, not persistent)
MyAppWeb.ActivityBar.render(assigns = %{
  active: socket.assigns[:active_action],
  on_select: &handle_activity_select/2
})
```

### Event Propagation

```elixir
# Component → Component → LiveView
handle_event("nested_event", params, socket) do
  # Component event bubbles to LiveView
  {:noreply, socket}
end
```

## 🚀 Quick Start Template

### New File Pattern

```elixir
defmodule MyAppWeb.MyComponent do
  use Phoenix.Component
  
  def render(assigns) do
    ~H"""
    # Your template here
    """
  end
  
  def handle_event(event_name, params, socket) do
    # Component doesn't have state, pass to LiveView
    {:noreply, socket}
  end
end
```

### New Route Pattern

```elixir
defmodule MyAppWeb.WorkspaceLive do
  use Phoenix.LiveView
  
  def mount(_params, _session, socket) do
    socket = assign(socket, 
      explorer_files: MyApp.explorer_get_files("/workspace"),
      terminal_view: MyApp.Terminal.get_view
    )
  end
end
```

## 🧪 Testing Checklist

### Component Tests
- [ ] Does component render correctly?
- [ ] Do events fire correctly?
- [ ] Are props passed correctly?
- [ ] Is event handling working?

### LiveView Tests
- [ ] Does mount assign correctly?
- [ ] Do events handle correctly?
- [ ] Is state updating correctly?
- [ ] Are renders clean?

## 📚 Related Files

- `docs/TECHNICAL_VIEW_REFERENCE.md` - Full reference
- `reference/wayofpi-ui/src/types/uiViewsCatalog.ts` - View catalog types
- `reference/wayofpi-ui/src/types/technicalShell.ts` - Technical types
- `reference/wayofpi-ui/src/components/ExplorerSidebar.tsx` - File explorer

## 🎯 Critical Success Factors

1. **Follow Reference Exactly** - UI patterns must match reference
2. **Use One Component Per Concern** - Don't combine unrelated concerns
3. **Ash for Business Logic** - Pure business logic in resources
4. **Phoenix Component for UI** - UI rendering in components
5. **LiveView for Pages** - Page-level controllers for LiveView
6. **Minimal Props** - Only pass what's needed for rendering
