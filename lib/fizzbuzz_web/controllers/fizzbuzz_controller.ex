defmodule FizzbuzzWeb.FizzbuzzController do
  use FizzbuzzWeb, :controller

  import Fizzbuzz.Fizzbuzz
  alias Fizzbuzz.RequestCounter

  @mandatory_parameters ~w[int1 int2 str1 str2 limit]

  def index(
        conn,
        params = %{
          "int1" => fizz_divider,
          "int2" => buzz_divider,
          "str1" => fizz_label,
          "str2" => buzz_label,
          "limit" => limit
        }
      ) do
    with {_, {fizz_divider, ""}} <- {"int1", Integer.parse(fizz_divider)},
         {_, {buzz_divider, ""}} <- {"int2", Integer.parse(buzz_divider)},
         {_, {limit, ""}} <- {"limit", Integer.parse(limit)} do
      RequestCounter.increment(params)

      json(conn, fizzbuzz({fizz_divider, fizz_label}, {buzz_divider, buzz_label}, limit))
    else
      {bad_param, _} ->
        conn
        |> put_status(:unprocessable_entity)
        |> json(%{error: "#{bad_param} is not an integer"})
    end
  end

  def index(conn, parameters) do
    [missing_parameter | _] =
      @mandatory_parameters -- Map.keys(parameters)

    conn
    |> put_status(:unprocessable_entity)
    |> json(%{error: "#{missing_parameter} is missing"})
  end
end
