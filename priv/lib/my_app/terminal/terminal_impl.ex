defmodule MyApp.Terminal.TerminalImpl do
  @moduledoc """
  Terminal process implementation module
  """
  
  require Logger
  
  use Supervisor
  
  @type t :: %__MODULE__{
    id: String.t(),
    terminal_id: Reference.t(),
    processes: %{String.t() => Supervisor.State.t()},
    current_process: Agent.state() | nil
  }
  
  defstruct [
    id:,
    terminal_id:,
    processes: %{},
    current_process: nil
  ]
  
  @children_spec [
    {MyApp.Shelf, :supervisor},
    {MyApp.Terminal.Echo, [id: "echo"]},
    {MyApp.Terminal.OverWrite, [id: "overwrite"]}
  ]
  
  def start_link(%__MODULE__{terminal_id: terminal_id}) do
    Supervisor.start_link(__MODULE__, %__MODULE__{
      terminal_id: terminal_id
    })
  end
  
  def init(_args) do
    process = MyApp.Terminal.ProcessManager.start_link(
      %{
        id: :echo
      }
    )
    
    {
      :ok,
      %__MODULE__{
        id: :echo,
        terminal_id: self(),
        processes: process
      },
      @children_spec
    }
  end
  
  def create_process(terminal_id, agent_id) do
    Supervisor.start_child({MyApp.Terminal.Factory, [terminal_id, agent_id]})
  end
  
  def delete_process(terminal_id, process_id) do
    # Implementation
    :ok
  end
  
  def get_all_processes(terminal_id) do
    # Implementation
    []
  end
  
  def current_process(terminal_name) do
    # Implementation
    nil
  end
  
  def stop_current_process(terminal_name) do
    # Implementation
    :ok
  end
  
  def set_current_process(terminal_name, process_id) do
    # Implementation
    :ok
  end
  
end
