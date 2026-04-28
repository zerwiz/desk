defmodule DeskWeb.Router do
  use DeskWeb, :controller
  
  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end
  
  pipeline :api do
    plug :accepts, ["json"]
  end
  
  scope "/desk", DeskWeb do
    pipe_through :browser
    
    # Live Views
    live "/file-explorer", FileExplorerLive, :index
    live "/chat", ChatLive, :index
    live "/settings", SettingsLive, :index
    live "/agents", AgentsLive, :index
    live "/plans", PlansLive, :index
    
    # Home
    live "/", HomeLive, :index
  
  end
  
  scope "/api", DeskWeb do
    pipe_through :browser
    
    # API routes will be handled here
  end
  
  # Other scopes with appropriate authentication pipelines
end