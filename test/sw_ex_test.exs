defmodule SwExTest do
  use ExUnit.Case

  test "allows requests under the limit" do
    key = "test:#{System.unique_integer([:positive])}"

    assert {:allow, remaining} = SwEx.limit(key, 3, 1000)
    assert remaining == 2
  end
end
