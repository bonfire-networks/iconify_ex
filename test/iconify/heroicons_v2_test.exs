defmodule Iconify.HeroiconsV2Test do
  use ExUnit.Case, async: true

  doctest Iconify

  describe "Heroicons v2 support" do
    test "translate v1 solid to v2 24px solid" do
      {family, icon} = Iconify.translate_heroicons_v1_to_v2("heroicons-solid", "camera")
      assert family == "heroicons"
      assert icon == "camera-solid"
    end

    test "translate v1 outline to v2 24px outline" do
      {family, icon} = Iconify.translate_heroicons_v1_to_v2("heroicons-outline", "camera")
      assert family == "heroicons"
      assert icon == "camera"
    end

    test "pass through non-heroicons families" do
      {family, icon} = Iconify.translate_heroicons_v1_to_v2("feather", "camera")
      assert family == "feather"
      assert icon == "camera"
    end

    test "v2 24px outline (default)" do
      {:css, _fun, assigns} = Iconify.prepare(%{icon: "heroicons:camera", __changed__: nil}, :css)
      assert assigns.icon_name == "heroicons:camera"
    end

    test "v2 24px solid" do
      {:css, _fun, assigns} =
        Iconify.prepare(%{icon: "heroicons:camera-solid", __changed__: nil}, :css)

      assert assigns.icon_name == "heroicons:camera-solid"
    end

    test "v2 20px solid (mini)" do
      {:css, _fun, assigns} =
        Iconify.prepare(%{icon: "heroicons:camera-20-solid", __changed__: nil}, :css)

      assert assigns.icon_name == "heroicons:camera-20-solid"
    end

    test "v2 16px solid (micro)" do
      {:css, _fun, assigns} =
        Iconify.prepare(%{icon: "heroicons:camera-16-solid", __changed__: nil}, :css)

      assert assigns.icon_name == "heroicons:camera-16-solid"
    end

    test "v1 solid backwards compatibility" do
      {:css, _fun, assigns} =
        Iconify.prepare(%{icon: "heroicons-solid:camera", __changed__: nil}, :css)

      # v1 name gets translated to v2
      assert assigns.icon_name == "heroicons:camera-solid"
    end

    test "v1 outline backwards compatibility" do
      {:css, _fun, assigns} =
        Iconify.prepare(%{icon: "heroicons-outline:camera", __changed__: nil}, :css)

      # v1 name gets translated to v2
      assert assigns.icon_name == "heroicons:camera"
    end

    test "renamed v1 icons resolve to v2 names" do
      renamed = [
        {"collection", "rectangle-stack"},
        {"adjustments", "adjustments-vertical"},
        {"annotation", "chat-bubble-bottom-center-text"},
        {"archive", "archive-box"},
        {"arrow-narrow-right", "arrow-long-right"},
        {"emoji-happy", "face-smile"},
        {"external-link", "arrow-top-right-on-square"},
        {"exclamation", "exclamation-triangle"},
        {"dots-horizontal", "ellipsis-horizontal"},
        {"search", "magnifying-glass"}
      ]

      for {v1, v2} <- renamed do
        {:css, _fun, outline} =
          Iconify.prepare(%{icon: "heroicons-outline:#{v1}", __changed__: nil}, :css)

        assert outline.icon_name == "heroicons:#{v2}"

        {:css, _fun, solid} =
          Iconify.prepare(%{icon: "heroicons-solid:#{v1}", __changed__: nil}, :css)

        assert solid.icon_name == "heroicons:#{v2}-solid"
      end
    end
  end
end
