import Config

config :desk, Desk.Endpoint,
  http_server: Plug.CowboyHttpServer,
  plug_options_builder: [
    parse_query: true,
    secret_key_base: System.get_env("SECRET_KEY_BASE") || generate_random_secret(),
    server: true,
    url: {:host, :env, {"PORT", 4000}},
    sign_in: :session,
    sign_in_flashes: {Phoenix.LiveView, :flash, [session: :sign_in]}
  ]

config :ash, :query,
  pool_size: 4

config :ash_postgres,
  pool_size: 4