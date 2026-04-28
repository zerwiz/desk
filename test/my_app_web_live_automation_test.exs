defmodule MyAppWeb.AutomationLiveTest do
  use MyAppWeb.ConnCase, async: true

  test "gets /automation", %{conn: conn} do
    assert {:ok, %{view: conn}} = MyAppWeb.AutomationLive.mount(nil, nil, nil)
  end
end
