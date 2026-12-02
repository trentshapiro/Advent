### Part 1

lines =
  Path.join(__DIR__, "input_1.txt")
  |> File.read!()
  |> String.trim()
  |> String.graphemes()
  |> Enum.map(&String.to_atom/1)

defmodule Day02 do
  def grapheme_map(str_in) do
    str_in
    |> String.graphemes()
    |> Enum.map(&String.to_atom/1)
    |> Enum.with_index()
    |> Map.new()
  end

  def sum_line(lines, positions) do
    [:r | lines]
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.map(fn [a, b] ->
      Integer.mod(
        Map.fetch!(positions, b) - Map.fetch!(positions, a) - 1,
        6
      ) + 1
    end)
    |> Enum.sum()
    |> IO.puts()
  end
end

Day02.sum_line(lines, Day02.grapheme_map("roygbv"))

### Part 2

Enum.frequencies(lines)
|> Enum.sort_by(&Map.fetch!(Day02.grapheme_map("rvbgyo"), elem(&1, 0)))
|> Enum.flat_map(&List.duplicate(elem(&1, 0), elem(&1, 1)))
|> Day02.sum_line(Day02.grapheme_map("roygbv"))
