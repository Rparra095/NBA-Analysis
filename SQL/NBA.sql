
-- VIEW: Individual NBA team performances - Combines home and away team statistics

GO

CREATE OR ALTER VIEW dbo.vw_TeamGamePerformance AS

SELECT
    g.game_id AS GameID,
    g.game_date AS GameDate,
    g.season_id - 20000 AS SeasonYear,
    t.team_id AS TeamID,
    t.full_name AS TeamName,
    g.team_abbreviation_home AS TeamAbbreviation,
    g.team_id_away AS OpponentID,
    g.team_name_away AS OpponentName,
    g.team_abbreviation_away AS OpponentAbbreviation,
    'Home' AS GameLocation,
    g.wl_home AS GameResult,
    g.pts_home AS Points,
    g.pts_away AS OppPoints,
    g.pts_home - g.pts_away AS PointDiff,
    g.fgm_home AS FGM,
    g.fga_home AS FGA,
    g.fg3m_home AS ThreePM,
    g.fg3a_home AS ThreePA,
    g.ftm_home AS FTM,
    g.fta_home AS FTA,
    CAST(g.fg_pct_home * 100
        AS DECIMAL(5,2)) AS FGPct,
    CAST(g.fg3_pct_home * 100
        AS DECIMAL(5,2)) AS ThreePointPct,
    CAST(g.ft_pct_home * 100
        AS DECIMAL(5,2)) AS FTPct,
    CAST(100.0 * (g.fgm_home + 0.5 * g.fg3m_home)
        / NULLIF(g.fga_home, 0)
        AS DECIMAL(5,2)) AS EffectiveFGPct,
    g.oreb_home AS OffensiveRebounds,
    g.dreb_home AS DefensiveRebounds,
    g.reb_home AS Rebounds,
    g.ast_home AS Assists,
    g.tov_home AS Turnovers,
    g.stl_home AS Steals,
    g.blk_home AS Blocks,
    g.pf_home AS PersonalFouls
FROM dbo.game AS g
INNER JOIN dbo.team AS t
    ON g.team_id_home = t.team_id

UNION ALL

SELECT
    g.game_id,
    g.game_date,
    g.season_id - 20000,
    t.team_id,
    t.full_name,
    g.team_abbreviation_away,
    g.team_id_home,
    g.team_name_home,
    g.team_abbreviation_home,
    'Away',
    g.wl_away,
    g.pts_away,
    g.pts_home,
    g.pts_away - g.pts_home,
    g.fgm_away,
    g.fga_away,
    g.fg3m_away,
    g.fg3a_away,
    g.ftm_away,
    g.fta_away,
    CAST(g.fg_pct_away * 100 AS DECIMAL(5,2)),
    CAST(g.fg3_pct_away * 100 AS DECIMAL(5,2)),
    CAST(g.ft_pct_away * 100 AS DECIMAL(5,2)),
    CAST(100.0 * (g.fgm_away + 0.5 * g.fg3m_away)
        / NULLIF(g.fga_away, 0)
        AS DECIMAL(5,2)),
    g.oreb_away,
    g.dreb_away,
    g.reb_away,
    g.ast_away,
    g.tov_away,
    g.stl_away,
    g.blk_away,
    g.pf_away
FROM dbo.game AS g
INNER JOIN dbo.team AS t
    ON g.team_id_away = t.team_id;

GO

-- STORED PROCEDURE: Retrieve NBA franchise performance for a specific season or the entire 10 seasons
-- Let's use this stored procedure to analyze a recent historical team and season. Golden State Warriors

CREATE OR ALTER PROCEDURE dbo.usp_FranchisePerformance
    @TeamAbbreviation VARCHAR(3),
    @SeasonYear INT = NULL
AS
BEGIN
    IF @SeasonYear IS NULL
    BEGIN
        SELECT
            TeamName,
            '2013-2023' AS AnalysisPeriod,
            COUNT(*) AS TotalGames,
            SUM(CASE WHEN GameResult = 'W'
                THEN 1 ELSE 0 END) AS TotalWins,
            SUM(CASE WHEN GameResult = 'L'
                THEN 1 ELSE 0 END) AS TotalLosses,
            CAST(100.0 * SUM(CASE WHEN GameResult = 'W'
                THEN 1 ELSE 0 END) / COUNT(*)
                AS DECIMAL(5,2)) AS WinPct,
            CAST(AVG(Points * 1.0)
                AS DECIMAL(6,2)) AS AvgPPG,
            CAST(AVG(OppPoints * 1.0)
                AS DECIMAL(6,2)) AS AvgOppPPG,
            CAST(AVG(PointDiff * 1.0)
                AS DECIMAL(5,2)) AS AvgPointDiff,
            CAST(100.0 * SUM(FGM) / NULLIF(SUM(FGA), 0)
                AS DECIMAL(5,2)) AS FGPct,
            CAST(100.0 * SUM(ThreePM) / NULLIF(SUM(ThreePA), 0)
                AS DECIMAL(5,2)) AS ThreePointPct,
            CAST(100.0 * SUM(FTM) / NULLIF(SUM(FTA), 0)
                AS DECIMAL(5,2)) AS FTPct,
            CAST(100.0 * (SUM(FGM) + 0.5 * SUM(ThreePM))
                / NULLIF(SUM(FGA), 0)
                AS DECIMAL(5,2)) AS EffectiveFGPct,
            CAST(AVG(Rebounds * 1.0)
                AS DECIMAL(5,2)) AS AvgRebounds,
            CAST(AVG(Assists * 1.0)
                AS DECIMAL(5,2)) AS AvgAssists,
            CAST(AVG(Turnovers * 1.0)
                AS DECIMAL(5,2)) AS AvgTurnovers,
            CAST(AVG(Steals * 1.0)
                AS DECIMAL(5,2)) AS AvgSteals,
            CAST(AVG(Blocks * 1.0)
                AS DECIMAL(5,2)) AS AvgBlocks
        FROM dbo.vw_TeamGamePerformance
        WHERE TeamAbbreviation = @TeamAbbreviation
            AND GameResult IN ('W', 'L')
        GROUP BY TeamName;
    END

    ELSE
    BEGIN
        SELECT
            TeamName,
            CONCAT(SeasonYear, '-', SeasonYear + 1)
                AS AnalysisPeriod,
            COUNT(*) AS TotalGames,
            SUM(CASE WHEN GameResult = 'W'
                THEN 1 ELSE 0 END) AS TotalWins,
            SUM(CASE WHEN GameResult = 'L'
                THEN 1 ELSE 0 END) AS TotalLosses,
            CAST(100.0 * SUM(CASE WHEN GameResult = 'W'
                THEN 1 ELSE 0 END) / COUNT(*)
                AS DECIMAL(5,2)) AS WinPct,
            CAST(AVG(Points * 1.0)
                AS DECIMAL(6,2)) AS AvgPPG,
            CAST(AVG(OppPoints * 1.0)
                AS DECIMAL(6,2)) AS AvgOppPPG,
            CAST(AVG(PointDiff * 1.0)
                AS DECIMAL(5,2)) AS AvgPointDiff,
            CAST(100.0 * SUM(FGM) / NULLIF(SUM(FGA), 0)
                AS DECIMAL(5,2)) AS FGPct,
            CAST(100.0 * SUM(ThreePM) / NULLIF(SUM(ThreePA), 0)
                AS DECIMAL(5,2)) AS ThreePointPct,
            CAST(100.0 * SUM(FTM) / NULLIF(SUM(FTA), 0)
                AS DECIMAL(5,2)) AS FTPct,
            CAST(100.0 * (SUM(FGM) + 0.5 * SUM(ThreePM))
                / NULLIF(SUM(FGA), 0)
                AS DECIMAL(5,2)) AS EffectiveFGPct,
            CAST(AVG(Rebounds * 1.0)
                AS DECIMAL(5,2)) AS AvgRebounds,
            CAST(AVG(Assists * 1.0)
                AS DECIMAL(5,2)) AS AvgAssists,
            CAST(AVG(Turnovers * 1.0)
                AS DECIMAL(5,2)) AS AvgTurnovers,
            CAST(AVG(Steals * 1.0)
                AS DECIMAL(5,2)) AS AvgSteals,
            CAST(AVG(Blocks * 1.0)
                AS DECIMAL(5,2)) AS AvgBlocks
        FROM dbo.vw_TeamGamePerformance
        WHERE TeamAbbreviation = @TeamAbbreviation
            AND SeasonYear = @SeasonYear
            AND GameResult IN ('W', 'L')
        GROUP BY TeamName, SeasonYear;
    END
END;

GO

-- Historic 73-win season
EXEC dbo.usp_FranchisePerformance
    @TeamAbbreviation = 'GSW',
    @SeasonYear = 2015;

-- Overall franchise performance
EXEC dbo.usp_FranchisePerformance 'GSW';


-- Q1: How have average points per game and scoring margins evolved across the ten NBA seasons?

SELECT
    season_id - 20000 AS SeasonYear,
    COUNT(*) AS TotalGames,
    ROUND(AVG((pts_home + pts_away) / 2.0), 2)
        AS AvgPPG,
    ROUND(AVG(CAST(pts_home + pts_away AS FLOAT)), 2)
        AS AvgCombinedPoints,
    ROUND(AVG(CAST(ABS(pts_home - pts_away) AS FLOAT)), 2)
        AS AvgWinningMargin,
    CAST(100.0 * SUM(
    CASE
        WHEN ABS(pts_home - pts_away) <= 5 THEN 1
        ELSE 0
    END) / COUNT(*) AS DECIMAL(5,2)) AS CloseGamePct
FROM dbo.game
GROUP BY season_id
ORDER BY season_id;


-- Q2: How has three-point shooting volume and efficiency evolved over time?

SELECT
    season_id - 20000 AS SeasonYear,
    CAST(AVG((fg3a_home + fg3a_away) / 2.0)
        AS DECIMAL(5,2)) AS Avg3PA,
    CAST(AVG((fg3m_home + fg3m_away) / 2.0)
        AS DECIMAL(5,2)) AS Avg3PM,
    CAST(100.0 * SUM(fg3m_home + fg3m_away)
        / SUM(fg3a_home + fg3a_away)
        AS DECIMAL(5,2)) AS ThreePointPct,
    CAST(100.0 * SUM(fg3a_home + fg3a_away)
        / SUM(fga_home + fga_away)
        AS DECIMAL(5,2)) AS ThreePointAttemptPct,
    CAST(300.0 * SUM(fg3m_home + fg3m_away)
        / SUM(pts_home + pts_away)
        AS DECIMAL(5,2)) AS PointsFromThreePct
FROM dbo.game
GROUP BY season_id
ORDER BY season_id;



-- Q3: What are the statistical differences between winning and losing NBA teams? 

SELECT
    GameResult,
    COUNT(*) AS TotalGames,
    CAST(AVG(Points * 1.0)
        AS DECIMAL(6,2)) AS AvgPPG,
    CAST(100.0 * SUM(FGM) / NULLIF(SUM(FGA), 0)
        AS DECIMAL(5,2)) AS FGPct,
    CAST(100.0 * SUM(ThreePM) / NULLIF(SUM(ThreePA), 0)
        AS DECIMAL(5,2)) AS ThreePointPct,
    CAST(100.0 * SUM(FTM) / NULLIF(SUM(FTA), 0)
        AS DECIMAL(5,2)) AS FTPct,
    CAST(100.0 * (SUM(FGM) + 0.5 * SUM(ThreePM))
        / NULLIF(SUM(FGA), 0)
        AS DECIMAL(5,2)) AS EffectiveFGPct,
    CAST(AVG(Rebounds * 1.0)
        AS DECIMAL(5,2)) AS AvgRebounds,
    CAST(AVG(Assists * 1.0)
        AS DECIMAL(5,2)) AS AvgAssists,
    CAST(AVG(Turnovers * 1.0)
        AS DECIMAL(5,2)) AS AvgTurnovers,
    CAST(AVG(Steals * 1.0)
        AS DECIMAL(5,2)) AS AvgSteals,
    CAST(AVG(Blocks * 1.0)
        AS DECIMAL(5,2)) AS AvgBlocks
FROM dbo.vw_TeamGamePerformance            -- Using the View we created to show why it helps make the code simpler.
WHERE GameResult IN ('W', 'L')
GROUP BY GameResult
ORDER BY GameResult DESC;




-- Q4: Which statistical advantages are associated with the highest probability of winning?

;WITH TeamPerformance AS
(
    SELECT
        game_id,
        team_id_home AS TeamID,
        wl_home AS GameResult,
        fg_pct_home AS FGPct,
        fg3_pct_home AS ThreePointPct,
        (fgm_home + 0.5 * fg3m_home)
            / NULLIF(fga_home, 0) AS EffectiveFGPct,
        fg3m_home AS ThreePM,
        ftm_home AS FTM,
        reb_home AS Rebounds,
        oreb_home AS OffensiveRebounds,
        ast_home AS Assists,
        tov_home AS Turnovers,
        stl_home AS Steals,
        blk_home AS Blocks
    FROM dbo.game

    UNION ALL

    SELECT
        game_id,
        team_id_away,
        wl_away,
        fg_pct_away,
        fg3_pct_away,
        (fgm_away + 0.5 * fg3m_away)
            / NULLIF(fga_away, 0),
        fg3m_away,
        ftm_away,
        reb_away,
        oreb_away,
        ast_away,
        tov_away,
        stl_away,
        blk_away
    FROM dbo.game
),
StatisticalAdvantages AS
(
    SELECT
        T.GameResult,
        V.StatisticalAdvantage,
        V.StatDifference
    FROM TeamPerformance AS T
    INNER JOIN TeamPerformance AS O
        ON T.game_id = O.game_id
        AND T.TeamID <> O.TeamID
    CROSS APPLY
    (
        VALUES
        ('Field Goal %', T.FGPct - O.FGPct),
        ('Three-Point %', T.ThreePointPct - O.ThreePointPct),
        ('Effective Field Goal %', T.EffectiveFGPct - O.EffectiveFGPct),
        ('Three-Pointers Made', T.ThreePM - O.ThreePM),
        ('Free Throws Made', T.FTM - O.FTM),
        ('Rebounds', T.Rebounds - O.Rebounds),
        ('Offensive Rebounds', T.OffensiveRebounds - O.OffensiveRebounds),
        ('Assists', T.Assists - O.Assists),
        ('Fewer Turnovers', O.Turnovers - T.Turnovers),
        ('Steals', T.Steals - O.Steals),
        ('Blocks', T.Blocks - O.Blocks)
    ) AS V(StatisticalAdvantage, StatDifference)
    WHERE V.StatDifference > 0
        AND T.GameResult IN ('W', 'L')
),
AdvantageSummary AS
(
    SELECT
        StatisticalAdvantage,
        COUNT(*) AS TotalGames,
        SUM(CASE WHEN GameResult = 'W'
            THEN 1 ELSE 0 END) AS TotalWins,
        SUM(CASE WHEN GameResult = 'L'
            THEN 1 ELSE 0 END) AS TotalLosses,
        100.0 * SUM(CASE WHEN GameResult = 'W'
            THEN 1 ELSE 0 END) / COUNT(*) AS WinPct
    FROM StatisticalAdvantages
    GROUP BY StatisticalAdvantage
)
SELECT
    RANK() OVER (ORDER BY WinPct DESC) AS StatRank,
    StatisticalAdvantage,
    TotalGames,
    TotalWins,
    TotalLosses,
    CAST(WinPct AS DECIMAL(5,2)) AS WinPct
FROM AdvantageSummary
ORDER BY StatRank;



-- Q5: Has the importance of three-point shooting in winning NBA games changed over time?

;WITH TeamPerformance AS
(
    SELECT
        g.season_id,
        g.game_id,
        t.team_id AS TeamID,
        t.full_name AS TeamName,
        g.wl_home AS GameResult,
        g.fg3a_home AS ThreePA,
        g.fg3m_home AS ThreePM,
        g.fg3_pct_home AS ThreePointPct
    FROM dbo.game AS g
    INNER JOIN dbo.team AS t
        ON g.team_id_home = t.team_id

    UNION ALL

    SELECT
        g.season_id,
        g.game_id,
        t.team_id,
        t.full_name,
        g.wl_away,
        g.fg3a_away,
        g.fg3m_away,
        g.fg3_pct_away
    FROM dbo.game AS g
    INNER JOIN dbo.team AS t
        ON g.team_id_away = t.team_id
),
ShootingAdvantages AS
(
    SELECT
        T.season_id,
        T.GameResult,
        V.ShootingAdvantage,
        V.StatDifference
    FROM TeamPerformance AS T
    INNER JOIN TeamPerformance AS O
        ON T.game_id = O.game_id
        AND T.TeamID <> O.TeamID
    CROSS APPLY
    (
        VALUES
        ('Three-Point Attempts', T.ThreePA - O.ThreePA),
        ('Three-Pointers Made', T.ThreePM - O.ThreePM),
        ('Three-Point Percentage', T.ThreePointPct - O.ThreePointPct)
    ) AS V(ShootingAdvantage, StatDifference)
    WHERE V.StatDifference > 0
        AND T.GameResult IN ('W', 'L')
)
SELECT
    season_id - 20000 AS SeasonYear,
    ShootingAdvantage,
    COUNT(*) AS TotalGames,
    SUM(CASE WHEN GameResult = 'W'
        THEN 1 ELSE 0 END) AS TotalWins,
    SUM(CASE WHEN GameResult = 'L'
        THEN 1 ELSE 0 END) AS TotalLosses,
    CAST(100.0 * SUM(
        CASE WHEN GameResult = 'W' THEN 1 ELSE 0 END
    ) / COUNT(*) AS DECIMAL(5,2)) AS WinPct
FROM ShootingAdvantages
GROUP BY season_id, ShootingAdvantage
ORDER BY season_id, ShootingAdvantage;




-- Q6: How has home-court advantage evolved across the ten NBA seasons?

SELECT
    season_id - 20000 AS SeasonYear,
    COUNT(*) AS TotalGames,
    SUM(CASE WHEN wl_home = 'W' THEN 1 ELSE 0 END)
        AS HomeWins,
    SUM(CASE WHEN wl_away = 'W' THEN 1 ELSE 0 END)
        AS AwayWins,
    CAST(100.0 * SUM(
        CASE WHEN wl_home = 'W' THEN 1 ELSE 0 END
    ) / COUNT(*) AS DECIMAL(5,2)) AS HomeWinPct,
    CAST(100.0 * SUM(
        CASE WHEN wl_away = 'W' THEN 1 ELSE 0 END
    ) / COUNT(*) AS DECIMAL(5,2)) AS AwayWinPct,
    CAST(AVG(pts_home * 1.0)
        AS DECIMAL(6,2)) AS AvgHomePPG,
    CAST(AVG(pts_away * 1.0)
        AS DECIMAL(6,2)) AS AvgAwayPPG,
    CAST(AVG((pts_home - pts_away) * 1.0)
        AS DECIMAL(5,2)) AS AvgHomePointDiff
FROM dbo.game
GROUP BY season_id
ORDER BY season_id;




-- Q7: Is higher attendance associated with greater home-team success?

;WITH AttendanceGroups AS
(
    SELECT
        g.game_id,
        g.wl_home,
        g.pts_home,
        g.pts_away,
        gi.attendance,
        CASE
            WHEN gi.attendance = 0 THEN 'No Attendance'
            WHEN gi.attendance < 10000 THEN 'Low Attendance'
            WHEN gi.attendance < 15000 THEN 'Moderate Attendance'
            WHEN gi.attendance < 18000 THEN 'High Attendance'
            ELSE 'Very High Attendance'
        END AS AttendanceCategory
    FROM dbo.game AS g
    INNER JOIN dbo.game_info AS gi
        ON g.game_id = gi.game_id
    WHERE gi.attendance IS NOT NULL
)
SELECT
    AttendanceCategory,
    COUNT(*) AS TotalGames,
    CAST(AVG(attendance * 1.0)
        AS DECIMAL(10,2)) AS AvgAttendance,
    SUM(CASE WHEN wl_home = 'W' THEN 1 ELSE 0 END)
        AS HomeWins,
    SUM(CASE WHEN wl_home = 'L' THEN 1 ELSE 0 END)
        AS HomeLosses,
    CAST(100.0 * SUM(
        CASE WHEN wl_home = 'W' THEN 1 ELSE 0 END
    ) / COUNT(*) AS DECIMAL(5,2)) AS HomeWinPct,
    CAST(AVG((pts_home - pts_away) * 1.0)
        AS DECIMAL(5,2)) AS AvgHomePointDiff
FROM AttendanceGroups
GROUP BY AttendanceCategory
ORDER BY AvgAttendance;




-- Q8: Which quarter's scoring advantage is most strongly associated with winning an NBA game?

;WITH QuarterPerformance AS
(
    SELECT
        g.game_id,
        V.Quarter,
        CASE
            WHEN V.HomePoints > V.AwayPoints THEN g.wl_home
            WHEN V.AwayPoints > V.HomePoints THEN g.wl_away
        END AS GameResult
    FROM dbo.game AS g
    INNER JOIN dbo.line_score AS ls
        ON g.game_id = ls.game_id
    CROSS APPLY
    (
        VALUES
        ('1st Quarter', ls.pts_qtr1_home, ls.pts_qtr1_away),
        ('2nd Quarter', ls.pts_qtr2_home, ls.pts_qtr2_away),
        ('3rd Quarter', ls.pts_qtr3_home, ls.pts_qtr3_away),
        ('4th Quarter', ls.pts_qtr4_home, ls.pts_qtr4_away)
    ) AS V(Quarter, HomePoints, AwayPoints)
),
QuarterSummary AS
(
    SELECT
        Quarter,
        COUNT(*) AS TotalGames,
        SUM(CASE WHEN GameResult = 'W'
            THEN 1 ELSE 0 END) AS TotalWins,
        SUM(CASE WHEN GameResult = 'L'
            THEN 1 ELSE 0 END) AS TotalLosses,
        100.0 * SUM(CASE WHEN GameResult = 'W'
            THEN 1 ELSE 0 END) / COUNT(*) AS WinPct
    FROM QuarterPerformance
    WHERE GameResult IN ('W', 'L')
    GROUP BY Quarter
)
SELECT
    RANK() OVER (ORDER BY WinPct DESC) AS QuarterRank,
    Quarter,
    TotalGames,
    TotalWins,
    TotalLosses,
    CAST(WinPct AS DECIMAL(5,2)) AS WinPct
FROM QuarterSummary
ORDER BY QuarterRank;



-- Q9: How often do teams overcome halftime deficits to win, and which franchises do it most successfully?

;WITH HalftimePerformance AS
(
    SELECT
        g.game_id,
        g.team_id_home AS TeamID,
        g.wl_home AS GameResult,
        ls.pts_qtr1_home + ls.pts_qtr2_home AS HalftimePoints,
        ls.pts_qtr1_away + ls.pts_qtr2_away AS OppHalftimePoints
    FROM dbo.game AS g
    INNER JOIN dbo.line_score AS ls
        ON g.game_id = ls.game_id

    UNION ALL

    SELECT
        g.game_id,
        g.team_id_away,
        g.wl_away,
        ls.pts_qtr1_away + ls.pts_qtr2_away,
        ls.pts_qtr1_home + ls.pts_qtr2_home
    FROM dbo.game AS g
    INNER JOIN dbo.line_score AS ls
        ON g.game_id = ls.game_id
),
ComebackSummary AS
(
    SELECT
        t.full_name AS TeamName,
        COUNT(*) AS GamesTrailingAtHalf,
        SUM(CASE WHEN h.GameResult = 'W'
            THEN 1 ELSE 0 END) AS ComebackWins,
        SUM(CASE WHEN h.GameResult = 'L'
            THEN 1 ELSE 0 END) AS Losses,
        100.0 * SUM(CASE WHEN h.GameResult = 'W'
            THEN 1 ELSE 0 END) / COUNT(*) AS ComebackWinPct,
        AVG((h.OppHalftimePoints - h.HalftimePoints) * 1.0)
            AS AvgHalftimeDeficit,
        AVG(CASE WHEN h.GameResult = 'W'
            THEN (h.OppHalftimePoints - h.HalftimePoints) * 1.0
            END) AS AvgDeficitOvercome,
        MAX(CASE WHEN h.GameResult = 'W'
            THEN h.OppHalftimePoints - h.HalftimePoints
            END) AS LargestDeficitOvercome
    FROM HalftimePerformance AS h
    INNER JOIN dbo.team AS t
        ON h.TeamID = t.team_id
    WHERE h.HalftimePoints < h.OppHalftimePoints
        AND h.GameResult IN ('W', 'L')
    GROUP BY t.team_id, t.full_name
    HAVING COUNT(*) >= 100
)
SELECT
    RANK() OVER (ORDER BY ComebackWinPct DESC) AS ComebackRank,
    TeamName,
    GamesTrailingAtHalf,
    ComebackWins,
    Losses,
    CAST(ComebackWinPct AS DECIMAL(5,2)) AS ComebackWinPct,
    CAST(AvgHalftimeDeficit AS DECIMAL(5,2)) AS AvgHalftimeDeficit,
    CAST(AvgDeficitOvercome AS DECIMAL(5,2)) AS AvgDeficitOvercome,
    LargestDeficitOvercome
FROM ComebackSummary
ORDER BY ComebackRank;




-- Q10: Which NBA franchises have the highest overall winning percentages and average scoring differentials?

;WITH TeamPerformance AS
(
    SELECT
        team_id_home AS TeamID,
        wl_home AS GameResult,
        pts_home AS Points,
        pts_away AS OppPoints
    FROM dbo.game

    UNION ALL

    SELECT
        team_id_away,
        wl_away,
        pts_away,
        pts_home
    FROM dbo.game
),
FranchiseSummary AS
(
    SELECT
        t.full_name AS TeamName,
        COUNT(*) AS TotalGames,
        SUM(CASE WHEN p.GameResult = 'W'
            THEN 1 ELSE 0 END) AS TotalWins,
        SUM(CASE WHEN p.GameResult = 'L'
            THEN 1 ELSE 0 END) AS TotalLosses,
        100.0 * SUM(CASE WHEN p.GameResult = 'W'
            THEN 1 ELSE 0 END) / COUNT(*) AS WinPct,
        AVG(p.Points * 1.0) AS AvgPPG,
        AVG(p.OppPoints * 1.0) AS AvgOppPPG,
        AVG((p.Points - p.OppPoints) * 1.0)
            AS AvgPointDiff
    FROM TeamPerformance AS p
    INNER JOIN dbo.team AS t
        ON p.TeamID = t.team_id
    WHERE p.GameResult IN ('W', 'L')
    GROUP BY t.team_id, t.full_name
)
SELECT
    RANK() OVER (ORDER BY WinPct DESC) AS FranchiseRank,
    TeamName,
    TotalGames,
    TotalWins,
    TotalLosses,
    CAST(WinPct AS DECIMAL(5,2)) AS WinPct,
    CAST(AvgPPG AS DECIMAL(6,2)) AS AvgPPG,
    CAST(AvgOppPPG AS DECIMAL(6,2)) AS AvgOppPPG,
    CAST(AvgPointDiff AS DECIMAL(5,2)) AS AvgPointDiff,
    CASE
        WHEN AvgPointDiff > (
            SELECT AVG(AvgPointDiff)
            FROM FranchiseSummary
        ) THEN 'Above Average'
        WHEN AvgPointDiff < (
            SELECT AVG(AvgPointDiff)
            FROM FranchiseSummary
        ) THEN 'Below Average'
        ELSE 'Average'
    END AS LeagueAvgPointDiffComparison
FROM FranchiseSummary
ORDER BY FranchiseRank;


-- Q11: Which NBA franchises have demonstrated the most consistency and improvement across the ten NBA seasons?

;WITH TeamPerformance AS
(
    SELECT
        season_id,
        team_id_home AS TeamID,
        wl_home AS GameResult
    FROM dbo.game

    UNION ALL

    SELECT
        season_id,
        team_id_away,
        wl_away
    FROM dbo.game
),
SeasonPerformance AS
(
    SELECT
        p.season_id - 20000 AS SeasonYear,
        t.team_id AS TeamID,
        t.full_name AS TeamName,
        COUNT(*) AS TotalGames,
        100.0 * SUM(CASE WHEN p.GameResult = 'W'
            THEN 1 ELSE 0 END) / COUNT(*) AS SeasonWinPct
    FROM TeamPerformance AS p
    INNER JOIN dbo.team AS t
        ON p.TeamID = t.team_id
    WHERE p.GameResult IN ('W', 'L')
    GROUP BY p.season_id, t.team_id, t.full_name
),
FranchiseConsistency AS
(
    SELECT
        TeamName,
        COUNT(*) AS SeasonsPlayed,
        AVG(SeasonWinPct) AS AvgSeasonWinPct,
        MAX(SeasonWinPct) AS BestSeasonWinPct,
        MIN(SeasonWinPct) AS WorstSeasonWinPct,
        SUM(CASE WHEN SeasonWinPct > 50
            THEN 1 ELSE 0 END) AS WinningSeasons,
        STDEVP(SeasonWinPct) AS WinPctStdDev,
        MAX(CASE WHEN SeasonYear = 2013
            THEN SeasonWinPct END) AS FirstSeasonWinPct,
        MAX(CASE WHEN SeasonYear = 2022
            THEN SeasonWinPct END) AS LastSeasonWinPct
    FROM SeasonPerformance
    GROUP BY TeamID, TeamName
    HAVING COUNT(*) = 10
)
SELECT
    TeamName,
    SeasonsPlayed,
    CAST(AvgSeasonWinPct AS DECIMAL(5,2))
        AS AvgSeasonWinPct,
    CAST(BestSeasonWinPct AS DECIMAL(5,2))
        AS BestSeasonWinPct,
    CAST(WorstSeasonWinPct AS DECIMAL(5,2))
        AS WorstSeasonWinPct,
    WinningSeasons,
    CAST(WinPctStdDev AS DECIMAL(5,2))
        AS WinPctStdDev,
    CAST(FirstSeasonWinPct AS DECIMAL(5,2))
        AS FirstSeasonWinPct,
    CAST(LastSeasonWinPct AS DECIMAL(5,2))
        AS LastSeasonWinPct,
    CAST(LastSeasonWinPct - FirstSeasonWinPct
        AS DECIMAL(5,2)) AS WinPctChange,
    RANK() OVER (ORDER BY WinPctStdDev ASC)
        AS ConsistencyRank,
    RANK() OVER (
        ORDER BY LastSeasonWinPct - FirstSeasonWinPct DESC
    ) AS ImprovementRank
FROM FranchiseConsistency
ORDER BY ConsistencyRank;


-- Q12: Which advanced game statistics are most strongly associated with winning NBA games?

;WITH AdvancedAdvantages AS
(
    SELECT
        g.game_id,
        V.Statistic,
        ABS(V.StatDifference) AS AdvantageMargin,
        CASE
            WHEN V.StatDifference > 0 THEN g.wl_home
            WHEN V.StatDifference < 0 THEN g.wl_away
        END AS GameResult
    FROM dbo.game AS g
    INNER JOIN dbo.other_stats AS os
        ON g.game_id = os.game_id
    CROSS APPLY
    (
        VALUES
        ('Points in the Paint',
            os.pts_paint_home - os.pts_paint_away),

        ('Second-Chance Points',
            os.pts_2nd_chance_home - os.pts_2nd_chance_away),

        ('Fast-Break Points',
            os.pts_fb_home - os.pts_fb_away),

        ('Points off Turnovers',
            os.pts_off_to_home - os.pts_off_to_away),

        ('Largest Lead',
            os.largest_lead_home - os.largest_lead_away),

        ('Fewer Total Turnovers',
            os.total_turnovers_away - os.total_turnovers_home)

    ) AS V(Statistic, StatDifference)
),
AdvancedSummary AS
(
    SELECT
        Statistic,
        COUNT(*) AS TotalGames,
        SUM(CASE WHEN GameResult = 'W'
            THEN 1 ELSE 0 END) AS TotalWins,
        SUM(CASE WHEN GameResult = 'L'
            THEN 1 ELSE 0 END) AS TotalLosses,
        AVG(AdvantageMargin * 1.0) AS AvgAdvantage,
        100.0 * SUM(CASE WHEN GameResult = 'W'
            THEN 1 ELSE 0 END) / COUNT(*) AS WinPct
    FROM AdvancedAdvantages
    WHERE GameResult IN ('W', 'L')
    GROUP BY Statistic
)
SELECT
    RANK() OVER (ORDER BY WinPct DESC) AS StatRank,
    Statistic,
    TotalGames,
    TotalWins,
    TotalLosses,
    CAST(AvgAdvantage AS DECIMAL(6,2)) AS AvgAdvantage,
    CAST(WinPct AS DECIMAL(5,2)) AS WinPct
FROM AdvancedSummary
ORDER BY StatRank;









