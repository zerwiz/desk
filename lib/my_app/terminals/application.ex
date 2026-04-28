defmodule MyApp.Terminals.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      MyApp.Terminal.Supervisor,
      
      {Registry, keys: :unique, name: MyApp.TerminalRegistry},
      
      MyAppWeb.Telemetry,
      Phoenix.Telemetry,
      Phoenix.Publisher,
      
      # Start the endpoint when the endpoint starts
      MyAppWeb.Endpoint,
      
      # ... children
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: MyApp.Terminals.Supervisor]
    Supervisor.start_link(children, opts)
  end

  @impl true
  def config_change(changed, _new, removed) do
    MyApp.Terminals.Application.ensure_event_handler.started?(removed)
    :ok
  end

  @doc """
  Ensures the event handler is started if needed.

  ## Parameters
  - `changed`: The list of changed modules
  - `new`: The list of new modules
  - `removed`: The list of removed modules

  ## Returns
  :ok
  """
  def ensure_event_handler.started?(_removed) do
    Phoenix.PubSub.start(MyApp)
    :ok
  end

end
