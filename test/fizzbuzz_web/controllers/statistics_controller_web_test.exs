defmodule FizzbuzzWeb.StatisticsControllerTest do
  use FizzbuzzWeb.ConnCase
  use ExUnitProperties

  alias Fizzbuzz.Repo
  alias Fizzbuzz.RequestCounter

  describe "GET /api/most_used" do
    property "returns the most used query with its params", %{conn: conn} do
      check all(
              params_1 <- params_generator(),
              params_2 <- params_generator(),
              params_1 != params_2,
              params_3 <- params_generator(),
              params_1 != params_3 && params_2 != params_3,
              params = [params_1, params_2, params_3],
              counts <- shuffle(1..20),
              params_with_counts = Enum.zip(params, counts)
            ) do
        Repo.transaction(fn ->
          params_with_counts
          |> Enum.each(fn {params, count} ->
            1..count
            |> Enum.each(fn _ ->
              assert RequestCounter.increment(params) == :ok
            end)
          end)

          {most_used_params, most_used_count} =
            params_with_counts
            |> Enum.max_by(fn {_, count} -> count end)

          conn =
            conn
            |> get(~p"/api/most_used")

          assert json_response(conn, 200) ==
                   %{
                     "params" => most_used_params,
                     "count" => most_used_count
                   }

          Repo.rollback(:test_end)
        end)
      end
    end
  end

  defp params_generator do
    map_of(string(:alphanumeric), one_of([integer(), string(:alphanumeric)]))
  end
end
