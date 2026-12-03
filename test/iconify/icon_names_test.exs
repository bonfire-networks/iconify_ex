defmodule Iconify.IconNamesTest do
  use ExUnit.Case, async: true

  @extensions Path.expand("../../../../extensions", __DIR__)

  defp set_names(family) do
    data =
      "#{File.cwd!()}/assets/node_modules/@iconify/json/json/#{family}.json"
      |> File.read!()
      |> Jason.decode!()

    MapSet.new(Map.keys(data["icons"]) ++ Map.keys(data["aliases"] || %{}))
  end

  test "every carbon:/ph: icon named in extension templates exists in its set" do
    sets = %{"carbon" => set_names("carbon"), "ph" => set_names("ph")}

    named =
      Path.wildcard("#{@extensions}/*/lib/**/*.sface")
      |> Enum.flat_map(fn file ->
        Regex.scan(~r/(?<![\w-])(carbon|ph):([a-z0-9-]+)/, File.read!(file))
        |> Enum.map(fn [_, family, name] ->
          {family, name, Path.relative_to(file, @extensions)}
        end)
      end)

    # the scan found icons, so an empty result below is not an empty scan
    assert Enum.any?(named, fn {family, name, _} -> MapSet.member?(sets[family], name) end)

    missing =
      for {family, name, file} <- named, not MapSet.member?(sets[family], name) do
        "#{family}:#{name} (#{file})"
      end

    assert Enum.uniq(missing) == []
  end
end
