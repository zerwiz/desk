defmodule DeskWeb.Router do
  use DeskWeb, :router


  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug :fetch_live_socket
    plug :put_auto_redirect, to: "/home"
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", DeskWeb do
    pipe_through [:browser]

    live "/", DeskWeb.HomeLive, :index
    live "/file_explorer", DeskWeb.FileExplorerLive, :index
    live "/chat", DeskWeb.ChatLive, :index
    live "/settings", DeskWeb.SettingsLive, :index

    # API routes (will be implemented with Ash)
    # GET /api/tree → FileExplorerController
    # GET /api/workspace → WorkspaceController
    # POST /api/chat → ChatController
  end

  scope "/api", DeskWeb do
    pipe_through :api

    # Dynamic routes via Ash
    # These will be connected to Ash resources
  end

  # Other scopes
  scope "/assets", DeskWeb do
    pipe_through :browser
    from "/*.js" to: DeskWeb.StaticFiles
    from "/*.css" to: DeskWeb.StaticFiles
  end
dependencies do
    use Ash.QueryEngine
    
      # Static file serving for assets
      if File.exists? "assets/css/app.css" do
        {:ok, DeskWeb.StaticFiles, [assets_path: "assets/css"]}
      else
        {:ok, DeskWeb.StaticFiles}
      end
    end
```