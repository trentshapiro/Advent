### Part 1

lines =
  Path.join(__DIR__, "input_1.txt")
  |> File.read!()
  |> String.trim()
  |> String.graphemes()

positions =
  Enum.with_index(["r", "o", "y", "g", "b", "v"])
  |> Map.new()

defmodule Day02 do
  def sum_line(lines, positions) do
    ["r" | lines]
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.map(fn [a, b] ->
      Integer.mod(
        Map.fetch!(positions, b) - Map.fetch!(positions, a) - 1,
        6
      ) + 1
    end)
    |> Enum.sum()
  end
end

Day02.sum_line(lines, positions) |> IO.puts()

### Part 2
max_order =
  ["r", "v", "b", "g", "y", "o"]
  |> Enum.with_index()
  |> Map.new()

Enum.frequencies(lines)
|> Enum.sort_by(&Map.fetch!(max_order, elem(&1,0)))
|> Enum.flat_map(&List.duplicate(elem(&1,0), elem(&1,1)))
|> Day02.sum_line(positions)
|> IO.puts()
