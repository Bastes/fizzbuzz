defmodule Fizzbuzz.RequestCounter do
  use Ecto.Schema

  import Ecto.Changeset
  import Ecto.Query

  alias Fizzbuzz.Repo

  @primary_key {:uuid, :binary_id, autogenerate: false}
  schema "request_counters" do
    field :params, :map
    field :count, :integer
    timestamps()
  end

  def to_uuid(params) do
    <<uuid::binary-16, _rest::binary>> =
      params
      |> :erlang.term_to_binary()
      |> then(&:crypto.hash(:sha256, &1))

    uuid
    |> Ecto.UUID.cast!()
  end

  def changeset(request_counter, params \\ %{}) do
    params =
      cond do
        Map.has_key?(params, :params) ->
          params
          |> Map.put(:uuid, to_uuid(Map.fetch!(params, :params)))

        Map.has_key?(params, "params") ->
          params
          |> Map.put("uuid", to_uuid(Map.fetch!(params, "params")))

        true ->
          params
      end

    request_counter
    |> cast(params, [:uuid, :params, :count])
    |> validate_required([:uuid, :params, :count])
  end

  def increment(params) do
    changeset =
      %__MODULE__{}
      |> changeset(%{params: params, count: 1})

    if changeset.valid? do
      Repo.insert(
        changeset,
        on_conflict: [inc: [count: 1]],
        conflict_target: :uuid
      )

      :ok
    else
      :error
    end
  end

  def most_used() do
    from(rc in __MODULE__,
      order_by: [desc: rc.count]
    )
    |> first()
    |> Repo.one()
  end

  def count_for(params) do
    uuid = to_uuid(params)

    from(rc in __MODULE__, where: rc.uuid == ^uuid, select: rc.count)
    |> first()
    |> Repo.one() || 0
  end
end
