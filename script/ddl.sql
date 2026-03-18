if db_id('project1') is not null
    begin
        alter database project1 set single_user with rollback immediate ;
        drop database project1;
    end
go


create database project1;
go

use project1;
go

create schema fifa_db;
go
/*
create table fifa_db.role(
    id int identity (1,1) primary key ,
    name varchar(50) ,
)
 */

create table fifa_db.outcome (
                                 id int identity (1,1) primary key ,
                                 name varchar (50) not null
);

create table fifa_db.height (
                                id int identity (1,1) primary key ,
                                name varchar(50) not null ,
);

create table fifa_db.body_part(
                                  id int identity (1,1) primary key ,
                                  name varchar(50) not null
);

create table fifa_db.technique(
                                  id int identity (1,1) primary key ,
                                  name varchar(50) not null ,
);

create table fifa_db.type(
                             id int identity (1,1) primary key ,
                             name varchar(50) not null ,
);

create table fifa_db.subtype(
                                id int identity (1,1) primary key ,
                                name varchar(50) not null
);

create table fifa_db.play_pattern(
                                     id int identity (1,1) primary key ,
                                     name varchar(50) not null
);

create table fifa_db.competition_stage(
                                          id int identity (1,1) primary key ,
                                          name varchar(50) not null
);

create table fifa_db.metadata(
                                 data_version varchar(10) primary key,
                                 shot_fidelity_version varchar(10) not null,
                                 xy_fidelity_version varchar(10) not null
);

create table fifa_db.season(
                               id int identity (1,1) primary key ,
                               name varchar(10) not null
);

create table fifa_db.continent(
                                  id int identity (1,1) primary key ,
                                  name varchar(50) not null,
);

/*
create table fifa_db.position_type(
    id int identity (1,1) primary key ,
    name varchar(50) not null,
);
 */
/*
create table fifa_db.association(
    id int identity (1,1) primary key ,
    name varchar(50) not null,
);
 */

-- Tablas con llaves foraneas

create table fifa_db.country(
                                id int identity (1,1) primary key ,
                                name varchar (50) not null ,
--    continent_id int  ,

--     constraint fk_country_continent
--                foreign key (continent_id)
--                             references fifa_db.country(id)
);

create table fifa_db.stadium(
                                id int identity (1,1) primary key ,
                                name varchar(500) not null,
                                country_id int ,

                                constraint fk_stadium_country
                                    foreign key (country_id)
                                        references fifa_db.country(id)
);

/*
create table fifa_db._user(
    id int identity (1,1) primary key ,
    player_name varchar(50) ,
    player_nickname varchar(50) ,
    country_id int not null ,
    role_id int ,
    dob date ,

    constraint fk_player_country
                           foreign key (country_id)
                           references fifa_db.country(id),
    constraint fk_player_role
                           foreign key (role_id)
                           references fifa_db.role(id)
);
 */

create table fifa_db.player(
                               id int identity (1,1) primary key ,
                               player_name varchar(50) ,
                               player_nickname varchar(50) ,
                               country_id int not null ,
                               dob date ,

                               constraint fk_player_country
                                   foreign key (country_id)
                                       references fifa_db.country(id),
);

create table fifa_db.team(
                             id int identity (1,1) primary key ,
                             name varchar(50),
                             gender varchar(50),
                             team_group varchar(50),
                             country_id int ,

                             constraint fk_team_country
                                 foreign key (country_id)
                                     references fifa_db.country(id)
);

/*
create table fifa_db.manager(
    id int identity (1,1) primary key ,
    team_id int ,
    user_id int ,

    constraint fk_manager_team
                            foreign key (team_id)
                            references fifa_db.team(id),
    constraint fk_manager_user
                            foreign key (user_id)
                            references fifa_db._user(id)
);
 */

-- PENDIENTE
create table fifa_db.team_ranking(
                                     team_code varchar(50)  primary key ,
                                     previous_rank int,
                                     rank int ,
                                     previous_points int ,
                                     points int ,
                                     team_id int ,

                                     constraint fk_team_rank_team
                                         foreign key (team_id)
                                             references fifa_db.team(id)
);

create table fifa_db.squad(
                              id int identity (1,1) primary key ,
                              player_id int ,
                              team_id int ,
                              jersey_number int ,

                              constraint fk_squad_team_id
                                  foreign key (team_id)
                                      references fifa_db.team(id),

                              constraint fk_squad_player_id
                                  foreign key (player_id)
                                      references fifa_db.player(id),
);

-- PENDIENTE
create table fifa_db.card(
                             id int identity (1,1) primary key ,
                             card_type varchar(50) ,
                             reason varchar(50) ,
                             card_period int ,
                             squad_id int ,

                             constraint fk_card_squad
                                 foreign key (squad_id)
                                     references fifa_db.squad(id)
);

create table fifa_db.position(
                                 id int identity (1, 1) primary key ,
                                 position_name varchar(50) ,
                                 from_time varchar(10) ,
                                 to_time varchar(10) ,
                                 from_period int ,
                                 to_period int ,
                                 start_reason varchar(50) ,
                                 end_reason varchar(50) ,
                                 squad_id int ,

                                 constraint fk_position_squad
                                     foreign key (squad_id)
                                         references fifa_db.squad(id),
);

create table fifa_db.competition(
                                    id int identity (1,1) primary key ,
                                    season_id int ,
--     country_id int ,
                                    country_name varchar(50),
                                    name varchar(50) ,
                                    gender varchar(50) ,
                                    is_youth bit ,
                                    is_international bit ,
                                    match_updated datetime2 ,
                                    match_updated360 datetime2 ,
                                    match_available datetime2 ,
                                    match_available360 datetime2 ,

--     constraint fk_competition_country
--                                 foreign key(country_id)
--                                 references fifa_db.country(id),

                                    constraint fk_competition_season_id
                                        foreign key (season_id)
                                            references fifa_db.season(id)
);

/*
create table fifa_db.referee(
    id int identity (1,1) primary key ,
    name varchar(50) ,
    country_id int ,

    constraint fk_referee_country
                            foreign key (country_id)
                            references country(id)
);
 */

create table fifa_db.match(
                              id int identity (1,1) primary key ,
                              match_date date ,
                              kick_off datetime2 ,
                              competition_id int ,
                              home_team_id int ,
                              away_team_id int ,
                              home_score int ,
                              away_score int ,
                              match_status varchar(50) ,
                              match_status360 varchar(50) ,
                              last_updated datetime2 ,
                              last_updated360 datetime2 ,
                              metadata_id varchar(10) ,
                              match_week int ,
                              competition_stage_id int ,
                              stadium_id int ,

                              constraint fk_match_competition
                                  foreign key (competition_id)
                                      references fifa_db.competition(id),
                              constraint fk_match_home_team
                                  foreign key (home_team_id)
                                      references fifa_db.team(id),
                              constraint fk_match_away_team
                                  foreign key (away_team_id)
                                      references fifa_db.team(id),
                              constraint fk_match_metadata
                                  foreign key (metadata_id)
                                      references fifa_db.metadata(data_version),
                              constraint fk_match_competition_stage
                                  foreign key (competition_stage_id)
                                      references fifa_db.competition_stage(id),
                              constraint fk_match_stadium
                                  foreign key (stadium_id)
                                      references fifa_db.stadium(id)
);

/*
create table fifa_db.referee(
                                id int identity (1,1) primary key ,
                                name varchar(50) not null,
                                country_id int not null ,
    constraint fk_referee_country
                            foreign key (country_id)
                            references country(id)
);
 */

/*
create table fifa_db.arbitration(
                                    id int identity (1,1) primary key ,
                                    referee_id int ,
                                    match_id int ,

                                    constraint fk_arbitration_referee
                                        foreign key (referee_id)
                                            references fifa_db._user(id),

                                    constraint fk_arbitration_match
                                        foreign key (match_id)
                                            references fifa_db.match(id)
);
 */

create table fifa_db.event(
                              id uniqueidentifier primary key ,
                              index_event int ,
                              second bigint ,
                              type_id int ,
                              possession_team_id int,
                              team_id int,
                              period_event int ,
                              timestamp datetime2 ,
                              minute int ,
                              possession int ,
                              play_pattern_id int ,
                              duration float ,
                              match_id int ,

                              constraint fk_event_type
                                  foreign key (type_id)
                                      references fifa_db.type(id),
                              constraint fk_event_possession_team
                                  foreign key (possession_team_id)
                                      references fifa_db.team(id),
                              constraint fk_event_team
                                  foreign key (team_id)
                                      references fifa_db.team(id),
                              constraint fk_event_play_pattern
                                  foreign key (play_pattern_id)
                                      references fifa_db.play_pattern(id),
                              constraint fk_event_match
                                  foreign key (match_id)
                                      references fifa_db.match(id),
                              unique (match_id, index_event)
);

create table fifa_db.associated_subtype(
                                           id int identity (1,1) primary key ,
                                           event_id uniqueidentifier ,
                                           subtype_id int,

                                           constraint fk_associated_subtype_type
                                               foreign key (event_id)
                                                   references fifa_db.event(id),
                                           constraint fk_associated_subtype_subtype
                                               foreign key (subtype_id)
                                                   references fifa_db.subtype(id)
);

create table fifa_db.startingXI(
                                   id int identity (1,1) primary key ,
                                   event_id uniqueidentifier ,

                                   constraint fk_startingXI_event
                                       foreign key (event_id)
                                           references fifa_db.event(id)
);

create table fifa_db.tactic(
                               id int identity (1,1) primary key ,
                               startingXI_id int ,
                               position_id int ,
                               formation int ,

                               constraint fk_tactic_startingXI
                                   foreign key (startingXI_id)
                                       references fifa_db.startingXI(id),
                               constraint fk_tactic_position
                                   foreign key (position_id)
                                       references fifa_db.position(id)
);

create table fifa_db.related_event(
                                      id int identity (1,1) primary key ,
                                      event_id uniqueidentifier
    ,
                                      related_event_id uniqueidentifier ,

                                      constraint fk_related_event_event
                                          foreign key (event_id)
                                              references fifa_db.event(id),
                                      constraint fk_related_event_related_event
                                          foreign key (related_event_id)
                                              references fifa_db.event(id)
);

create table fifa_db.event_player(
                                     id int identity (1,1) primary key ,
                                     event_id uniqueidentifier ,
                                     player_id  int,
                                     location_x float ,
                                     location_y float ,
                                     is_under_pressure bit ,
                                     position_name varchar(100),

                                     constraint fk_event_player_event
                                         foreign key (event_id)
                                             references fifa_db.event(id),
                                     constraint fk_event_player_player
                                         foreign key (player_id)
                                             references fifa_db.player(id)
);

create table fifa_db.end_location_event(
                                           id int identity (1,1) primary key ,
                                           location_x float ,
                                           location_y float ,
                                           event_player_id int ,

                                           constraint fk_end_location_event_event_player
                                               foreign key (event_player_id)
                                                   references fifa_db.event_player(id)
);

create table fifa_db.pass(
                             id int identity (1,1) primary key ,
                             angle float ,
                             outcome_id int ,
                             body_part_id int ,
                             end_location_event_id int ,
                             height_id int ,
                             length float ,
                             recipient_id int ,

                             constraint fk_pass_outcome
                                 foreign key (outcome_id)
                                     references fifa_db.outcome(id),
                             constraint fk_pass_body_part
                                 foreign key (body_part_id)
                                     references fifa_db.body_part(id),
                             constraint fk_pass_end_location_event
                                 foreign key (end_location_event_id)
                                     references fifa_db.end_location_event(id),
                             constraint fk_pass_recipient
                                 foreign key (recipient_id)
                                     references fifa_db.player(id),
);

create table fifa_db.ball_receipt(
                                     id int identity (1,1) primary key ,
                                     outcome_id int ,
                                     event_player_id int ,

                                     constraint fk_ball_receipt_outcome
                                         foreign key (outcome_id)
                                             references fifa_db.outcome(id),
                                     constraint fk_ball_receipt_event_player
                                         foreign key (event_player_id)
                                             references fifa_db.event_player(id)
);

create table fifa_db.foul_committed(
                                       id int identity (1,1) primary key ,
                                       event_player_id int ,
                                       is_penalty bit ,
                                       is_advantage bit ,

                                       constraint fk_foul_committed_event_player_id
                                           foreign key (event_player_id)
                                               references fifa_db.event_player(id)
);

create table fifa_db.shot(
                             id int identity (1,1) primary key ,
                             stats_bomb_xg float ,
                             technique_id int ,
                             outcome_id int ,
                             body_part_id int ,
                             end_location_event_id int ,

                             constraint fk_shot_technique
                                 foreign key (technique_id)
                                     references fifa_db.technique(id),
                             constraint fk_shot_outcome
                                 foreign key (outcome_id)
                                     references fifa_db.outcome(id),
                             constraint fk_shot_body_part
                                 foreign key (body_part_id)
                                     references fifa_db.body_part(id),
                             constraint fk_shot_end_location_event
                                 foreign key (end_location_event_id)
                                     references fifa_db.end_location_event(id)
);

create table fifa_db.goal_keeper(
                                    id int identity (1,1) primary key ,
                                    technique_id int ,
                                    position_id int ,
                                    end_location_event_id int ,
                                    outcome_id int ,

                                    constraint fk_goal_keeper_technique
                                        foreign key (technique_id)
                                            references fifa_db.technique(id),
                                    constraint fk_goal_keeper_position_type
                                        foreign key (position_id)
                                            references fifa_db.position(id),
                                    constraint fk_goal_keeper_end_location
                                        foreign key (end_location_event_id)
                                            references fifa_db.end_location_event(id),
                                    constraint fk_goal_keeper_outcome
                                        foreign key (outcome_id)
                                            references fifa_db.outcome(id)
);

create table fifa_db.clearance(
                                  id int identity (1,1) primary key ,
                                  is_head bit ,
                                  body_part_id int ,
                                  event_player_id int,

                                  constraint fk_clearance_body_part
                                      foreign key (body_part_id)
                                          references fifa_db.body_part(id),
                                  constraint fk_clearance_event_player
                                      foreign key (event_player_id)
                                          references fifa_db.event_player(id)
);

create table fifa_db.foul_won(
                                 id int identity (1,1) primary key ,
                                 is_advantage bit ,
                                 event_player_id int ,

                                 constraint fk_foul_won_event_player
                                     foreign key (event_player_id)
                                         references fifa_db.event_player(id),
);

create table fifa_db.interception(
                                     id int identity (1,1) primary key ,
                                     outcome_id int ,
                                     event_player_id int ,

                                     constraint fk_interception_event_player
                                         foreign key (event_player_id)
                                             references fifa_db.event_player(id)
);

