defmodule FizzbuzzWeb.StatisticsController do
  use FizzbuzzWeb, :controller

  alias Fizzbuzz.RequestCounter

  def most_used(conn, _params) do
    RequestCounter.most_used()
    |> Map.take([:params, :count])
    |> then(&json(conn, &1))
  end
end
