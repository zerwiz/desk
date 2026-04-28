defmodule MyAppWeb.Router do
  @moduledoc "Router module"
  
  use MyAppWeb, :router
  
  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_secure_browser_headers
    plug :fetch_plug_session
  end
  
  pipeline :api do
    plug :accepts, ["json"]
  end
  
  scope "/", MyAppWeb do
    pipe_through :browser
  
    live "/files/new", LiveView.File.New, :new
  end
  
  scope "/", MyAppWeb do
    pipe_through [:browser, :api]
  
    live "/files", LiveView.FileExplorer, :index
  end
  
  # Terminal routes
  forward "/ws/term/:terminal_id", MyAppWeb.Socket, to: :socket
  
  forward "/ws/chat/:room_id", MyAppWeb.Socket, to: :chat
  
  # File operations
  get "/files/:path", to: :FileController do
    {:ok, "file contents"}
  end
  
  # Activity bar paths
  get "/explorer", to: :ExplorerController, action: :index
  get "/search", to: :SearchController, action: :index
  get "/scm", to: :ScmController, action: :index
  get "/extensions", to: :ExtensionsController, action: :index
  get "/planning", to: :PlanningController, action: :index
  get "/settings", to: :SettingsController, action: :index
  
end
