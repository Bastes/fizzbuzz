defmodule FizzbuzzWeb.FizzbuzzControllerTest do
  use FizzbuzzWeb.ConnCase
  use ExUnitProperties

  import Fizzbuzz.Fizzbuzz

  alias Fizzbuzz.Repo
  alias Fizzbuzz.RequestCounter

  describe "GET /api/fizzbuzz" do
    property "given proper parameters, it should do a fizzbuzz, " <>
               "and increment the request counter",
             %{conn: conn} do
      check all(
              fizz_divider <- integer(2..10),
              buzz_divider <- integer(2..10),
              fizz_divider != buzz_divider,
              fizz_label <- string(?a..?z, min_length: 1, max_length: 10),
              buzz_label <- string(?a..?z, min_length: 1, max_length: 10),
              fizz_label != buzz_label,
              limit <- integer((fizz_divider * buzz_divider)..100)
            ) do
        Repo.transaction(fn ->
          conn =
            conn
            |> get(
              ~p"/api/fizzbuzz?int1=#{fizz_divider}&int2=#{buzz_divider}&str1=#{fizz_label}&str2=#{buzz_label}&limit=#{limit}"
            )

          assert json_response(conn, 200) ==
                   fizzbuzz({fizz_divider, fizz_label}, {buzz_divider, buzz_label}, limit)

          params = %{
            "int1" => "#{fizz_divider}",
            "int2" => "#{buzz_divider}",
            "str1" => fizz_label,
            "str2" => buzz_label,
            "limit" => "#{limit}"
          }

          assert RequestCounter.count_for(params) == 1
        end)
      end
    end

    property "absent a parameter, it should fail", %{conn: conn} do
      check all(
              fizz_divider <- integer(2..10),
              buzz_divider <- integer(2..10),
              fizz_divider != buzz_divider,
              fizz_label <- string(?a..?z, min_length: 1, max_length: 10),
              buzz_label <- string(?a..?z, min_length: 1, max_length: 10),
              fizz_label != buzz_label,
              limit <- integer((fizz_divider * buzz_divider)..100),
              absent_parameter <- member_of(~w[int1 int2 str1 str2 limit]a)
            ) do
        parameters =
          %{
            int1: fizz_divider,
            int2: buzz_divider,
            str1: fizz_label,
            str2: buzz_label,
            limit: limit
          }
          |> Map.delete(absent_parameter)

        conn =
          conn
          |> get(~p"/api/fizzbuzz?#{parameters}")

        assert error = json_response(conn, 422)

        assert error == %{"error" => "#{absent_parameter} is missing"}
      end
    end

    property "given bad int1, it should fail", %{conn: conn} do
      check all(
              fizz_divider <- string(:utf8),
              fizz_divider == "" || fizz_divider =~ ~r/[^0-9]/,
              buzz_divider <- integer(2..10),
              fizz_label <- string(?a..?z, min_length: 1, max_length: 10),
              buzz_label <- string(?a..?z, min_length: 1, max_length: 10),
              fizz_label != buzz_label,
              limit <- integer(1..100)
            ) do
        conn =
          conn
          |> get(
            ~p"/api/fizzbuzz?int1=#{fizz_divider}&int2=#{buzz_divider}&str1=#{fizz_label}&str2=#{buzz_label}&limit=#{limit}"
          )

        assert error = json_response(conn, 422)

        assert error == %{"error" => "int1 is not an integer"}
      end
    end

    property "given bad int2, it should fail", %{conn: conn} do
      check all(
              fizz_divider <- integer(2..10),
              buzz_divider <- string(:utf8),
              buzz_divider == "" || buzz_divider =~ ~r/[^0-9]/,
              fizz_label <- string(?a..?z, min_length: 1, max_length: 10),
              buzz_label <- string(?a..?z, min_length: 1, max_length: 10),
              fizz_label != buzz_label,
              limit <- integer(1..100)
            ) do
        conn =
          conn
          |> get(
            ~p"/api/fizzbuzz?int1=#{fizz_divider}&int2=#{buzz_divider}&str1=#{fizz_label}&str2=#{buzz_label}&limit=#{limit}"
          )

        assert error = json_response(conn, 422)

        assert error == %{"error" => "int2 is not an integer"}
      end
    end

    property "given bad limit, it should fail", %{conn: conn} do
      check all(
              fizz_divider <- integer(2..10),
              buzz_divider <- integer(2..10),
              fizz_divider != buzz_divider,
              fizz_label <- string(?a..?z, min_length: 1, max_length: 10),
              buzz_label <- string(?a..?z, min_length: 1, max_length: 10),
              fizz_label != buzz_label,
              limit <- string(:utf8),
              limit == "" || limit =~ ~r/[^0-9]/
            ) do
        conn =
          conn
          |> get(
            ~p"/api/fizzbuzz?int1=#{fizz_divider}&int2=#{buzz_divider}&str1=#{fizz_label}&str2=#{buzz_label}&limit=#{limit}"
          )

        assert error = json_response(conn, 422)

        assert error == %{"error" => "limit is not an integer"}
      end
    end
  end
end
