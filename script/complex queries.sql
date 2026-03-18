-- =====================================================
-- CONSULTA 0
-- ¿En que tablas hay registros almacenados?
-- =====================================================
select
    t.name as tabla,
    p.rows as total_registros
from
    sys.tables t
inner join
        sys.partitions p on t.object_id = p.object_id
where
    p.index_id in (0,1)
    and p.rows > 0
    and t.schema_id = schema_id('fifa_db')
order by
    p.rows desc ;


-- =====================================================
-- CONSULTA 1
-- ¿Qué equipo ha anotado más goles y cuántos en UCL?
-- =====================================================
SELECT TOP 1
    t.name          AS equipo,
    SUM(CASE
            WHEN m.home_team_id = t.id THEN m.home_score
            WHEN m.away_team_id = t.id THEN m.away_score
        END)            AS total_goles
FROM fifa_db.match m
         INNER JOIN fifa_db.team t
                    ON t.id IN (m.home_team_id, m.away_team_id)
         INNER JOIN fifa_db.competition c ON m.competition_id = c.id
WHERE c.name = 'Champions League'
GROUP BY t.id, t.name
ORDER BY total_goles DESC;


-- =====================================================
-- CONSULTA 2
-- 5 equipos con más partidos ganados como visitante
-- en Copa del Mundo, La Liga y UCL
-- =====================================================
SELECT TOP 5
    t.name          AS equipo,
    c.name          AS competencia,
    COUNT(*)        AS partidos_ganados_visitante
FROM fifa_db.match m
         INNER JOIN fifa_db.team t        ON t.id = m.away_team_id
         INNER JOIN fifa_db.competition c ON m.competition_id = c.id
WHERE
    c.name IN ('Champions League', 'FIFA World Cup', 'La Liga')
  AND m.away_score > m.home_score
GROUP BY t.id, t.name, c.name
ORDER BY partidos_ganados_visitante DESC;


-- =====================================================
-- CONSULTA 3
-- Equipo con mayor posesión promedio
-- (calculado como % de eventos donde el equipo tiene posesión)
-- =====================================================
SELECT TOP 10
    t.name          AS equipo,
    c.name          AS competencia,
    ROUND(
            COUNT(CASE WHEN e.possession_team_id = t.id THEN 1 END) * 100.0
                / COUNT(*), 2
    )               AS porcentaje_posesion
FROM fifa_db.event e
         INNER JOIN fifa_db.match m       ON e.match_id       = m.id
         INNER JOIN fifa_db.competition c ON m.competition_id = c.id
         INNER JOIN fifa_db.team t        ON t.id IN (m.home_team_id, m.away_team_id)
WHERE c.name IN ('Champions League', 'FIFA World Cup', 'La Liga')
GROUP BY t.id, t.name, c.name
ORDER BY porcentaje_posesion DESC;


-- =====================================================
-- CONSULTA 4
-- Portero con más partidos con portería a cero
-- (partidos donde el equipo no recibió goles)
-- =====================================================
SELECT TOP 5
    p.player_name,
    t.name          AS equipo,
    c.name          AS competencia,
    COUNT(*)        AS porterias_a_cero
FROM fifa_db.event_player ep
         INNER JOIN fifa_db.player p      ON ep.player_id     = p.id
         INNER JOIN fifa_db.event e       ON ep.event_id      = e.id
         INNER JOIN fifa_db.match m       ON e.match_id       = m.id
         INNER JOIN fifa_db.competition c ON m.competition_id = c.id
         INNER JOIN fifa_db.team t        ON e.team_id        = t.id
WHERE
    ep.position_name = 'Goalkeeper'
  AND c.name IN ('La Liga', 'Champions League')
  AND (
    (e.team_id = m.home_team_id AND m.home_score > 0 AND m.away_score = 0)
        OR
    (e.team_id = m.away_team_id AND m.away_score > 0 AND m.home_score = 0)
    )
GROUP BY p.player_name, t.name, c.name
ORDER BY porterias_a_cero DESC;


-- =====================================================
-- CONSULTA 5
-- Jugador con mejor promedio de goles por minuto
-- en Copa del Mundo (mínimo 500 minutos)
-- =====================================================
SELECT TOP 10
    p.player_name,
    t.name                              AS equipo,
    COUNT(*)                            AS total_tiros,
    COUNT(CASE WHEN s.name = 'Penalty' THEN 1 END) AS tiros_penal,
    COUNT(CASE WHEN s.name = 'Open Play' THEN 1 END) AS tiros_juego_abierto
FROM fifa_db.event_player ep
         INNER JOIN fifa_db.player p          ON ep.player_id     = p.id
         INNER JOIN fifa_db.event e           ON ep.event_id      = e.id
         INNER JOIN fifa_db.type ty           ON e.type_id        = ty.id
         INNER JOIN fifa_db.match m           ON e.match_id       = m.id
         INNER JOIN fifa_db.competition c     ON m.competition_id = c.id
         INNER JOIN fifa_db.team t            ON e.team_id        = t.id
         INNER JOIN fifa_db.associated_subtype ast ON ast.event_id   = e.id
         INNER JOIN fifa_db.subtype s         ON ast.subtype_id   = s.id
WHERE
    ty.name = 'Shot'
  AND c.name = 'FIFA World Cup'
GROUP BY p.player_name, t.name
ORDER BY total_tiros DESC;


-- =====================================================
-- CONSULTA 6
-- Partidos con mayor cantidad de goles combinados
-- en Copa del Mundo y UCL
-- =====================================================
-- Usando FIFA World Cup donde SÍ tienes eventos
SELECT TOP 5
    p.player_name,
    t.name                              AS equipo,
    MONTH(m.match_date)                 AS mes,
    YEAR(m.match_date)                  AS anio,
    COUNT(CASE WHEN ty.name = 'Pass'    THEN 1 END) AS pases,
    COUNT(CASE WHEN ty.name = 'Shot'    THEN 1 END) AS tiros,
    COUNT(*)                            AS total_acciones
FROM fifa_db.event_player ep
         INNER JOIN fifa_db.player p          ON ep.player_id     = p.id
         INNER JOIN fifa_db.event e           ON ep.event_id      = e.id
         INNER JOIN fifa_db.type ty           ON e.type_id        = ty.id
         INNER JOIN fifa_db.match m           ON e.match_id       = m.id
         INNER JOIN fifa_db.competition c     ON m.competition_id = c.id
         INNER JOIN fifa_db.team t            ON e.team_id        = t.id
WHERE c.name = 'FIFA World Cup'
GROUP BY p.player_name, t.name, MONTH(m.match_date), YEAR(m.match_date)
ORDER BY total_acciones DESC;


-- =====================================================
-- CONSULTA 7
-- Jugador con más tarjetas amarillas
-- (foul committed con subtype Dangerous Play o Handball)
-- =====================================================
SELECT TOP 10
    p.player_name,
    t.name          AS equipo,
    c.name          AS competencia,
    COUNT(*)        AS faltas_graves
FROM fifa_db.event_player ep
         INNER JOIN fifa_db.player p          ON ep.player_id     = p.id
         INNER JOIN fifa_db.event e           ON ep.event_id      = e.id
         INNER JOIN fifa_db.type ty           ON e.type_id        = ty.id
         INNER JOIN fifa_db.match m           ON e.match_id       = m.id
         INNER JOIN fifa_db.competition c     ON m.competition_id = c.id
         INNER JOIN fifa_db.team t            ON e.team_id        = t.id
         INNER JOIN fifa_db.associated_subtype ast ON ast.event_id = e.id
         INNER JOIN fifa_db.subtype s         ON ast.subtype_id   = s.id
WHERE
    ty.name = 'Foul Committed'
  AND s.name IN ('Dangerous Play', 'Handball')
  AND c.name IN ('FIFA World Cup', 'Champions League')
GROUP BY p.player_name, t.name, c.name
ORDER BY faltas_graves DESC;


-- =====================================================
-- CONSULTA 8
-- Promedio de goles por partido en La Liga
-- y equipos por encima de ese promedio en Champions y Copa
-- =====================================================
WITH promedio_liga AS (
    SELECT
        AVG(CAST(m.home_score + m.away_score AS FLOAT)) AS promedio_goles
    FROM fifa_db.match m
             INNER JOIN fifa_db.competition c ON m.competition_id = c.id
    WHERE c.name = 'La Liga'
),
     goles_por_equipo AS (
         SELECT
             t.name      AS equipo,
             c.name      AS competencia,
             AVG(CAST(
                     IIF(m.home_team_id = t.id, m.home_score, m.away_score) AS FLOAT
                 ))          AS promedio_goles_equipo
         FROM fifa_db.match m
                  INNER JOIN fifa_db.team t        ON t.id IN (m.home_team_id, m.away_team_id)
                  INNER JOIN fifa_db.competition c ON m.competition_id = c.id
         WHERE c.name IN ('Champions League', 'FIFA World Cup')
         GROUP BY t.name, c.name
     )
SELECT
    g.equipo,
    g.competencia,
    ROUND(g.promedio_goles_equipo, 2)   AS promedio_equipo,
    ROUND(p.promedio_goles, 2)          AS promedio_liga_referencia
FROM goles_por_equipo g
         CROSS JOIN promedio_liga p
WHERE g.promedio_goles_equipo > p.promedio_goles
ORDER BY g.promedio_goles_equipo DESC;


-- =====================================================
-- CONSULTA 9
-- Equipos con mejor diferencia de goles
-- en los últimos 10 minutos (min 80-90)
-- en Champions y Copa del Mundo
-- =====================================================
SELECT TOP 10
    t.name          AS equipo,
    c.name          AS competencia,
    COUNT(*)        AS goles_recibidos_ultimos_10
FROM fifa_db.event e
         INNER JOIN fifa_db.type ty           ON e.type_id        = ty.id
         INNER JOIN fifa_db.match m           ON e.match_id       = m.id
         INNER JOIN fifa_db.competition c     ON m.competition_id = c.id
         INNER JOIN fifa_db.team t            ON e.team_id        = t.id
         INNER JOIN fifa_db.associated_subtype ast ON ast.event_id = e.id
         INNER JOIN fifa_db.subtype s         ON ast.subtype_id   = s.id
WHERE
    ty.name  = 'Goal Keeper'
  AND s.name  = 'Goal Conceded'
  AND e.minute BETWEEN 80 AND 90
  AND c.name IN ('Champions League', 'FIFA World Cup')
GROUP BY t.name, c.name
ORDER BY goles_recibidos_ultimos_10 DESC;


-- =====================================================
-- CONSULTA 10
-- TOP 10 jugadores cuartos de final Copa del Mundo
-- puntuación por pases, tiros, intercepciones
-- =====================================================
SELECT TOP 10
    p.player_name,
    t.name                          AS equipo,
    COUNT(CASE WHEN ty.name = 'Pass'          THEN 1 END) AS pases,
    COUNT(CASE WHEN ty.name = 'Shot'          THEN 1 END) AS tiros,
    COUNT(CASE WHEN ty.name = 'Interception'  THEN 1 END) AS intercepciones,
    COUNT(CASE WHEN ty.name = 'Clearance'     THEN 1 END) AS despejes,
    -- Formula de puntuacion
    (COUNT(CASE WHEN ty.name = 'Pass'         THEN 1 END) * 1 +
     COUNT(CASE WHEN ty.name = 'Shot'         THEN 1 END) * 3 +
     COUNT(CASE WHEN ty.name = 'Interception' THEN 1 END) * 2 +
     COUNT(CASE WHEN ty.name = 'Clearance'    THEN 1 END) * 2
        )                               AS puntuacion_total
FROM fifa_db.event_player ep
         INNER JOIN fifa_db.player p          ON ep.player_id     = p.id
         INNER JOIN fifa_db.event e           ON ep.event_id      = e.id
         INNER JOIN fifa_db.type ty           ON e.type_id        = ty.id
         INNER JOIN fifa_db.match m           ON e.match_id       = m.id
         INNER JOIN fifa_db.competition c     ON m.competition_id = c.id
         INNER JOIN fifa_db.competition_stage cs ON m.competition_stage_id = cs.id
         INNER JOIN fifa_db.team t            ON e.team_id        = t.id
WHERE
    c.name  = 'FIFA World Cup'
  AND cs.name = 'Quarter-finals'
GROUP BY p.player_name, t.name
ORDER BY puntuacion_total DESC;


-- =====================================================
-- CONSULTA 11
-- Jugador del mes en La Liga
-- (mes con más acciones destacadas)
-- =====================================================
SELECT TOP 1
    p.player_name,
    t.name                              AS equipo,
    MONTH(m.match_date)                 AS mes,
    YEAR(m.match_date)                  AS anio,
    COUNT(CASE WHEN ty.name = 'Pass'    THEN 1 END) AS pases,
    COUNT(CASE WHEN ty.name = 'Shot'    THEN 1 END) AS tiros,
    COUNT(*)                            AS total_acciones
FROM fifa_db.event_player ep
         INNER JOIN fifa_db.player p          ON ep.player_id     = p.id
         INNER JOIN fifa_db.event e           ON ep.event_id      = e.id
         INNER JOIN fifa_db.type ty           ON e.type_id        = ty.id
         INNER JOIN fifa_db.match m           ON e.match_id       = m.id
         INNER JOIN fifa_db.competition c     ON m.competition_id = c.id
         INNER JOIN fifa_db.team t            ON e.team_id        = t.id
WHERE
    c.name = 'La Liga'
  AND MONTH(m.match_date) = 3        -- cambia el mes aquí
  AND YEAR(m.match_date)  = 2021     -- cambia el año aquí
GROUP BY p.player_name, t.name, MONTH(m.match_date), YEAR(m.match_date)
ORDER BY total_acciones DESC;


-- =====================================================
-- CONSULTA 12
-- Jugadores con más asistencias en Copa del Mundo
-- (pases que terminaron en gol = pass seguido de shot goal)
-- =====================================================
WITH pases_previos AS (
    SELECT
        ep.player_id,
        e.match_id,
        e.team_id
    FROM fifa_db.event e
             INNER JOIN fifa_db.type ty         ON e.type_id  = ty.id
             INNER JOIN fifa_db.event_player ep ON ep.event_id = e.id
    WHERE ty.name = 'Pass'
      AND EXISTS (
        SELECT 1
        FROM fifa_db.event e2
                 INNER JOIN fifa_db.type ty2 ON e2.type_id = ty2.id
        WHERE ty2.name       = 'Shot'
          AND e2.match_id    = e.match_id
          AND e2.team_id     = e.team_id
          AND e2.index_event = e.index_event + 1
    )
)
SELECT TOP 10
    p.player_name,
    t.name          AS equipo,
    COUNT(*)        AS pases_previos_a_tiro
FROM pases_previos pp
         INNER JOIN fifa_db.player p      ON pp.player_id    = p.id
         INNER JOIN fifa_db.team t        ON pp.team_id      = t.id
         INNER JOIN fifa_db.match m       ON pp.match_id     = m.id
         INNER JOIN fifa_db.competition c ON m.competition_id = c.id
WHERE c.name = 'FIFA World Cup'
GROUP BY p.player_name, t.name
ORDER BY pases_previos_a_tiro DESC;


-- =====================================================
-- CONSULTA 13
-- Penales anotados por equipo en finales de Champions
-- y porcentaje de efectividad
-- =====================================================
SELECT
    t.name                              AS equipo,
    COUNT(CASE WHEN ty.name = 'Shot'
        AND s.name  = 'Penalty' THEN 1 END) AS penales_ejecutados,
    COUNT(CASE WHEN ty.name = 'Goal Keeper'
        AND s.name  = 'Penalty Conceded' THEN 1 END) AS penales_concedidos
FROM fifa_db.event e
         INNER JOIN fifa_db.type ty           ON e.type_id      = ty.id
         INNER JOIN fifa_db.match m           ON e.match_id     = m.id
         INNER JOIN fifa_db.competition c     ON m.competition_id = c.id
         INNER JOIN fifa_db.competition_stage cs ON m.competition_stage_id = cs.id
         INNER JOIN fifa_db.team t            ON e.team_id      = t.id
         INNER JOIN fifa_db.associated_subtype ast ON ast.event_id = e.id
         INNER JOIN fifa_db.subtype s         ON ast.subtype_id  = s.id
WHERE
    c.name  = 'Champions League'
  AND cs.name = 'Final'
GROUP BY t.name
ORDER BY penales_ejecutados DESC;


-- =====================================================
-- CONSULTA 14
-- Equipo con más victorias por competencia
-- (reemplaza entrenador ya que no tienes managers)
-- =====================================================
SELECT TOP 10
    t.name          AS equipo,
    c.name          AS competencia,
    COUNT(*)        AS victorias,
    COUNT(*) * 3    AS puntos
FROM fifa_db.match m
         INNER JOIN fifa_db.team t        ON t.id IN (m.home_team_id, m.away_team_id)
         INNER JOIN fifa_db.competition c ON m.competition_id = c.id
WHERE
    (m.home_team_id = t.id AND m.home_score > m.away_score)
   OR
    (m.away_team_id = t.id AND m.away_score > m.home_score)
GROUP BY t.name, c.name
ORDER BY victorias DESC;


-- =====================================================
-- CONSULTA 15
-- Frecuencia de cambios de jugadores en final Champions
-- =====================================================
SELECT
    e.minute,
    COUNT(*)        AS cantidad_cambios,
    t.name          AS equipo
FROM fifa_db.event e
         INNER JOIN fifa_db.type ty           ON e.type_id      = ty.id
         INNER JOIN fifa_db.match m           ON e.match_id     = m.id
         INNER JOIN fifa_db.competition c     ON m.competition_id = c.id
         INNER JOIN fifa_db.competition_stage cs ON m.competition_stage_id = cs.id
         INNER JOIN fifa_db.team t            ON e.team_id      = t.id
WHERE
    ty.name  = 'Substitution'
  AND c.name  = 'Champions League'
  AND cs.name = 'Final'
GROUP BY e.minute, t.name
ORDER BY e.minute;


-- =====================================================
-- CONSULTA 16
-- Frecuencia de cambios de jugadores en La Liga
-- =====================================================
SELECT
    e.minute,
    COUNT(*)        AS cantidad_cambios
FROM fifa_db.event e
         INNER JOIN fifa_db.type ty           ON e.type_id      = ty.id
         INNER JOIN fifa_db.match m           ON e.match_id     = m.id
         INNER JOIN fifa_db.competition c     ON m.competition_id = c.id
WHERE
    ty.name  = 'Substitution'
  AND c.name = 'La Liga'
GROUP BY e.minute
ORDER BY e.minute;


-- =====================================================
-- CONSULTA 17
-- Equipos con más posesión y tiros en partidos perdidos
-- Copa del Mundo
-- =====================================================
WITH equipos_derrotados AS (
    SELECT
        m.id        AS match_id,
        m.away_team_id AS equipo_id
    FROM fifa_db.match m
             INNER JOIN fifa_db.competition c ON m.competition_id = c.id
    WHERE
        c.name = 'FIFA World Cup'
      AND m.home_score > m.away_score
    UNION ALL
    SELECT
        m.id,
        m.home_team_id
    FROM fifa_db.match m
             INNER JOIN fifa_db.competition c ON m.competition_id = c.id
    WHERE
        c.name = 'FIFA World Cup'
      AND m.away_score > m.home_score
)
SELECT TOP 10
    t.name          AS equipo,
    COUNT(CASE WHEN ty.name = 'Shot'     THEN 1 END) AS tiros,
    ROUND(
            COUNT(CASE WHEN e.possession_team_id = ed.equipo_id THEN 1 END) * 100.0
                / NULLIF(COUNT(*), 0), 2
    )               AS posesion_pct
FROM equipos_derrotados ed
         INNER JOIN fifa_db.event e      ON e.match_id  = ed.match_id
    AND e.team_id  = ed.equipo_id
         INNER JOIN fifa_db.type ty      ON e.type_id   = ty.id
         INNER JOIN fifa_db.team t       ON ed.equipo_id = t.id
GROUP BY t.name, ed.equipo_id
ORDER BY posesion_pct DESC;


-- =====================================================
-- CONSULTA 18
-- Datos para mapa de calor de posesión por equipo
-- en Copa del Mundo (usar en Python con mplsoccer)
-- =====================================================
SELECT
    t.name          AS equipo,
    ep.location_x,
    ep.location_y
FROM fifa_db.event_player ep
         INNER JOIN fifa_db.event e           ON ep.event_id      = e.id
         INNER JOIN fifa_db.match m           ON e.match_id       = m.id
         INNER JOIN fifa_db.competition c     ON m.competition_id = c.id
         INNER JOIN fifa_db.team t            ON e.possession_team_id = t.id
WHERE
    c.name = 'FIFA World Cup'
  AND ep.location_x IS NOT NULL
  AND ep.location_y IS NOT NULL
ORDER BY t.name;


-- =====================================================
-- CONSULTA 19
-- Datos para mapa de goles de un jugador
-- (ubicación inicial del disparo)
-- =====================================================
SELECT
    p.player_name,
    ep.location_x   AS disparo_x,
    ep.location_y   AS disparo_y,
    el.location_x   AS destino_x,
    el.location_y   AS destino_y,
    m.match_date,
    t.name          AS equipo_rival
FROM fifa_db.event_player ep
         INNER JOIN fifa_db.player p          ON ep.player_id     = p.id
         INNER JOIN fifa_db.event e           ON ep.event_id      = e.id
         INNER JOIN fifa_db.type ty           ON e.type_id        = ty.id
         INNER JOIN fifa_db.match m           ON e.match_id       = m.id
         INNER JOIN fifa_db.competition c     ON m.competition_id = c.id
         INNER JOIN fifa_db.team t            ON
    t.id = IIF(e.team_id = m.home_team_id, m.away_team_id, m.home_team_id)
         LEFT JOIN fifa_db.end_location_event el ON el.event_player_id = ep.id
WHERE
    ty.name = 'Shot'
  AND p.player_name LIKE '%Messi%'   -- cambia por el jugador
ORDER BY m.match_date;


-- =====================================================
-- CONSULTA 20
-- Camino de Argentina en Mundial 2022
-- eficiencia y posesión por partido
-- =====================================================
SELECT
    m.match_date,
    cs.name                                     AS fase,
    t_home.name                                 AS local,
    t_away.name                                 AS visitante,
    m.home_score,
    m.away_score,
    ROUND(
            COUNT(CASE WHEN e.possession_team_id = t_arg.id THEN 1 END) * 100.0
                / NULLIF(COUNT(*), 0), 2
    )                                           AS posesion_argentina_pct,
    COUNT(CASE WHEN ty.name = 'Shot'
        AND e.team_id = t_arg.id THEN 1 END) AS tiros_argentina
FROM fifa_db.match m
         INNER JOIN fifa_db.competition c     ON m.competition_id      = c.id
         INNER JOIN fifa_db.competition_stage cs ON m.competition_stage_id = cs.id
         INNER JOIN fifa_db.team t_home       ON m.home_team_id         = t_home.id
         INNER JOIN fifa_db.team t_away       ON m.away_team_id         = t_away.id
         INNER JOIN fifa_db.team t_arg        ON t_arg.name             = 'Argentina'
         INNER JOIN fifa_db.event e           ON e.match_id             = m.id
         INNER JOIN fifa_db.type ty           ON e.type_id              = ty.id
WHERE
    c.name = 'FIFA World Cup'
  AND (m.home_team_id = t_arg.id OR m.away_team_id = t_arg.id)
GROUP BY m.match_date, cs.name, t_home.name, t_away.name,
         m.home_score, m.away_score, t_arg.id
ORDER BY m.match_date;


-- =====================================================
-- CONSULTA 21
-- Jugador más determinante en UCL
-- basado en pases, tiros e intercepciones
-- =====================================================
SELECT TOP 1
    p.player_name,
    t.name                                      AS equipo,
    COUNT(CASE WHEN ty.name = 'Pass'        THEN 1 END) AS pases,
    COUNT(CASE WHEN ty.name = 'Shot'        THEN 1 END) AS tiros,
    COUNT(CASE WHEN ty.name = 'Interception' THEN 1 END) AS intercepciones,
    (
        COUNT(CASE WHEN ty.name = 'Pass'         THEN 1 END) * 1 +
        COUNT(CASE WHEN ty.name = 'Shot'         THEN 1 END) * 4 +
        COUNT(CASE WHEN ty.name = 'Interception' THEN 1 END) * 2
        )                                           AS score_determinante
FROM fifa_db.event_player ep
         INNER JOIN fifa_db.player p          ON ep.player_id     = p.id
         INNER JOIN fifa_db.event e           ON ep.event_id      = e.id
         INNER JOIN fifa_db.type ty           ON e.type_id        = ty.id
         INNER JOIN fifa_db.match m           ON e.match_id       = m.id
         INNER JOIN fifa_db.competition c     ON m.competition_id = c.id
         INNER JOIN fifa_db.team t            ON e.team_id        = t.id
WHERE c.name = 'Champions League'
GROUP BY p.player_name, t.name
ORDER BY score_determinante DESC;


-- =====================================================
-- CONSULTA 22
-- Equipo más determinante en UCL
-- =====================================================
SELECT TOP 1
    t.name          AS equipo,
    COUNT(CASE WHEN ty.name = 'Pass'  THEN 1 END) AS pases,
    COUNT(CASE WHEN ty.name = 'Shot'  THEN 1 END) AS tiros,
    SUM(CASE WHEN m.home_team_id = t.id AND m.home_score > m.away_score THEN 1
             WHEN m.away_team_id = t.id AND m.away_score > m.home_score THEN 1
             ELSE 0 END)                          AS victorias,
    (
        COUNT(CASE WHEN ty.name = 'Pass' THEN 1 END) * 1 +
        COUNT(CASE WHEN ty.name = 'Shot' THEN 1 END) * 3 +
        SUM(CASE WHEN m.home_team_id = t.id AND m.home_score > m.away_score THEN 10
                 WHEN m.away_team_id = t.id AND m.away_score > m.home_score THEN 10
                 ELSE 0 END)
        )               AS score_determinante
FROM fifa_db.event e
         INNER JOIN fifa_db.type ty           ON e.type_id        = ty.id
         INNER JOIN fifa_db.match m           ON e.match_id       = m.id
         INNER JOIN fifa_db.competition c     ON m.competition_id = c.id
         INNER JOIN fifa_db.team t            ON e.team_id        = t.id
WHERE c.name = 'Champions League'
GROUP BY t.id, t.name
ORDER BY score_determinante DESC;


-- =====================================================
-- CONSULTA 23
-- Jugador más determinante en Copa del Mundo
-- =====================================================
SELECT TOP 1
    p.player_name,
    t.name          AS equipo,
    COUNT(CASE WHEN ty.name = 'Pass'         THEN 1 END) AS pases,
    COUNT(CASE WHEN ty.name = 'Shot'         THEN 1 END) AS tiros,
    COUNT(CASE WHEN ty.name = 'Interception' THEN 1 END) AS intercepciones,
    (
        COUNT(CASE WHEN ty.name = 'Pass'          THEN 1 END) * 1 +
        COUNT(CASE WHEN ty.name = 'Shot'          THEN 1 END) * 4 +
        COUNT(CASE WHEN ty.name = 'Interception'  THEN 1 END) * 2
        )               AS score_determinante
FROM fifa_db.event_player ep
         INNER JOIN fifa_db.player p          ON ep.player_id     = p.id
         INNER JOIN fifa_db.event e           ON ep.event_id      = e.id
         INNER JOIN fifa_db.type ty           ON e.type_id        = ty.id
         INNER JOIN fifa_db.match m           ON e.match_id       = m.id
         INNER JOIN fifa_db.competition c     ON m.competition_id = c.id
         INNER JOIN fifa_db.team t            ON e.team_id        = t.id
WHERE c.name = 'FIFA World Cup'
GROUP BY p.player_name, t.name
ORDER BY score_determinante DESC;


-- =====================================================
-- CONSULTA 24
-- Equipo más determinante por pases completados
-- en los últimos 10 minutos en La Liga
-- =====================================================
SELECT TOP 5
    t.name          AS equipo,
    COUNT(*)        AS pases_ultimos_10_min
FROM fifa_db.event e
         INNER JOIN fifa_db.type ty           ON e.type_id        = ty.id
         INNER JOIN fifa_db.match m           ON e.match_id       = m.id
         INNER JOIN fifa_db.competition c     ON m.competition_id = c.id
         INNER JOIN fifa_db.team t            ON e.team_id        = t.id
WHERE
    ty.name  = 'Pass'
  AND c.name  = 'La Liga'
  AND e.minute BETWEEN 80 AND 90
GROUP BY t.name
ORDER BY pases_ultimos_10_min DESC;


-- =====================================================
-- CONSULTA 25
-- Equipo más determinante en Copa del Mundo
-- =====================================================
SELECT TOP 1
    t.name          AS equipo,
    COUNT(CASE WHEN ty.name = 'Pass' THEN 1 END) AS pases,
    COUNT(CASE WHEN ty.name = 'Shot' THEN 1 END) AS tiros,
    SUM(CASE
            WHEN m.home_team_id = t.id AND m.home_score > m.away_score THEN 1
            WHEN m.away_team_id = t.id AND m.away_score > m.home_score THEN 1
            ELSE 0
        END)            AS victorias,
    (
        COUNT(CASE WHEN ty.name = 'Pass' THEN 1 END) * 1 +
        COUNT(CASE WHEN ty.name = 'Shot' THEN 1 END) * 3 +
        SUM(CASE
                WHEN m.home_team_id = t.id AND m.home_score > m.away_score THEN 10
                WHEN m.away_team_id = t.id AND m.away_score > m.home_score THEN 10
                ELSE 0
            END)
        )               AS score_determinante
FROM fifa_db.event e
         INNER JOIN fifa_db.type ty           ON e.type_id        = ty.id
         INNER JOIN fifa_db.match m           ON e.match_id       = m.id
         INNER JOIN fifa_db.competition c     ON m.competition_id = c.id
         INNER JOIN fifa_db.team t            ON e.team_id        = t.id
WHERE c.name = 'FIFA World Cup'
GROUP BY t.id, t.name
ORDER BY score_determinante DESC;


-- =====================================================
-- CONSULTA 26
-- Sucesión de pases que terminaron en gol
-- Cuartos de final Copa del Mundo 1986
-- (usando events de los 5 partidos disponibles)
-- =====================================================
WITH secuencia AS (
    SELECT
        e.match_id,
        e.index_event,
        e.minute,
        ty.name         AS tipo,
        p.player_name,
        t.name          AS equipo,
        ep.location_x,
        ep.location_y,
        el.location_x   AS end_x,
        el.location_y   AS end_y,
--         LEAD(ty.name) OVER (
--             PARTITION BY e.match_id
--             ORDER BY e.index_event
--             )               AS siguiente_tipo
        LEAD(ty.name, 1) OVER (PARTITION BY e.match_id ORDER BY e.index_event) AS sig_1,
        LEAD(ty.name, 2) OVER (PARTITION BY e.match_id ORDER BY e.index_event) AS sig_2,
        LEAD(ty.name, 3) OVER (PARTITION BY e.match_id ORDER BY e.index_event) AS sig_3,
        LEAD(ty.name, 4) OVER (PARTITION BY e.match_id ORDER BY e.index_event) AS sig_4,
        LEAD(ty.name, 5) OVER (PARTITION BY e.match_id ORDER BY e.index_event) AS sig_5

    FROM fifa_db.event e
             INNER JOIN fifa_db.type ty           ON e.type_id        = ty.id
             INNER JOIN fifa_db.match m           ON e.match_id       = m.id
             INNER JOIN fifa_db.competition c     ON m.competition_id = c.id
             INNER JOIN fifa_db.competition_stage cs ON m.competition_stage_id = cs.id
             LEFT  JOIN fifa_db.event_player ep   ON ep.event_id      = e.id
             LEFT  JOIN fifa_db.player p          ON ep.player_id     = p.id
             LEFT  JOIN fifa_db.team t            ON e.team_id        = t.id
             LEFT  JOIN fifa_db.end_location_event el ON el.event_player_id = ep.id
    WHERE
        c.name  = 'FIFA World Cup'
      AND cs.name = 'Quarter-finals'
)
SELECT
    match_id,
    index_event,
    minute,
    tipo,
    player_name,
    equipo,
    location_x,
    location_y,
    end_x,
    end_y
FROM secuencia
WHERE
    tipo = 'Pass'
  AND (
    sig_1 = 'Shot' OR
    sig_2 = 'Shot' OR
    sig_3 = 'Shot' OR
    sig_4 = 'Shot' OR
    sig_5 = 'Shot'
    )
ORDER BY match_id, index_event;


-- =====================================================
-- CONSULTA 27
-- Sucesión de pases que terminaron en gol
-- Cuartos de final UCL 2019
-- =====================================================
WITH secuencia_ucl AS (
    SELECT
        e.match_id,
        e.index_event,
        e.minute,
        ty.name         AS tipo,
        p.player_name,
        t.name          AS equipo,
        ep.location_x,
        ep.location_y,
        el.location_x   AS end_x,
        el.location_y   AS end_y,
        -- Busca el siguiente tipo ignorando eventos intermedios
        LEAD(ty.name, 1) OVER (PARTITION BY e.match_id ORDER BY e.index_event) AS sig_1,
        LEAD(ty.name, 2) OVER (PARTITION BY e.match_id ORDER BY e.index_event) AS sig_2,
        LEAD(ty.name, 3) OVER (PARTITION BY e.match_id ORDER BY e.index_event) AS sig_3,
        LEAD(ty.name, 4) OVER (PARTITION BY e.match_id ORDER BY e.index_event) AS sig_4,
        LEAD(ty.name, 5) OVER (PARTITION BY e.match_id ORDER BY e.index_event) AS sig_5
    FROM fifa_db.event e
             INNER JOIN fifa_db.type ty              ON e.type_id              = ty.id
             INNER JOIN fifa_db.match m              ON e.match_id             = m.id
             INNER JOIN fifa_db.competition c        ON m.competition_id       = c.id
             INNER JOIN fifa_db.competition_stage cs ON m.competition_stage_id = cs.id
             LEFT  JOIN fifa_db.event_player ep      ON ep.event_id            = e.id
             LEFT  JOIN fifa_db.player p             ON ep.player_id           = p.id
             LEFT  JOIN fifa_db.team t               ON e.team_id              = t.id
             LEFT  JOIN fifa_db.end_location_event el ON el.event_player_id    = ep.id
    WHERE
        c.name  = 'Champions League'
      AND cs.name = 'Final'
)
SELECT
    match_id,
    index_event,
    minute,
    tipo,
    player_name,
    equipo,
    location_x,
    location_y,
    end_x,
    end_y
FROM secuencia_ucl
WHERE
    tipo = 'Pass'
  AND (
    sig_1 = 'Shot' OR
    sig_2 = 'Shot' OR
    sig_3 = 'Shot' OR
    sig_4 = 'Shot' OR
    sig_5 = 'Shot'
    )
ORDER BY match_id, index_event;


-- =====================================================
-- CONSULTA 28
-- Datos para mapa de calor de eventos de un jugador
-- (usar en Python con mplsoccer)
-- =====================================================
SELECT
    p.player_name,
    ty.name         AS tipo_evento,
    ep.location_x,
    ep.location_y,
    m.match_date,
    c.name          AS competencia
FROM fifa_db.event_player ep
         INNER JOIN fifa_db.player p          ON ep.player_id     = p.id
         INNER JOIN fifa_db.event e           ON ep.event_id      = e.id
         INNER JOIN fifa_db.type ty           ON e.type_id        = ty.id
         INNER JOIN fifa_db.match m           ON e.match_id       = m.id
         INNER JOIN fifa_db.competition c     ON m.competition_id = c.id
WHERE
    p.player_name LIKE '%Messi%'    -- cambia por el jugador
  AND ep.location_x IS NOT NULL
  AND ep.location_y IS NOT NULL
ORDER BY m.match_date, e.index_event;


-- =====================================================
-- CONSULTA 29
-- País con mayor efectividad en 2018
-- comparando UCL y Copa del Mundo
-- =====================================================
SELECT
    t.name          AS equipo,
    c.name          AS competencia,
    COUNT(CASE WHEN ty.name = 'Pass' THEN 1 END)    AS pases,
    SUM(CASE
            WHEN m.home_team_id = t.id AND m.home_score > m.away_score THEN 1
            WHEN m.away_team_id = t.id AND m.away_score > m.home_score THEN 1
            ELSE 0
        END)            AS victorias,
    SUM(CASE
            WHEN m.home_team_id = t.id THEN m.home_score
            WHEN m.away_team_id = t.id THEN m.away_score
        END)            AS goles_anotados,
    ROUND(
            COUNT(CASE WHEN ty.name = 'Pass' THEN 1 END) * 1.0
                / NULLIF(COUNT(*), 0), 4
    )               AS ratio_pases
FROM fifa_db.event e
         INNER JOIN fifa_db.type ty           ON e.type_id        = ty.id
         INNER JOIN fifa_db.match m           ON e.match_id       = m.id
         INNER JOIN fifa_db.competition c     ON m.competition_id = c.id
         INNER JOIN fifa_db.team t            ON e.team_id        = t.id
WHERE
    c.name IN ('Champions League', 'FIFA World Cup')
GROUP BY t.name, c.name, t.id
ORDER BY goles_anotados DESC, victorias DESC;


-- =====================================================
-- CONSULTA 30
-- Competición más completa futbolísticamente
-- TOP 3 países por competencia
-- =====================================================
WITH ranking_equipos AS (
    SELECT
        t.name          AS equipo,
        c.name          AS competencia,
        COUNT(CASE WHEN ty.name = 'Pass' THEN 1 END)    AS pases,
        COUNT(CASE WHEN ty.name = 'Shot' THEN 1 END)    AS tiros,
        ROUND(
                COUNT(CASE WHEN e.possession_team_id = t.id THEN 1 END) * 100.0
                    / NULLIF(COUNT(*), 0), 2
        )               AS posesion_pct,
        ROW_NUMBER() OVER (
            PARTITION BY c.name
            ORDER BY COUNT(CASE WHEN ty.name = 'Pass' THEN 1 END) DESC
            )               AS ranking
    FROM fifa_db.event e
             INNER JOIN fifa_db.type ty           ON e.type_id        = ty.id
             INNER JOIN fifa_db.match m           ON e.match_id       = m.id
             INNER JOIN fifa_db.competition c     ON m.competition_id = c.id
             INNER JOIN fifa_db.team t            ON e.team_id        = t.id
    WHERE c.name IN ('Champions League', 'FIFA World Cup', 'La Liga')
    GROUP BY t.name, c.name, t.id
)
SELECT
    equipo,
    competencia,
    pases,
    tiros,
    posesion_pct,
    ranking
FROM ranking_equipos
WHERE ranking <= 3
ORDER BY competencia, ranking;