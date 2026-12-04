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
        {row_next, col_next} <- start_points,
        offset_down = row_next - row_idx,
        offset_right = col_next - col_idx,
        offset_down >= 1,
        offset_right >= 0,
        atom == :rotated or offset_right == 0,
        MapSet.member?(start_points, {row_idx - offset_right, col_idx + offset_down}),
        MapSet.member?(start_points, {row_next - offset_right, col_next + offset_down}) do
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
