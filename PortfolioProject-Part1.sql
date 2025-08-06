/*
SELECT DISTINCT continent
FROM CovidDeaths
WHERE continent = '';
*/

/*
SELECT *
FROM CovidDeaths
WHERE continent IS  NOT NULL
order by 3, 4;

SELECT *
FROM CovidVaccinations
ORDER BY 3, 4; 
*/

SELECT Location, date, total_cases, new_cases, total_deaths, population
FROM CovidDeaths
order by 1,2; 

-- Looking at Total Cases VS Total Deaths 
-- Shows likwlihood of dying if you contact covid in different countries
SELECT Location, date, total_cases, total_deaths, ROUND((total_deaths/total_cases)*100, 2) as DeathPercentage
FROM CovidDeaths
order by DeathPercentage DESC; 

-- Looking at Total Cases vs Population
-- Shows what percentage of poulation got Covid
SELECT Location, date, total_cases, total_deaths, Population, (total_deaths/Population)*100 as PercentPopulationInfected
FROM CovidDeaths
-- where location like '%australia%'
order by 1,2; 

-- Looking at Countries with Highest Infection Rate compared to Population

SELECT Location, Population, MAX(total_cases) as HighestInfectionCount,  MAX(((total_cases/Population)*100)) as PercentPopulationInfected
FROM CovidDeaths
Group by Location, Population
order by PercentPopulationInfected DESC; 

-- Shwong countries with Highest Death Count per Population

SELECT continent, MAX(CAST(NULLIF(total_deaths, '') as  UNSIGNED)) as TotalDeathCount
FROM CovidDeaths
WHERE CONTINENT IS NOT NULL AND CONTINENT != ''
Group by continent
order by TotalDeathCount DESC;

-- LET"S BREAK THINGS DOWN BY CONTINENT
-- Showing continents with the highest death count

SELECT continent, MAX(CAST(NULLIF(total_deaths, '') as  UNSIGNED)) as TotalDeathCount
FROM CovidDeaths
WHERE continent IS NOT NULL AND CONTINENT != ''
Group by continent
order by TotalDeathCount DESC;

-- GLOBAL NUMBERS
Select date, SUM(new_cases) as total_cases, SUM(new_deaths) as total_deaths, (SUM(new_deaths)/SUM(new_cases))* 100 as DeathPercentage
From CovidDeaths
where continent is not null and continent != ''
Group by date
order by 1,2;

-- Covid Vaccinations
/*
Select * 
From CovidVaccinations;
*/

-- Joining Both Tables
/*
Select *
From CovidDeaths as dea
Join CovidVaccinations as vac
ON dea.location = vac.location
AND dea.date = vac.date
WHERE dea.continent is not null and dea.continent != '';
*/

-- Looking at Total Population VS Vaccinations
Select 
	dea.continent, 
    dea.location, 
    dea.date, 
    dea.population, 
    vac.new_vaccinations,
    SUM(vac.new_vaccinations) OVER (Partition by dea.Location ORDER BY dea.Location , dea.date) AS RollingPeopleVaccinated
From 
	CovidDeaths as dea
Join 
	CovidVaccinations as vac
ON 
	dea.location = vac.location
AND 
	dea.date = vac.date
WHERE 
	dea.continent is not null 
AND 
	dea.continent != '' 
order by 
	2, 3;

-- USE CTE 

WITH 
	PopvsVac (Continent, Location, Date, Population, New_Vaccinations, ROllingPeopleVaccinated) 
AS
(
	Select 
		dea.continent, 
		dea.location, 
		dea.date, 
		dea.population, 
		vac.new_vaccinations,
		SUM(vac.new_vaccinations) OVER (Partition by dea.Location ORDER BY dea.Location , dea.date) AS RollingPeopleVaccinated
	From 
		CovidDeaths as dea
	Join 
		CovidVaccinations as vac
	ON 
		dea.location = vac.location
	AND 
		dea.date = vac.date
	WHERE 
		dea.continent is not null 
	AND 
		dea.continent != '' 
	order by 
		2, 3
)
SELECT 
	*,
    (RollingPeopleVaccinated / Population) * 100
FROM
	PopVsVac;
    
-- TEMP TABLE 
DROP TABLE IF EXISTS PortfolioProject.PercentPopulationVaccinated;
CREATE TABLE 
	PortfolioProject.PercentPopulationVaccinated
	(
    Continent VARCHAR(50),
    Location VARCHAR(50),
    Date date,
    Population FLOAT,
    New_Vaccinations FLOAT,
    RollingPeopleVaccinated FLOAT
    );
    
INSERT INTO PortfolioProject.PercentPopulationVaccinated 
(
	Continent,
    Location, 
    Date,
    Population,
    New_Vaccinations,
    RollingPeopleVaccinated
)
(
	Select 
		dea.continent, 
		dea.location, 
		dea.date, 
		dea.population, 
		vac.new_vaccinations,
		SUM(vac.new_vaccinations) OVER (Partition by dea.Location ORDER BY dea.Location , dea.date) AS RollingPeopleVaccinated
	From 
		PortfolioProject.CovidDeaths as dea
	Join 
		PortfolioProject.CovidVaccinations as vac
	ON 
		dea.location = vac.location
	AND 
		dea.date = vac.date
	WHERE 
		dea.continent is not null 
	AND 
		dea.continent != '' 
);

-- Creating View To Store Data For Later Visualizations


CREATE VIEW
	PercentPopulationVaccinatedView
AS
	SELECT
		dea.continent, 
		dea.location, 
		dea.date, 
		dea.population, 
		vac.new_vaccinations,
		SUM(vac.new_vaccinations) OVER (
											Partition by dea.Location 
                                            ORDER BY dea.Location , dea.date
										) 	
                                        AS 
											RollingPeopleVaccinated
	From 
		PortfolioProject.CovidDeaths as dea
	Join 
		PortfolioProject.CovidVaccinations as vac
	ON 
		dea.location = vac.location
	AND 
		dea.date = vac.date
	WHERE 
		dea.continent is not null 
	AND 
		dea.continent != '';





























