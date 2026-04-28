use Config

# Configure for tests
import_config

config :logger, level: :warning

config :my_app, MyAppWeb.Endpoint,
  http: [ip: {0, 0, 0, 0}, port: 4002],
  secret_key_base: "test-secret",
  check_origin: false,
  code_reloader: false,

config :my_app, MyAppWeb.Endpoint,
  url: [host: "localhost"],
  render_errors: [format: :json],
  secret_key_base: "test-secret-key",
  code_reloader: false,
  check_origin: false,
  live_view: [signing_salt: "abcdefg123456"],
  transport_mod: :cowboy_cow

config :my_app_web, MyAppWeb.Endpoint,
  url: [host: "example.com", port: 4000, http: [:inet6]],
  http: [ip: {0, 0, 0, 0}, port: 4000],
  secret_key_base: "test-secret",
  server: true
