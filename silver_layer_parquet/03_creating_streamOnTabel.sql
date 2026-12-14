


-- for device vitals stream
create stream if not exists Meditekdb.Silver_sch.S_DEVICE_VITALS
    on table Meditekdb.Silver_sch.DEVICE_VITALS;

-- for lab results stream
create stream if not exists Meditekdb.Silver_sch.S_LAB_RESULTS
    on table Meditekdb.Silver_sch.LAB_RESULTS;