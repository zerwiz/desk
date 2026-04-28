defmodule DeskWeb do
  @moduledoc """
  The entrypoint for defining your web interface, such
  as controllers, components, channels, and so on.

  This can be used in your application as:

      use DeskWeb, :controller
      use DeskWeb, :live_view
  """
  
  use Phoenix.Endpoint, otp: [application: :desk]
  
  # Serve at "/" the render function for your live_view template
  plug :accepts, ["html"]
  plug :scope, "/desk"
  plug :fetch_session
  plug :fetch_live_flash
  plug :protect_from_forgery
  plug :put_secure_browser_headers
  plug :fetch_consumer
  
  def start(_type, _args) do
    maybe_import(DeskWeb.Endpoint)
  end
  
  defp maybe_import(mod) do
    {:ok, mod}
  end
end