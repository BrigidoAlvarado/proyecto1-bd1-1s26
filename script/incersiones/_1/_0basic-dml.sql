/*
insert into fifa_db.role(name) values
                                   ('player'),
                                   ('referee'),
                                   ('manager');

 */
-- ==================== metadata.sql ====================
INSERT INTO fifa_db.metadata (data_version, shot_fidelity_version, xy_fidelity_version) VALUES
    ('1.1.0', '2', '2');
