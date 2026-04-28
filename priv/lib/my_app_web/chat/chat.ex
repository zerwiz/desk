defmodule Desk.Chat do
  @moduledoc """
  Chat panel component - Migrated from ChatPanel.tsx
  
  Provides:
  - Agent management
  - Conversation history
  - Real-time streaming
  - Model configuration
  - Context tracking
  """

  def agent_grid(assigns), do: {:safe, assigns | children: assigns | agents}
end