defmodule Day05 do
  def part1(file_name) do
    file_name
    |> parse()
    |> count_fresh_of_available()
  end

  def part2(file_name) do
    file_name
    |> parse()
    |> elem(0)
    |> merge_all_fresh()
    |> count_all_fresh()
  end

  def count_all_fresh(fresh_ranges) do
    Enum.reduce(fresh_ranges, 0, fn range, count ->
      range_count = range.last - range.first + 1
      count + range_count
    end)
  end

  def merge_all_fresh(fresh_ranges) do
    fresh_ranges
    |> Enum.sort_by(fn range -> range.first end)
    |> Enum.reduce([], &merge_ranges/2)
  end

  def merge_ranges(range, []) do
    [range]
  end

  def merge_ranges(current_range, [merged_range | tail] = acc) do
    if Range.disjoint?(current_range, merged_range) do
      [current_range | acc]
    else
      new_first = Enum.min([current_range.first, merged_range.first])
      new_last = Enum.max([current_range.last, merged_range.last])
      [new_first..new_last | tail]
    end
  end

  def count_fresh_of_available({fresh_ranges, available}) do
    {fresh_ranges, available}

    Enum.reduce(available, 0, fn ingredient_id, count ->
      is_in_any_range =
        Enum.any?(fresh_ranges, fn range -> ingredient_id in range end)

      if is_in_any_range do
        count + 1
      else
        count
      end
    end)
  end

  def parse(file_name) do
    {before, rest} =
      file_name
      |> File.stream!()
      |> Stream.map(&String.trim_trailing/1)
      |> Enum.split_while(fn line -> line != "" end)

    fresh_ranges = fresh_ranges(before)
    available = rest |> tl() |> Enum.map(&String.to_integer/1)

    {fresh_ranges, available}
  end

  def fresh_ranges(list) do
    Enum.map(list, fn line ->
      line
      |> String.split("-")
      |> Enum.map(&String.to_integer/1)
      |> then(fn [first, last] -> first..last end)
    end)
  end
end
