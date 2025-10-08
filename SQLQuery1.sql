SELECT *
FROM dbo.CovidDeaths$
WHERE continent is NOT NULL
order by 3,4;

SELECT *
FROM dbo.CovidVax$
order by 3,4;

SELECT Location, Date, total_cases, new_cases, total_deaths, population
FROM dbo.CovidDeaths$
order by 1,2;

-- Chance of death

SELECT Location, Date, total_cases, total_deaths, (total_deaths/total_cases) * 100 as DeathPerc
FROM dbo.CovidDeaths$
WHERE Location like '%states' AND new_cases is NOT NULL
order by 1,2;

-- Percentage of Population who have contracted the virus

SELECT Location, Date, population, total_cases, (total_cases/population) * 100 as Percentage
FROM dbo.CovidDeaths$
WHERE Location like '%states' AND total_cases is NOT NULL
order by 1,2;

-- Maximum number of infection

SELECT Location, population, MAX(total_cases) AS HighestInfectionCount, MAX((total_cases/population)) * 100 as Percentage
FROM dbo.CovidDeaths$
--WHERE Location like '%states' AND 
WHERE total_cases is NOT NULL
GROUP BY population, location
order by Percentage Desc;

-- Countries with the highest mortality rate

SELECT Location, MAX(cast(Total_deaths AS INT)) as TotalDeathCount
FROM dbo.CovidDeaths$
WHERE continent is not null
Group by Location
order by TotalDeathCount DESC;

-- Continents with highest death count

SELECT continent, MAX(cast(Total_deaths AS INT)) as TotalDeathCount
FROM dbo.CovidDeaths$
WHERE continent is not null
Group by continent
order by TotalDeathCount DESC;

-- GLOBAL NUMBERS

Select sum(new_cases) AS Total_Cases, sum(cast(new_deaths as INT)) AS total_deaths, SUM(cast(new_deaths as INT))/SUM(new_cases)*100 AS DeathPercentage
FROM dbo.CovidDeaths$
WHERE continent IS NOT NULL
--GROUP BY DATE
ORDER BY 1,2;

--Total Population/Vaccinated
WITH PopvsVac (Continent, Location, Date, Population, New_Vaccinations, RollingPeopleVaccinated)
as
(
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(convert(int, vac.new_vaccinations)) OVER (Partition BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
FROM dbo.CovidDeaths$ dea
JOIN dbo.CovidVaccinations$ vac
on dea.location = vac.location
and dea.date = vac.date
WHERE dea.continent is not null
--ORDER BY 2,3
)
SELECT *, (RollingPeopleVaccinated/Population)*100 AS PercentofPopulationVaccinated
FROM PopvsVac

-- creating view to store data for later visualizations

CREATE View PercentofPopulationVaccinated as 
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(convert(int, vac.new_vaccinations)) OVER (Partition BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
FROM dbo.CovidDeaths$ dea
JOIN dbo.CovidVaccinations$ vac
on dea.location = vac.location
and dea.date = vac.date
WHERE dea.continent is not null

-- Creating vew