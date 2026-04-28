defmodule MyAppWeb.ChatLiveTest do
  use MyAppWeb.ConnCase, async: true

  test "gets /chat", %{conn: conn} do
    assert {:ok, %{view: conn}} = MyAppWeb.ChatLive.mount(nil, nil, nil)
  end
end
