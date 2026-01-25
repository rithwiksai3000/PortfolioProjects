select *
from [Portfolio Project]..[Covid Deaths]
where continent is not null
order by 3,4




--select *
--from [Portfolio Project]..[Covid Vaccinations]
--order by 3,4


-- Total Cases vs Total Deaths

select Location , Date , total_cases , total_deaths ,  ( total_deaths * 100.0 / NULLIF(total_cases, 0) ) AS Percentage_Deaths
from [Portfolio Project]..[Covid Deaths]
where location like '%states'
order by 1,2


-- Total Cases vs Population
-- Shows what percentage of Population died with Covid

select Location , Date , total_cases , population ,  ( total_cases * 100.0 / NULLIF(population, 0) ) AS Percentage_Deaths
from [Portfolio Project]..[Covid Deaths]
--where location like '%states'
order by 1,2



-- Countries with highest infection rates compared to population

SELECT
    Location,
	MAX(population) AS Population,
    MAX(total_cases) AS HighestInfectionCount,
    MAX(total_cases) * 100.0 / NULLIF(MAX(population), 0) AS PercentageofPopulationInfected
FROM [Portfolio Project]..[Covid Deaths]
where continent is not null
GROUP BY Location , population
ORDER BY PercentageofPopulationInfected desc;


-- Showing Countires with highest death count per population

SELECT
    continent , max(cast(total_deaths as int )) as TotalDeathCount
FROM [Portfolio Project]..[Covid Deaths]
where continent is not null
GROUP BY continent
ORDER BY TotalDeathCount desc;



-- Looking at things WRT Continent


-- Showing continents with highest death counts

SELECT
    location , max(cast(total_deaths as int )) as TotalDeathCount
FROM [Portfolio Project]..[Covid Deaths]
where continent is null
GROUP BY location
ORDER BY TotalDeathCount desc;




-- Global Numbers
-- Here when we use sum(new_deaths) col we encounter a datatype mismatch , so we cast this col as int , but as my dataset is layest i got it as int , but for the tutorial its varchar 

SELECT
    
    SUM(new_cases) AS Sum_of_New_Cases,
    SUM(new_deaths) AS Sum_of_New_Deaths,
    (SUM(new_deaths) * 100.0) / NULLIF(SUM(new_cases), 0) AS Percentage_Deaths
FROM [Portfolio Project]..[Covid Deaths]
WHERE continent IS NOT NULL
--GROUP BY date
ORDER BY 1,2



-- Looking at Total Population vs Vaccinations

select dea.continent , dea.location , dea.date , dea.population , dea.new_deaths ,
sum(dea.new_deaths) over (partition by dea.location order by dea.location, dea.date) as Rolling_People_Deaths
from [Portfolio Project]..[Covid Deaths] dea
join [Portfolio Project]..[Covid Vaccinations] vac
on dea.location = vac.location 
and dea.date = vac.date 
where dea.continent is not null
order by 2,3






-- Use CTE

with PopvsVac ( Continent , Location , Date , Population ,new_deaths, Rolling_People_Deaths)
as
(

select dea.continent , dea.location , dea.date , dea.population , dea.new_deaths ,
sum(dea.new_deaths) over (partition by dea.location order by dea.location, dea.date) as Rolling_People_Deaths
from [Portfolio Project]..[Covid Deaths] dea
join [Portfolio Project]..[Covid Vaccinations] vac
on dea.location = vac.location 
and dea.date = vac.date 
where dea.continent is not null
--order by 2,3
)

select * ,  (Rolling_People_Deaths/Population)*100 as Rolling_Deaths_Percentage
from PopvsVac





-- Temp Table 

drop table if exists #PercentPopulationDeath
Create table #PercentPopulationDeath
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime ,
Population numeric,
new_deaths numeric,
Rolling_People_Deaths numeric 
) 


Insert into #PercentPopulationDeath

select dea.continent , dea.location , dea.date , dea.population , dea.new_deaths ,
sum(dea.new_deaths) over (partition by dea.location order by dea.location, dea.date) as Rolling_People_Deaths
from [Portfolio Project]..[Covid Deaths] dea
join [Portfolio Project]..[Covid Vaccinations] vac
on dea.location = vac.location 
and dea.date = vac.date 
--where dea.continent is not null
--order by 2,3



select * ,  (Rolling_People_Deaths/Population)*100 as Rolling_Deaths_Percentage
from  #PercentPopulationDeath










-- Creating view to store data for visualization

create view PercentPopulationDeath as 

select dea.continent , dea.location , dea.date , dea.population , dea.new_deaths ,
sum(dea.new_deaths) over (partition by dea.location order by dea.location, dea.date) as Rolling_People_Deaths
from [Portfolio Project]..[Covid Deaths] dea
join [Portfolio Project]..[Covid Vaccinations] vac
on dea.location = vac.location 
and dea.date = vac.date 
where dea.continent is not null
--order by 2,3

select * from PercentPopulationDeath




















































































