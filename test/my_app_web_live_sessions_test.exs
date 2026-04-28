defmodule MyAppWeb.SessionsLiveTest do
  use MyAppWeb.ConnCase, async: true

  test "gets /sessions", %{conn: conn} do
    assert {:ok, %{view: conn}} = MyAppWeb.SessionsLive.mount(nil, nil, nil)
  end
end
