import Config

config :desk, Endpoint,
  url: System.get_env("APP_ENV", "development") == :dev
    |> URI.parse(),
  secret_key_base: "CHANGE-ME",
  http: [ip: {127,0,0,1}, port: 4004, check_origin: true],
  https: [
    port: 443,
    cipher_suite: :strong,
    keyfile:  "",
    certfile: ""
  ],
  socket: [
    port: 4004
  ],
  server: [port: 3333, ip: {"127.0.0.1", 3333}]
  # Endpoint configuration
  transport: :http,
  adapter: Plug.Adapted.HTTP.Server,
  pool_size: 5
  
config :logger, :console,
  format: "$time $metadata[$level] [$pid] $message\n",
  level: :debug