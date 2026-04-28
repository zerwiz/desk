defmodule MyAppWeb.GitLiveTest do
  use MyAppWeb.ConnCase, async: true

  test "gets /git", %{conn: conn} do
    assert {:ok, %{view: conn}} = MyAppWeb.GitLive.mount(nil, nil, nil)
  end
end
