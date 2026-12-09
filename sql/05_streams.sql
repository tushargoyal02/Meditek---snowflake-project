-- departments stream

create stream meditek_db.bronze_schema.meditek_departments_stream
on table meditek_db.bronze_schema.departments_raw;

-- doctors stream
create stream meditek_db.bronze_schema.meditek_doctors_stream
on table meditek_db.bronze_schema.doctors_raw;

-- patients stream
create stream meditek_db.bronze_schema.meditek_patients_stream
on table meditek_db.bronze_schema.patients_raw;