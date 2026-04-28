defmodule Desk.MixProject do
  use Mix.Project

  def project do
    [
      app: :desk,
      version: "0.1.0",
      elixir: "~> 1.14",
      elixirc_paths: elixirc_paths(Mix.env),
      start_permanent: Mix.env == :prod,
      deps: deps(),
      elixir_logger: true,
      aliases: aliases()
    ]
  end

  def application do
    [
      mod: {Desk.Application, []},
      extra_applications: [:logger, :runtime_tools]
    ]
  end

  defp elixirc_paths(env) do
    [nil, "lib/my_app"] ++ (if Mix.env == :dev, do: ["lib/my_app_web/dev"], else: []) ++ ["lib/my_app_web"]
  end

  def dependency do
    [
      # Core Phoenix
      {:phoenix, "~> 1.7.12"},
      {:phoenix_live_view, "~> 1.0.0"},
      {:phoenix_live_reload, "~> 1.4", only: :dev},
      {:plug_cowboy, "~> 2.5"},
      
      # Ecto
      {:ecto, "~> 3.10"},
      {:ecto_sql, "~> 3.10"},
      {:ecto_sqlite3, "~> 0.16"},
      
      # Ash Framework
      {:ash, "~> 3.0"},
      {:ash_postgres, "~> 2.0"},
      {:ash_query, "~> 0.15"},
      {:ash_serializers, "~> 1.0"},
      
      # Testing
      {:floki, ">= 0.30.0", only: :test},
      {:exunit, "~> 1.0"},
      
      # Metrics
      {:telemetry_metrics, "~> 1.0"},
      {:telemetry_poller, "~> 1.0"},
      
      # Other
      {:gettext, "~> 0.21"},
      {:jason, "~> 1.2"},
      {:dash_ui, "~> 1.0"},
      {:dash_components, "~> 1.0"},
      {:dash_table, "~> 1.0"},
      {:dash_html, "~> 1.0"},
      {:dash_css, "~> 1.0"}
    ]
  end

  defp aliases do
    [
      setup: ["deps.get", "assets.deploy"]
    ]
  end
end
