defmodule MyAppWeb.HomeLiveTest do
  use MyAppWeb.ConnCase, async: true

  test "gets /", %{conn: conn} do
    assert {:ok, %{view: conn}} = MyAppWeb.HomeLive.mount(nil, nil, nil)
  end

  test "renders welcome", %{conn: conn} do
    assert {:ok, %{view: view}} = MyAppWeb.HomeLive.mount(nil, nil, nil)
    assert view.render == :live
  end
end
