defmodule Fizzbuzz.Repo.Migrations.CreateRequestCounters do
  use Ecto.Migration

  def change do
    create table(:request_counters, primary_key: false) do
      add :uuid, :binary_id, primary_key: true
      add :params, :map
      add :count, :integer

      timestamps()
    end
  end
end
