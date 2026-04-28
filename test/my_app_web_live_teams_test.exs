defmodule MyAppWeb.TeamsLiveTest do
  use MyAppWeb.ConnCase, async: true

  test "gets /teams", %{conn: conn} do
    assert {:ok, %{view: conn}} = MyAppWeb.TeamsLive.mount(nil, nil, nil)
  end
end
