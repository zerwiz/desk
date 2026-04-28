# Repo configuration for desk
defmodule Desk.Repo do
  use Ash.QueryEngine
  
  def connection do
    Application.get_env(:desk, :db_pool_connection, Elixir.Ash.SQLite.Connection)
  end
  
  use Ash.QueryEngine, repo_config: [
    pool_size: Application.get_env(:desk, :db_pool_size, 5),
    stacktrace: true,
    log: true,
    strategy: :one_for_one,
    name: Desk.Repo
  ]
end