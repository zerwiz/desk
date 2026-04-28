defmodule MyAppWeb.TerminalLive do
  @moduledoc """
  Terminal LiveView for persistent terminal sessions.

  Manages terminal session lifecycle, handles client input/output,
  and renders Xterm.js terminal interface in browser.

  ## Features
  - Persistent terminal sessions that survive page refreshes
  - Real-time output broadcasting via Phoenix.PubSub
  - Ring buffer history management
  - Client keyboard event forwarding

  ## Usage
  ```elixir
  socket MyAppWeb.Socket, port: /live
  live MyAppWeb.TerminalLive, :terminal,
    session_id: "123456789"
  ```
  """

  use MyAppWeb, :live_view

  alias MyApp.Terminal
  alias Phoenix.PubSub

  @doc """
  Handle socket mount.

  Ensures terminal session is running and subscribes to outputs.

  ## Parameters
  - `params`: Session ID params
  - `session`: Current session state

  ## Returns
  `{:ok, state}`
  """
  def mount(%{"session_id" => session_id} = params, _session, socket) do
    # Ensure terminal session exists
    {:ok, pid} = Terminal.Supervisor.ensure_started(session_id)

    # Subscribe to session topic
    PubSub.subscribe(MyApp, "terminal:#{session_id}")

    # Get initial state and history
    {:ok, history} = Terminal.History.get_history(%{"session_id" => session_id})

    # Set initial state with history
    socket =
      socket
      |> assign(:session_id, session_id)
      |> assign(:history, history)
      |> assign(:output_cursor, [])
      |> assign(:buffer_size, 1000)
      |>assign(:theme, "default")

    {:ok, socket}
  end

  @doc """
  Handle keyboard events from client.

  """
  def handle_event("keyboard_event", %{"keydown" => {:keys, key}} = %{"key" => event}, socket) do
    # Forward keystroke to terminal session
    event = event |> Map.from_struct() |> elem(:raw)
    {:noreply, socket |> assign(:key_event, event)}
  end

  @doc """
  Handle client input command.

  """
  def handle_event("user_input", %{"command" => input}, socket) do
    # Send input to terminal session
    {:noreply, socket |> assign(:input, input)}
  end

  @impl true
  def handle_info({:history, history}, socket) do
    {:noreply, assign(socket, :history, history)}
  end

  @impl true
  def handle_info({:cursor, cursor}, socket) do
    {:noreply, assign(socket, :cursor, cursor)}
  end

  @impl true
  def handle_info({:theme, theme}, socket) do
    {:noreply, assign(socket, :theme, theme)}
  end

  @impl true
  def handle_info({:output, output}, socket) do
    {:noreply, assign(socket, :output, output)}
  end

  @impl true
  def handle_info({:buffer, buffer}, socket) do
    {:noreply, assign(socket, :buffer, buffer)}
  end

  @doc """
  Handle mount callbacks for state updates.

  # Example usage:
  handle_event("mount_event", %{}, %{})
  """
  def handle_event("mount_event", %{}, %{}) do
    {:noreply, nil}
  end

  @doc """
  Handle keyboard input events.

  # Example usage:
  handle_event("input_event", %{"input" => "command"}, %{})
  """
  def handle_event("input_event", %{"input" => input}, %{}) do
    {:noreply, nil}
  end

  @doc """
  Handle client resize events.

  # Example usage:
  handle_event("resize_event", %{"cols": 80, "rows": 24}, %{})
  """
  def handle_event("resize_event", %{"cols" => cols, "rows" => rows}, socket) do
    Terminal.Supervisor.resize(socket.session_id, cols, rows)
    {:noreply, socket}
  end

  @doc """
  Clear terminal output.

  # Example usage:
  handle_event("clear_event", %{}, socket)
  """
  def handle_event("clear_event", _, socket) do
    Terminal.Supervisor.clear(socket.session_id)
    {:noreply, socket}
  end

  @doc """
  Execute command in terminal.

  # Example usage:
  handle_event("exec_event", %{"command" => "ls -la"}, socket)
  """
  def handle_event("exec_event", %{"command" => command}, socket) do
    Terminal.Supervisor.execute(socket.session_id, command)
    {:noreply, socket}
  end

  @doc """
  Handle keyboard events from terminal.
  
  # Example usage:
  handle_event("cursor_input", %{"input" => "text"}, socket)
  """
  def handle_event("cursor_input", %{"input" => input}, socket) do
    # Forward cursor input to terminal
    {:noreply, socket |> assign(:cursor_text, input)}
  end

  @doc """
  Set cursor position.
  
  # Example usage:
  handle_event("cursor_position", %{"column": 42, "row": 3}, socket)
  """
  def handle_event("cursor_position", %{"column" => column, "row" => row}, socket) do
    Terminal.Supervisor.set_cursor(socket.session_id, column, row)
    {:noreply, socket}
  end

  @doc """
  Handle theme changes.
  
  # Example usage:
  handle_event("theme_change", %{"theme" => "dark"}, socket)
  """
  def handle_event("theme_change", %{"theme" => theme}, socket) do
    Terminal.Supervisor.set_theme(socket.session_id, theme)
    {:noreply, socket}
  end

  @doc """
  Handle terminal state changes.
  
  # Example usage:
  handle_event("state_change", %{"state" => :ready}, socket)
  """
  def handle_event("state_change", %{"state" => state}, socket) do
    {:noreply, assign(socket, :state, state)}
  end

end
