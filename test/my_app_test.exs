defmodule MyAppTest do
  use ExUnit.Case, async: true

  # Test MyApp
  test "app starts" do
    assert {:ok, _} = MyApp.start_link(name: :my_app)
  end

  # Test MyAppWeb
  test "application has web module" do
    assert MyAppWeb.Application doctitle("MyAppWeb") |> is_atom
  end
end
