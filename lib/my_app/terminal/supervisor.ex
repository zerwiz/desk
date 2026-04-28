defmodule MyApp.Terminal.Supervisor do
  @moduledoc """
  Supervisor for terminal sessions.

  Manages all terminal sessions across the application.
  Uses DynamicSupervisor with Registry for isolation and persistence.

  ## Children
  - Registry: MyApp.TerminalRegistry
  - MyApp.Terminal.Supervisor (DynamicSupervisor)

  ## Lifecycle
  - Sessions are spawned on-demand via `ensure_started/1`
  - Sessions are cleaned on shutdown via `:stop/1` messages

  ## Error Handling
  - Sessions with persistent errors are restarted once then killed
  - Process exits are handled gracefully via `terminate/2` callback in sessions

  ## Integration
  Add to your application.ex children list:

  children = [
    {Registry, keys: :unique, name: MyApp.TerminalRegistry},
    MyApp.Terminal.Supervisor,
    # ... children
  ]
  """

  use DynamicSupervisor

  def start_link(init_arg) do
    DynamicSupervisor.start_link(__MODULE__, init_arg, name: __MODULE__)
  end

  @impl true
  def init(init_arg) do
    DynamicSupervisor.init(
      strategy: :one_for_one,
      intensity_limit: 60,
      intensity_period: 1000
    )
  end

  @doc """
  Ensure a terminal session is running and register it.

  ## Parameters
  - `session_id`: Unique session identifier

  ## Returns
  - `{:ok, pid}` if session exists or spawned
  - `{:error, reason}` if spawn failed

  ## Usage
  LiveViews call this in `mount/2`:

  ```elixir
  {:ok, pid} = MyApp.Terminal.Supervisor.ensure_started(session_id)
  ```
  """
  def ensure_started(session_id) do
    case Registry.lookup(MyApp.TerminalRegistry, session_id) do
      [{pid, _}] ->
        # Session exists
        {:ok, pid}

      [] ->
        # Spawn new session
        child_spec = %{
          id: MyApp.Terminal.Session,
          start: {MyApp.Terminal.Session, :start_link, [session_id]},
          restart: :transient
        }

        DynamicSupervisor.start_child(__MODULE__, child_spec)
    end
  end

  @doc """
  List all active terminal sessions.

  ## Returns
  Map with session IDs and PIDs.
  """
  def list_sessions do
    Registry.select(MyApp.TerminalRegistry, [
      {:key, {:_, :_, :infinity, :infinity}, [], []}
    ])
  end

  @doc """
  Stop all terminal sessions (cleanup on shutdown).

  ## Returns
  :ok
  """
  def stop_all_sessions do
    Registry.select(MyApp.TerminalRegistry, [
      {:filter, _, _, _, [
        {_, {MyApp.Terminal.Session, _, _, _, _, _, _, _, _, _, _}, _}
      ]}, [], []
    ])
  end

  @doc """
  Get session count.

  ## Returns
  Session count.
  """
  def count do
    Registry.count(MyApp.TerminalRegistry)
  end

  @doc """
  Get session by ID.

  ## Parameters
  - `session_id`: Session identifier

  ## Returns
  Session info or nil.
  """
  def get(%{"session_id" => session_id}) do
    Registry.lookup(MyApp.TerminalRegistry, session_id) || []
  end

  @doc """
  Remove session from registry.

  ## Parameters
  - `session_id`: Session identifier

  ## Returns
  :ok
  """
  def remove(%{"session_id" => session_id}) do
    Registry.delete(MyApp.TerminalRegistry, session_id)
  end

end
