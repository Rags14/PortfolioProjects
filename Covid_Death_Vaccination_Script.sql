SELECT 
    *
FROM
    covidtable
WHERE
    continent NOT LIKE '';

SELECT 
    *
FROM
    covidvaccinations
WHERE
    continent NOT LIKE '';

-- Select Data that we are going to be using

SELECT 
    location,
    date_dt,
    total_cases,
    new_cases,
    total_deaths,
    population
FROM
    covidtable
ORDER BY 1 , 2;

-- Looking at Total Cases vs Total Deaths
-- Shows likelihood of dying if you contravt covid in your country
SELECT 
    location,
    MAX(total_cases) AS `Total cases`,
    MAX(total_deaths) AS `Total Deaths`,
    CONCAT((MAX(total_deaths) / MAX(total_cases)) * 100,
            '%') AS `DeathPercantage`
FROM
    covidtable
WHERE
    continent NOT LIKE ''
GROUP BY location
ORDER BY DeathPercantage DESC;

-- Looking at the Total Cases vs Population
--  Shows what percentage of population got Covid
SELECT 
    location,
    MAX(total_cases) AS `Total cases`,
    MAX(population) AS `Population`,
    CONCAT((MAX(total_cases) / MAX(population)) * 100,
            '%') AS `PercantageofPopulationInfected`
FROM
    covidtable
WHERE
    continent NOT LIKE ''
GROUP BY location
ORDER BY PercantageofPopulationInfected DESC;

-- Showing Countries with the Highest Death Count per Population
SELECT 
    location,
    MAX(total_deaths) AS `TotalDeaths`,
    MAX(population) AS `Population`,
    CONCAT((MAX(total_deaths) / MAX(population)) * 100,
            '%') AS `PercantageofPopulationdied`
FROM
    covidtable
WHERE
    continent NOT LIKE ''
GROUP BY location
ORDER BY TotalDeaths DESC;

-- Let's Break Things Down by Continent

-- Showing the continents with the highest death count per population

SELECT 
    location,
    MAX(total_deaths) AS `TotalDeaths`,
    MAX(population) AS `Population`,
    CONCAT((MAX(total_deaths) / MAX(population)) * 100,
            '%') AS `PercantageofPopulationdied`
FROM
    covidtable
WHERE
    continent LIKE ''
GROUP BY location
ORDER BY TotalDeaths DESC;

-- Global Numbers

SELECT 
    date_dt,
    SUM(new_cases) AS `Total cases`,
    SUM(new_deaths) AS `Total Deaths`,
    CONCAT((SUM(new_deaths) / SUM(new_cases)) * 100,
            '%') AS `DeathPercantage`
FROM
    covidtable
WHERE
    continent NOT LIKE ''
GROUP BY date_dt
ORDER BY 1,2;

SELECT 
    SUM(new_cases) AS `Total cases`,
    SUM(new_deaths) AS `Total Deaths`,
    CONCAT((SUM(new_deaths) / SUM(new_cases)) * 100,
            '%') AS `DeathPercantage`
FROM
    covidtable
WHERE
    continent NOT LIKE ''
ORDER BY 1,2;

-- Looking at Total Population vs Vaccinations
SELECT 
    ct.continent,
    ct.location,
    (ct.date_dt),
    ct.population,
    cv.new_vaccinations
FROM
    covidtable ct
        JOIN
    covidvaccinations cv ON ct.location = cv.location
        AND ct.date_dt = cv.date_dt
WHERE
    ct.continent NOT LIKE ''
ORDER BY 2 , 3;

-- Rolling Count  of Vaccinations per country
SELECT 
    ct.continent,
    ct.location,
    (ct.date_dt),
    ct.population,
    cv.new_vaccinations,
    sum(cv.new_vaccinations) over(PARTITION BY ct.location order by ct.location, ct.date_dt) as `RollingPeopleVaccinated`
FROM
    covidtable ct
        JOIN
    covidvaccinations cv ON ct.location = cv.location
        AND ct.date_dt = cv.date_dt
WHERE
    ct.continent NOT LIKE ''
ORDER BY 2 , 3;

-- USE CTE
with PopvsVac (Continent, Location, date_dt, population, new_vaccinations, RollingPeopleVaccinated)
as
(
SELECT 
    ct.continent,
    ct.location,
    (ct.date_dt),
    ct.population,
    cv.new_vaccinations,
    sum(cv.new_vaccinations) over(PARTITION BY ct.location order by ct.location, ct.date_dt) as `RollingPeopleVaccinated`
FROM
    covidtable ct
        JOIN
    covidvaccinations cv ON ct.location = cv.location
        AND ct.date_dt = cv.date_dt
WHERE
    ct.continent NOT LIKE ''
)

SELECT *, (RollingPeopleVaccinated/population)*100 from popvsvac;


-- Show casing when did every country started rolling out its vaccination 
WITH FirstVaccination AS (
    SELECT 
        ct.date_dt,
        ct.location,
        cv.new_vaccinations,
        ROW_NUMBER() OVER (
            PARTITION BY ct.location
            ORDER BY ct.date_dt
        ) AS rn
    FROM covidtable ct
    JOIN covidvaccinations cv
        ON ct.location = cv.location
       AND ct.date_dt = cv.date_dt
    WHERE ct.continent NOT LIKE ''
      AND cv.new_vaccinations IS NOT NULL
)
SELECT 
    date_dt,
    location,
    new_vaccinations
FROM FirstVaccination
WHERE rn = 1
order by 1,2;

-- Creating view to store data for later visualizations

create view PercentagePopulationVaccinated as
SELECT 
    ct.continent,
    ct.location,
    (ct.date_dt),
    ct.population,
    cv.new_vaccinations,
    sum(cv.new_vaccinations) over(PARTITION BY ct.location order by ct.location, ct.date_dt) as `RollingPeopleVaccinated`
FROM
    covidtable ct
        JOIN
    covidvaccinations cv ON ct.location = cv.location
        AND ct.date_dt = cv.date_dt
WHERE
    ct.continent NOT LIKE '';

SELECT * FROM portfolioproject.percentagepopulationvaccinated;