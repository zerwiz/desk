defmodule MyAppWeb.FileExplorerLiveTest do
  use MyAppWeb.ConnCase, async: true

  test "gets /files", %{conn: conn} do
    assert {:ok, %{view: conn}} = MyAppWeb.FileExplorerLive.mount(nil, nil, nil)
  end
end
