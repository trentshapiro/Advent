lines =
  Path.join(__DIR__, "input_1.txt")
  |> File.read!()
  |> String.trim()
  |> String.split("\n")
  |> Enum.map(&String.graphemes/1)

defmodule Day03 do
  def find_squares(lines, atom) do
    start_points =
      for {row_chars, row_idx} <- Enum.with_index(lines),
          {"#", col_idx} <- Enum.with_index(row_chars),
          into: MapSet.new() do
        {row_idx, col_idx}
      end

    for {row_idx, col_idx} <- start_points,
        {row_b, col_b} <- start_points,
        offset_x = row_b - row_idx,
        offset_y = col_b - col_idx,
        offset_x >= 1,
        offset_y >= 0,
        atom == :rotated or offset_y == 0,
        MapSet.member?(start_points, {row_idx - offset_y, col_idx + offset_x}),
        MapSet.member?(start_points, {row_b - offset_y, col_b + offset_x}) do
      1
    end
    |> length()
    |> IO.puts()
  end
end

## Part 1
lines
|> Day03.find_squares(:straight)

## Part 2
lines
|> Day03.find_squares(:rotated)
