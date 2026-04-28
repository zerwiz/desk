defmodule DeskWeb.HomeLive do
  use DeskWeb, :live_view
  
  def mount(_params, _session, socket) do
    socket = 
      socket
      |> assign(
        title: "Desk - Way of Pi",
        tree: fetch_tree(),
        agents: fetch_agents(),
        loading: true
      )
    
    {:ok, socket}
  end
  
  defp fetch_tree do
    case get_tree() do
      {:ok, tree} -> tree
      _ -> %{}
    end
  end
  
  defp fetch_agents do
    case list_agents() do
      {:ok, agents} -> agents
      _ -> []
    end
  end
  
  def mount(_params, _session, socket) do
    {:ok, socket}
  end
  
  def update(assigns, socket) do
    {:ok, assign(socket, assigns)}
  end
end