defmodule DeskWeb.AgentTeamPulseLive do
  @moduledoc """
  Agent Team Pulse Grid - Migrated from AgentTeamPulseGrid.tsx
  
  Displays:
  - Agent availability
  - Team status indicators
  - Real-time pulse monitoring
  - Agent work queues
  """

  use DeskWeb, :live_view

  def index(assigns) do
    {:live_view_render, assigns}
  end
end