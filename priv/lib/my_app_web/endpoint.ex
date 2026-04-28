defmodule DeskWeb.Endpoint do
  use Phoenix.Endpoint, otp_app: :desk

  channel "desk:lobby*", DeskWeb.LobbyChannel

  # Serve static files from ./priv/static
  plug :protect_from_forgery
  plug :put_secure_browser_headers

  socket "/live", Phoenix.LiveView.Socket, 
    websocket: [debug: Connecter.get_localhost?(self)],
    websocket_query_params: {"endpoint", :env, {:hostname, "host_header", "http_host", {Phoenix.LiveView, :socket_host}}},
    config: [signing_salt: desk_socket]
end
