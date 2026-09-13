Sequel.migration do
  up do
    create_table(:clock) do
      primary_key :id
      Date :current_date, null: false
    end
  end

  down do
    drop_table(:clock)
  end
end
