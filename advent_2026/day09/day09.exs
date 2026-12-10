alias Enum, as: E
alias Map, as: M

grid =
  Path.join(__DIR__, "input_1.txt")
  |> File.read!()
  |> String.split("\n", trim: true)
  |> E.with_index()
  |> E.flat_map(fn {line, row} ->
    line |> String.graphemes() |> E.with_index(fn val, col -> {{col, row}, val} end)
  end)
  |> M.new()

defmodule Day09 do
  @pipes %{
    "|" => {[:top, :bottom], 2},
    "-" => {[:left, :right], 3},
    "F" => {[:bottom, :right], 5},
    "7" => {[:bottom, :left], 7},
    "L" => {[:top, :right], 11},
    "J" => {[:top, :left], 13}
  }

  @offsets %{
    top: {0, -1},
    bottom: {0, 1},
    left: {-1, 0},
    right: {1, 0}
  }

  def adjacent({col, row}, direction) do
    {col_step, row_step} = @offsets[direction]
    {col + col_step, row + row_step}
  end

  def merge_chains(state, _first, _second, false), do: state

  def merge_chains(%{ends: ends} = state, first, second, true) do
    {first_end, second_end} = {ends[first], ends[second]}

    new_ends =
      if first_end == second, do: %{}, else: %{first_end => second_end, second_end => first_end}

    %{
      state
      | ends: ends |> M.drop([first, second]) |> M.merge(new_ends),
        queue: [first_end, second_end | state.queue]
    }
  end

  def set_edges(state, edges, joined?) do
    E.reduce(edges, state, fn {first, second} = edge, state ->
      if M.has_key?(state.edges, edge) do
        state
      else
        %{
          state
          | edges: M.merge(state.edges, %{edge => joined?, {second, first} => joined?}),
            queue: [first, second | state.queue]
        }
        |> merge_chains(first, second, joined?)
      end
    end)
  end

  def settle(%{queue: []} = state), do: state

  def settle(%{queue: [cell | rest]} = state) do
    state = %{state | queue: rest}
    undecided = E.reject(state.neighbors[cell], &M.has_key?(state.edges, {cell, &1}))
    undecided_edges = E.map(undecided, &{cell, &1})
    joined_count = E.count(state.neighbors[cell], &state.edges[{cell, &1}])
    other_end = state.ends[cell]
    closes_early? = state.single_loop? and other_end in undecided and map_size(state.ends) > 2

    cond do
      joined_count == 2 -> set_edges(state, undecided_edges, false)
      joined_count + length(undecided) == 2 -> set_edges(state, undecided_edges, true)
      closes_early? -> set_edges(state, [{cell, other_end}], false)
      true -> state
    end
    |> settle()
  end

  def total_cost(grid, single_loop?) do
    neighbors =
      for {position, tile} <- grid, tile != "#", into: %{} do
        {position,
         @offsets
         |> M.keys()
         |> E.map(&adjacent(position, &1))
         |> E.filter(&(M.get(grid, &1, "#") != "#"))}
      end

    given_edges =
      for {position, tile} <- grid,
          {directions, _print_time} = M.get(@pipes, tile, {[], 0}),
          direction <- directions,
          do: {position, adjacent(position, direction)}

    %{edges: edges} =
      %{
        neighbors: neighbors,
        single_loop?: single_loop?,
        edges: %{},
        ends: M.new(neighbors, fn {cell, _cell_neighbors} -> {cell, cell} end),
        queue: M.keys(neighbors)
      }
      |> set_edges(given_edges, true)
      |> settle()

    E.sum_by(grid, fn {{col, row} = position, _tile} ->
      E.find_value(@pipes, 0, fn {_pipe, {directions, print_time}} ->
        E.all?(directions, &edges[{position, adjacent(position, &1)}]) && print_time
      end) * (1 + row + 1000 * col)
    end)
  end
end

# Part 1
grid
|> Day09.total_cost(false)
|> IO.puts()

# Part 2
grid
|> Day09.total_cost(true)
|> IO.puts()
