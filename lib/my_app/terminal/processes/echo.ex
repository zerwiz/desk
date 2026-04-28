defmodule MyApp.Terminal.Processes.Echo do
  @moduledoc """
  Terminal echo process
  Handles real-time echoing of content to the terminal
  """
  
  require Logger
  
  use Agent
  use GenServer
  
  @type t :: %__MODULE__{
    id: String.t(),
    name: String.t(),
    path: nil | String.t()
  }
  
  defstruct [
    id: "echo",
    name: "echo",
    path: nil
  ]
  
  @doc "start_link/3 - Start a new echo process"
  def start_link(_name, _args, opts) do
    GenServer.start_link(__MODULE__, %{id: opts[:id] || "echo", name: opts[:name] || opts[:id] || "echo", path: opts[:path] || ""}, opts)
  end
  
  @doc "subscribe/1 - Subscribe to terminal output"
  def subscribe(pid) do
    GenServer.cast(pid, {:subscribe})
  end
  
  @doc "send/2 - Send content to echo process"
  def send(pid, content) do
    GenServer.cast(pid, {:send, content})
  end
  
  @doc "handle_cast/3 - Handle cast messages"
  def handle_cast({:send, content}, state) do
    {:noreply, state}
  end
  
  def handle_cast({:subscribe}, state) do
    Logger.info("Echo process subscribed")
    {:noreply, state}
  end
  
  def handle_cast({:unsubscribe}, state) do
    Logger.info("Echo process unsubscribed")
    {:noreply, state}
  end
  
  @doc "handle_call/3 - Handle call messages"
  def handle_call(:is_active?, _from, state) do
    {:reply, true, state}
  end
  
  @doc "handle_info/2 - Handle info messages"
  def handle_info({:echo, content}, state) do
    Logger.info("Echoed content: #{content}")
    {:noreply, state}
  end
  
  def handle_info({:unsubscribe, _reason}, state) do
    Logger.info("Unsubscribing from echo")
    {:stop, :normal, state}
  end
  
  def handle_info(_info, state) do
    {:noreply, state}
  end
  
  @doc "terminate/2 - Cleanup on shutdown"
  def terminate(_reason, state) do
    Logger.debug("Terminating echo process #{state.id}")
    :ok
  end
  
end
