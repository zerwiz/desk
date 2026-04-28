# Terminal Commands Reference

## GenServer API

### Start Terminal Session

```elixir
MyApp.Terminal.Supervisor.ensure_started(session_id)

# Returns: {:ok, pid} or {:error, reason}

# Example:
{:ok, pid} = MyApp.Terminal.Supervisor.ensure_started("my_terminal_123")
IO.inspect(pid, label: "Terminal PID")
```

### Stop Terminal Session

```elixir
MyApp.Terminal.Registry.remove(%{"session_id" => session_id})

# Returns: :ok

# Example:
MyApp.Terminal.Registry.remove(%{"session_id" => "my_terminal_123"})
```

### Execute Command

```elixir
MyApp.Terminal.History.run(%{
  session_id: session_id,
  command: "ls -la"
})

# Returns: {:ok, output}

# Example:
MyApp.Terminal.History.run(%{
  session_id: "session1",
  command: "cat /etc/passwd"
}) |> then(&IO.inspect(&1))
```

### Clear Terminal Output

```elixir
MyApp.Terminal.History.clear(%{"session_id" => "session1"})

# Returns: :ok

# Example:
MyApp.Terminal.History.clear(%{"session_id" => "session1"})
```

### Get Terminal State

```elixir
MyApp.Terminal.Session.get(%{"session_id" => "session1"})

# Returns: %{pid: pid, cwd: "/home/user", theme: "dark"}

# Example:
state = MyApp.Terminal.Session.get(%{"session_id" => "session1"})
IO.inspect(state, label: "Terminal State")
```

---

## Registry API

### Register Session

```elixir
MyApp.Terminal.Registry.register(session_id, gen_server_pid)

# Returns: :ok or {:error, :already_registered}

# Example:
:ok = MyApp.Terminal.Registry.register("session1", pid_of_gen_server)
```

### Lookup Session

```elixir
MyApp.Terminal.Registry.lookup(%{"session_id" => "session1"})

# Returns: pid or nil if not found

# Example:
pid = MyApp.Terminal.Registry.lookup(%{"session_id" => "session1"})
IO.inspect(pid, label: "Found PID")
```

### Remove Session

```elixir
MyApp.Terminal.Registry.remove(%{"session_id" => "session1"})

# Returns: :ok or {:error, :not_found}

# Example:
:ok = MyApp.Terminal.Registry.remove(%{"session_id" => "session1"})
```

---

## PubSub API

### Subscribe to Terminal

```elixir
Phoenix.PubSub.subscribe(MyApp, "terminal:#{session_id}")

# Returns: :ok

# Example:
Phoenix.PubSub.subscribe(MyApp, "terminal:session1")
```

### Subscribe to All Terminals

```elixir
Phoenix.PubSub.subscribe(MyApp, "terminal:")

# Returns: :ok

# Example:
Phoenix.PubSub.subscribe(MyApp, "terminal:")
# Receives updates from all terminals
```

### Broadcast Message

```elixir
Phoenix.PubSub.broadcast(MyApp, "terminal:#{session_id}", output)

# Returns: :ok

# Example:
Phoenix.PubSub.broadcast(MyApp, "terminal:session1", "Command output here")
```

---

## History API

### Get History

```elixir
MyApp.Terminal.History.get(%{"session_id" => "session1"})

# Returns: [%{line: "output", timestamp: ~U[...]}]

# Example:
history = MyApp.Terminal.History.get(%{"session_id" => "session1"})
IO.inspect(history[:lines], limit: 10)
```

### Set Buffer Size

```elixir
MyApp.Terminal.History.set_buffer_size(session_id, size)

# Returns: :ok

# Example:
:ok = MyApp.Terminal.History.set_buffer_size("session1", 500)
```

### Clear History

```elixir
MyApp.Terminal.History.clear(%{"session_id" => "session1"})

# Returns: :ok

# Example:
:ok = MyApp.Terminal.History.clear(%{"session_id" => "session1"})
```

### Error History

```elixir
MyApp.Terminal.History.error(%{
  session_id: "session1",
  error: "Command failed"
})

# Returns: :ok

# Example:
:ok = MyApp.Terminal.History.error(%{
  session_id: "session1",
  error: "Command invalid"
})
```

---

## Terminal Operations

### Resize Terminal

```elixir
MyApp.Terminal.Resize.resize(%{
  session_id: "session1",
  cols: 80,
  rows: 24
})

# Returns: :ok

# Example:
:ok = MyApp.Terminal.Resize.resize(%{
  session_id: "session1",
  cols: 160,
  rows: 50
})
```

### Set Theme

```elixir
MyApp.Terminal.set_theme(%{
  session_id: "session1",
  theme: "nord"
})

# Themes: light, dark, dracula, monokai, nord

# Example:
MyApp.Terminal.set_theme(session_id: "session1", theme: "dracula")
```

### Get Working Directory

```elixir
MyApp.Terminal.getcwd(%{"session_id" => "session1"})

# Returns: path string

# Example:
"/home/user/projects" = MyApp.Terminal.getcwd(%{"session_id" => "session1"})
```

### Change Working Directory

```elixir
MyApp.Terminal.chdir(%{
  session_id: "session1",
  dir: "/var/log"
})

# Returns: :ok or {:error, reason}

# Example:
:ok = MyApp.Terminal.chdir(%{
  session_id: "session1",
  dir: "/etc"
})
```

---

## Batch Operations

### Execute Multiple Commands

```elixir
MyApp.Terminal.History.batch(%{
  session_id: session_id,
  commands: [
    "ls -la",
    "pwd",
    "whoami"
  ]
})

# Returns: [{:ok, output}, {:ok, output}, {:ok, output}]

# Example:
results = MyApp.Terminal.History.batch(%{
  session_id: "session1",
  commands: ["ls -la", "pwd", "cat /etc/passwd"]
})
```

### Send Input

```elixir
MyApp.Terminal.History.send(%{
  session_id: "session1",
  input: "echo hello"
})

# Returns: :ok

# Example:
:ok = MyApp.Terminal.History.send(%{
  session_id: "session1",
  input: "date"
})
```

---

## Process Information

### Get Process Info

```elixir
:process.info(pid, :memory)

# Returns: %{heap_size, stack_size, ...}

# Example:
{:heap, 1024*1024} = :process.info(pid, :memory)
```

### Monitor Process

```elixir
MyApp.Terminal.Registry.monitor(pid)

# Returns: :ok

# Example:
:ok = MyApp.Terminal.Registry.monitor(pid)
```

---

## Error Handling

### Handle GenServer Errors

```elixir
case MyApp.Terminal.Supervisor.ensure_started(session_id) do
  {:ok, pid} -> IO.puts("Started")
  {:error, reason} -> IO.puts("Failed: #{inspect(reason)}")
end
```

### Catch Broadcast Errors

```elixir
try do
  Phoenix.PubSub.broadcast(MyApp, "terminal:session1", output)
rescue
  e -> IO.puts("Broadcast failed: #{inspect(e)}")
end
```

---

## Examples

### Full Session Example

```elixir
# Create session
{:ok, pid} = MyApp.Terminal.Supervisor.ensure_started("my_terminal")

# Subscribe to updates
Phoenix.PubSub.subscribe(MyApp, "terminal:my_terminal")

# Execute command
Phoenix.PubSub.broadcast(MyApp, "terminal:my_terminal", "echo Hello")

# Read output from PubSub
Phoenix.PubSub.subscribe(MyApp, "terminal:my_terminal", :receive)

# Execute multiple commands
results = MyApp.Terminal.History.batch(%{
  session_id: "session1",
  commands: [
    "ls -la",
    "pwd",
    "whoami"
  ]
})

# Get state
state = MyApp.Terminal.Session.get(pid)
IO.inspect(state, label: "Terminal State")
```

### LiveView Integration

```elixir
# In LiveView mount
{:ok, socket} = MyApp.Terminal.Supervisor.ensure_started(@session_id)
Phoenix.PubSub.subscribe(MyApp, "terminal:#{@session_id}")

# In handle_event
def handle_event("command", %{"cmd" => cmd}, socket) do
  MyApp.Terminal.History.run(%{
    session_id: @session_id,
    command: cmd
  })
  
  {:noreply, socket}
end

# In handle_info
def handle_info({:output, output}, socket) do
  {:noreply, assign(socket, :output, output)}
end
```

### WebSocket Example

```elixir
# In Phoenix.Endpoint
channel MyAppWeb.Socket, "terminal:#{socket.session_id}" do
  Phoenix.PubSub.subscribe(MyApp, "terminal:#{socket.session_id}")
  Phoenix.PubSub.subscribe(MyApp, "terminal:")
end

def handle_info({:out, output}, socket) do
  {:ok, %{payload: output}}
end
```

---

## Complete Workflow

```elixir
# 1. Start terminal
{:ok, pid} = MyApp.Terminal.Supervisor.ensure_started(session_id)

# 2. Subscribe to pubsub
Phoenix.PubSub.subscribe(MyApp, "terminal:#{session_id}")

# 3. Handle commands
def handle_event("run", %{"command" => command}, socket) do
  MyApp.Terminal.History.run(%{
    session_id: session_id,
    command: command
  })
  
  {:noreply, socket}
end

# 4. Handle output
def handle_info({:output, output}, socket) do
  {:noreply, assign(socket, :output, output)}
end

# 5. Cleanup on disconnect
def mount(params, session, socket) do
  {:ok, socket |> assign(:session_id, params["session_id"])}
end

def terminate(reason, _state) do
  MyApp.Terminal.Registry.remove(%{"session_id" => @session_id})
end
```

---

## Advanced Patterns

### Multi-Session Manager

```elixir
defmodule MyApp.Terminal.Manager do
  def start_sessions(count) do
    for i <- 1..count do
      {:ok, pid} = MyApp.Terminal.Supervisor.ensure_started("session_i_#{i}")
      [pid: pid, id: "session_i_#{i}", port: Port.open({:spawn, "bash"})]
    end
  end
end

defmodule MyApp.LiveView.TerminalManagerLive do
  use MyAppWeb, :live_view

  def mount(_params, _session, socket) do
    count = 3
    {:ok, socket |> assign(:sessions, count)}
  end
end

def handle_event("create_more", %{"count" => count}, socket) do
  MyApp.TerminalManager.create_sessions(count - socket.assigns.sessions)
  {:noreply, socket}
end
end

def handle_info({:create}, socket) do
  MyApp.TerminalManager.create_sessions(socket.assigns.sessions)
  {:noreply, socket}
end
end

def handle_event("stop_all", %{}, socket) do
  MyApp.Terminal.Registry.delete_all_terminals(socket.assigns.sessions)
  {:noreply, socket}
end
end
```

---

## Performance Tips

1. **Batch commands**: Execute multiple commands at once
2. **Use ring buffers**: Don't store full history
3. **Monitor memory**: Check process memory usage
4. **Timeout idle sessions**: Auto-close inactive terminals
5. **Limit concurrent sessions**: Max 100 typical

---

## Security Considerations

### Prevent Shell Injection

```elixir
def unsafe_command(command) do
  # Dangerous: shell executes literally
  system(command)
end

def safe_command(command) do
  # Safe: quote and validate
  command |> String.trim() |> validate_length() |> execute()
end

def validate_length(command) do
  case byte_size(command) do
    len when len > 1000 -> {:error, "Too long"}
    len when len < 1 -> {:error, "Empty"}
    len -> {:ok, command}
  end
end
```

### Validate Commands

```elixir
def allowed_commands do
  [
    "ls",
    "pwd",
    "whoami",
    "date",
    "echo"
  ]
end

def allow?(command) do
  base = String.split(command)[0]
  case List.keyfind(allowed(), base) do
    nil -> {:error, "Not allowed"}
    _ -> {:ok, command}
  end
end
```

---

## Next Steps

- [ ] Complete API Reference
- [ ] Add more examples
- [ ] Add troubleshooting guide
- [ ] Add security patterns
- [ ] Add performance monitoring
