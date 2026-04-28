use Config

# Configure the app in dev mode
if !system("mix") do
  import_config
end

config :my_app, MyAppWeb.Endpoint,
  http: [ip: {0, 0, 0, 0}, port: 4000],
  check_origin: false,
  code_reloader: true,
  debug_errors: true,
  secret_key_base: "dev-secret-key-base",
  server: Plug.SSE,
  pool_size_env_var: "POOL_SIZE",
  http: [:inet6],
  transport_mod: [:cowboy_cow]