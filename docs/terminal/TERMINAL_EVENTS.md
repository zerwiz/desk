# Terminal Events - Critical Reference

## 🎯 Overview

Terminal events are CRITICAL for making the build work correctly. They're managed via WebSocket subscriptions from the Phoenix terminal API layer that provides real-time terminal output and state updates to the browser.

## 🏗️ Event Flow Architecture

```
┌───┬───┬───┬───┬───┬───┬───┐
│   │   │   │   │   │   │   ▼
│  Elixir Backend   ───► WebSocket ───► Phoenix Server ───► Browser UI
│    Terminal    ───►  Stream      │       │
│   Process      ───►  Handler     │      ┌─┴─┐
│                  │              │      │   │
│                  │    ──►      └───────┤   │
│                  │   Events Queue      │   │
│                  │      │              │   │
│                  └──────┴──────────────└─┬─┘
│                                         │
│   Terminal Process Events               │
│   ├─── Output Events                    │
│   ├─── CWD Change Events                │
│   ├─── Process Exit Events              │
│   └─── Error Events                     │
└───┴───┴───┴───┴───┴───┴───┴───────────┘
```

## 📋 Terminal Event Types

### 1. OutputEvent

```elixir
@type OutputEvent :: %{
  type: :output,
  term_id: number,
  data: {
    content: String,          # Output line text
    timestamp: integer,       # Unix timestamp or millisecond
    type: "stdout" | "stderr" | "error",
    is_new: boolean
  },
  # ... more properties
}
```

### 2. CWDChange Event

```elixir
@type CWDChange :: %{
  type: :cwd_change,
  term_id: number,
  data: {
    cwd: Path.t,             # New working directory
    timestamp: integer,
    is_new: boolean
  }
}
```

### 3. ProcessExit Event

```elixir
@type ProcessExit :: %{
  type: :process_exit,
  term_id: number,
  data: {
    pid: pid(),
    reason: :normal | :kill | {reason(), term()} | :shutdown,
    exit_code: number,
    timestamp: integer
  }
}
```

### 4. ErrorEvent

```elixir
@type ErrorEvent :: %{
  type: :error,
  term_id: number,
  data: {
    message: String,
    timestamp: integer
  }
}
```

### 5. InfoEvent

```elixir
@type InfoEvent :: %{
  type: :info,
  term_id: number,
  data: {
    message: String,
    level: :info | :warning | :success | :debug,
    timestamp: integer
  }
}
```

## 🛠️ Event Handler Functions

### Output Event Handler

```elixir
@doc false
def handle_output_event %{term_id: term_id, data: content} = event do
  # Validate event data
  content |> String.trim() |> then(fn
    "" -> :continue
    _ -> content
  end)
  
  # Format output
  formatted = format_output_content(content, event.type)
  
  # Emit WebSocket event
  broadcast_event {:term_output, term_id} = formatted
end

@doc false
def format_output_content String = content, event_type do
  # Add timestamp
  timestamp = System.monotonic_time(:millisecond)
  
  case event_type do
    "stdout" -> ~s{["#{timestamp}"] #{content |> String.trim() |> indent_lines(2)}] |> List.wrap()}
    "stderr" -> ~s{["#{timestamp}"] [#{content |> String.trim() |> indent_lines(2)}] |> List.wrap()}
    "error"  -> ~s{["#{timestamp}"] ERROR: #{content} |> String.trim() |> indent_lines(2)}] |> List.wrap()}
  end
end
```

### CWD Change Handler

```elixir
@doc false
def handle_cwd_change %{:cwd_change, cwd} = event do
  # Validate path
  path = cwd |> Path.absname() |> Path.relative_to_cwd()
  
  case path do
    "" -> :continue
    _ -> path
  end
end

@doc false
def emit_cwd_change %{cwd: path} = change do
  broadcast_event {:term_cwd_change, path}
end

@doc false
def handle_cwd_change %{:cwd_change, cwd} = event do
  # Get cwd from event
  path = Path.absname(cwd)
  
  # Emit WebSocket event
  broadcast_event {:term_cwd_change, path}
end

@doc false
def broadcast_event %{event: {:term_cwd_change, path}} do
  # Emit to subscribers
  Enum.each(:persistent_term.get(term_id), fn
    {:term_cwd_change, path} ->
      Phoenix.Subscription.publish(subscription, event)
  end)
end
```

### Process Exit Handler

```elixir
@doc false
def handle_process_exit %{:exit, exit_status} = event do
  # Handle terminated process
  case exit_status do
    {:normal, exit_code} -> ~s{exit_code} |> Enum.each(fn
      0 -> :exit_normal
      _ -> :exit_error
    end)
  end
end

@doc false
def handle_process_exit %{:exit, exit_status} do
  # Cleanup terminal state
  {:exit, exit_status} |> TerminalState.update_state()
  
  # Emit exit event
  broadcast_event {:term_process_exit, exit_status}

@impl true
def terminate(_reason, state) do
  # Cleanup terminal state on shutdown
  state.terminals |> Terminals.map(fn
    terminal -> Terminal.stop/1
  end)
  
  # Remove subscriptions
  :persistent_term.delete(term_id)
  
  {:ok, :stop}
end
```

### Error Event Handler

```elixir
@doc false
def handle_error %{message: message} = event do
  # Log error
  error = Logger.error("Terminal error: #{message}")
  
  # Emit error event
  broadcast_event {:term_error, message}
end

@doc false
def handle_error %{:error, message} = event do
  # Validate error
  message |> String.trim() |> then(fn
    "" -> :continue
    _ -> message
  end)
  
  # Broadcast error
  broadcast_event {:term_error, message}
end

@doc false
def broadcast_event %{event: {:term_error, message}} do
  # Emit to UI
  Phoenix.Subscription.publish(subscription, event)
end
```

### Info Event Handler

```elixir
@doc false
def handle_info %{level: level, message: message} = event do
  # Handle info event
  case level do
    # Info level
    :info -> broadcast_event {:term_info, message}
    
    # Warning level  
    :warning -> broadcast_event {:term_warning, message}
    
    # Success level
    :success -> broadcast_event {:term_success, message}
    
    # Debug level
    :debug -> broadcast_event {:term_debug, message}
    
    _ -> :continue
  end
end
```

## 🔌 Event Subscription Pattern

### Subscription Management

```elixir
@doc false
def handle_event {:join, _ref}, msg do
  # Subscribe to terminal event
  %TerminalEvent{
    type: :output,
    term_id: id,
    data: output
  } = Jason.decode!(msg)
  
  {:noreply, assigns}
end

# Handle output event
def handle_event {:join, _ref}, msg do
  # Subscribe to terminal event
  %TerminalEvent{
    type: :output,
    term_id: id,
    data: output
  } = Jason.decode!(msg)
  
  {:noreply, assigns}
end

# Handle cwd change
def handle_event {:join, _ref}, msg do
  # Subscribe to terminal event
  %TerminalEvent{
    type: :cwd_change,
    cwd: path
  } = Jason.decode!(msg)
  
  {:noreply, assigns}
end
```

## 📦 Terminal Output Line Handler

### Output Line Renderer

```elixir
@doc false
def handle_output_line {output, content} = line do
  # Format output line
  formatted = line |> then(fn
    line ->
      %TerminalOutput{
        content: line,
        timestamp: System.monotonic_time(:millisecond),
        is_new: true
      }
  end)
  
  # Emit to subscribers
  broadcast_event {output, formatted}
end

@doc false
def handle_output_line {output, content} = line do
  # Add to output buffer
  add_output_content(line.terminal_id, line.content)
  
  # Emit with timestamp
  formatted = %TerminalOutput{
    content: content,
    timestamp: line.timestamp,
    type: line.type,
    is_new: line.is_new
  }
  
  Phoenix.Subscription.publish(subscription, formatted)
end

@doc false
def emit_output_buffer %{output, term_id} do
  # Emit output buffer
  broadcast_event {term_id, output}
end
```

## 🚀 Terminal Resize Handler

### Resize Event Handler

```elixir
@doc false
def handle_resize %{width, height} = size do
  # Handle terminal resize
  term = get_terminal(term_id)
  
  # Notify terminal process
  term.pid |> send_event({:resize_event, size})
  
  # Update term size state
  update_terminal_size(term_id, size)
end

@doc false
def handle_resize %{width: width, height: height} do
  # Resize terminal container
  update_terminal_size(term_id, size)
end
```

## 📊 Event Statistics

### Event Metrics

```elixir
@doc false
def handle_event %{type: :output, data: output} = event do
  # Track output events
  output_events_count = event.output_events_count + 1
  
  # Track error events
  error_events_count = event.error_events_count + 1
  
  # Track CWD events
  cwd_events_count = event.cwd_events_count + 1
  
  # Emit metrics
  emit_metrics %{
    output: output_events_count,
    error: error_events_count,
    cwd: cwd_events_count
  }
end
```

## 🔍 Event Filtering

### Event Filter Pattern

```elixir
@doc false
def handle_event %{type: :output, term_id: term_id} = event do
  # Filter output events
  case event.term_id do
    id when id == term_id ->
      # Emit output event
      emit_event event
      
    _ ->
      # Skip event
      {:noreply, assigns}
  end
end

def handle_event %{cwd_change, cwd: path, term_id: term_id} = event do
  # Filter cwd events
  path |> Path.absname() |> then(fn
    path when path == term.cwd ->
      emit_event event
      
    _ ->
      {:noreply, assigns}
  end)
  
  {:noreply, assigns}
end

def handle_event %{process_exit, pid: pid, term_id: term_id} = event do
  # Filter process exit events
  term = get_terminal(term_id)
  
  case term.pid when pid == term.pid do
    true ->
      emit_event event
    false ->
      {:noreply, assigns}
  end
end
```

## 📖 Related Documentation

- `docs/terminal/TERMINAL_ARCHITECTURE.md` - Core architecture
- `docs/terminal/TERMINAL_OUTPUT.md` - Output line rendering
- `docs/terminal/TERMINAL_SECURE.md` - Secure terminal patterns
- `docs/TECHNICAL_VIEW_REFERENCE.md` - Core technical reference

---

## 📝 Architecture Philosophy

Terminal events must be:
- **Streamed** - Events flow continuously without blocking
- **Filtered** - UI subscribes to specific events only
- **Type-safe** - Events match TypeScript types
- **Categorized** - Different event types handled separately

This architecture ensures:
- Terminal output is real-time via event streams
- CWD changes propagate instantly
- Errors are handled and reported safely
- UI state is consistent across all events
