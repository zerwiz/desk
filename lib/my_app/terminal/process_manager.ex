defmodule MyApp.Terminal.ProcessManager do
  @moduledoc """
  Terminal Process Manager
  Manages multiple terminal processes (echo, overwrite)
  """
  
  require Logger
  
  use GenServer
  
  @type state :: %{
    processes: %{
      echo => Process.info(),
      overwrite => Process.info()
    }
  }
  
  @doc "start_link/1 - Start the process manager"
  def start_link([%{id: id} | _] = opts) do
    name = opts[:name] || opts[:id] || "echo"
    GenServer.start_link(__MODULE__, %{}, name: name)
  end
  
  @doc "start_echo/0 - Start the echo process"
  def start_echo do
    GenServer.cast(self(), :start_echo)
  end
  
  @doc "start_overwrite/0 - Start the overwrite process"
  def start_overwrite do
    GenServer.cast(self(), :start_overwrite)
  end
  
  @doc "handle_cast/2 - Handle messages"
  def handle_cast(:start_echo, state) do
    process = MyApp.Terminal.Processes.Echo.start_link(
      :echo,
      opts: %{
        id: :echo,
        name: "echo",
        path: ""
      }
    )
    new_processes = Map.put(state.processes, :echo, self())
    {:noreply, %{state | processes: new_processes}}
  end
  
  def handle_cast(:start_overwrite, state) do
    process = MyApp.Terminal.Processes.OverWrite.start_link(
      :overwrite,
      opts: %{
        id: :overwrite,
        name: "overwrite",
        path: ""
      }
    )
    new_processes = Map.put(state.processes, :overwrite, self())
    {:noreply, %{state | processes: new_processes}}
  end
  
  def handle_cast(_msg, state) do
    {:noreply, state}
  end
  
  @doc "handle_call/2 - Handle synchronous calls"
  def handle_call(:is_active?, _from, state) do
    {:reply, !Map.get(state.processes, :echo, nil), state}
  end
  
  def handle_call(_msg, _from, state) do
    {:reply, state, state}
  end
  
  @doc "handle_info/2 - Handle async messages"
  def handle_info(_info, state) do
    {:noreply, state}
  end
  
  @doc "terminate/2 - Cleanup on shutdown"
  def terminate(_reason, state) do
    Logger.debug("Terminating process manager: #{inspect(state)}")
    :ok
  end
  
end
