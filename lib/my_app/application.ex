defmodule Desk.Application do
  use Mix.Application
  
  def start(_type, _args) do
    import_config
    
    kids = [
      {Desk.Repo, 
       [
         pool_size: 5,
         stacktrace: true,
         log: true,
         strategy: :one_for_one,
         name: Desk.Repo,
         pool: Elixir.Ash.Pool
       ]},
      DeskWeb.Endpoint,
      
      # Ash Application
      {Ash, 
       [
         pool: [size: 5]
       ]}
    ]
    
    opts = [strategy: :one_for_one, name: Desk.Supervisor]
    Supervisor.start_link(kids, opts)
  end
  
  defp import_config do
    Application.ensure_all_environments_loaded()
    Mix.env()
    
    case Application.get_env(:desk, :repo) do
      # Load from .env
      nil ->
        :ok
      repo_config ->
        :ok
    end
  end
end