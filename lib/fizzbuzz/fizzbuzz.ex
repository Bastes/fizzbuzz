defmodule Fizzbuzz.Fizzbuzz do
  @moduledoc """
  Very simple fizzbuzz implementation
  """

  @doc """
  Generates a fizz-buzz like list of strings with every number dividable by
  `fizz_divider` replaced by `fizz_label`, every number dividable by
  `buzz_divider` replaced by `buzz_label`, and every number dividable by both
  replaced by `fizz_label <> buzz_label`.

  ## Examples

      iex> Fizzbuzz.Fizzbuzz.fizzbuzz({3, "fizz"}, {5, "buzz"}, 10)
      ~w[1 2 fizz 4 buzz fizz 7 8 fizz buzz]

      iex> Fizzbuzz.Fizzbuzz.fizzbuzz({2, "bazz"}, {7, "ban"}, 10)
      ~w[1 bazz 3 bazz 5 bazz ban bazz 9 bazz]
  """
  def fizzbuzz({fizz_divider, fizz_label}, {buzz_divider, buzz_label}, limit) do
    1..limit
    |> Enum.map(&fizzbuzz_at(&1, {fizz_divider, fizz_label}, {buzz_divider, buzz_label}))
  end

  defp fizzbuzz_at(position, {fizz_divider, fizz_label}, {buzz_divider, buzz_label}) do
    case {rem(position, fizz_divider), rem(position, buzz_divider)} do
      {0, 0} ->
        fizz_label <> buzz_label

      {0, _} ->
        fizz_label

      {_, 0} ->
        buzz_label

      _ ->
        "#{position}"
    end
  end
end
