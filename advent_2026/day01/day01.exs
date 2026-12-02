{:ok, lines} = File.read("input_1.txt")

lines = Enum.map(String.split(lines), &String.to_integer(&1))

freq = Enum.frequencies(lines)

# sorted = Enum.sort_by(freq, fn {_key, count} -> count end, :desc)
# Enum.each(sorted, fn {key, count} -> IO.puts("#{key}: #{count}") end)
# Enum.each(sorted, &IO.puts(["#{elem(&1,0)}", ":", "#{elem(&1,1)}"]))

# Part 1
sorted_up = Enum.sort_by(freq, &elem(&1, 1), :desc)
top_3_up = Enum.reduce(Enum.map(Enum.take(sorted_up, 3), &elem(&1, 0)), &(&1 * &2))
IO.puts(top_3_up)

# Part 2
sorted_down = Enum.sort_by(freq, &elem(&1, 1), :asc)
top_3_down = Enum.reduce(Enum.map(Enum.take(sorted_down, 3), &elem(&1, 0)), &(&1 * &2))
IO.puts(top_3_down)