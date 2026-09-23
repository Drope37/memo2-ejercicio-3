Sequel.migration do
  up do
    create_table(:job_applications) do
      primary_key :id
      foreign_key :job_offer_id, :job_offers
      String :applicant_name, null: false
      String :applicant_surname, null: false
      String :applicant_email, null: false
      Date :applicant_birth_date, null: false
      Date :created_on
      Date :updated_on
      index %i[job_offer_id applicant_email], unique: true
    end
  end

  down do
    drop_table(:job_applications)
  end
end
