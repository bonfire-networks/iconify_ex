defmodule Iconify.IconClassTest do
  use ExUnit.Case, async: true

  alias Iconify.Icon

  describe "class_to_string" do
    test "keeps a string class" do
      assert Icon.class_to_string("size-4 text-red") == "size-4 text-red"
    end

    test "joins a list of classes" do
      assert Icon.class_to_string(["size-4", "text-red"]) == "size-4 text-red"
    end

    test "turns a missing class into an empty string" do
      assert Icon.class_to_string(nil) == ""
    end
  end
end
