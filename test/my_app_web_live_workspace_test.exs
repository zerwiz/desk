defmodule MyAppWeb.WorkspaceLiveTest do
  use MyAppWeb.ConnCase, async: true
  test "gets /workspace" do
    assert {:ok, %{view: conn}} = MyAppWeb.WorkspaceLive.mount(nil, nil, nil)
  end
end
