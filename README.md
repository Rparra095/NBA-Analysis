# NBA-Analysis
# Blueprint for Success: The Evolution of Winning in the NBA

## Group Members

- Ricardo Parra
- Alberto Lopez
- Gregory Gass

---

## Database and Source

NBA regular-season data from 2013–14 through 2022–23.

- 30 NBA franchises
- 10 regular seasons
- 11,979 NBA games
- 6 database tables
- 54,920 total records

[ NBA Database SQL File](https://github.com/Rparra095/NBA-Analysis/blob/main/Database%20File/NBA_Database.sql)

---

## Overview

This project analyzes NBA game statistics using T-SQL to better understand how basketball has evolved over the years and which statistical factors are most closely associated with winning.

Our main goal is to identify what contributes to winning basketball games and determine which NBA franchises have been the most successful throughout our research period.

---

## Brief Description

The NBA has experienced several changes over the years, especially with the increased use of three-point shooting. Our project explores offensive trends, shooting efficiency, home-court advantage, halftime comebacks and overall franchise performance.

We created 12 analytical queries, a SQL view, a stored procedure and four Excel visualizations to support our analysis.

---

## Objectives

- Analyze the evolution of NBA scoring and three-point shooting.
- Identify which statistical advantages are most closely associated with winning.
- Compare shooting efficiency and shooting volume.
- Evaluate home-court advantage and attendance.
- Analyze quarterly scoring and halftime comebacks.
- Identify the most successful and consistent NBA franchises.

---

## Tools & Technologies

- Azure SQL Database
- T-SQL (SQL Server)
- Visual Studio Code
- Microsoft Excel and Power Query
- GitHub
- Microsoft PowerPoint

---

## Key Analysis & Queries

Our project includes 12 analytical queries covering:

1. Evolution of NBA scoring
2. Evolution of three-point shooting
3. Statistical differences between winning and losing teams
4. Statistical advantages associated with winning
5. Importance of three-point shooting
6. Evolution of home-court advantage
7. Attendance and home-team success
8. Quarterly scoring advantages
9. Halftime comebacks
10. Most successful NBA franchises
11. Franchise consistency and improvement
12. Advanced game statistics and winning

[View our SQL scripts](SQL/)

---

## Key Findings

- Average NBA scoring increased from 101.01 to 114.69 points per game.
- Three-point attempts increased by approximately 59%, while shooting accuracy remained relatively stable.
- Effective field goal percentage had the strongest association with winning among traditional statistics at 81.4%.
- Home-court advantage declined around the COVID-19 pandemic before recovering in the 2022–23 season.
- The Golden State Warriors had the highest overall winning percentage and halftime comeback winning percentage.
- The Miami Heat were the most consistent franchise, while the Los Angeles Clippers maintained winning records in all ten seasons.

---

## Visualizations

### Blueprint for Winning Basketball

![Blueprint for Winning Basketball](https://github.com/Rparra095/NBA-Analysis/blob/main/Visualizations/Q4%20-%20WInning%20Factors.png)

Shooting efficiency had the strongest association with winning NBA games. Interestingly, offensive rebounds were the only statistical advantage associated with a winning percentage below 50%.

### Comeback Efficiency

![Comeback Efficiency](https://github.com/Rparra095/NBA-Analysis/blob/main/Visualizations/Q9%20-%20Comeback%20Efficiency.png)

The Golden State Warriors had the highest comeback winning percentage at 38.27%. Our analysis also showed that teams facing smaller average halftime deficits generally had greater comeback success.

[View all visualizations](https://github.com/Rparra095/NBA-Analysis/tree/main/Visualizations)

---

## SQL View and Stored Procedure

- `vw_TeamGamePerformance` — Combines home and away team statistics into a reusable view.
- `usp_FranchisePerformance` — Allows users to retrieve franchise performance statistics for a specific season or the entire research period using IF/ELSE.

---

## Conclusion

Our analysis showed that although the NBA has changed over the years, shooting efficiency remains one of the most important factors associated with winning basketball games.

The Golden State Warriors were the most successful franchise overall during our research period. This project allowed us to better understand the game of basketball while applying the SQL and data analytics skills we learned throughout the course.

Our findings show statistical relationships rather than causation. Some games were also missing attendance and additional statistical information.

---

## References

- [NBA Database SQL File](https://github.com/Rparra095/NBA-Analysis/blob/main/Database%20File/NBA_Database.sql)
- [NBA Analysis GitHub Repository](https://github.com/Rparra095/NBA-Analysis)
- [ChatGPT](https://chatgpt.com/) — Assistance with the bonus CROSS APPLY technique, data cleaning and preparation.
