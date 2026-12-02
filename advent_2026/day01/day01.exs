##################################
# 
##################################

# {:ok, lines} = File.read("input_1.txt")

# lines = Enum.map(String.split(lines), &String.to_integer(&1))

# freq = Enum.frequencies(lines)

# # Part 1
# sorted_up = Enum.sort_by(freq, &elem(&1, 1), :desc)
# top_3_up = Enum.reduce(Enum.map(Enum.take(sorted_up, 3), &elem(&1, 0)), &(&1 * &2))
# IO.puts(top_3_up)

# # Part 2
# sorted_down = Enum.sort_by(freq, &elem(&1, 1), :asc)
# top_3_down = Enum.reduce(Enum.map(Enum.take(sorted_down, 3), &elem(&1, 0)), &(&1 * &2))
# IO.puts(top_3_down)

##################################
# PIPE DREAM
##################################

defmodule Day01 do
  def top_3_product(freqs, ord) do
    freqs
    |> Enum.sort_by(&elem(&1, 1), ord)
    |> Enum.take(3)
    |> Enum.map(&elem(&1, 0))
    |> Enum.product()
    |> IO.puts()
  end
end

freqs =
  Path.join(__DIR__, "input_1.txt")
  |> File.read!()
  |> String.split()
  |> Enum.map(&String.to_integer(&1))
  |> Enum.frequencies()

freqs
|> Day01.top_3_product(:desc)

freqs
|> Day01.top_3_product(:asc)
