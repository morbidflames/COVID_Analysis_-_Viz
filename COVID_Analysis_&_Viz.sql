--SELECT * 
--FROM Portfolio_Projects..CovidDeath
--ORDER BY 3,4

--SELECT *
--FROM Portfolio_Projects..CovidVaccinations
--ORDER BY 3,4

SELECT Location, date, total_cases, new_cases, total_deaths, population
FROM Portfolio_Projects..CovidDeath
order by 1,2


--Total cases vs Total deaths
SELECT Location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 AS DeathPercentage
FROM Portfolio_Projects..CovidDeath
WHERE location like '%states%'
order by 1,2


--Total Cases vs Population
SELECT Location, date, population, total_cases, (total_cases/population)*100 AS DeathPercentage
FROM Portfolio_Projects..CovidDeath
WHERE location like '%states%'
order by 1,2


--Countries with Highest infection rates
SELECT Location, population, MAX(total_cases) AS HighestInfectionCount, MAX((total_cases/population))*100 AS PercentPopulationInfected
FROM Portfolio_Projects..CovidDeath
GROUP BY location, population
order by PercentPopulationInfected DESC


--Countries with highest death count per population
SELECT Location, MAX(cast(Total_deaths AS int)) AS TotalDeathCount
FROM Portfolio_Projects..CovidDeath
WHERE continent is not null
GROUP BY location
order by TotalDeathCount DESC


--CONTINENTS

--Continents with highest death count per population
SELECT continent, MAX(cast(Total_deaths AS int)) AS TotalDeathCount
FROM Portfolio_Projects..CovidDeath
WHERE continent is not null
GROUP BY continent
order by TotalDeathCount DESC


--Global numbers_
SELECT date, SUM(new_cases) AS total_cases, SUM(CAST(new_deaths as int)) AS total_deaths, SUM(cast(new_deaths as int))/SUM(new_cases) *100 AS DeathPercentage
FROM Portfolio_Projects..CovidDeath
WHERE continent is not null
GROUP BY date
ORDER BY 1,2


SELECT SUM(new_cases) AS total_cases, SUM(CAST(new_deaths as int)) AS total_deaths, SUM(cast(new_deaths as int))/SUM(new_cases) *100 AS DeathPercentage
FROM Portfolio_Projects..CovidDeath
WHERE continent is not null
ORDER BY 1,2


--Total Population vs Vaccinations
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
SUM(CONVERT(int, vac.new_vaccinations)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) as RollingPeopleVaccinated
From Portfolio_Projects..CovidDeath dea
JOIN Portfolio_Projects..CovidVaccinations vac
	ON dea.location = vac.location 
	AND dea.date = vac.date
WHERE dea.continent is not null
ORDER BY 2,3


--USING CTE
With PopvsVac (Continent, location, date, population, new_vaccinations, RollingPeopleVaccinated)
as
(
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
SUM(CONVERT(int, vac.new_vaccinations)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) as RollingPeopleVaccinated
From Portfolio_Projects..CovidDeath dea
JOIN Portfolio_Projects..CovidVaccinations vac
	ON dea.location = vac.location 
	AND dea.date = vac.date
WHERE dea.continent is not null
--ORDER BY 2,3
)
SELECT *, (RollingPeopleVaccinated/population)*100
FROM PopvsVac


--Temp Table
DROP TABLE IF EXISTS #PercentPopulationVaccinated
CREATE TABLE #PercentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_Vaccinations numeric,
RollingPeopleVaccinated numeric
)

INSERT INTO #PercentPopulationVaccinated
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
SUM(CONVERT(int, vac.new_vaccinations)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.Date) as RollingPeopleVaccinated
From Portfolio_Projects..CovidDeath dea
JOIN Portfolio_Projects..CovidVaccinations vac
	ON dea.location = vac.location 
	AND dea.date = vac.date

SELECT *, (RollingPeopleVaccinated/population)*100
FROM #PercentPopulationVaccinated

--Creating view to store data for viz
CREATE VIEW PercentPopulationVaccinated AS
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
SUM(CONVERT(int, vac.new_vaccinations)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.Date) as RollingPeopleVaccinated
From Portfolio_Projects..CovidDeath dea
JOIN Portfolio_Projects..CovidVaccinations vac
	ON dea.location = vac.location 
	AND dea.date = vac.date
WHERE dea.continent is not null

SELECT * 
FROM PercentPopulationVaccinated
