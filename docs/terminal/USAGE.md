# Terminal Usage Guide

## Quick Start

1. **Install Dependencies**

   ```bash
   mix deps.get
   mix phx.gen.live Terminal MyApp terminal
   cd lib/my_app && mix clean && mix deps.get
   ```

2. **Start Terminal**

   ```bash
   mix phx.server
   ```

3. **Access Terminal**

   Visit: `http://localhost:4000/terminal`

4. **Execute Commands**

   Type commands in the terminal window:

   ```bash
   ls -la
   pwd
   whoami
   ```

---

## LiveView Integration

### Adding Terminal Component

Add to your LiveView layouts or views:

```elixir
defmodule MyAppWeb.TerminusLiveComponent do
  # Component for terminal in LiveView
  def render(assigns) do
    ~H"""
    <div id="terminal-<%= @id %>"></div>
    """
  end
end
```

### Using Terminal in LiveView

```elixir
defmodule MyAppWeb.DashboardLive do
  use MyAppWeb, :live_view

  # Initialize terminal
  def mount(params, session, socket) do
    {:ok, socket |> assign(:session_id, params["terminal_id"])}
  end
end
```

---

## CLI Usage

### Running Terminal from Terminal

```bash
# Start interactive shell
mix phx.server
# Visit http://localhost:4000/terminal
```

### Running Terminal Scripting Mode

```bash
# Execute command and capture output
TERMINAL_COMMAND="ls -la" mix terminal.run

# Pipe command output to file
TERMINAL_COMMAND="ps aux" mix terminal.run > output.txt
```

### Running Terminal in Docker

```bash
docker run -it -p 4000:4000 terminal-phoenix
```

---

## Phoenix Integration

### Adding to Phoenix Project

1. Add to `mix.exs`:

   ```elixir
   defp deps do
     [
       {:phoenix, "~> 1.7"},
       {:phoenix_html, "~> 3.3"},
       {:phoenix_live_reload, "~> 1.4", only: :dev},
       {:phoenix_live_view, "~> 0.20"},
       {:phoenix_ecto, "~> 4.4"},
       {:telemetry, "~> 0.4"},
       {:plug_crypto, "~> 1.2"},
       {:jason, "~> 1.2"},
       {:gettext, "~> 0.18"},
       {:credo, "~> 1.7", only: [:dev, :test]},
       {:excoveralls, "~> 0.15", only: :dev},
       {:dns_cluster, "~> 1.1", only: [:dev, :test]}
     ]
   end
   ```

2. Add to application.ex:

   ```elixir
   def start(type, args) do
     children = [
       MyAppWeb.Telemetry,
       Phoenix.Telemetry,
       MyAppWeb.Endpoint
     ]
   end
   ```

---

## Configuration Options

### Terminal Size

```elixir
# Via environment
TERMINAL_COLS=80 TERMINAL_ROWS=24

# Via code
Terminal.resize("session1", 120, 30)
```

### Theme Selection

```elixir
# Themes available:
# - light
# - dark (default)
# - dracula
# - monokai
# - nord

Terminal.set_theme("session1", "nord")
```

### Buffer Size

```elixir
# Default: 1000 lines
Terminal.set_buffer_size("session1", 500)
```

---

## WebSocket Connections

### Phoenix Channel Integration

```elixir
# Subscribe to terminal topic
@topic "terminal:#{session_id}"

# Handle messages
def handle_info({:out, output}, socket) do
  {:noreply, assign(socket, :output, output)}
end

def handle_info({:cmd, command}, socket) do
  {:noreply, assign(socket, :command, command)}
end
```

---

## Debugging

### View Processes

```bash
# List running terminal sessions
mix ecto.query all(MyApp.TerminalRegistry)

# Inspect GenServer state
:shell |> :gen.call(MyApp.Terminal.Supervisor, {:get, "session1"})
```

### Enable Logging

```elixir
# Add logger
use Phoenix.LiveView

def mount(_params, _session, socket) do
  {:ok, socket |> assign(:debug, true)}
end
```

---

## Common Operations

### Clear Terminal

```elixir
Terminal.clear("session1")
```

### Get History

```elixir
Terminal.History.get_history(%{"session_id" => "session1"})
```

### Run Command

```elixir
Terminal.Supervisor.execute("session1", "ls -la")
```

### Change Directory

```elixir
Terminal.cwd("session1", "/var/log")
```

### Get Working Directory

```elixir
Terminal.getcwd("session1")
```

---

## Advanced Features

### Multi-Session Example

```elixir
defmodule MyApp.Workers.TerminatorLive do
  use MyAppWeb, :live_view

  def mount(%{"sessions" => sessions} = params, _session, socket) do
    # Create multiple terminals
    for session_id <- Enum.map(sessions, &"session_#{@"} do
      {:ok, pid} = MyApp.Terminal.Supervisor.ensure_started(session_id)
      PubSub.subscribe(MyApp, "terminal:#{session_id}")
    end

    {:ok, socket |> assign(:sessions, sessions)}
  end

  def handle_event("run_batch", %{"commands" => cmds}, socket) do
    # Execute multiple commands
    Enum.each(cmds, fn cmd ->
      Terminal.Supervisor.execute(socket.session_id, cmd)
    end)

    {:noreply, socket}
  end
end
```

### Terminal Multiplexer (tmux-like)

```elixir
defmodule MyApp.Terminal.Muxer do
  def spawn_window(title, command, parent_id) do
    MyApp.Terminal.Registry.spawn(title, command, parent_id)
  end

  def attach_window(title, parent_id) do
    # Implement window attachment
  end

  def detach_window(title) do
    # Implement window detachment
  end
end
```

### Terminal Recording

```elixir
defmodule MyApp.Terminal.Recorder do
  def record_session(session_id, file_path) do
    # Record terminal session
    MyApp.Terminal.Session.record(session_id, file_path)
  end

  def replay_session(file_path) do
    # Replay recorded session
    MyApp.Terminal.Session.replay(file_path)
  end
end
```

---

## Troubleshooting

### Issue: Terminal not connecting

1. Check Phoenix.Endpoint is running:

   ```bash
   ps aux | grep mix
   ```

2. Verify socket is configured:

   ```elixir
   # In endpoint.ex
   socket MyAppWeb.Socket, port: "/live"
   ```

### Issue: GenServer crashes

1. Check logs:

   ```bash
   mix ecto.query all(MyApp.Terminal.Supervisor)
   ```

2. Restart supervisor:

   ```bash
   mix ecto.query all(MyApp.Terminal.Supervisor) |> Enum.map(&(MyApp.Terminal.Supervisor.ensure_started/1))
   ```

### Issue: High memory usage

1. Reduce buffer size:

   ```elixir
   Terminal.History.set_buffer_size("session_id", 500)
   ```

2. Monitor processes:

   ```bash
   mix ecto.query all(MyApp.Terminal.Supervisor) |> Enum.map(&:process.info(&1, :memory))
   ```

---

## Best Practices

1. **Always quote string arguments** - Prevents shell injection
2. **Validate input length** - Don't exceed 1000 chars
3. **Use ring buffers** - Don't store full history
4. **Handle process exits** - Gracefully clean up resources
5. **Subscribe to topics** - Maintain clean connections

---

## Next Steps

- [ ] Learn PubSub channels
- [ ] Study GenServer patterns
- [ ] Explore Phoenix LiveView hooks
- [ ] Implement WebSocket upgrade
- [ ] Add session persistence
- [ ] Build multi-user support

---

## Getting Help

- **Documentation**: `/docs/terminal/README.md`
- **API Reference**: `/docs/terminal/API.md`
- **Examples**: `/docs/terminal/EXAMPLES.md`
- **Issues**: [GitHub](https://github.com/your-repo)
