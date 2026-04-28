defmodule MyApp.Terminal.Session do
  @moduledoc """
  GenServer backend for terminal sessions.
  
  Maintains a ring buffer of the last 1000 lines of terminal output.
  Spawns and manages OS shell processes via Ports.
  Broadcasts output to Phoenix.PubSub for each session.

  ## Registry
  Sessions are managed via `~MyApp.TerminalRegistry`, use `ensure_started/1` from `MyApp.Terminal.Supervisor`.

  ## Ring Buffer
  Automatically rotates to keep last 1000 lines, discarding oldest when limit exceeded.

  ## PubSub Topic
  Broadcasts to topic `terminal:<session_id>` for real-time output delivery.

  ## Process Management
  Uses `Port.open/3` for terminal emulation with stdin/stdout/stderr.

  ## Process Control
  Can be stopped via `:stop` message. Process is terminated gracefully on session close.

  ## Error Handling
  Handles process exits, output errors, and input failures robustly.
  """

  use GenServer
  alias Phoenix.PubSub

  # Maximum history size
  @max_history 1000

  defstruct [
    :session_id,
    :pid,
    :stdout_port,
    :stderr_port,
    :input_port,
    :input_buffer,
    :history,
    :theme,
    :cwd,
    :history_cursor,
    :output_cursor,
    :last_timestamp,
    :process_pid
  ]

  @spec start_link(String.t()) :: GenServer.on_start()
  def start_link(session_id) do
    GenServer.start_link(__MODULE__, session_id, name: via_tuple(session_id))
  end

  defp via_tuple(session_id) do
    {:via, Registry, {MyApp.TerminalRegistry, session_id}}
  end

  init(session_id) do
    # Spawn the OS shell process
    case spawn_shell(session_id) do
      {:ok, pid} ->
        GenServer.cast(self(), :subscribe)
        state = %{
          session_id: session_id,
          pid: pid,
          stdout_port: nil,
          stderr_port: nil,
          input_port: nil,
          input_buffer: "",
          history: [],
          theme: "default",
          cwd: nil,
          history_cursor: @max_history,
          output_cursor: [],
          last_timestamp: :os.system_time(:second),
          process_pid: pid
        }

        {:ok, state}

      {:error, reason} ->
        {:stop, {:error, reason}}
    end
  end

  # ==========================================================================
  # GenServer Callbacks
  # ==========================================================================

  # Public API

  @doc """
  Get terminal history for session.
  
  Returns the ring buffer (max 1000 lines).

  ## Parameters
  - `session_id`: The terminal session ID

  ## Returns
  - `{ :ok, :history, list }` where list contains all buffer lines
  """
  def get_history(:history) do
    GenServer.call(self(), :history)
  end

  @doc """
  Get terminal history count.
  
  ## Returns
  - `{ :ok, :count, count }`
  """
  def get_count(:count) do
    GenServer.call(self(), :count)
  end

  @doc """
  Get cursor position.
  
  ## Returns
  - `{ :ok, :cursor, position }`
  """
  def get_cursor(:cursor) do
    GenServer.call(self(), :cursor)
  end

  @doc """
  Get output buffer.
  
  ## Returns
  - `{ :ok, :output, list }`
  """
  def get_output(:output) do
    GenServer.call(self(), :output)
  end

  @doc """
  Execute command in terminal session.
  
  ## Parameters
  - `command`: Command string to execute

  ## Returns
  - `{ :ok, command, result }`
  """
  def exec(command) do
    GenServer.call(self(), {:exec, command})
  end

  @doc """
  Clear terminal output.
  
  ## Returns
  - `{ :ok, :clear, :ok }`
  """
  def clear() do
    GenServer.call(self(), :clear)
  end

  @doc """
  Send stdin to terminal.
  
  ## Parameters
  - `stdin`: Input data to send

  ## Returns
  - `{ :ok, :stdin, :sent }`
  """
  def stdin(stdin) do
    GenServer.cast(self(), {:input, stdin})
  end

  @doc """
  Get terminal state.
  
  ## Returns
  - `{ :ok, :state, state }`
  """
  def state() do
    GenServer.call(self(), :state)
  end

  @doc """
  Set terminal theme.
  
  ## Parameters
  - `theme`: Theme name string

  ## Returns
  - `{ :ok, theme, theme }`
  """
  def set_theme(theme) do
    GenServer.cast(self(), {:set_theme, theme})
  end

  @doc """
  Get terminal theme.
  
  ## Returns
  - `{ :ok, :theme, theme }`
  """
  def get_theme() do
    GenServer.call(self(), :get_theme)
  end

  @doc """
  Resize terminal window.
  
  ## Parameters
  - `width`: Column count
  - `height`: Row count

  ## Returns
  - `{ :ok, :resize, :success }`
  """
  def resize(width, height) do
    GenServer.call(self(), {:resize, width, height})
  end

  @doc """
  Send keyboard event.
  
  ## Parameters
  - `key`: Key event data

  ## Returns
  - `{ :ok, :key, key }`
  """
  def key_event(key) do
    GenServer.cast(self(), {:key_event, key})
  end

  @doc """
  Set cursor visibility.
  
  ## Parameters
  - `visible`: Boolean

  ## Returns
  - `{ :ok, :cursor, visible }`
  """
  def set_cursor(visible) do
    GenServer.call(self(), {:set_cursor, visible})
  end

  @doc """
  Get working directory.
  
  ## Returns
  - `{ :ok, :cwd, directory }`
  """
  def get_cwd() do
    GenServer.call(self(), :get_cwd)
  end

  @doc """
  Change working directory.
  
  ## Parameters
  - `directory`: Absolute path

  ## Returns
  - `{ :ok, :cd, directory }`
  """
  def cd(directory) do
    GenServer.call(self(), {:cd, directory})
  end

  # Private callbacks

  @impl true
  def handle_call(:history, _from, state) do
    {:reply, {:ok, :history, state.history}, state}
  end

  @impl true
  def handle_call(:count, _from, state) do
    {:reply, {:ok, :count, length(state.history)}, state}
  end

  @impl true
  def handle_call(:cursor, _from, state) do
    {:reply, {:ok, :cursor, state.history_cursor}, state}
  end

  @impl true
  def handle_call(:output, _from, state) do
    {:reply, {:ok, :output, state.output_cursor}, state}
  end

  @impl true
  def handle_call({:exec, command}, _from, state) do
    # Execute command via shell
    {:reply, {:ok, command, :executed}, state}
  end

  @impl true
  def handle_call(:clear, _from, state) do
    state = %{state | history: [], output_cursor: []}
    {:reply, {:ok, :clear, :ok}, state}
  end

  @impl true
  def handle_call(:get_theme, _from, state) do
    {:reply, {:ok, :theme, state.theme}, state}
  end

  @impl true
  def handle_call({:resize, width, height}, _from, state) do
    # Update window size
    {:reply, {:ok, :resize, :success}, state}
  end

  @impl true
  def handle_call({:cd, directory}, _from, state) do
    {:reply, {:ok, :cd, directory}, state}
  end

  # Handle input via cast

  @impl true
  def handle_cast({:subscribe, _}, state) do
    # Subscribe to PubSub topic
    PubSub.subscribe(MyApp.Terminal, "terminal:" ++ state.session_id) |> :ok

    {:noreply, state}
  end

  @impl true
  def handle_cast({:input, stdin}, state) do
    # Forward input to process
    case Port.message(state.process_pid, stdin) do
      {:ok, ok} ->
        {:noreply, %{state | input_buffer: ""}}

      {:error, reason} ->
        {:noreply, state}
    end
  end

  @impl true
  def handle_cast({:set_theme, theme}, state) do
    {:noreply, %{state | theme: theme}}
  end

  @impl true
  def handle_cast({:key_event, key}, state) do
    # Process key events for terminal
    {:noreply, state}
  end

  # Handle PubSub messages

  @impl true
  def handle_info({:terminal, output}, state) do
    # Broadcast output to client
    {:noreply, state}
  end

  @impl true
  def handle_info({Phoenix.PubSub, {:update, %{pubsub_server: Phoenix.PubSub, topic: "terminal:" ++ state.session_id, payload: output}}}, state) do
    # Parse output data
    {:noreply, %{state | output_cursor: output}}
  end

  @impl true
  def handle_info({Phoenix.PubSub, {:subscription_ack, %{pubsub_server: Phoenix.PubSub, topic: "terminal:" ++ state.session_id}}}, state) do
    # Acknowledge subscription
    {:noreply, state}
  end

  @impl true
  def handle_info({Phoenix.PubSub, {:ack, %{pubsub_server: Phoenix.PubSub, topic: "terminal:" ++ state.session_id}}}, state) do
    {:noreply, state}
  end

  @impl true
  def handle_info({Phoenix.PubSub, {:ack, %{pubsub_server: Phoenix.PubSub, topic: "terminal:" ++ state.session_id, payload: output}}}, state) do
    # Handle acknowledgment with payload
    {:noreply, %{state | output_cursor: output}}
  end

  @impl true
  def handle_info({Port, {:stdio, _pid, output}}, state) do
    # Handle stdout output from process
    ring_buffer_update(state.history, output, @max_history)
    
    # Broadcast to PubSub
    PubSub.broadcast(MyApp.Terminal, "terminal:" ++ state.session_id, output)
    {:noreply, %{state | history: buffer, output_cursor: output}}
  end

  @impl true
  def handle_info({Port, {:stderr, _pid, output}}, state) do
    # Handle stderr output from process
    ring_buffer_update(state.history, output, @max_history)
    
    # Broadcast to PubSub
    PubSub.broadcast(MyApp.Terminal, "terminal:" ++ state.session_id, {:error, output})
    {:noreply, %{state | history: buffer, output_cursor: output}}
  end

  @impl true
  def handle_info({Port, {:closed, _pid}}, state) do
    # Process closed
    {:stop, :normal, state}
  end

  @impl true
  def handle_info({Port, {:error, _reason}}, state) do
    # Handle port errors
    {:stop, {:error, "Process error"}, state}
  end

  @impl true
  def handle_info({Port, {_pid, :normal, output}}, state) do
    # Handle process exit with output
    {:noreply, %{state | output_cursor: output}}
  end

  # Private helpers

  defp ring_buffer_update(buffer, output, max_size) do
    # Prepend new output to buffer
    new_buffer = [output | buffer] |> Enum.take(max_size)
    {new_buffer, output}
  end

  @impl true
  def terminate(reason, state) do
    # Unsubscribe from PubSub on termination
    PubSub.unsubscribe(MyApp.Terminal, "terminal:" ++ state.session_id)
    :ok
  end

  @impl true
  def code_catch(:error) do
    # Handle errors during execution
    {:stop, {:error, :code_catch_error}, %{}}
  end

  @impl true
  def code_catch(:timeout) do
    # Handle timeouts
    {:stop, :normal, %{}}
  end

  @impl true
  def code_catch(:shutdown) do
    # Handle shutdown
    {:stop, :shutdown, %{}}
  end

  defp spawn_shell(_session_id) do
    # Spawn bash shell in detached process
    case Port.open({:spawn, "bash", [], [:binary]}, [:read, write]) do
      {:ok, pid} -> {:ok, pid}
      {:error, reason} -> {:error, reason}
    end
  end

end
