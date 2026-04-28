defmodule MyApp.Agent do
  def create_session_id do
    session_id = :crypto.strong_rand_bytes(32) 
    |> Base.decode16(padding: false)
  end
  
  @doc false
  def create_agent do
    name = 
      case :proclist.get("pi_planner") do
        {:ok, {:ok, _name, _pid}} -> "planner_agent"
        {:ok, _, _pid} -> "planning_agent_worker"
        :error -> :unknown
      end
      
    %{
      name: name,
      model: nil,
      status: :running
    }
  end
end
