## Part 1

lines =
  Path.join(__DIR__, "input_1.txt")
  |> File.read!()
  |> String.trim()
  |> String.split("\n")
  |> Enum.map(&String.graphemes/1)

start_points =
  for {row_chars, row_idx} <- Enum.with_index(lines),
      {"#", col_idx} <- Enum.with_index(row_chars),
      into: MapSet.new() do
    {row_idx, col_idx}
  end

num_rows = length(lines)
num_cols = length(hd(lines))

squares =
  for {row_idx, col_idx} <- start_points,
      offset <- 1..num_rows-1,
      MapSet.member?(start_points, {row_idx, col_idx + offset}),
      MapSet.member?(start_points, {row_idx + offset, col_idx}),
      MapSet.member?(start_points, {row_idx + offset, col_idx + offset}) do
    1
  end

squares
|> length()
|> IO.puts()

## Part 2

rotated_squares =
  for {row_idx, col_idx} <- start_points,
      offset_x <- 1..num_rows-1,
      offset_y <- 0..num_cols-1,
      MapSet.member?(start_points, {row_idx + offset_x, col_idx + offset_y}),
      MapSet.member?(start_points, {row_idx - offset_y, col_idx + offset_x}),
      MapSet.member?(start_points, {row_idx + offset_x - offset_y, col_idx + offset_y + offset_x}) do
    1
  end

rotated_squares
|> length()
|> IO.puts()
