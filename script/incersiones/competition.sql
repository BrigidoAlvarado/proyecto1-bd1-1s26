SET IDENTITY_INSERT fifa_db.competition ON;

INSERT INTO fifa_db.competition (id, season_id, country_name, name, gender, is_youth, is_international, match_updated, match_updated360, match_available, match_available360) VALUES
(9, 27, 'Germany', '1. Bundesliga', 'male', 0, 0, '2024-05-19T11:11:14.192381', NULL, '2024-05-19T11:11:14.192381', NULL),
(16, 4, 'Europe', 'Champions League', 'male', 0, 0, '2025-05-08T15:10:50.835274', '2021-06-13T16:17:31.694', '2025-05-08T15:10:50.835274', NULL),
(37, 90, 'England', 'FA Women''s Super League', 'female', 0, 0, '2025-04-23T14:16:46.924831', '2021-06-13T16:17:31.694', '2025-04-23T14:16:46.924831', NULL),
(43, 106, 'International', 'FIFA World Cup', 'male', 0, 1, '2024-12-16T10:15:11.055845', '2024-12-16T10:21:13.710934', '2024-12-16T10:15:11.055845', '2024-12-16T10:21:13.710934'),
(11, 90, 'Spain', 'La Liga', 'male', 0, 0, '2025-01-29T17:39:28.924386', '2025-01-29T18:09:18.620699', '2025-01-29T17:39:28.924386', '2025-01-29T18:09:18.620699'),
(7, 27, 'France', 'Ligue 1', 'male', 0, 0, '2024-12-16T08:48:23.066123', NULL, '2024-12-16T08:48:23.066123', NULL),
(49, 3, 'United States of America', 'NWSL', 'female', 0, 0, '2024-12-15T12:31:48.035735', '2021-06-13T16:17:31.694', '2024-12-15T12:31:48.035735', NULL),
(2, 27, 'England', 'Premier League', 'male', 0, 0, '2025-04-23T14:36:29.347042', '2021-06-13T16:17:31.694', '2025-04-23T14:36:29.347042', NULL),
(12, 27, 'Italy', 'Serie A', 'male', 0, 0, '2025-07-21T05:01:00.434081', NULL, '2025-07-21T05:01:00.434081', NULL),
(53, 106, 'Europe', 'UEFA Women''s Euro', 'female', 0, 1, '2024-02-13T13:27:17.178263', '2024-02-13T13:30:52.820588', '2024-02-13T13:27:17.178263', '2024-02-13T13:30:52.820588');

SET IDENTITY_INSERT fifa_db.competition OFF;