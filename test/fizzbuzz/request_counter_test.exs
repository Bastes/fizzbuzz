defmodule Fizzbuzz.RequestCounterTest do
  use Fizzbuzz.RepoCase, async: true
  use ExUnitProperties

  import Ecto.Changeset

  alias Fizzbuzz.RequestCounter

  describe "changeset/2" do
    property "accepts a request with params and an integer count" do
      check all(
              params <- params_generator(),
              count <- integer(),
              uuid = RequestCounter.to_uuid(params)
            ) do
        changeset =
          %RequestCounter{}
          |> RequestCounter.changeset(%{"params" => params, "count" => count})

        assert changeset.valid?
        assert fetch_change(changeset, :params) == {:ok, params}
        assert fetch_change(changeset, :count) == {:ok, count}
        assert fetch_change(changeset, :uuid) == {:ok, uuid}

        changeset =
          %RequestCounter{count: count}
          |> RequestCounter.changeset(%{"params" => params})

        assert changeset.valid?
        assert fetch_change(changeset, :params) == {:ok, params}
        assert fetch_change(changeset, :count) == :error

        changeset =
          %RequestCounter{
            params: params,
            uuid: uuid
          }
          |> RequestCounter.changeset(%{"count" => count})

        assert changeset.valid?
        assert fetch_change(changeset, :params) == :error
        assert fetch_change(changeset, :count) == {:ok, count}
      end
    end

    property "rejects a request without an integer count" do
      check all(params <- params_generator()) do
        changeset =
          %RequestCounter{}
          |> RequestCounter.changeset(%{"params" => params})

        refute changeset.valid?
        assert changeset.errors == [{:count, {"can't be blank", [validation: :required]}}]
      end
    end

    property "rejects a request without params" do
      check all(
              params <- params_generator(),
              count <- integer(),
              uuid = RequestCounter.to_uuid(params)
            ) do
        changeset =
          %RequestCounter{uuid: uuid}
          |> RequestCounter.changeset(%{"count" => count})

        refute changeset.valid?
        assert changeset.errors == [{:params, {"can't be blank", [validation: :required]}}]
      end
    end
  end

  describe "increment/1" do
    property "increments the count of a specific query based on its params" do
      check all(
              params <- params_generator(),
              other_params <- params_generator(),
              params != other_params
            ) do
        Repo.transaction(fn ->
          count_request =
            from rc in RequestCounter, where: rc.params == ^params, select: rc.count

          other_count_request =
            from rc in RequestCounter, where: rc.params == ^other_params, select: rc.count

          assert Repo.all(count_request) == []
          assert Repo.all(other_count_request) == []

          assert RequestCounter.increment(params) == :ok

          assert Repo.all(count_request) == [1]
          assert Repo.all(other_count_request) == []

          assert RequestCounter.increment(params) == :ok

          assert Repo.all(count_request) == [2]
          assert Repo.all(other_count_request) == []

          assert RequestCounter.increment(other_params) == :ok

          assert Repo.all(count_request) == [2]
          assert Repo.all(other_count_request) == [1]

          assert RequestCounter.increment(params) == :ok

          assert Repo.all(count_request) == [3]
          assert Repo.all(other_count_request) == [1]

          Repo.rollback(:test_end)
        end)
      end
    end
  end

  describe "most_used/0" do
    property "returns the most used query with its params" do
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

          assert %{params: ^most_used_params, count: ^most_used_count} =
                   RequestCounter.most_used()

          Repo.rollback(:test_end)
        end)
      end
    end
  end

  defp params_generator do
    map_of(string(:alphanumeric), one_of([integer(), string(:alphanumeric)]))
  end
end
