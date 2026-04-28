# Test configuration helper
# Phoenix testing harness
code_conf = :config
# Configure your test database
# Run "mix deps.get" first
Mix.install([
    # ...
])

# Configure paths
MIX_PATH = System.get_env("MIX_PATH") || "."
System.put_env("MIX_PATH", MIX_PATH)

Application.get_env(:my_app, [])
code_conf
