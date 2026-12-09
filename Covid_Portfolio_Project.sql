SELECT COUNT(*) FROM covid_deaths;

SELECT COUNT(*) FROM covid_vaccinations;

SELECT *
FROM covid_deaths;

--Select data we are going to be using

select location, date, total_cases, new_cases, total_deaths, population
from covid_deaths cd
order by 1,2;

--Looking at total cases vs total deaths
--likelihood of dying if you get covid in your country
select location, date, total_cases, total_deaths, (cd.total_deaths/cd.total_cases)*100 as death_percentage
from covid_deaths cd
where cd."location" Ilike '%state%'
order by 1,2;

--looking at total cases vs population
select location, date, total_cases, population, (cd.total_cases/population)*100 as case_percentage
from covid_deaths cd
where cd."location" Ilike '%india%'
order by 1,2;

--countries with highest infection rate compared to population
select location, population, max(total_cases) as highest_cases, (max(cd.total_cases/population)*100) as max_case_percentage
from covid_deaths cd
group by location, population
order by 4 desc;

--showing countries with the highest death count per population
select location, max(cd.total_deaths)
from covid_deaths cd
where continent is not null
group by location
order by 2 desc;

--Breaking things down by continent
select continent, max(cd.total_deaths)
from covid_deaths cd
where continent is not null
group by continent
order by 2 desc;

select*from covid_vaccinations cv;

--testing join
select*
from covid_deaths cd 
join covid_vaccinations cv 
on cd."location" = cv."location" 
and cd."date" = cv."date" 

--Looking at total population vs total vaccination
select cd.continent, cd."location" , cd."date" , cv.new_vaccinations, 
sum(cv.new_vaccinations) over(partition by cd."location" order by cd."location", cd.date ) as rolling_ppl_vaccinated
from covid_deaths cd 
join covid_vaccinations cv 
on cd."location" = cv."location" 
and cd."date" = cv."date"
where cd.continent is not null 
order by 2,3;

--Using a cte get 

with cte_PopvsVac(continent, location, date, population, new_vaccination, rolling_ppl_vaccinated) as 
(
	select cd.continent, cd."location" , cd."date" , cd.population, cv.new_vaccinations, 
	sum(cv.new_vaccinations) over(partition by cd."location" order by cd."location", cd.date )
	from covid_deaths cd 
	join covid_vaccinations cv 
	on cd."location" = cv."location" 
	and cd."date" = cv."date"
	where cd.continent is not null 
	order by 2,3
)
select *,(rolling_ppl_vaccinated/population)*100 
from cte_PopvsVac;

--temp tables
drop table if exists PercentPopulationVaccinated;
create temp table PercentPopulationVaccinated
(
	continent varchar(255),
	location varchar(255),
	date date,
	population numeric,
	new_vaccinations numeric,
	rolling_ppl_vaccinated numeric
);

insert into PercentPopulationVaccinated
select cd.continent, cd."location" , cd."date" , cd.population, cv.new_vaccinations, 
	sum(cv.new_vaccinations) over(partition by cd."location" order by cd."location", cd.date )
	from covid_deaths cd 
	join covid_vaccinations cv 
	on cd."location" = cv."location" 
	and cd."date" = cv."date"
	where cd.continent is not null 
	order by 2,3;
	
select *,(rolling_ppl_vaccinated/population)*100 
from PercentPopulationVaccinated;

--Creating View to store for later data visualization
create view PercentPopulationVaccinated as
select cd.continent, cd."location" , cd."date" , cd.population, cv.new_vaccinations, 
	sum(cv.new_vaccinations) over(partition by cd."location" order by cd."location", cd.date )
	from covid_deaths cd 
	join covid_vaccinations cv 
	on cd."location" = cv."location" 
	and cd."date" = cv."date"
	where cd.continent is not null 
	order by 2,3;

