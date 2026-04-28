defmodule MyAppWeb.AppLiveTest do
  use MyAppWeb.ConnCase, async: true

  test "gets /app", %{conn: conn} do
    assert {:ok, %{view: conn}} = MyAppWeb.AppLive.mount(nil, nil, nil)
  end
end
