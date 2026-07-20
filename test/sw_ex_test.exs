defmodule SwExTest do
  use ExUnit.Case
  doctest SwEx

  test "greets the world" do
    assert SwEx.hello() == :world
  end
end
