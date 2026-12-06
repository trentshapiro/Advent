lines =
  Path.join(__DIR__, "input_1.txt")
  |> File.read!()
  |> String.trim()

defmodule Day04 do
  def min_period(line) do
    Stream.iterate(1, &(&1 + 1))
    |> Enum.find(fn test_mod ->
      line
      |> Enum.group_by(
        fn {_char, idx} -> rem(idx, test_mod) end,
        fn {char, _idx} -> char end
      )
      |> Map.values()
      |> Enum.all?(fn chars -> length(Enum.uniq(chars)) == 1 end)
    end)
  end
end

# Part 1
lines
|> String.split("\n")
|> Enum.map(&String.graphemes/1)
|> Enum.map(&Enum.with_index/1)
|> Enum.map(&Enum.reject(&1, fn {char, _idx} -> char == "?" end))
|> Enum.map(&Day04.min_period/1)
|> Enum.sum()
|> IO.puts()

# Part 2
lines
|> String.replace("\n", "")
|> String.graphemes()
|> Enum.with_index()
|> Enum.reject(fn {char, _idx} -> char == "?" end)
|> Day04.min_period()
|> IO.puts()
