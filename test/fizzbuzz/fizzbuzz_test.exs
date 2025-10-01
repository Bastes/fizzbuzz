defmodule Fizzbuzz.FizzbuzzTest do
  use ExUnit.Case, async: true
  doctest Fizzbuzz.Fizzbuzz

  use ExUnitProperties

  import Fizzbuzz.Fizzbuzz

  describe "fizzbuzz/3" do
    test "classic fizzbuzz (3: fizz, 5: buzz) up to 30" do
      assert fizzbuzz({3, "fizz"}, {5, "buzz"}, 30) ==
               ~w[
               1 2 fizz 4 buzz fizz 7 8 fizz buzz
               11 fizz 13 14 fizzbuzz 16 17 fizz 19 buzz
               fizz 22 23 fizz buzz 26 fizz 28 29 fizzbuzz
               ]
    end

    test "classic fizzbuzz (3: fizz, 5: buzz) up to 100" do
      assert fizzbuzz({3, "fizz"}, {5, "buzz"}, 100) ==
               ~w[
               1 2 fizz 4 buzz fizz 7 8 fizz buzz
               11 fizz 13 14 fizzbuzz 16 17 fizz 19 buzz
               fizz 22 23 fizz buzz 26 fizz 28 29 fizzbuzz
               31 32 fizz 34 buzz fizz 37 38 fizz buzz
               41 fizz 43 44 fizzbuzz 46 47 fizz 49 buzz
               fizz 52 53 fizz buzz 56 fizz 58 59 fizzbuzz
               61 62 fizz 64 buzz fizz 67 68 fizz buzz
               71 fizz 73 74 fizzbuzz 76 77 fizz 79 buzz
               fizz 82 83 fizz buzz 86 fizz 88 89 fizzbuzz
               91 92 fizz 94 buzz fizz 97 98 fizz buzz
               ]
    end

    test "inverted fizzbuzz (5: buzz, 3: fizz) up to 100" do
      assert fizzbuzz({5, "buzz"}, {3, "fizz"}, 100) ==
               ~w[
               1 2 fizz 4 buzz fizz 7 8 fizz buzz
               11 fizz 13 14 buzzfizz 16 17 fizz 19 buzz
               fizz 22 23 fizz buzz 26 fizz 28 29 buzzfizz
               31 32 fizz 34 buzz fizz 37 38 fizz buzz
               41 fizz 43 44 buzzfizz 46 47 fizz 49 buzz
               fizz 52 53 fizz buzz 56 fizz 58 59 buzzfizz
               61 62 fizz 64 buzz fizz 67 68 fizz buzz
               71 fizz 73 74 buzzfizz 76 77 fizz 79 buzz
               fizz 82 83 fizz buzz 86 fizz 88 89 buzzfizz
               91 92 fizz 94 buzz fizz 97 98 fizz buzz
               ]
    end

    test "fizzkass  (3: fizz, 7: kass) up to 100" do
      assert fizzbuzz({3, "fizz"}, {7, "kass"}, 100) ==
               ~w[
               1 2 fizz 4 5 fizz kass 8 fizz 10
               11 fizz 13 kass fizz 16 17 fizz 19 20
               fizzkass 22 23 fizz 25 26 fizz kass 29 fizz
               31 32 fizz 34 kass fizz 37 38 fizz 40
               41 fizzkass 43 44 fizz 46 47 fizz kass 50
               fizz 52 53 fizz 55 kass fizz 58 59 fizz
               61 62 fizzkass 64 65 fizz 67 68 fizz kass
               71 fizz 73 74 fizz 76 kass fizz 79 80
               fizz 82 83 fizzkass 85 86 fizz 88 89 fizz
               kass 92 fizz 94 95 fizz 97 kass fizz 100
               ]
    end

    property "there should always be as many labels as required" do
      check all(
              fizz_divider <- integer(2..10),
              buzz_divider <- integer(2..10),
              fizz_divider != buzz_divider,
              fizz_label <- string(?a..?z, min_length: 1, max_length: 10),
              buzz_label <- string(?a..?z, min_length: 1, max_length: 10),
              fizz_label != buzz_label,
              limit <- integer((fizz_divider * buzz_divider)..100)
            ) do
        result = fizzbuzz({fizz_divider, fizz_label}, {buzz_divider, buzz_label}, limit)

        assert length(result) == limit
      end
    end

    property "there should always be fizz at the start of every fizz_divider count" do
      check all(
              fizz_divider <- integer(2..10),
              buzz_divider <- integer(2..10),
              fizz_divider != buzz_divider,
              fizz_label <- string(?a..?z, min_length: 1, max_length: 10),
              buzz_label <- string(?a..?z, min_length: 1, max_length: 10),
              fizz_label != buzz_label,
              limit <- integer((fizz_divider * buzz_divider)..100)
            ) do
        fizzes =
          fizzbuzz({fizz_divider, fizz_label}, {buzz_divider, buzz_label}, limit)
          |> Stream.chunk_every(fizz_divider)
          |> Stream.map(fn items ->
            items
            |> Enum.drop(fizz_divider - 1)
            |> List.last()
          end)
          |> Enum.filter(& &1)

        assert Enum.all?(fizzes, &String.starts_with?(&1, fizz_label))
      end
    end

    property "there should always be buzz at the end of every fizz_divider count" do
      check all(
              fizz_divider <- integer(2..10),
              buzz_divider <- integer(2..10),
              fizz_divider != buzz_divider,
              fizz_label <- string(?a..?z, min_length: 1, max_length: 10),
              buzz_label <- string(?a..?z, min_length: 1, max_length: 10),
              fizz_label != buzz_label,
              limit <- integer((fizz_divider * buzz_divider)..100)
            ) do
        buzzes =
          fizzbuzz({fizz_divider, fizz_label}, {buzz_divider, buzz_label}, limit)
          |> Stream.chunk_every(buzz_divider)
          |> Stream.map(fn items ->
            items
            |> Enum.drop(buzz_divider - 1)
            |> List.last()
          end)
          |> Enum.filter(& &1)

        assert Enum.all?(buzzes, &String.ends_with?(&1, buzz_label))
      end
    end

    property "every non-fizzing, non-buzzing count should be just that number" do
      check all(
              fizz_divider <- integer(2..10),
              buzz_divider <- integer(2..10),
              fizz_divider != buzz_divider,
              fizz_label <- string(?a..?z, min_length: 1, max_length: 10),
              buzz_label <- string(?a..?z, min_length: 1, max_length: 10),
              fizz_label != buzz_label,
              limit <- integer((fizz_divider * buzz_divider)..100)
            ) do
        non_fizzbuzzes =
          fizzbuzz({fizz_divider, fizz_label}, {buzz_divider, buzz_label}, limit)
          |> Stream.with_index(1)
          |> Enum.reject(fn {_, index} ->
            rem(index, fizz_divider) == 0 || rem(index, buzz_divider) == 0
          end)

        assert Enum.all?(non_fizzbuzzes, fn {number, index} -> number == "#{index}" end)
      end
    end
  end
end
