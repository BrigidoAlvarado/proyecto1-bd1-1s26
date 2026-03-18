-- ==================== continent.sql ====================
SET IDENTITY_INSERT fifa_db.continent ON;

INSERT INTO fifa_db.continent (id, name) VALUES
(1, 'South America'),
(2, 'Africa'),
(3, 'Europe'),
(4, 'Oceania'),
(5, 'Asia'),
(6, 'North America');

SET IDENTITY_INSERT fifa_db.continent OFF;

-- ==================== country.sql ====================
SET IDENTITY_INSERT fifa_db.country ON;

INSERT INTO fifa_db.country (id, name) VALUES
(214, 'Spain'),
(68, 'England'),
(201, 'Scotland'),
(103, 'Hungary'),
(11, 'Argentina'),
(31, 'Brazil'),
(183, 'Portugal'),
(56, 'Croatia'),
(78, 'France'),
(85, 'Germany'),
(54, 'Costa Rica'),
(249, 'Wales'),
(82, 'Gabon'),
(154, 'Morocco'),
(221, 'Switzerland'),
(49, 'Colombia'),
(86, 'Ghana'),
(112, 'Italy'),
(28, 'Bosnia and Herzegovina'),
(242, 'Uruguay'),
(22, 'Belgium'),
(152, 'Montenegro'),
(208, 'Slovenia'),
(61, 'Denmark'),
(121, 'Korea'),
(118, 'Kenya'),
(55, 'Cote d''Ivoire'),
(160, 'Netherlands'),
(39, 'Cameroon'),
(66, 'Egypt'),
(202, 'Senegal'),
(109, 'Ireland'),
(203, 'Serbia'),
(185, 'Qatar'),
(14, 'Australia'),
(182, 'Poland'),
(4, 'Algeria'),
(107, 'Iran, Islamic Republic of'),
(232, 'Tunisia'),
(65, 'Ecuador'),
(200, 'Saudi Arabia'),
(147, 'Mexico'),
(67, 'El Salvador'),
(83, 'Gambia'),
(114, 'Japan'),
(241, 'United States of America'),
(246, 'Venezuela'),
(239, 'United Arab Emirates'),
(40, 'Canada'),
(211, 'South Africa'),
(163, 'New Zealand'),
(93, 'Guatemala'),
(253, 'Zambia'),
(71, 'Estonia'),
(60, 'Czech Republic'),
(166, 'Nigeria'),
(79, 'French Guiana'),
(238, 'Ukraine'),
(140, 'Mali'),
(15, 'Austria'),
(179, 'Peru'),
(233, 'Turkey'),
(188, 'Russia'),
(220, 'Sweden'),
(178, 'Paraguay'),
(176, 'Panama'),
(18, 'Bahrain'),
(171, 'Norway'),
(104, 'Iceland'),
(244, 'Uzbekistan'),
(45, 'Chile');

SET IDENTITY_INSERT fifa_db.country OFF;

-- ==================== height.sql ====================
SET IDENTITY_INSERT fifa_db.height ON;

INSERT INTO fifa_db.height (id, name) VALUES
(1, 'Ground Pass'),
(3, 'High Pass'),
(2, 'Low Pass');

SET IDENTITY_INSERT fifa_db.height OFF;

-- ==================== type.sql ====================
SET IDENTITY_INSERT fifa_db.type ON;

INSERT INTO fifa_db.type (id, name) VALUES
(35, 'Starting XI'),
(18, 'Half Start'),
(30, 'Pass'),
(42, 'Ball Receipt*'),
(43, 'Carry'),
(4, 'Duel'),
(17, 'Pressure'),
(22, 'Foul Committed'),
(16, 'Shot'),
(23, 'Goal Keeper'),
(9, 'Clearance'),
(2, 'Ball Recovery'),
(21, 'Foul Won'),
(10, 'Interception'),
(38, 'Miscontrol'),
(3, 'Dispossessed'),
(39, 'Dribbled Past'),
(14, 'Dribble'),
(33, '50/50'),
(6, 'Block'),
(28, 'Shield'),
(40, 'Injury Stoppage'),
(41, 'Referee Ball-Drop'),
(34, 'Half End'),
(19, 'Substitution'),
(36, 'Tactical Shift'),
(8, 'Offside'),
(37, 'Error'),
(24, 'Bad Behaviour'),
(27, 'Player Off'),
(26, 'Player On');

SET IDENTITY_INSERT fifa_db.type OFF;

-- ==================== body_part.sql ====================
SET IDENTITY_INSERT fifa_db.body_part ON;

INSERT INTO fifa_db.body_part (id, name) VALUES
(40, 'Right Foot'),
(37, 'Head'),
(38, 'Left Foot'),
(69, 'Keeper Arm'),
(68, 'Drop Kick'),
(39, 'Left Hand'),
(70, 'Other'),
(35, 'Both Hands'),
(106, 'No Touch'),
(41, 'Right Hand');

SET IDENTITY_INSERT fifa_db.body_part OFF;

-- ==================== subtype.sql ====================
SET IDENTITY_INSERT fifa_db.subtype ON;

INSERT INTO fifa_db.subtype (id, name) VALUES
(65, 'Kick Off'),
(66, 'Recovery'),
(10, 'Aerial Lost'),
(24, 'Handball'),
(88, 'Penalty'),
(28, 'Penalty Conceded'),
(67, 'Throw-in'),
(11, 'Tackle'),
(61, 'Corner'),
(87, 'Open Play'),
(32, 'Shot Faced'),
(63, 'Goal Kick'),
(30, 'Punch'),
(62, 'Free Kick'),
(25, 'Collected'),
(64, 'Interception'),
(33, 'Shot Saved'),
(26, 'Goal Conceded'),
(27, 'Keeper Sweeper'),
(21, 'Dangerous Play');

SET IDENTITY_INSERT fifa_db.subtype OFF;

-- ==================== technique.sql ====================
SET IDENTITY_INSERT fifa_db.technique ON;

INSERT INTO fifa_db.technique (id, name) VALUES
(108, 'Through Ball'),
(93, 'Normal'),
(45, 'Diving'),
(104, 'Inswinging'),
(107, 'Straight'),
(105, 'Outswinging'),
(95, 'Volley'),
(91, 'Half Volley'),
(92, 'Lob'),
(46, 'Standing');

SET IDENTITY_INSERT fifa_db.technique OFF;

-- ==================== outcome.sql ====================
SET IDENTITY_INSERT fifa_db.outcome ON;

INSERT INTO fifa_db.outcome (id, name) VALUES
(9, 'Incomplete'),
(77, 'Unknown'),
(97, 'Goal'),
(55, 'No Touch'),
(75, 'Out'),
(13, 'Lost In Play'),
(14, 'Lost Out'),
(4, 'Won'),
(16, 'Success In Play'),
(8, 'Complete'),
(1, 'Lost'),
(3, 'Success To Team'),
(98, 'Off T'),
(53, 'In Play Safe'),
(2, 'Success To Opposition'),
(15, 'Success'),
(96, 'Blocked'),
(117, 'Punched out'),
(101, 'Wayward'),
(76, 'Pass Offside'),
(100, 'Saved'),
(59, 'Touched Out'),
(52, 'In Play Danger'),
(103, 'Tactical'),
(17, 'Success Out'),
(74, 'Injury Clearance'),
(56, 'Saved Twice'),
(102, 'Injury'),
(48, 'Clear'),
(47, 'Claim'),
(49, 'Collected Twice'),
(99, 'Post');

SET IDENTITY_INSERT fifa_db.outcome OFF;

-- ==================== competition_stage.sql ====================
SET IDENTITY_INSERT fifa_db.competition_stage ON;

INSERT INTO fifa_db.competition_stage (id, name) VALUES
(1, 'Regular Season'),
(10, 'Group Stage'),
(33, 'Round of 16'),
(11, 'Quarter-finals'),
(26, 'Final'),
(25, '3rd Place Final'),
(15, 'Semi-finals');

SET IDENTITY_INSERT fifa_db.competition_stage OFF;

-- ==================== play_pattern.sql ====================
SET IDENTITY_INSERT fifa_db.play_pattern ON;

INSERT INTO fifa_db.play_pattern (id, name) VALUES
(1, 'Regular Play'),
(9, 'From Kick Off'),
(5, 'Other'),
(4, 'From Throw In'),
(2, 'From Corner'),
(7, 'From Goal Kick'),
(3, 'From Free Kick'),
(8, 'From Keeper'),
(6, 'From Counter');

SET IDENTITY_INSERT fifa_db.play_pattern OFF;

-- ==================== season.sql ====================
SET IDENTITY_INSERT fifa_db.season ON;

INSERT INTO fifa_db.season (id, name) VALUES
(278, '1973/1974'),
(22, '2010/2011'),
(38, '2005/2006'),
(4, '2018/2019'),
(106, '2022'),
(25, '2013/2014'),
(24, '2012/2013'),
(23, '2011/2012'),
(39, '2006/2007'),
(2, '2016/2017'),
(90, '2020/2021'),
(40, '2007/2008'),
(3, '2018'),
(54, '1986'),
(26, '2014/2015'),
(21, '2009/2010'),
(1, '2017/2018'),
(27, '2015/2016'),
(41, '2008/2009'),
(42, '2019/2020'),
(37, '2004/2005');

SET IDENTITY_INSERT fifa_db.season OFF;

