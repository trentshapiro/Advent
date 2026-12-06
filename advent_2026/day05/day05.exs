ops =
  Path.join(__DIR__, "input_1.txt")
  |> File.read!()
  |> String.trim()
  |> String.split(" ")
  |> Enum.map(&String.slice(&1, 1..-2//1))

defmodule Day05 do
  def parse_op(op) do
    case String.split(op, "->") do
      ["oct"] -> :oct
      ["bksp"] -> :bksp
      ["*" <> n] -> {:mul, String.to_integer(n)}
      ["/" <> n] -> {:div, String.to_integer(n)}
      [a, b] -> {:replace, a, b}
      [digits] -> {:append, digits}
    end
  end

  def press(op, n) do
    case {op, n} do
      {{:mul, k}, n} -> n * k
      {{:div, k}, n} -> div(n, k)
      {:oct, n} -> n |> Integer.digits(8) |> Integer.undigits()
      {:bksp, n} when n < 10 -> 0
      {:bksp, n} -> div(n, 10)
      {{:append, d}, 0} -> String.to_integer(d)
      {{:append, d}, n} -> String.to_integer("#{n}#{d}")
      {{:replace, a, b}, n} ->
        n |> Integer.to_string() |> String.replace(a, b) |> String.to_integer()
    end
  end


  def reachable(ops, presses, seen \\ MapSet.new([0])) do
    next = for n <- seen, op <- ops, into: seen, do: press(op, n)
    if presses == 0, do: seen, else: reachable(ops, presses - 1, next)
  end

  def capped_reachable(ops, seen \\ MapSet.new([0])) do
    next = for n <- seen, op <- ops, m = press(op, n), m <= 9999, into: seen,  do: m
    if MapSet.size(next) == MapSet.size(seen), do: seen, else: capped_reachable(ops, next)
  end
end

ops = Enum.map(ops, &Day05.parse_op/1)

# Part 1
ops
|> Day05.reachable(3)
|> Enum.sum()
|> IO.inspect()

# Part 2
ops
|> Day05.capped_reachable()
|> Enum.sum()
|> IO.inspect()
