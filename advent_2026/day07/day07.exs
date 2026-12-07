alias Enum, as: E
alias String, as: S
alias Integer, as: I

defmodule Day07 do
  @type name :: S.t()
  @type point :: {integer, integer}
  @type row :: {%{name => integer}, point}
  @type pivots :: %{name => row}

  @spec parse_row(S.t()) :: row
  def parse_row(line) do
    [name, rest] = S.split(line, " is ")

    case S.split(rest, [" from ", " and "]) do
      ["at " <> coords] ->
        {%{name => 1}, parse_point(coords)}

      ["between " <> left, right] ->
        coeffs =
          %{name => 2}
          |> Map.update(left, -1, &(&1 - 1))
          |> Map.update(right, -1, &(&1 - 1))

        {coeffs, {0, 0}}

      [offset, anchor] ->
        {%{name => 1, anchor => -1}, parse_point(offset)}
    end
  end

  @spec parse_point(S.t()) :: point
  def parse_point(coords) do
    coords |> S.split(",") |> E.map(&S.to_integer/1) |> List.to_tuple()
  end

  @spec scale(row, (integer -> integer)) :: row
  def scale({coeffs, {x, y}}, fun) do
    {Map.new(coeffs, fn {name, coeff} -> {name, fun.(coeff)} end), {fun.(x), fun.(y)}}
  end

  @spec simplify(row) :: row
  def simplify({coeffs, {x, y}}) do
    coeffs = Map.reject(coeffs, fn {_name, coeff} -> coeff == 0 end)
    divisor = coeffs |> Map.values() |> E.reduce(I.gcd(x, y), &I.gcd/2)

    if divisor in [0, 1],
      do: {coeffs, {x, y}},
      else: scale({coeffs, {x, y}}, &div(&1, divisor))
  end

  @spec eliminate(row, name, row) :: row
  def eliminate({coeffs, _rhs} = row, pivot, {pivot_coeffs, _pivot_rhs} = pivot_row) do
    case coeffs[pivot] do
      nil ->
        row

      coeff ->
        {coeffs, {x, y}} = scale(row, &(&1 * pivot_coeffs[pivot]))
        {other_coeffs, {other_x, other_y}} = scale(pivot_row, &(&1 * -coeff))

        {Map.merge(coeffs, other_coeffs, fn _name, a, b -> a + b end), {x + other_x, y + other_y}}
        |> simplify()
    end
  end

  @spec reduce(row, pivots) :: row
  def reduce({coeffs, _rhs} = row, pivots) do
    pivots
    |> Map.take(Map.keys(coeffs))
    |> E.reduce(row, fn {pivot, pivot_row}, acc -> eliminate(acc, pivot, pivot_row) end)
  end

  @spec add_row(pivots, row) :: pivots
  def add_row(pivots, row) do
    case reduce(row, pivots) do
      {coeffs, {0, 0}} when map_size(coeffs) == 0 ->
        pivots

      {coeffs, _rhs} = reduced ->
        {pivot, _coeff} = E.min_by(coeffs, fn {_name, coeff} -> abs(coeff) end)

        pivots
        |> Map.new(fn {name, pivot_row} -> {name, eliminate(pivot_row, pivot, reduced)} end)
        |> Map.put(pivot, reduced)
    end
  end

  @spec solve(pivots, name) :: point
  def solve(pivots, name) do
    {%{^name => coeff} = coeffs, {x, y}} = pivots[name]
    1 = map_size(coeffs)
    {0, 0} = {rem(x, coeff), rem(y, coeff)}
    {div(x, coeff), div(y, coeff)}
  end
end

pivots =
  Path.join(__DIR__, "input_1.txt")
  |> File.read!()
  |> S.split("\n", trim: true)
  |> E.map(&Day07.parse_row/1)
  |> E.reduce(%{}, &Day07.add_row(&2, &1))

# Part 1
pivots
|> Day07.solve("SHOVEL")
|> IO.inspect()

# Part 2
pivots
|> Day07.solve("X")
|> IO.inspect()
