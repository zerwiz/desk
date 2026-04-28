defmodule MyApp.Terminal.Factory do
  @moduledoc """
  Terminal Process Factory
  Creates terminal-specific processes
  """
  
  require Logger
  
  use GenServer
  
  @doc "start_link/3 - Start a new terminal process"
  def start_link([terminal_id, agent_id] = args) do
    GenServer.start_link(__MODULE__, args)
  end
  
  @doc "init/1 - Initialize a terminal"
  def init([terminal_id, agent_id]) do
    echo = MyApp.Terminal.Processes.Echo.start_link(
      terminal_id,
      opts: %{
        id: "echo",
        name: "#{terminal_id}_echo",
        path: ""
      }
    )
    
    overwrite = MyApp.Terminal.Processes.OverWrite.start_link(
      terminal_id,
      opts: %{
        id: "overwrite",
        name: "#{terminal_id}_overwrite",
        path: ""
      }
    )
    
    # Create terminal process
    terminal = MyApp.Terminal.TerminalImpl.start_link(%{
      terminal_id: terminal_id
    })
    
    {:ok, %{terminal: terminal, echo: echo, overwrite: overwrite}}
  end
  
  @doc "get_process/2 - Get a process reference"
  def get_process(state, process_type) do
    case process_type do
      :echo -> Map.get(state, :echo)
      :overwrite -> Map.get(state, :overwrite)
      _ -> nil
    end
  end
  
end
