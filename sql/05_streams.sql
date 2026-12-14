-- CREATE BRONZE STREAMS FOR CSV TABLES

create stream if not exists meditekdb.bronze_sch.meditek_departments_stream
on table meditekdb.bronze_sch.departments_raw;

create stream if not exists meditekdb.bronze_sch.meditek_doctors_stream
on table meditekdb.bronze_sch.doctors_raw;

create stream if not exists meditekdb.bronze_sch.meditek_patients_stream
on table meditekdb.bronze_sch.patients_raw;