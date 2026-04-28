defmodule DeskWeb.SettingsLive do
  use DeskWeb, :live_view
  
  # Settings page
  # Reference: existing settings functionality
  
  def mount(_params, _session, socket) do
    socket = 
      socket
      |> assign(
        title: "Settings",
        agents: [
          %{:name => "default", :role => "assistant"},
          # Additional agents discovered via CLI/API
        ],
        models: [%{:llm => "llama3.2"}, %{:llm => "qwen3"}],
        schedule_enabled: false,
        git_status: :enabled
      )
    
    {:ok, socket}
  end
  
  def render(assigns) do
    ~H"""
    <div class="settings-page">
      <h2>Settings</h2>
      
      <div class="agent-list">
        <h3>Agents</h3>
        {for agent <- assigns.agents do}
          <div class="agent-item">{agent.name}</div>
        end
      </div>
      
      <div class="llm-settings">
        <h3>LLM Provider</h3>
        <p>{if assigns.models do, do: "Current: #{assigns.models};"}</p>
        <form method="post">
          <input type="hidden" name="_csrf" value={fetch_csrf_token()}>"
          <button>Update</button>
        </form>
      </div>
      
      <div class="claw-settings">
        <h3>Claw Automation</h3>
        <div class="toggle">
          <label>Auto-schedule: {if assigns.schedule_enabled do, do: "ON", else: "OFF"}</label>
          <input type="checkbox" name="schedule_enabled">
        </div>
      </div>
    </div>
    """
  end
  
  def handle_params(params, _url, socket) do
    {:noreply, socket |> assign(:params, params)}
  end
end