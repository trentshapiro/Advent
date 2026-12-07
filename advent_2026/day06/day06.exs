alias Enum, as: E
alias String, as: S

defmodule Day06 do
  @type id :: String.t()
  @type pieces :: %{id => [id]}
  @type pos :: {integer, integer}
  @type grid :: %{id => pos}

  @spec walk(pieces, id, id) :: [id]
  def walk(pieces, prev, cur) do
    path =
      {prev, cur}
      |> Stream.iterate(fn {prev, cur} ->
        next =
          E.find(
            pieces[cur],
            fn p -> p != prev and E.filter(pieces[p], &(&1 in pieces[prev])) == [cur] end
          )

        {cur, next}
      end)
      |> E.take_while(fn {_prev, cur} -> cur != nil end)
      |> E.map(fn {_prev, cur} -> cur end)

    [prev | path]
  end

  @spec build_grid(pieces, id, id) :: grid
  def build_grid(pieces, corner, first) do
    top_row = walk(pieces, corner, first)

    top_row
    |> E.map(fn top ->
      walk(pieces, top, E.find(pieces[top], fn p -> p not in top_row end))
    end)
    |> E.with_index()
    |> E.flat_map(fn {column, x} ->
      column |> E.with_index() |> E.map(fn {id, y} -> {id, {x, y}} end)
    end)
    |> Map.new()
  end
end

pieces =
  Path.join(__DIR__, "input_1.txt")
  |> File.read!()
  |> S.trim()
  |> S.split("\n")
  |> E.map(&S.split(&1, ["-", ","]))
  |> E.flat_map(fn [id | others] -> E.flat_map(others, &[{id, &1}, {&1, id}]) end)
  |> E.uniq()
  |> E.group_by(fn {id, _other} -> id end, fn {_id, other} -> other end)

# Part 1
halfway = pieces |> map_size() |> :math.sqrt() |> round() |> div(2)
corners = for {id, links} <- pieces, length(links) == 2, do: id

E.at(corners, 0)
|> then(&Day06.build_grid(pieces, &1, hd(pieces[&1])))
|> E.find_value(fn {id, pos} -> if pos == {halfway, halfway}, do: id end)
|> IO.inspect()

# Part 2
known = %{
  "1" => {47, 30},
  "2" => {29, 59},
  "3" => {56, 35}
}

corners
|> Stream.flat_map(fn corner ->
  Stream.map(pieces[corner], &Day06.build_grid(pieces, corner, &1))
end)
|> E.find_value(fn coords ->
  {kx, ky} = known["1"]
  {x1, y1} = coords["1"]
  shift = fn {x, y} -> {x + kx - x1, y + ky - y1} end

  if E.all?(known, fn {id, pos} -> shift.(coords[id]) == pos end) do
    shift.(coords["2026"])
  end
end)
|> IO.inspect()
