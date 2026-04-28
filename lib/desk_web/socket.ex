defmodule DeskWeb.Socket do
  @moduledoc """
  WebSocket endpoint that handles realtime connections
  """
  
  use Phoenix.Socket
  
  # Socket ID function required by Phoenix behavior
  def id(_) do
    :desk_web_socket
  end
  
  # Channel init function  
  def channel_init(socket, channel) do
    {:ok, assign(channel, join_params: channel.params)}
  end
  
  # Connect to socket
  def connect(_params, socket, _connect_info) do
    {:ok, socket}
  end
  
  # Handle terminal join
  def on_join("terminal", _payload, socket) do
    {:ok, assign(socket, terminal: %{state: :connected})}
  end
  
  # Handle chat join  
  def on_join("chat", _payload, socket) do
    {:ok, assign(socket, chat: %{state: :connected})}
  end
  
  # Handle file join
  def on_join("file", _payload, socket, _join_params) do
    {:ok, assign(socket, file: %{state: :connected})}
  end
  
  # Handle agent tools join
  def on_join("agent_tools", _payload, socket, _join_params) do
    {:ok, assign(socket, agent_tools: %{state: :connected})}
  end
  
end
