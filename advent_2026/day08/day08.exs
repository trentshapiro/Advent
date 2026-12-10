alias Enum, as: E
alias String, as: S

file_inputs =
  Path.join(__DIR__, "input_1.txt")
  |> File.read!()
  |> S.split("\n", trim: true)
  |> E.map(&E.at(S.split(&1, ": "), 1))
  |> E.map(
    &case Integer.parse(&1) do
      {num, ""} -> num
      _ -> &1
    end
  )

[input, idx_target, len_target] = file_inputs

defmodule Day08 do
  def len_after(seed_len, step), do: seed_len + div(step * (step + 1), 2)

  def char_at(seed, pos) do
    seed_len = S.length(seed)

    if pos < seed_len do
      S.at(seed, pos)
    else
      min_step = trunc(:math.sqrt(2 * (pos - seed_len)))

      step =
        E.find(
          (min_step - 1)..(min_step + 1),
          &(len_after(seed_len, &1 - 1) <= pos and pos < len_after(seed_len, &1))
        )

      offset = pos - len_after(seed_len, step - 1)
      char_at(seed, 2 * step - 2 - offset)
    end
  end
end

# Part 1
(idx_target - 1)..(idx_target + len_target - 2)
|> E.map(&Day08.char_at(input, &1))
|> IO.puts()

# Part 2
new_target = 100_000_000_000_000 + idx_target

(new_target - 1)..(new_target + len_target - 2)
|> E.map(&Day08.char_at(input, &1))
|> IO.puts()
