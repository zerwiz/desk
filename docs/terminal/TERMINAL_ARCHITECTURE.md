# Terminal Architecture - Critical Reference

## 🎯 Overview

The **Terminal** is the Phoenix/terminal API layer that enables the browser UI to interact with backend services. It's CRITICAL for making the build work correctly.

## 🏗️ Core Concept

```
┌────────────────────────────────────────────────────────────────────────┐
│                          Browser (React)                                │
│                         ─────────────────                               │
│                        Terminal Components                               │
│                    ───────────────────                                 │
│                (my_app_web/components/*)                                 │
│                    ───────────────────                                 │
│                LiveView Controllers                                      │
│                    ───────────────────                                 │
│                        ─────────────────                               │
│                        API Layer (Ash Resources)                        │
│                    ───────────────────                                 │
│                          Backend (Elixir/Erlang)                        │
└────────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌────────────────────────────────────────────────────────────────────────┐
│                   Terminal WebSocket Events                              │
│        ┌─────────────┬─────────────┬─────────────┬───────────────┐      │
│        │   stdout    │    stderr   │   cwd      │   resize    │      │
│        │   events    │   events    │   changes  │  events      │      │
│        └─────────────┴─────────────┴─────────────┴───────────────┘      │
└────────────────────────────────────────────────────────────────────────┘
```

## 📋 Key Terminal Data Structures

### 1. TerminalConfig

```elixir
type TerminalConfig = {
  name: string,                   # "shell", "git", "agent-team", etc.
  icon: string,                   # "terminal", "git", "cog", etc.
  terminal_id: number,            # Unique identifier
  position: number,               # Position in bottom panel
  terminal_type: "shell" | "git" | "agent-team" | "runner" | undefined,
  is_terminal: boolean,           # Whether it's a persistent terminal
  on_focus: (number -> void),     # Focus handler
  on_blur: (number -> void),      # Blur handler
  on_toggle_output: (number -> void),  # Toggle output visibility
  on_toggle_cwd: (number -> void),     # Toggle cwd visibility
  on_run: (number -> string -> promise),  # Run command handler
  on_toggle_expand: (number -> void)     # Expand/collapse handler
}
```

### 2. TerminalSession

```elixir
@type TerminalSession :: %{
  pid: nil | pid(),              # Elixir process pid if running
  command: String | nil,         # Running command or nil
  cwd: Path.t | nil,            # Current working directory
  is_focused: boolean,           # Whether terminal is focused
  is_expanded: boolean,          # Whether terminal is expanded
  output_visible: boolean,       # Whether output is visible
  cwd_visible: boolean,          # Whether cwd is visible
  shell: String,                # Shell command: "sh", "bash", "zsh", etc.
  # ... more properties
}
```

### 3. TerminalOutput

```elixir
type TerminalOutput = {
  content: string,               # Output text/content
  timestamp: number,            # Milliseconds since epoch
  type: "stdout" | "stderr" | "error" | "info",
  is_new: boolean,               # Whether this is new output
  # ... more properties
}
```

## 🛠️ Terminal API Interface

### TerminalManagerRef (Terminal Operations API)

```elixir
@doc false
defimpl MyAppWeb.TerminalManagerRef do
  def interface do
    %{
      open_terminal: &handle_open_terminal/1,
      run_command: &handle_run_command/2,
      toggle_output: &handle_toggle_output/1,
      toggle_cwd: &handle_toggle_cwd/1,
      expand_terminal: &handle_expand_terminal/1,
      focus_terminal: &handle_focus_terminal/1,
      get_output: &handle_get_output/1,
      clear_output: &handle_clear_output/1,
      # ... more operations
    }
  end
end
```

### Operations Breakdown:

#### Terminal Control
- `open_terminal(shell_spec)` - Open a terminal with specified shell
- `close_terminal(term_id)` - Close a terminal
- `toggle_output(term_id, show)` - Show/hide terminal output
- `toggle_cwd(term_id, show)` - Show/hide current directory

#### Terminal Execution
- `run_command(term_id, command)` - Run a command in terminal
- `spawn_process(term_id, command, args)` - Spawn child process
- `kill_process(process_id)` - Kill a running process

#### Terminal State
- `is_focused(term_id)` - Check if terminal is focused
- `is_expanded(term_id)` - Check if terminal is expanded
- `get_cwd(term_id)` - Get current working directory

#### Terminal Output
- `get_output(term_id)` - Get terminal output (buffered)
- `clear_output(term_id)` - Clear terminal output
- `add_output(term_id, content, type)` - Add output to buffer

## 🎨 Terminal UI Components

### 1. TerminalPanel

```elixir
defmodule MyAppWeb.TerminalPanel do
  use Phoenix.Component
  
  @type t :: %__MODULE__{
    terminal_id: number,
    terminal: TerminalSession,
    on_output_received: (TerminalOutput -> void) | nil,
    on_command_submitted: (number, String -> void) | nil,
    on_terminal_focused: (number -> void) | nil,
    on_terminal_blurred: (number -> void) | nil,
    on_output_toggled: (number, boolean -> void),
    on_cwd_toggled: (number, boolean -> void),
    on_terminal_expanded: (number, boolean -> void)
  }
end
```

### TerminalPanel Props

```elixir
@terminal_panel_props %{
  show_header: boolean,            # Show terminal header bar
  show_output: boolean,            # Display terminal output
  show_cwd: boolean,              # Display current directory
  show_terminal_bar: boolean,     # Show terminal control bar
  show_shell_name: boolean,       # Show shell name
  on_output_received: (...),
  on_command_submitted: (...),
  on_toggle_output: (...),
  on_toggle_cwd: (...)
}
```

## 🎯 Terminal Types

### Shell Terminal

```elixir
type ShellType = "shell" | "bash" | "zsh" | "fish" | "powershell"
```

### Git Terminal

```elixir
type GitType = "git" | "scm"
```

### Agent Team Terminal

```elixir
type AgentType = "agent-team" | "runner" | "debug" | "agent-chat"
```

### TerminalType Union

```elixir
type TerminalType = ShellType | GitType | AgentType
```

## 🔌 Terminal Event Stream API

### TerminalEvent

```elixir
@type TerminalEvent :: {
  type: :output | :cwd_change | :stdout | :process_exit | :error | :info,
  term_id: number,
  data: term()
}
```

### Event Types

- `:output` - New output lines (stdout/stderr)
- `:cwd_change` - Working directory changed
- `:stdout` - Raw stdout stream
- `:stderr` - Raw stderr stream
- `:process_exit` - Process terminated
- `:error` - Terminal error occurred
- `:info` - Informational message

### Event Handlers Pattern

```elixir
@doc false
defmodule MyAppWeb.WorkspaceLive do
  use Phoenix.LiveView
  
  # Subscribe to terminal events
  subscribe_to("terminal", &handle_terminal_event/2)
  
  @doc false
  def handle_terminal_event({:join, _ref}, msg) do
    %TerminalEvent{type: :output, term_id: id, data: content} =
      Jason.decode!(msg, TerminalEvent)
    
    # Update terminal state
    TerminalState.update(id, &put_in(&1.output, &1.output ++ [content]))
    
    {:noreply, assigns}
  end
end
```

## 📦 Terminal Output Buffer

### TerminalOutputBuffer

```elixir
@type TerminalOutputBuffer :: %{
  content: list(TerminalOutput),   # Buffered output
  position: number,                # Current scroll position
  max_lines: number,              # Maximum lines to keep
  last_command: String,           # Last executed command
  cwd: Path.t | nil,              # Current working directory
  timestamp: number               # Buffer last updated
}
```

### Buffer Management

```elixir
@doc false
def manage_buffer(%{term_id: id} = config, output) do
  # Add new output
  new_output = %{
    content: output,
    timestamp: System.monotonic_time(:second),
    type: "output",
    is_new: true
  }
  
  # Update buffer position
  buffer = put_in(config.output, config.output ++ [new_output])
  
  # Trim if exceeding max lines
  trim_buffer(buffer, config.max_lines)
end

@doc false
def trim_buffer(%{output: content, max_lines: max} = buffer) when length(content) > max do
  max_content = Enum.take_tail(content, max)
  %{buffer | output: max_content}
end
```

## 🚧 Terminal Command Execution

### Command History

```elixir
@type CommandHistory :: {
  command: String,                # Executed command
  cwd: Path.t,                    # Working directory
  timestamp: number,              # Execution time
  exit_code: number | "running",  # Exit status
  duration: number,              # Execution duration in ms
  is_in_progress: boolean,        # Whether command is running
  is_error: boolean              # Whether command failed
}
```

### Command Executor Pattern

```elixir
@doc false
def handle_command_execution %{term_id: term_id, command: cmd} = state
  do
  # Spawn Elixir process to execute command
  task = Task.async(fn ->
    {:ok, _pid} = System.cmd(state.shell, [cmd], into: IO.iodata_stream([]))
  end)
  
  # Register task and handle events stream
  Task.async_handle_events(task, &handle_task_events/2)
end

@doc false
def handle_task_events(_event, task_events) do
  # Stream stdout/stderr from task
  Enum.each(task_events, fn
    {:output, line} ->
      # Push to terminal output buffer
      {:ok, task_events ++ [line]}
      
    {:exit, {:alive, _pid}} ->
      # Process terminated
      {:ok, task_events}
      
    {:exit, {:normal, exit_status}} ->
      # Process completed
      {:ok, task_events}
      
    _ ->
      task_events
  end)
end
```

## 🎨 Terminal Toolbar

### ToolbarComponents

```elixir
defmodule MyAppWeb.TerminalToolbar do
  use Phoenix.Component
  
  @type t :: %__MODULE__{
    terminal_id: number,
    show_header: boolean,
    show_output: boolean,
    show_cwd: boolean,
    show_shell_name: boolean,
    on_toggle_output: (...),
    on_toggle_cwd: (...),
    on_run_command: (...),
    on_expand_terminal: (...)
  }
end
```

### Toolbar Props

```elixir
@terminal_toolbar_props %{
  header_visible: boolean,
  output_visible: boolean,
  cwd_visible: boolean,
  shell_name_visible: boolean,
  # Toggle handlers
  on_toggle_header: (...),
  on_toggle_output: (...),
  on_toggle_cwd: (...),
  # Run command
  on_run: (...)
}
```

## 🔍 Terminal State Management

### TerminalState

```elixir
@doc false
defmodule MyAppWeb.TerminalState do
  use GenServer
  
  def start_link(terminals) do
    GenServer.start_link(__MODULE__, terminals)
  end
  
  # Subscribe to terminal events
  def subscribe(term_id) do
    {:ok, ref} = :persistent_term.get(term_id)
  end
  
  # Get terminal state
  def get_terminals() do
    # Return list of all terminals
  end
  
  # Get specific terminal
  def get_terminal(term_id) do
    # Return terminal config
  end
  
  # Update terminal state
  def update_terminal(term_id, updates) do
    # Apply updates to terminal state
  end
  
  # Handle terminal events
  def handle_event(term_id, event) do
    # Process terminal event
  end
  
  def handle_event({term_id, term}, {:output, content}) do
    # Handle output event
  end
  
  @impl true
  def init(terminals) do
    state = %{
      terminals: terminals,
      subscriptions: Elixir.Map.new()
    }
  end
end
```

## 📁 Terminal Shell Management

### ShellType

```elixir
@type ShellType :: "sh" | "bash" | "zsh" | "fish" | "pwsh"

@doc false
def handle_shell_selection %{} = args do
  # Validate requested shell
  case args.type do
    "shell" -> {:ok, args.shell || "bash"}
    "bash"  -> {:ok, "bash"}
    "zsh"   when System.cmd("which", ["zsh"]) != [] -> {:ok, "zsh"}
    "fish"  when System.cmd("which", ["fish"]) != [] -> {:ok, "fish"}
    "pwsh"  when System.cmd("pwsh", ["-Version"]) != [] -> {:ok, "pwsh"}
    _ -> {:error, "Shell not found: #{args.shell}"}
  end
end

@doc false
def validate_shell_command(command) do
  # Validate command syntax
  command |> String.trim() |> String.split() |> List.first
end
```

## 🔌 Terminal Resize Handler

### TerminalResizer

```elixir
@doc false
def handle_resize(term_id, size) do
  # Notify terminal process of resize
  term = get_terminal(term_id)
  term.pid 
     |> send_event({:resize_event, {size.width, size.height}})
end
```

## 📦 Terminal Output Line

### OutputData

```elixir
@type OutputData :: {
  type: "stdout" | "stderr" | "error" | "info",
  content: String,
  timestamp: number,
  is_new: boolean,
  # ... more properties
}
```

### Output Renderer

```elixir
@doc false
def render_output_line %{type: "stdout"} = data do
  # Render stdout line
  ~H"""
  <div class="text-[#000000]">#{data.content}</div>
  """
end

@doc false
def render_output_line %{type: "stderr"} = data do
  # Render stderr line (typically red)
  ~H"""
  <div class="text-[#f87171]">#{data.content}</div>
  """
end

@doc false
def render_output_line %{type: "error"} = data do
  # Render error line (urgent red)
  ~H"""
  <div class="text-[#f87171] font-bold">ERROR: #{data.content}</div>
  """
end

@doc false
def render_output_line %{type: "info"} = data do
  # Render info line (typically blue)
  ~H"""
  <div class="text-[#4ade80]">#{data.content}</div>
  """
end

@doc false
def render_output_line %{type: "other"} = data do
  # Render other type
  data.content
end
```

## 🚀 Terminal Event Pattern

### Event Stream

```elixir
@type TerminalEventStream :: {:output, String} | {:cwd_change, Path.t}

@doc false
def handle_stream_event %{} = stream do
  # Handle stream event
  case stream do
    {:output, content} ->
      # Add to output buffer
      add_output_content(stream.terminal_id, content)
      
    {:cwd_change, new_cwd} ->
      # Update cwd state
      update_cwd(stream.terminal_id, new_cwd)
      
    {:exit, pid} ->
      # Handle process exit
      handle_process_exit(stream.terminal_id, pid)
      
    {:error, message} ->
      # Handle error
      handle_error(stream.terminal_id, message)
      
    _ ->
      :ok
  end
end
```

## 📖 Related Documentation

- `docs/terminal/TERMINAL_EVENTS.md` - Event types and handling
- `docs/terminal/TERMINAL_SHELL.md` - Shell configuration
- `docs/terminal/TERMINAL_SECURE.md` - Secure terminal patterns
- `docs/terminal/TERMINAL_OUTPUT.md` - Output line rendering

## 🔧 Key Implementation Requirements

### DO for Terminal Implementation:

1. **Use Elixir Tasks** to manage terminal process execution
2. **Use Persistent Term** for terminal state storage
3. **Stream output lines** using GenServer callbacks
4. **Keep state clean** - separate UI from process management
5. **Follow TS types** - map types for maintainability

### DON'T:

1. Don't spawn too many terminals without cleanup
2. Don't leak terminal processes
3. Don't bypass terminal event streams
4. Don't ignore shell validation

## 🎨 Terminal Styling

### Terminal Output Styles

```elixir
/* Terminal Output */
.terminal-output {
  white-space: pre-wrap;          # Preserve whitespace
  overflow-x: auto;              # Allow horizontal scroll
}

/* Output lines */
.output-line {
  padding: 0.125rem 0;           # Spacing between lines
  border-top: 1px solid #3b3b3b; # Separator lines
}

/* Stdout */
.output-line.stdout {
  color: #e0e0e0;
}

/* Stderr */
.output-line.stderr {
  color: #f87171;
}

/* Errors */
.output-line.error {
  color: #f87171;
  font-weight: bold;
}

/* Info */
.output-line.info {
  color: #4ade80;
}

/* Cwd */
.cwd {
  color: #858585;
  background: #2d2d2d;
}
```

## 📊 Terminal Performance Considerations

1. **Buffer Output** - Keep buffer size reasonable (max 500 lines)
2. **Stream Events** - Don't block on terminal responses
3. **Clean Up Tasks** - Monitor terminal process memory
4. **Resize Handling** - Don't ignore resize events

**Critical**: Terminal processes should be cleaned up on tab close to prevent memory leaks.

---

## 📝 Architecture Philosophy

The Terminal API ensures:
- Terminal processes are managed via GenServer tasks
- Output is streamed to prevent blocking
- State is persisted and recoverable on reload
- UI components are separated from process management
