defmodule MyAppWeb.RouterTest do
  use ExUnit.Case, async: true

  test "index route" do
    assert {:ok, %{route: "/"}} = MyAppWeb.Router.call(nil, "/")
  end

  test "api routes" do
    # Test API endpoints
    assert {:ok, %{route: "/api/agents"}} = MyAppWeb.Router.call(nil, "/api/agents")
  end
end
