ops =
  Path.join(__DIR__, "input_1.txt")
  |> File.read!()
  |> String.trim()
  |> String.split(" ")
  |> Enum.map(&String.slice(&1, 1..-2//1))

defmodule Day05 do
  def parse_op("oct"), do: :oct
  def parse_op("bksp"), do: :bksp
  def parse_op("*" <> n), do: {:mul, String.to_integer(n)}
  def parse_op("/" <> n), do: {:div, String.to_integer(n)}

  def parse_op(op) do
    case String.split(op, "->") do
      [a, b] -> {:replace, a, b}
      [digits] -> {:append, digits}
    end
  end

  def press({:mul, k}, n), do: n * k
  def press({:div, k}, n), do: div(n, k)
  def press(:oct, n), do: n |> Integer.digits(8) |> Integer.undigits()
  def press(:bksp, n) when n < 10, do: 0
  def press(:bksp, n), do: div(n, 10)
  def press({:append, d}, 0), do: String.to_integer(d)
  def press({:append, d}, n), do: String.to_integer("#{n}#{d}")

  def press({:replace, a, b}, n),
    do: n |> Integer.to_string() |> String.replace(a, b) |> String.to_integer()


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
