defmodule DeskWeb.Socket do
  @moduledoc """
  WebSocket endpoint that handles realtime connections
  """
  
  use Phoenix.Socket
  
  alias DeskWeb.Endpoint
  
  # Channels, for example:
  # use Phoenix.Channel, v: "/api/chat"
  
  def channel_init(socket, channel) do
    {:ok, assign(channel, join_params: channel.params)}
  end
  
  def connect(_params, socket, _connect_info) do
    {:ok, socket}
  end
  
  def on_join("terminal", _payload, socket) do
    {:ok, assign(socket, terminal: %{state: :connected})}
  end
end