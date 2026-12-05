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

  describe "Heroicons v1 names under the plain heroicons family" do
    # (v1 name, v2 name) for every entry of the renaming map
    @v1_to_v2 [
      {"collection", "rectangle-stack"},
      {"adjustments", "adjustments-vertical"},
      {"annotation", "chat-bubble-bottom-center-text"},
      {"archive", "archive-box"},
      {"arrow-narrow-right", "arrow-long-right"},
      {"emoji-happy", "face-smile"},
      {"external-link", "arrow-top-right-on-square"},
      {"exclamation", "exclamation-triangle"},
      {"dots-horizontal", "ellipsis-horizontal"},
      {"search", "magnifying-glass"},
      {"duplicate", "square-2-stack"},
      {"selector", "chevron-up-down"},
      {"support", "lifebuoy"},
      {"view-grid", "squares-2x2"},
      {"x", "x-mark"},
      {"location-marker", "map-pin"},
      {"globe", "globe-alt"},
      {"dots-vertical", "ellipsis-vertical"},
      {"chat-alt-2", "chat-bubble-left-right"},
      {"menu-alt-2", "bars-3-bottom-left"},
      {"view-boards", "view-columns"},
      {"user-add", "user-plus"},
      {"speakerphone", "megaphone"},
      {"badge-check", "check-badge"}
    ]

    @json_path Path.expand(
                 "../../assets/node_modules/@iconify/json/json/heroicons.json",
                 __DIR__
               )
    @json @json_path |> File.read!() |> Jason.decode!()
    @icon_names @json["icons"] |> Map.keys() |> MapSet.new()
    @alias_names @json["aliases"] |> Map.keys() |> MapSet.new()

    test "translate renames the base and keeps the size/style suffix" do
      assert Iconify.translate_heroicons_v1_to_v2("heroicons", "x") == {"heroicons", "x-mark"}

      assert Iconify.translate_heroicons_v1_to_v2("heroicons", "x-solid") ==
               {"heroicons", "x-mark-solid"}

      assert Iconify.translate_heroicons_v1_to_v2("heroicons", "location-marker-solid") ==
               {"heroicons", "map-pin-solid"}

      assert Iconify.translate_heroicons_v1_to_v2("heroicons", "archive") ==
               {"heroicons", "archive-box"}

      assert Iconify.translate_heroicons_v1_to_v2("heroicons", "user-add-20-solid") ==
               {"heroicons", "user-plus-20-solid"}

      assert Iconify.translate_heroicons_v1_to_v2("heroicons", "user-add-16-solid") ==
               {"heroicons", "user-plus-16-solid"}
    end

    test "v2 names pass through unchanged" do
      for name <- ~w(x-mark map-pin-solid camera camera-20-solid camera-16-solid) do
        assert Iconify.translate_heroicons_v1_to_v2("heroicons", name) == {"heroicons", name}
      end
    end

    test "prepare resolves plain-family v1 names to v2 names" do
      for {input, expected} <- [
            {"heroicons:x", "heroicons:x-mark"},
            {"heroicons:x-solid", "heroicons:x-mark-solid"},
            {"heroicons:location-marker-solid", "heroicons:map-pin-solid"},
            {"heroicons:archive", "heroicons:archive-box"},
            {"heroicons:user-add-20-solid", "heroicons:user-plus-20-solid"},
            {"heroicons:x-mark", "heroicons:x-mark"},
            {"heroicons:map-pin-solid", "heroicons:map-pin-solid"}
          ] do
        {:css, _fun, assigns} = Iconify.prepare(%{icon: input, __changed__: nil}, :css)
        assert assigns.icon_name == expected
      end
    end

    # `<#Icon solid="X">` etc. build these strings in `Iconify.Icon.prepare_icon_name/1` (a private function of a Surface macro component, only reachable through compilation), so the same strings are fed to the public `Iconify.prepare/2`
    test "names built from the solid/outline/mini/micro attributes resolve through the real icon set lookup" do
      for {input, expected} <- [
            {"heroicons:LocationMarker-solid", "heroicons:map-pin-solid"},
            {"heroicons:Archive", "heroicons:archive-box"},
            {"heroicons:Chat-alt-2-solid", "heroicons:chat-bubble-left-right-solid"},
            {"heroicons:UserAdd-20-solid", "heroicons:user-plus-20-solid"},
            {"heroicons:Speakerphone-16-solid", "heroicons:megaphone-16-solid"},
            {"heroicons:Globe", "heroicons:globe-alt"}
          ] do
        log =
          ExUnit.CaptureLog.capture_log(fn ->
            {:css, _fun, assigns} = Iconify.prepare(%{icon: input, __changed__: nil}, :css)
            # an icon_error falls back to the question-mark icon instead
            assert assigns.icon_name == expected
          end)

        refute log =~ "Iconify error with icon", "#{input}: #{log}"
      end
    end

    test "every renamed v1 name is absent from heroicons.json and its v2 name is present, bare and solid" do
      for {v1, v2} <- @v1_to_v2 do
        refute v1 in @icon_names, "v1 name #{v1} is a real v2 icon"
        refute v1 in @alias_names, "v1 name #{v1} is a v2 alias"
        assert v2 in @icon_names, "#{v2} missing from heroicons.json"
        assert "#{v2}-solid" in @icon_names, "#{v2}-solid missing from heroicons.json"

        assert Iconify.translate_heroicons_v1_to_v2("heroicons", v1) == {"heroicons", v2}

        assert Iconify.translate_heroicons_v1_to_v2("heroicons", "#{v1}-solid") ==
                 {"heroicons", "#{v2}-solid"}
      end
    end
  end
end
