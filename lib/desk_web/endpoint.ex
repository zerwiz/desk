defmodule DeskWeb.Endpoint do
  use Phoenix.Endpoint, otp: [application: :desk]
  
  # The endpoint will start if it doesn already exist
  def start(_type, _args) do
    maybe_import(DeskWeb.Endpoint)
    Supervisor.start_link(children, strategy: :one_for_one)
  end
  
  # Import default Phoenix configuration
  def import_config do
    Application.ensure_all_environments_loaded()
  end
  
  children = [
    # This is not by default with Phx but is needed for HotReloader
    Phoenix.PubSub,
    name: Desk.PubSub,
    adapter: Phoenix.PubSub.PG2,
    server: true,
    opts: [hosts: [], keys: :persistent]
  ]
  
  # See http://www.phoenixframework.org/docs/etcd for further guidance
  Plug.Telemetry.setup_metrics
  
  channel "/desk", DeskWeb.Socket
  socket "/desk/socket", DeskWeb.Socket
  
  import Phoenix.LiveDashboard.Router
  
  def child_spec(_args) do
    %{
      id: {DeskWeb.Endpoint, state: :started},
      start: {DeskWeb.Endpoint, :ignore}
    }
  end
  
  def on_mount(:fetch_session) do
    {:cont, session: session(session), assign: session(session)}
  end
end
