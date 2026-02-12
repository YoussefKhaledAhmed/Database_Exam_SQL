/*********************************************************
 * File name: SQL_Exam_part_2                            *
 * Author: Youssef Khaled                                *
 * Date: 08/02/2026 | dd/mm/yyyy                         *
 * Description: Solving part2 of database exam           *
 *********************************************************/


USE master;
ALTER AUTHORIZATION ON DATABASE::UniversityResearchSystem TO sa;

/* using UniversityResearchSystem DB*/
USE UniversityResearchSystem;

/***********************************************************
 * Question 1: 											   *
 * Write a query to display all researchers along with the *
 * projects they work on. Include researchers who are not  *
 * currently working on any project.					   *
 ***********************************************************/
GO
	SELECT
		R.Id AS researcherId,
		CONCAT(
		ISNULL((R.FirstName + ' '), ' '), 
		ISNULL((R.MiddleName + ' '), ' '),
		ISNULL(R.LastName, ' '))
		 AS researcherFullName,
		ISNULL(P.Title , '**not working on project') AS projectTitle
	FROM Researcher R
	LEFT JOIN WorksOn W
	  ON R.Id = W.ResearcherId
	LEFT JOIN ResearchProject P
	  ON W.ProjectId = P.Id
GO

/*********************************************************************/

/***********************************************************
 * Question 2:											   *
 * List all research projects with their lead researcher's *
 * full name and email. Show only projects 				   *
 * that have at least one grant funding them.			   *
 ***********************************************************/
GO
	-- disctinct here to avoid dublicates if a project 
	-- is funded more than once
	SELECT DISTINCT
		P.Id AS projectId,
		R.Id AS researcherId,
		CONCAT(
		ISNULL((R.FirstName + ' '), ' '), 
		ISNULL((R.MiddleName + ' '), ' '),
		ISNULL(R.LastName, ' '))
		 AS researcherFullName,
		R.Email AS researcherEmail
	FROM ResearchProject P
	INNER JOIN Researcher R
	  ON P.LeaderId = R.Id
	INNER JOIN Funds F
	  ON P.Id = F.ProjectId
GO


/*********************************************************************/

/*******************************************************
 * Question 3: 										   *
 * Write a query to show all possible combinations 	   *
 * of researchers and publications. Then explain 	   *
 * why this might be a bad idea for a production query.* 
 *******************************************************/
-- Explanation:
-- this query generates cartesian product between 
-- Researcher and Publication tables, where this 
-- is a bad idea as it produces meaningless data
-- and can cause severe performance if the tables 
-- are big as if each table is 1000 record, then
-- they will be 1000 * 1000 = 1000,000 record

GO
	SELECT *
	FROM Researcher
	CROSS JOIN Publication
GO

/*********************************************************************/

/*******************************************************
 * Question 4:										   *
 * Display all researchers who supervise others, along *
 * with the names of researchers they supervise. 	   *
 * Include the supervision start date and role. 	   *
 *******************************************************/
GO
	SELECT
		CONCAT(
		ISNULL((SeniorResearcher.FirstName + ' '), ' '), 
		ISNULL((SeniorResearcher.MiddleName + ' '), ' '),
		ISNULL(SeniorResearcher.LastName, ' '))
		 AS SupervisorName,
		CONCAT(
		ISNULL((JuniorResearcher.FirstName + ' '), ' '), 
		ISNULL((JuniorResearcher.MiddleName + ' '), ' '),
		ISNULL(JuniorResearcher.LastName, ' '))
		 AS SupervisedName,
		S.SupervisionStartDate,
		S.Role
	FROM Supervises S
	INNER JOIN Researcher JuniorResearcher
	  ON S.SupervisedId = JuniorResearcher.Id
	INNER JOIN Researcher SeniorResearcher
	  ON S.SupervisorId = SeniorResearcher.Id
GO

/*********************************************************************/


/***************************************************************
 * Question 5:											       *
 * Write a query to find all researchers who have published    *
 * papers but are NOT currently working on any active project. *
 ***************************************************************/
GO
	SELECT 
		CONCAT(
		ISNULL((R.FirstName + ' '), ' '), 
		ISNULL((R.MiddleName + ' '), ' '),
		ISNULL(R.LastName, ' '))
		 AS researcherFullName,
		R.Email AS researcherMail,
		R.DateOfBirth AS researcherDateOfBirth
	FROM Researcher R
	INNER JOIN Publishes P
	  ON R.Id = P.ResearcherId
	WHERE NOT EXISTS(
		SELECT 1
		FROM WorksOn W
		INNER JOIN ResearchProject proj
		  ON W.ProjectId = proj.Id
		WHERE proj.Status = 'Active' AND
		      R.Id = W.ResearcherId
	)
GO



/*********************************************************************/

/*****************************************************************
 * Question 6: 													 *
 * Retrieve the five most-cited publications, ensuring that any  *
 * publications sharing the same citation count as the 			 *
 * fifth-ranked entry are also included.						 *
 *****************************************************************/
GO
	SELECT 
		Id AS PublicationId,
		Title AS PublicationTitle,
		CitationCount,
		PublicationDate,
		CitationRnk AS CitationRank
	FROM (
		SELECT
			Id ,
			Title,
			CitationCount,
			DENSE_RANK() OVER(ORDER BY CitationCount DESC) AS CitationRnk,
			PublicationDate
		FROM Publication
	) AS rankedPublication
	WHERE CitationRnk <= 5
GO

/*********************************************************************/

/**************************************************************
 * Question 7: 												  *
 * Retrieve researchers ordered by last name, displaying the  *
 * second page of results with 10 records per page. 		  *
 **************************************************************/
GO
	DECLARE @RecordsPerPage INT = 10;
	DECLARE @PageNumber INT = 2;
	SELECT 
		CONCAT(
		ISNULL((FirstName + ' '), ' '), 
		ISNULL((MiddleName + ' '), ' '),
		ISNULL(LastName, ' '))
		 AS researcherFullName
	FROM Researcher
	ORDER BY LastName
	OFFSET (@RecordsPerPage * (@PageNumber - 1)) ROWS
	FETCH NEXT @RecordsPerPage ROWS ONLY;
GO

/*********************************************************************/

/********************************************
 * Question 8:								*
 * Compare the results of: 					*
 * SELECT TOP 3 *  							*
 * FROM Researcher 							*
 * ORDER BY LastName  						*
 * Versus -----------------					*
 * SELECT *  								*
 * FROM Researcher  						*
 * ORDER BY LastName  						*
 * OFFSET 0 ROWS FETCH NEXT 3 ROWS ONLY 	*
 * Are they functionally identical? 		*
 * What are the advantages of OFFSET-FETCH 	*
 * over TOP? 								*
 ********************************************/

-- both of them will generate the same result
-- as they will SELECT the first 3 recods 
-- after ordering 
-- the advantages of OFFSET-FETCH over TOP
-- is that by using OFFSET-FETCH we can get
-- the page we want not just the TOP records
-- So, we can skip the records that we need
-- and select the records that we need also 
-- after the ones that we skipped, while using
-- TOP command we can only get the TOP n records
-- if u need records from the middle of the table
-- you can't get them using TOP.
-- there is one more difference: ORDER BY isn't 
-- neccessary when using TOP command, but when 
-- using OFFSET-FETCH it's mandatory

/*********************************************************************/

/*********************************************************
 * Question 9:											 *
 * Assign a unique sequential index to each researcher 	 *
 * within the same building, ordered by date 			 *
 * of birth from oldest to youngest. 					 *
 *********************************************************/
GO
	SELECT
		CONCAT(
		ISNULL((FirstName + ' '), ' '), 
		ISNULL((MiddleName + ' '), ' '),
		ISNULL(LastName, ' '))
		 AS researcherFullName,
		Building,
		DateOfBirth,
		ROW_NUMBER() OVER(
		PARTITION BY Building
		ORDER BY DateOfBirth) AS sequentialIdx
	FROM Researcher
GO

/*********************************************************************/

/***************************************************
 * Question 10:									   *
 * Rank publications within each publication type  *
 * (Journal or Conference) based on their citation *
 * count, and display the publication title, type, *
 * citation count, and rank.					   *
 ***************************************************/
GO
	SELECT
		Title AS PublicationTitle,
		Type AS PublicationType,
		CitationCount,
		DENSE_RANK() OVER(
			PARTITION BY Type 
			ORDER BY CitationCount DESC
			) AS PublicationRank
	FROM Publication
GO

/*********************************************************************/

/**************************************************
 * Question 11:									  *
 * Rank research projects by their budget within  *
 * each status category, then explain how ranking *
 * with gaps differs from ranking without gaps.   *
 **************************************************/
GO
	SELECT 
		Id AS ProjectId,
		Title AS ProjectTitle,
		Budget,
		Status,
		RANK() OVER(
			PARTITION BY Status
			ORDER BY Budget DESC) AS ProjectRank
	FROM ResearchProject
GO

-- here rank with gap which is RANK() function
-- won't bahave in a different way from the 
-- rank without gap which is DENSE_RANK() as
-- there is no repeated budgets
-- but in general the difference is as follows:
-- lets consider the following example:
-------------------------------------------------
-- Researcher |	Citations|	RANK()|	DENSE_RANK()|
-- Dr. Smith  |	100	     |  1	  | 1			|
-- Dr. Jones  |	90	     |  2	  | 2			|
-- Dr. Brown  |	90	     |  2	  | 2			|
-- Dr. Taylor | 80	     |  4	  | 3			|
-------------------------------------------------
-- here in this example
-- when using RANK() Citation 100 took rank 1
-- the 2 90s took 2 then the 80 took 4 as there 
-- are 3 records before it 1 then 2 which is 2 
-- then another 2 whihc is 3 then as the Citation 
-- value differes it will take another rank but with 
-- gap, while in DENSE_RANK no gaps.


/*********************************************************************/

/****************************************************
 * Question 12: 									*
 * Divide researchers into four equal groups based 	*
 * on the number of publications they have 			*
 * authored, and display each researcher’s 			*
 * ID, name, publication count, and group number.	*
 ****************************************************/
GO
	WITH PublicationCount AS(
		SELECT 
			R.Id AS ResearcherId,
			CONCAT(
			ISNULL((R.FirstName + ' '), ' '), 
			ISNULL((R.MiddleName + ' '), ' '),
			ISNULL(R.LastName, ' '))
			 AS researcherFullName,
			COUNT(P.PublicationId) AS PublicationCount
		FROM Researcher R
		INNER JOIN Publishes P
		  ON R.Id = P.ResearcherId
		GROUP BY R.Id,R.FirstName, R.MiddleName, R.LastName
	)

	SELECT
		ResearcherId,
		researcherFullName,
		PublicationCount,
		NTILE(4) OVER(ORDER BY PublicationCount DESC) AS groupNum
	FROM PublicationCount
GO


/*********************************************************************/

/*********************************************************
 * Question 13:											 *
 * Explain the logical execution order of the following  *
 * query clauses: SELECT, FROM, WHERE, 					 *
 * GROUP BY, HAVING, ORDER BY, TOP/OFFSET-FETCH.		 *
 *********************************************************/

---------------------------------------------------------------------
--  order |  Clause	      | Purpose                                 |
--------------------------------------------------------------------|
--  1	  |  FROM	      | Gather the raw data.					|
--  2	  |  WHERE	      | Filter the raw rows.					|
--  3	  |  GROUP BY	  | Aggregate rows into groups.				|
--  4	  |  HAVING	      | Filter the aggregated groups.			|
--  5	  |  SELECT	      | Choose columns & calculate expressions.	|
--  6	  |  ORDER BY	  | Sort the final result.					|
--  7	  |  OFFSET / TOP | Limit the number of rows displayed.	    |
---------------------------------------------------------------------

/*********************************************************************/

/*************************************************
 * Question 14:									 *
 * Given this query, explain why it produces an  *
 * error and how to fix it: 					 *
 * SELECT ResearcherId, COUNT(*) as ProjectCount *
 * FROM WorksOn  								 *
 * WHERE ProjectCount > 2 GROUP BY ResearcherId  *
 *************************************************/
-- the error is that there is ProjectCount used
-- in WHERE clause where it's an alias for aggregate
-- function, However WHERE clause is before execting
-- the aggregate function in the execution order
-- So, tipically WHERE clause should be executed before
-- COUNT()

-- the following is one of the possible fixes
GO
	SELECT
		ResearcherId,
		ProjectCount
	FROM (
		SELECT 
			ResearcherId, 
			COUNT(*) as ProjectCount 
		FROM WorksOn  
		GROUP BY ResearcherId
	) AS Result
	WHERE ProjectCount > 2
GO

-- the other possible fix
GO
	SELECT 
		ResearcherId, 
		COUNT(*) as ProjectCount 
	FROM WorksOn  
	GROUP BY ResearcherId
	HAVING COUNT(*) > 2
GO

/*********************************************************************/

/********************************************************
 * Question 15:											*
 * Write a query to display each researcher's 			*
 * full name (FirstName + MiddleName + LastName) as 	*
 * a single column, their email in lowercase, and their *
 * age in years. 										*
 ********************************************************/
GO
	SELECT
		Id,
		CONCAT(
		ISNULL((FirstName + ' '), ' '), 
		ISNULL((MiddleName + ' '), ' '),
		ISNULL(LastName, ' '))
		 AS researcherFullName,
		LOWER(Email) AS Email,
		DateOfBirth,
		DATEDIFF(YEAR , DateOfBirth , GETDATE()) AS AgeInYears
	FROM Researcher
GO

/*********************************************************************/

/**********************************************************
 * Question 16:											  *
 * For each research project, calculate the 			  *
 * duration in days between StartDate and EndDate 		  *
 * (or current date if EndDate is NULL). 				  *
 * Also show the month and year when the project started. *
 **********************************************************/
GO
	SELECT
		StartDate,
		EndDate,
		DATEDIFF(DAY , StartDate , ISNULL(EndDate , GETDATE())) AS durationInDays,
		DATENAME(MONTH , StartDate) AS StartMonthName,
		YEAR(StartDate) AS StartYear
	FROM ResearchProject
GO

/*********************************************************************/

/***************************************************
 * Question 17:									   *
 * Write a query to find all researchers whose 	   *
 * email domain (part after @) is 'university.edu'.* 
 ***************************************************/
GO
	SELECT
		Id AS ResearcherId,
		CONCAT(
		ISNULL((FirstName + ' '), ' '), 
		ISNULL((MiddleName + ' '), ' '),
		ISNULL(LastName, ' '))
		 AS researcherFullName,
		LOWER(Email) AS Email
	FROM Researcher
	WHERE Email LIKE '%@university.edu'
GO

/*********************************************************************/

/*****************************************************
 * Question 18:										 *
 * Display researcher details, substituting 'N/A' 	 *
 * wherever the MiddleName or RoomNumber is missing. *
 *****************************************************/
GO
	SELECT
		Id AS ResearcherId,
		CONCAT(
			ISNULL((FirstName + ' '), ' '), 
			ISNULL((MiddleName + ' '), ' N/A '),
			ISNULL(LastName, ' ')) AS researcherFullName,
		ISNULL(RoomNumber , 'N/A') As RoomNumber
	FROM Researcher
GO

/*********************************************************************/

/*******************************************************
 * Question 19: 									   *
 * Write a query to classify projects into categories  *
 * based on their budget: 'Small' for budgets 		   *
 * under 50,000, 'Medium' for budgets between 50,000   *
 * and 150,000, and 'Large' for budgets 			   *
 * exceeding 150,000. 								   *
 *******************************************************/
GO
	SELECT
		Id AS ProjectId,
		Title AS ProjectTitle,
		Budget,
		(
		CASE 
			WHEN Budget < 50000 THEN 'Small'
			WHEN (Budget >= 50000 AND Budget <= 150000) THEN 'Medium'
			WHEN (Budget > 150000) THEN 'Large'
		END
		) AS ProjectCategory
	FROM ResearchProject 
GO

/*********************************************************************/

/**************************************************
 * Question 20:									  *
 * Calculate the total budget managed by each 	  *
 * researcher who leads one or more projects, and *
 * display their full name alongside this total.  *
 **************************************************/
GO
	SELECT
		Result.researcherId,
		CONCAT(
		ISNULL((R.FirstName + ' '), ' '), 
		ISNULL((R.MiddleName + ' '), ' '),
		ISNULL(R.LastName, ' '))
		 AS researcherFullName,
		Result.TotalBudget
	FROM (
		SELECT
			R.Id AS researcherId,
			SUM(RP.Budget) AS TotalBudget
		FROM Researcher R
		INNER JOIN ResearchProject RP
		  ON R.Id = RP.LeaderId
		GROUP BY R.Id
	) AS Result
	INNER JOIN Researcher R
	  ON R.Id = Result.researcherId
GO


/*********************************************************************/

/********************************************************
 * Question 21:											*
 * Display the number of researchers in each building, 	*
 * but only for buildings that have more than 3 		*
 * researchers.											*
 ********************************************************/
GO
	SELECT
		Building,
		COUNT(Id) AS ResearcherCount
	FROM Researcher
	GROUP BY Building
	HAVING COUNT(Id) > 3
GO

/*********************************************************************/

/*****************************************************
 * Question 22: 									 *
 * For each publication type, calculate the average  *
 * citation count, total citations, and number of 	 *
 * publications. Filter to show only types with an 	 *
 * average citation count above 50.					 *
 *****************************************************/
GO
	SELECT 
		Type AS PublicationType,
		AVG(CitationCount) AS averageCitationCount,
		SUM(CitationCount) AS TotalCitationCount,
		COUNT(Id) AS PublicationCount
	FROM Publication
	GROUP BY Type
	HAVING AVG(CitationCount) > 50
GO

/*********************************************************************/

/******************************************************
 * Question 23:										  *
 * Find researchers who work on more than 2 projects  *
 * and have a total weekly hour commitment 			  *
 * exceeding 60 hours. Show ResearcherId, 			  *
 * project count, and total hours.					  *
 ******************************************************/
GO
	SELECT
		R.Id AS ResearcherId,
		COUNT(W.ProjectId) AS ProjectCount,
		SUM(W.HoursPerWeek) AS TotalHours
	FROM Researcher R
	INNER JOIN WorksOn W
	  ON R.Id = W.ResearcherId
	GROUP BY R.Id
	HAVING COUNT(W.ProjectId) > 2
		   AND
		   SUM(W.HoursPerWeek) > 60
GO

/*********************************************************************/

/********************************************************
 * Question 24:											*
 * Write a query using a subquery to find all projects 	*
 * that have a budget greater than the average 			*
 * budget of all projects.								*
 ********************************************************/
GO
	SELECT
		Id AS ProjectId,
		Title AS ProjectTitle,
		Status AS ProjectStatus,
		Budget AS ProjectBudjet
	FROM ResearchProject
	WHERE Budget > (
		SELECT
			AVG(Budget)
		FROM ResearchProject
	)
GO

/*********************************************************************/

/***************************************************
 * Question 25:									   *
 * Write a query using a subquery to find 		   *
 * researchers who have more publications than the *
 * average number of publications for researchers  *
 * in the same building.						   *
 ***************************************************/
GO	
	SELECT
		R1.Id AS researcherId,
		CONCAT(
		ISNULL((R1.FirstName + ' '), ' '), 
		ISNULL((R1.MiddleName + ' '), ' '),
		ISNULL(R1.LastName, ' '))
		 AS researcherFullName,
		R1.Building,
		COUNT(P1.PublicationId) AS PublicationCount
	FROM Researcher R1
	INNER JOIN Publishes P1
	  ON R1.Id = P1.ResearcherId
	GROUP BY R1.Id, R1.FirstName, R1.MiddleName, R1.LastName, R1.Building
	HAVING COUNT(P1.PublicationId) > 
	(
		SELECT
			AVG(PublicationCountPerBuidlding) AS AvgPublicationCount
		FROM 
		(
			SELECT
				COUNT(P.PublicationId) AS PublicationCountPerBuidlding
			FROM Researcher R
			INNER JOIN Publishes P
			  ON P.ResearcherId = R.Id
			WHERE R1.Building = R.Building
			GROUP BY R.Id
		) AS PublicationCount	
	)
GO

/*********************************************************************/

/******************************************************
 * Question 26:										  *
 * Write a query using EXISTS to find all researchers *
 * who supervise at least one other researcher.		  *
 ******************************************************/
GO
	SELECT
		R.Id AS researcherId,
		CONCAT(
		ISNULL((R.FirstName + ' '), ' '), 
		ISNULL((R.MiddleName + ' '), ' '),
		ISNULL(R.LastName, ' '))
		 AS researcherFullName
	FROM Researcher R
	WHERE EXISTS (
		SELECT 1 FROM Supervises WHERE R.Id = SupervisorId
	)
GO

/*********************************************************************/

/*****************************************************
 * Question 27:										 *
 * Use a subquery to display each project along with *
 * the total number of researchers working on it. 	 *
 *****************************************************/
GO
	SELECT
		RP.Id AS ProjectId,
		RP.Title AS ProjectName,
		RP.Status AS ProjectStatus,
		RP.StartDate AS ProjectStartDate,
		(
			SELECT
				COUNT(W.ResearcherId)
			FROM WorksOn W
			WHERE RP.Id = W.ProjectId
		) AS ResearcherCount
	FROM ResearchProject RP
GO

-- another solution without subquery
GO
	SELECT
		RP.Id AS ProjectId,
		RP.Title AS ProjectName,
		RP.Status AS ProjectStatus,
		RP.StartDate AS ProjectStartDate,
		COUNT(W.ResearcherId) AS ResearcherCount
	FROM WorksOn W
	INNER JOIN ResearchProject RP
	  ON W.ProjectId = RP.Id
	GROUP BY RP.Id ,RP.Title,RP.Status,RP.StartDate
GO

/*********************************************************************/

/***************************************************
 * Question 28:									   *
 * Write a query to find the second highest budget *
 * among all research projects (Do not use 		   *
 * OFFSET-FETCH or ranking functions). 			   *
 ***************************************************/
GO
	SELECT TOP 1
		Id AS ProjectId,
		Title AS ProjectTitle,
		Budget AS ProjectBudget
	FROM ResearchProject
	WHERE Budget < (
		SELECT MAX(Budget)
		FROM ResearchProject
	)
	ORDER BY Budget DESC
GO

/*********************************************************************/

/***********************************************
 * Question 29: 							   *
 * Combine the list of all researcher emails   *
 * and all grant funding agency names into a   *
 * single list labeled "Contact Information".  *
 ***********************************************/
GO
	SELECT Email AS 'Contact Information' FROM Researcher
	UNION
	SELECT FundingAgency FROM Grants
GO

/*********************************************************************/

/**********************************************
 * Question 30: 							  *
 * Identify researchers involved in projects  *
 * who have not authored any publications. 	  *
 **********************************************/
GO
	SELECT
		CONCAT(
		ISNULL((R.FirstName + ' '), ' '), 
		ISNULL((R.MiddleName + ' '), ' '),
		ISNULL(R.LastName, ' '))
		 AS researcherFullName
	FROM Researcher R
	INNER JOIN WorksOn W
	  ON R.Id = W.ResearcherId
	EXCEPT
	SELECT
		AuthorName
	FROM PublicationAuthor
GO

/*********************************************************************/

/************************************************
 * Question 31:									*
 * Find researchers who supervise others 		*
 * and also lead one or more research projects.	*
 ************************************************/
GO
	SELECT
		R.Id AS researcherId,
		CONCAT(
		ISNULL((R.FirstName + ' '), ' '), 
		ISNULL((R.MiddleName + ' '), ' '),
		ISNULL(R.LastName, ' '))
		 AS researcherFullName
	FROM Researcher R
	INNER JOIN Supervises S
	  ON R.Id = S.SupervisorId

	INTERSECT

	SELECT DISTINCT
		R.Id AS researcherId,
		CONCAT(
		ISNULL((R.FirstName + ' '), ' '), 
		ISNULL((R.MiddleName + ' '), ' '),
		ISNULL(R.LastName, ' '))
		 AS researcherFullName
	FROM Researcher R
	INNER JOIN ResearchProject RP
	  ON R.Id = RP.LeaderId
GO

/*********************************************************************/

/****************************************************
 * Question 32:										*
 * Write a CTE to calculate the total hours 		*
 * per week for each researcher across all 			*
 * their projects, then use it to find 				*
 * researchers working more than 40 hours per week. *
 ****************************************************/
GO
	WITH TotalHours AS
	(
		SELECT
			ResearcherId,
			SUM(HoursPerWeek) AS TotalHoursPerWeek
		FROM WorksOn
		GROUP BY ResearcherId
	)

	SELECT 
		R.Id AS researcherId,
		CONCAT(
		ISNULL((R.FirstName + ' '), ' '), 
		ISNULL((R.MiddleName + ' '), ' '),
		ISNULL(R.LastName, ' '))
		 AS researcherFullName,
		TH.TotalHoursPerWeek AS TotalHoursPerWeek
	FROM TotalHours TH
	INNER JOIN Researcher R
	  ON TH.ResearcherId = R.Id
	WHERE TH.TotalHoursPerWeek > 40
GO

/*********************************************************************/

/******************************************************
 * Question 33:										  *
 * Write a query using multiple CTEs: one to get 	  *
 * the total budget per researcher (who leads 		  *
 * projects), another to get their publication count, *
 * then join them to show researchers with 			  *
 * budget > 100000 AND at least 3 publications. 	  *
 ******************************************************/
GO
	WITH
		TotalBudgetCte AS
		(
			SELECT 
				LeaderId,
				SUM(Budget) AS TotalBudgetPerLeader
			FROM ResearchProject
			GROUP BY LeaderId
		),
		PublicationCountCte AS
		(
			SELECT
				ResearcherId,
				COUNT(PublicationId) AS PublicationCount
			FROM Publishes
			GROUP BY ResearcherId
		)
	SELECT
		TBC.LeaderId AS ResearcherId,
		TBC.TotalBudgetPerLeader,
		PCC.PublicationCount
	FROM TotalBudgetCte TBC
	INNER JOIN PublicationCountCte PCC
	  ON TBC.LeaderId = PCC.ResearcherId
	WHERE TBC.TotalBudgetPerLeader > 100000
		  AND
		  PCC.PublicationCount >= 3
GO

/*********************************************************************/

/****************************************************
 * Question 34:										*
 * Write a reusable function that takes a ProjectId *
 * and returns how many days the project has 		*
 * been active, calculating from the start date to 	*
 * either the end date or today if the project is 	*
 * ongoing.											*
 ****************************************************/
GO

	CREATE OR ALTER FUNCTION NumberOfDays (@ProjectId VARCHAR(10))
	RETURNS INT
	AS
	BEGIN
		RETURN (
			SELECT
				DATEDIFF(DAY , StartDate , ISNULL(EndDate, GETDATE()))
			FROM ResearchProject 
			WHERE Id = @ProjectId
		)
	END;

GO
-- Testing the function
SELECT
	Id AS ProjectId,
	Title AS ProjectTitle,
	dbo.NumberOfDays(Id) AS NumberOfDays
FROM ResearchProject

/*********************************************************************/

/********************************************************
 * Question 35: 										*
 * Write a reusable function that takes a ResearcherId 	*
 * and returns all projects they are involved in, 		*
 * showing the project title, their role, and 			*
 * hours worked per week.								*
 ********************************************************/
GO
	CREATE OR ALTER FUNCTION ListProjectsPerResearcher(@ResearcherId VARCHAR(10))
	RETURNS TABLE
	AS
		RETURN(
			SELECT
				W.ResearcherId,
				RP.Title AS ProjectTitle,
				W.Role AS ResearcherRole,
				W.HoursPerWeek
			FROM WorksOn W
			INNER JOIN ResearchProject RP
			  ON W.ProjectId = RP.Id
			WHERE W.ResearcherId = @ResearcherId
		)
GO

-- Testing the function
SELECT * FROM dbo.ListProjectsPerResearcher('R001')


/*********************************************************************/

/*************************************************************
 * Question 36:												 *
 * Write a function that takes a ResearcherId 				 *
 * and returns a table containing the total number of 		 *
 * projects, total publications, total hours worked per week,* 
 * and average citations per publication for that researcher.* 
 * Also, explain the scenarios where a multi-statement 		 *
 * table-valued function is preferred over 					 *
 * an inline table-valued function. 						 *
 *************************************************************/
GO
	CREATE OR ALTER FUNCTION ResearcherStats(@ResearcherId VARCHAR(10))
	RETURNS @Result TABLE
	(
		TotalProjectsNumber INT,
		TotalPublications INT,
		TotalHoursPerWeek INT,
		AvgCitationPerPublication FLOAT
	)
	AS
	BEGIN
		INSERT INTO @Result
		SELECT
			(SELECT COUNT(ProjectId) FROM WorksOn WHERE ResearcherId = @ResearcherId) AS TotalProjectsNumber,
			(SELECT COUNT(PublicationId) FROM Publishes WHERE ResearcherId = @ResearcherId) AS TotalPublications,
			(SELECT SUM(HoursPerWeek) FROM WorksOn WHERE ResearcherId = @ResearcherId) AS TotalHoursPerWeek,
			(SELECT AVG(CAST(Pub.CitationCount AS FLOAT)) 
			 FROM Publishes P
			 INNER JOIN Publication Pub 
			   ON P.PublicationId = Pub.Id
			 WHERE P.ResearcherId = @ResearcherId) AS AvgCitationPerPublication
		RETURN;
	END
GO

-- Testing the function
SELECT * FROM ResearcherStats('R001');

/*********************************************************************/

/*************************************************************
 * Question 37:												 *
 * Create a non-clustered index on the ResearchProject table *
 * to improve queries that search by Status and StartDate.   *
 *************************************************************/
GO
	CREATE NONCLUSTERED INDEX IX_ResearchProject_Status_StartDate
	ON ResearchProject (Status, StartDate)
GO

/*********************************************************************/

/********************************************************
 * Question 38:											*
 * Explain the difference between a clustered 			*
 * and non-clustered index. How many clustered 			*
 * indexes can a table have? What happens to 			*
 * existing indexes when you create a clustered index?	*
 ********************************************************/

-- Clustered index: Sorts and stores the table data physically
--                  based on the key, i.e., the table will be
--                  restructured based on the key in B+tree 
--                  datastructure format.
-- Non-clustered index: separate structure with pointers to the
--                      row data, i.e., the separate stucture
--                      will contain the data that is indexed
--                      with pointers to the record where they
--                      are comming from.
-----------------------------------------------------------------
-- No. of clustered index: only one per table
-- No. of non-clustered index: many per table (but not recommended
--                             to create too many as each non-clustered
--                             index mean new separate datastructure
--                             containing the data to be index with 
--                             the pointers)
-----------------------------------------------------------------
-- What happens to existing indexes when you create a clustered index?
-- when creating a clustered index on a table that has non-clustered 
-- indexes a significant reorganization happens:
-- 1. physical reordring the table as every row will be resorted to match
--    the clustered key
-- 2. rebuilding the non-clustered index as the non-clustered index uses
--    pointers to tables records, so, since the clustered index is built
--    the non-clustered index must be rebuilt to use the new clustered 
--    index key as there pointer instead of the original pointer

/*********************************************************************/

/*********************************************************************
 * Question 39: 													 *
 * You have a query that frequently searches for researchers 		 *
 * by Email and retrieves their FirstName and LastName. 			 *
 * Write a covering index that would make this query more efficient. *
 * Explain what a covering index is and why it improves performance. *
 *********************************************************************/
GO
	CREATE NONCLUSTERED INDEX IX_Researcher_Email_FirstName_LastName
	ON Researcher (Email)
	INCLUDE (FirstName , LastName)
GO

-- Explanation:
-- this is a non-clustered index on Researchers table where the 
-- key is Email column this is the one used to be create the 
-- index, where the index structure will be created according to
-- Email column, and it's leafs will contain Email, FirstName, LastName
-- as FirstName and LastName is INCLUEDED

/*********************************************************************/

/****************************************************************
 * Question 40:													*
 * Create a view named ActiveProjectSummary that 				*
 * shows project title, leader name, number of team 			*
 * members, total hours per week allocated, and total budget.. 	*
 ****************************************************************/
GO
	CREATE OR ALTER VIEW V_ActiveProjectSummary
	AS
		SELECT
			RP.Title AS projectTitle,
			CONCAT(
			ISNULL((R.FirstName + ' '), ' '), 
			ISNULL((R.MiddleName + ' '), ' '),
			ISNULL(R.LastName, ' '))
			 AS leaderFullName,
			COUNT(W.ResearcherId) AS NumberOfTeamMembers,
			SUM(W.HoursPerWeek) AS TotalHoursPerWeek,
			MAX(RP.Budget) AS TotalBudget
		FROM ResearchProject RP
		INNER JOIN Researcher R
		  ON RP.LeaderId = R.Id
		INNER JOIN WorksOn W
		  ON RP.Id = W.ProjectId
		GROUP BY RP.Id, RP.Title, R.FirstName, R.MiddleName, R.LastName
GO

-- Testing the view:
SELECT * FROM V_ActiveProjectSummary

/*********************************************************************/

/************************************************************
 * Question 41:										    	*
 * Create an indexed view named ResearcherPublicationStats  *
 * that shows ResearcherId, researcher full name, and       *
 * total number of publications. Include the necessary.     * 
 ************************************************************/
GO
	CREATE OR ALTER VIEW dbo.V_ResearcherPublicationStats
	WITH SCHEMABINDING
	AS
		SELECT
			R.Id AS ResearcherId,
			R.FirstName,
			R.MiddleName,
			R.LastName,
			COUNT_BIG(*) AS TotalNumberOfPublication
		FROM dbo.Researcher R
		INNER JOIN dbo.Publishes P
		  ON R.Id = P.ResearcherId
		GROUP BY R.Id, R.FirstName, R.MiddleName, R.LastName
GO

-- Create index
CREATE UNIQUE CLUSTERED INDEX IX_V_ResearcherPublicationStats_ResearcherId
ON dbo.V_ResearcherPublicationStats (ResearcherId);


-- Selecting from the VIEW
SELECT ResearcherId, 
       CONCAT(FirstName, ' ', MiddleName, ' ', LastName) AS FullName, 
       TotalNumberOfPublication
FROM V_ResearcherPublicationStats;


/*********************************************************************/

/*******************************************************
 * Question 42:										   *
 * Explain the requirements and restrictions for 	   *
 * creating an indexed view. What are the performance  *
 * benefits? When would you choose an indexed view 	   *
 * over a regular view or a table?					   *
 *******************************************************/

-------------------
-- INDEXED VIEWS: |
-------------------

-- REQUIREMENTS:
-- • WITH SCHEMABINDING
-- • Two-part names (dbo.TableName)
-- • Deterministic functions only
-- • Use COUNT_BIG (not COUNT)
-- • UNIQUE CLUSTERED INDEX required

-- RESTRICTIONS:
-- • No window functions (DENSE_RANK, ROW_NUMBER)
-- • No STRING_AGG or string functions
-- • No LEFT/RIGHT JOIN (must use INNER JOIN)
-- • No UNION, DISTINCT, TOP

-- PERFORMANCE BENEFITS:
-- • Pre-computed results = very fast reads
-- • No aggregation computation needed
-- • Reduces CPU usage significantly

-- WHEN TO USE:
-- • Data changes infrequently (daily/weekly)
-- • Heavy read queries (100s per day)
-- • Complex aggregations
--
-- WHEN NOT TO USE:
-- • Data changes frequently
-- • Need window functions or LEFT JOIN
-- • Need query flexibility/parameters

/*********************************************************************/

/*************************************************************
 * Question 43:												 *
 * Create a stored procedure named AddResearcherToProject 	 *
 * that accepts ResearcherId, ProjectId, JoinDate, Role, 	 *
 * and HoursPerWeek as parameters. The procedure should:	 *
 * ● Validate that both researcher and project exist 		 *
 * ● Check that the researcher isn't already on the project  *
 * ● Insert the record into WorksOn 						 *
 * ● Return 0 for success, -1 for errors 					 *
 *************************************************************/
GO
	CREATE OR ALTER PROC AddResearcherToProject
						 @ResearcherId VARCHAR(10),
						 @ProjectId VARCHAR(10),
						 @JoinDate DATETIME,
						 @Role VARCHAR(50),
						 @HoursPerWeek INT,
						 @Status INT OUTPUT
	AS
	BEGIN
		-- TRY block
		BEGIN TRY
			-- 1. Validate that both researcher and project exist
			IF NOT EXISTS(SELECT 1 FROM Researcher WHERE Id = @ResearcherId) OR
			   NOT EXISTS(SELECT 1 FROM ResearchProject WHERE Id = @ProjectId)
			BEGIN
				;THROW 50001 , 'invalid researcherId or projectId', 1
			END

			-- 2. Check that the researcher isn't already on the project
			IF NOT EXISTS( SELECT 1 FROM WorksOn 
			               WHERE ResearcherId = @ResearcherId AND 
						   ProjectId = @ProjectId)
			BEGIN
				BEGIN TRY
					INSERT INTO WorksOn(ResearcherId, ProjectId, JoinDate, Role, HoursPerWeek)
					VALUES (@ResearcherId, @ProjectId, GETDATE() , @Role, @HoursPerWeek)
				END TRY

				BEGIN CATCH
					;THROW 50002, 'Insert operation failed', 1
				END CATCH
			END

			SET @Status = 0

		END TRY

		-- CATCH block
		BEGIN CATCH
			SET @Status = -1
			
			-- printing some info about the error
			SELECT ERROR_NUMBER(),
				   ERROR_MESSAGE(),
				   ERROR_SEVERITY()
			
			-- Throw exception
			;THROW
		END CATCH
	END
GO

-- Testing the procedure


/*********************************************************************/

/*********************************************************
 * Question 44:											 *
 * Create a stored procedure named UpdateProjectStatus 	 *
 * that accepts a ProjectId and changes its status from  *
 * 'Pending' to 'Active', but only if the project has 	 *
 * at least one researcher assigned and at least one 	 *
 * funding source. Use appropriate error handling.		 *
 *********************************************************/
GO
	CREATE OR ALTER PROC UpdateProjectStatus
						 @ProjectId VARCHAR(10)
	AS
	BEGIN
		BEGIN TRY

			-- Check project exists
			IF NOT EXISTS (
				SELECT 1 
				FROM ResearchProject 
				WHERE Id = @ProjectId
			)
			BEGIN
				;THROW 50001, 'Project does not exist.', 1;
			END

			-- Check current status is Pending
			IF NOT EXISTS (
				SELECT 1
				FROM ResearchProject
				WHERE Id = @ProjectId
				  AND Status = 'Pending'
			)
			BEGIN
				;THROW 50002, 'Project is not in Pending status.', 1;
			END

			-- Check researcher and funding exist
			IF NOT EXISTS (
				SELECT 1 FROM WorksOn WHERE ProjectId = @ProjectId
			)
			OR NOT EXISTS (
				SELECT 1 FROM Funds WHERE ProjectId = @ProjectId
			)
			BEGIN
				;THROW 50003, 
				'Project must have at least one researcher and one funding source.', 
				1;
			END

			-- Perform update
			UPDATE ResearchProject
			SET Status = 'Active'
			WHERE Id = @ProjectId
			  AND Status = 'Pending';

		END TRY

		BEGIN CATCH
			SELECT 
				ERROR_NUMBER() AS ErrorNumber,
				ERROR_MESSAGE() AS ErrorMessage,
				ERROR_SEVERITY() AS ErrorSeverity

			;THROW
		END CATCH
	END
GO

/*********************************************************************/

/****************************************************
 * Question 45:										*
 * Write a stored procedure with OUTPUT parameters 	*
 * that accepts a ResearcherId and returns the 		*
 * total number of projects they work on, their 	*
 * total publications, and their total weekly hours *
 * across all projects. 							*
 ****************************************************/
GO
	CREATE OR ALTER PROC ResearcherStatus
						 @ResearcherId VARCHAR(10),
						 @TotalNumOfProjects INT OUTPUT,
						 @TotalPublications INT OUTPUT,
						 @TotalWeeklyHrs INT OUTPUT
	AS
	BEGIN
		
		-- 1. Total number of projects
		SELECT
			@TotalNumOfProjects = COUNT(*),
			@TotalWeeklyHrs = ISNULL(SUM(HoursPerWeek), 0)
		FROM WorksOn
		WHERE ResearcherId = @ResearcherId
		GROUP BY ResearcherId

		-- 2. Total publications
		SELECT
			@TotalPublications = COUNT(*)
		FROM Publishes
		WHERE ResearcherId = @ResearcherId

	END
GO

-- Testing the procedure
DECLARE @ProjCount INT, @PubCount INT, @Hours INT;

EXEC ResearcherStatus 
    @ResearcherId = 'R001', 
    @TotalNumOfProjects = @ProjCount OUTPUT, 
    @TotalPublications = @PubCount OUTPUT, 
    @TotalWeeklyHrs = @Hours OUTPUT;

SELECT @ProjCount AS Projects, @PubCount AS Publications, @Hours AS Hours;


/*********************************************************************/

/*******************************************************
 * Question 46: 									   *
 * Create an AFTER INSERT trigger on the WorksOn 	   *
 * table that prevents a researcher from being 		   *
 * assigned to more than 5 projects. If the insertion  *
 * would exceed this limit, rollback the 			   *
 * transaction and raise an error. 					   *
 *******************************************************/
GO
	CREATE OR ALTER TRIGGER TR_WorksOn_PreventExceedProjectLimit
	ON dbo.WorksOn
	AFTER INSERT
	AS
	BEGIN
		SET NOCOUNT ON;
	
		-- Check if any researcher now has more than 5 projects
		IF EXISTS (
			SELECT 1
			FROM inserted i
			INNER JOIN dbo.WorksOn W
				ON i.ResearcherId = W.ResearcherId
			GROUP BY W.ResearcherId
			HAVING COUNT(DISTINCT W.ProjectId) > 5
		)
		BEGIN
			-- Raise error and rollback transaction
			RAISERROR('Error: A researcher cannot be assigned to more than 5 projects.', 16, 1);
			ROLLBACK TRANSACTION;
			RETURN;
		END
	END
GO

/*********************************************************************/

/***************************************************************
 * Question 47: 											   *
 * Create a trigger on the ResearchProject table that 		   *
 * automatically updates the Status to 'Completed' 			   *
 * when an EndDate is set to a date in the past. Should 	   *
 * this be an AFTER or INSTEAD OF trigger? Explain your choice.* 
 ***************************************************************/
GO
	CREATE OR ALTER TRIGGER TR_ResearchProject_UpdateStatusOnEndDate
	ON ResearchProject
	AFTER UPDATE
	AS
	BEGIN
		SET NOCOUNT ON;
	
		-- Update Status to 'Completed' for projects with EndDate in the past
		UPDATE dbo.ResearchProject
		SET Status = 'Completed'
		WHERE Id IN (
			SELECT Id
			FROM inserted
			WHERE EndDate < CAST(GETDATE() AS DATE)
			  AND Status != 'Completed'  -- Avoid redundant updates
		);
	END
GO

/*********************************************************************/

/*******************************************
 * Question 48:							   *
 * Create an audit trigger that logs all   *
 * updates to the Grants table. Create an  *
 * appropriate audit table to store: 	   *
 * GrantId, OldAmount, NewAmount, 		   *
 * ModifiedBy (SYSTEM_USER), ModifiedDate. * 
 *******************************************/
CREATE TABLE GrantsAudit
(
    AuditId INT IDENTITY(1,1) PRIMARY KEY,
    GrantId VARCHAR(10),
    OldAmount DECIMAL(18,2),
    NewAmount DECIMAL(18,2),
    ModifiedBy SYSNAME,
    ModifiedDate DATETIME DEFAULT GETDATE()
);

GO
	CREATE TRIGGER trg_Grants_Update_Audit
	ON Grants
	AFTER UPDATE
	AS
	BEGIN
		SET NOCOUNT ON;

		INSERT INTO GrantsAudit( GrantId,
								 OldAmount,
								 NewAmount,
								 ModifiedBy,
								 ModifiedDate
							   )
		SELECT
			d.Id AS GrantId,
			d.Amount AS OldAmount,
			i.Amount AS NewAmount,
			SYSTEM_USER,
			GETDATE()
		FROM deleted d
		INNER JOIN inserted i
			ON d.Id = i.Id;
	END;
GO


/*********************************************************************/

/******************************************************
 * Question 49:										  *
 * Write a transaction that: 						  *
 * 1. Creates a new research project 				  *
 * 2. Assigns the project leader to work on it 		  *
 * 3. Allocates a grant to fund it 					  *
 * Include proper error handling with TRY-CATCH and   *
 * ROLLBACK if any step fails. 						  *
 ******************************************************/
GO
	CREATE OR ALTER PROC CreateProjectWithFunding
						 @ProjectId VARCHAR(10),
						 @Title VARCHAR(100),
						 @LeaderId VARCHAR(10),
						 @Budget DECIMAL(18,2),
						 @FundingGrant VARCHAR(50)
	AS
	BEGIN
		SET NOCOUNT ON;

		BEGIN TRY
			BEGIN TRANSACTION;

			-------------------------------------
			-- 1️. Insert Project
			-------------------------------------
			INSERT INTO ResearchProject(Id,Title,Status,StartDate,LeaderId,Budget)
			VALUES(@ProjectId, @Title, 'Pending', GETDATE(), @LeaderId, @Budget);

			-------------------------------------
			-- 2️. Assign Leader
			-------------------------------------
			INSERT INTO WorksOn(ResearcherId, ProjectId, Role, HoursPerWeek)
			VALUES (@LeaderId, @ProjectId, 'Lead Investigator', 40);

			-------------------------------------
			-- 3️. Allocate Funding
			-------------------------------------
			INSERT INTO Funds(GrantId, ProjectId, AllocationAmount, AllocationDate)
			VALUES(@FundingGrant, @ProjectId, @Budget, GETDATE());

			COMMIT TRANSACTION;

		END TRY
		BEGIN CATCH
			
			-- ROLLBACK if any step fails
			IF @@TRANCOUNT > 0
				ROLLBACK TRANSACTION;
			
			-- printing some info about the error
			SELECT ERROR_NUMBER(),
				   ERROR_MESSAGE(),
				   ERROR_SEVERITY()
			
			-- Throw exception
			;THROW

		END CATCH
	END
GO


/*********************************************************************/

/***********************************************************
 * Question 50:											   *
 * Explain the ACID properties of transactions. 		   *
 * For each property, give an example from the 			   *
 * university research database showing why it's important.*
 ***********************************************************/
------------------------------------
-- 1. Atomicity — “All or Nothing” |
------------------------------------
-- Example:
-- Create a new project, assign leader, and allocate funding.

GO
	CREATE OR ALTER PROC AtomicityExample
	AS
	BEGIN
		BEGIN TRY
			BEGIN TRANSACTION;

			INSERT INTO ResearchProject
			(Id, Title, Status, StartDate, LeaderId, Budget)
			VALUES ('P900', 'Quantum AI', 'Pending', GETDATE(), 'R001', 300000);

			INSERT INTO WorksOn(ResearcherId, ProjectId, HoursPerWeek)
			VALUES ('R001', 'PR900', 40);

			-- This will fail if Amount cannot be negative
			INSERT INTO Funds
			(ProjectId, AllocationAmount, GrantId)
			VALUES ('P900', -5000, 'G001');

			COMMIT TRANSACTION;

		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION;
		END CATCH;

	END
GO

----------------------------------------------
-- 2. Consistency — “Rules Must Always Hold” |
----------------------------------------------
-- Example:
-- Foreign key between WorksOn and ResearchProject.
-- Query That Violates Consistency:
INSERT INTO WorksOn(ResearcherId, ProjectId, HoursPerWeek)
VALUES ('R001', 'PR9999', 20);

-- If P9999 does not exist in ResearchProject:
-- SQL Server should rejects it by AFTER INSERT Triggers for example.


--------------------------------------------------
-- 3. Isolation — “Transactions Don’t Interfere” |
--------------------------------------------------
-- Example: Two Users Updating Budget
-- print the following in Session 1:
BEGIN TRANSACTION;

UPDATE ResearchProject
SET Budget = 1000000
WHERE Id = 'PR001';

-- do not commit yet

-- print this in another session: Session 2 
-- (while Session 1 not committed)
SELECT Budget
FROM ResearchProject
WHERE Id = 'PR001';
-- With proper isolation (default READ COMMITTED):
-- Session 2 does NOT see uncommitted value
-- Prevents dirty reads

-- there are more than isolation levels like: 
-- Repeatable Read and so on

--------------------------------------------
-- 4. Durability — “Committed = Permanent” |
--------------------------------------------
-- Once committed, changes survive system failures, 
-- crashes, power outages, and restarts.
-- Example:
GO 
	CREATE OR ALTER PROC DurabilityExample
	AS
	BEGIN
		BEGIN TRANSACTION;

		INSERT INTO Publication
		(Id, Title, Type, CitationCount)
		VALUES ('PUB900', 'AI in Medicine', 'Journal', 120);

		COMMIT TRANSACTION;
	END
GO

-- After commit even if:
-- ● SQL Server crashes
-- ● Power failure occurs
-- The publication must still exist.

/*********************************************************************/

/*****************************************************************
 * Question 51:													 *
 * Write the necessary GRANT statements to: 					 *
 * ● Give user 'ResearchManager' full permissions on all tables  *
 * ● Give user 'ResearchAssistant' SELECT and INSERT permissions *
 *   only on Researcher and Publication tables.					 *
 * ● Give user 'DataAnalyst' SELECT permission on all views but  *
 *   no direct table access. 									 *
 *****************************************************************/
GO
	-- 1. Create roles
	IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'ResearchManager')
		CREATE ROLE ResearchManager;
	IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'ResearchAssistant')
		CREATE ROLE ResearchAssistant;
	IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'DataAnalyst')
		CREATE ROLE DataAnalyst;
GO

	-- 2. Grant permissions to ResearchManager (full control on dbo schema)
	GRANT CONTROL ON SCHEMA::dbo TO ResearchManager;
GO

	-- 3. Grant limited access to ResearchAssistant
	GRANT SELECT, INSERT ON dbo.Researcher TO ResearchAssistant;
	GRANT SELECT, INSERT ON dbo.Publication TO ResearchAssistant;
GO

	-- 4. Grant SELECT on specific view (V_ActiveProjectSummary
	--    implemented above) to DataAnalyst
	GRANT SELECT ON OBJECT::dbo.V_ActiveProjectSummary TO DataAnalyst;
GO

	-- 5. Deny access to base tables for DataAnalyst
	DENY SELECT ON dbo.Researcher TO DataAnalyst;
	DENY SELECT ON dbo.ResearchProject TO DataAnalyst;
	DENY SELECT ON dbo.WorksOn TO DataAnalyst;
	DENY SELECT ON dbo.Funds TO DataAnalyst;
	DENY SELECT ON dbo.Publishes TO DataAnalyst;
	DENY SELECT ON dbo.Publication TO DataAnalyst;
GO


/*********************************************************************/

/**************************************************
 * Question 53:									  *
 * Write REVOKE statements to remove INSERT 	  *
 * and UPDATE permissions from user 			  *
 * 'ResearchAssistant' on the Researcher table.   *
 * Explain the difference between GRANT, REVOKE,  *
 * and DENY. 									  *
 **************************************************/
GO

	-- 1. GRANT permissions
	-- Give ResearchAssistant INSERT and UPDATE on Researcher table
	GRANT INSERT, UPDATE ON dbo.Researcher TO ResearchAssistant;
GO

	-- 2. REVOKE UPDATE
	REVOKE UPDATE ON dbo.Researcher TO ResearchAssistant;
GO
	-- 4. DENY one permission (block INSERT)
	DENY INSERT ON dbo.Researcher TO ResearchAssistant;
GO

-- Explanation
-- GRANT = Allow access
-- REVOKE = Remove a permission you gave
-- DENY = Block access completely (even through roles)

-- Explaining REVOKE and DENY in more details:
-- REVOKE - Removes direct permission only:
-- Takes away permission directly given to user
-- User can still access through role/group permissions
-- Result: UserA CAN access 

-- DENY - Blocks all access:
-- Explicitly forbids access
-- Overrides role/group permissions
-- Result: UserA CANNOT access 

/*********************************************************************/

/*******************************************
 * Question 53:							   *
 * Compare these two queries for finding   *
 * researchers who work on project 'P001': *
 * Which query is likely to perform better *
 * and why? What factors influence the 	   *
 * optimizer's choice? 					   *
 *******************************************/

-- Query A: 
SELECT r.*  
FROM Researcher r 
WHERE r.Id IN (SELECT ResearcherId FROM WorksOn WHERE ProjectId = 'P001')

-- Query B: 
SELECT r.*  
FROM Researcher r 
WHERE EXISTS (SELECT 1 FROM WorksOn w WHERE w.ResearcherId = r.Id AND w.ProjectId = 
'P001') 

-- Query B is likely to work better
-- as Query A will form a set of IDs then compare the r.Id to check
-- whether it exists in this new set of IDs or not, so, if the 
-- new IDs set is large this will be slower than Query B, which 
-- checks row by row and stops at the first matching row

/*********************************************************************/

/*****************************************************
 * Question 54:										 *
 * A query retrieving all projects with their 		 *
 * researchers is running slowly: 					 *
 * Suggest at least 3 different optimizations 		 *
 * (indexes, query rewrite, etc.) that could improve *
 * performance.										 *
 *****************************************************/
-- the query:
SELECT 
	p.Title, 
	r.FirstName, 
	r.LastName 
FROM ResearchProject p 
LEFT JOIN WorksOn w  
  ON p.Id = w.ProjectId 
LEFT JOIN Researcher r  
  ON w.ResearcherId = r.Id 
WHERE p.Status = 'Active' 
ORDER BY p.StartDate DESC 

----------------
-- 1. indexes: |
----------------
-- Index on WorksOn table for join performance:
-- Join p → w is slow, Indexes the join column
CREATE NONCLUSTERED INDEX NONIX_WorksOn_ProjectId 
ON WorksOn(ProjectId) 
INCLUDE (ResearcherId);

-- Index on WorksOn table for reverse join lookup
-- Join w → r is slow
CREATE NONCLUSTERED INDEX NONIX_WorksOn_ResearcherId 
ON WorksOn(ResearcherId);

-- Index on ResearchProject for Status filtering and StartDate ordering
-- WHERE and ORDER BY are slow
CREATE NONCLUSTERED INDEX NONIX_ResearchProject_Status_StartDate 
ON ResearchProject(Status, StartDate DESC) 
INCLUDE (Title);

-- Index on Researcher table
-- Lookup researcher names slow
CREATE NONCLUSTERED INDEX NONIX_Researcher_Id 
ON Researcher(Id) 
INCLUDE (FirstName, LastName);


---------------------------------
-- 2. Query rewrite using CTE:  |
---------------------------------
-- Problem: Current query joins ALL projects, then filters by Status
-- Solution: Filter Active projects BEFORE joining to WorksOn
WITH ActiveProjects AS (
	SELECT 
		Id,
		Title,
		StartDate
	FROM ResearchProject
	WHERE Status = 'Active'  -- Filter early in CTE
)
SELECT 
	ap.Title, 
	r.FirstName, 
	r.LastName 
FROM ActiveProjects ap
LEFT JOIN WorksOn w  
  ON ap.Id = w.ProjectId 
LEFT JOIN Researcher r  
  ON w.ResearcherId = r.Id 
ORDER BY ap.StartDate DESC;


----------------------------------------
-- 3. Query rewrite using INNER JOIN:  |
----------------------------------------
-- Problem: LEFT JOINs may include projects with no researchers
-- Solution: Use INNER JOIN if all projects must have researchers
SELECT 
	p.Title, 
	r.FirstName, 
	r.LastName 
FROM ResearchProject p 
INNER JOIN WorksOn w  -- Changed from LEFT
  ON p.Id = w.ProjectId 
INNER JOIN Researcher r  -- Changed from LEFT
  ON w.ResearcherId = r.Id 
WHERE p.Status = 'Active' 
ORDER BY p.StartDate DESC;

/*********************************************************************/

/******************************************************
 * Question 55: 									  *
 * You need to regularly retrieve the top 10 most 	  *
 * cited publications along with their authors. You   *
 * have four options: 								  *
 * Option A: Write the query each time it's needed 	  *
 * Option B: Create a view 							  *
 * Option C: Create a stored procedure 				  *
 * Option D: Create an indexed view 				  *
 * Discuss the pros and cons of each approach. 		  *
 * Which would you choose and why? Consider 		  *
 * factors like performance, maintenance, and data 	  *
 * freshness.										  *
 ******************************************************/

-----------------------------
-- Option A: BASELINE QUERY |
-----------------------------
WITH RankedPublications AS (
	SELECT
		p.Id,
		p.Title,
		p.CitationCount,
		p.Type,
		DENSE_RANK() OVER(ORDER BY p.CitationCount DESC) AS CitationRank
	FROM dbo.Publication p
)
SELECT 
	rp.Id AS PublicationId,
	rp.Title AS PublicationTitle,
	rp.CitationCount,
	rp.Type,
	rp.CitationRank,
	pa.AuthorName
FROM RankedPublications rp
LEFT JOIN dbo.PublicationAuthor pa
	ON rp.Id = pa.PublicationId
WHERE rp.CitationRank <= 10
ORDER BY rp.CitationCount DESC, rp.Id, pa.AuthorName;

-----------------------------
-- Option B: Create a View  |
-----------------------------
GO
	CREATE OR ALTER VIEW V_Top10CitedPublications
	AS
	WITH RankedPublications AS (
		SELECT
			p.Id,
			p.Title,
			p.CitationCount,
			p.Type,
			DENSE_RANK() OVER(ORDER BY p.CitationCount DESC) AS CitationRank
		FROM dbo.Publication p
	)
	SELECT 
		rp.Id AS PublicationId,
		rp.Title AS PublicationTitle,
		rp.CitationCount,
		rp.Type,
		rp.CitationRank,
		pa.AuthorName
	FROM RankedPublications rp
	LEFT JOIN dbo.PublicationAuthor pa
		ON rp.Id = pa.PublicationId;
GO

-- Testing the view:
SELECT * 
FROM V_Top10CitedPublications
WHERE CitationRank <= 10
ORDER BY CitationCount DESC, PublicationId, AuthorName;


-----------------------------------------
-- Option C: Create a stored procedure  |
-----------------------------------------
GO
	CREATE OR ALTER PROCEDURE sp_GetTopCitedPublications
		@TopRank INT = 10 -- default value
	AS
	BEGIN
		SET NOCOUNT ON;
	
		BEGIN TRY
			-- Validate parameter
			IF @TopRank < 1
			BEGIN
				;THROW 50001, 'TopRank must be greater than 0', 1
			END
		
			-- Main query using CTE with DENSE_RANK
			;WITH RankedPublications AS (
				SELECT
					p.Id,
					p.Title,
					p.CitationCount,
					p.Type,
					DENSE_RANK() OVER(ORDER BY p.CitationCount DESC) AS CitationRank
				FROM dbo.Publication p
			)
			SELECT 
				rp.Id AS PublicationId,
				rp.Title AS PublicationTitle,
				rp.CitationCount,
				rp.Type,
				rp.CitationRank,
				pa.AuthorName
			FROM RankedPublications rp
			LEFT JOIN dbo.PublicationAuthor pa
				ON rp.Id = pa.PublicationId
			WHERE rp.CitationRank <= @TopRank
			ORDER BY rp.CitationCount DESC, rp.Id, pa.AuthorName;
		
		END TRY
		BEGIN CATCH
			-- printing some info about the error
			SELECT ERROR_NUMBER(),
				   ERROR_MESSAGE(),
				   ERROR_SEVERITY()
			
			-- Throw exception
			;THROW
		END CATCH
	END;
GO

-- Testing the procedure with different topRank values:
EXEC sp_GetTopCitedPublications;                -- Default: top 10
EXEC sp_GetTopCitedPublications @TopRank = 5;   -- Top 5
EXEC sp_GetTopCitedPublications @TopRank = 20;  -- Top 20



-------------------------------------
-- Option D: Create an indexed view |
-------------------------------------
GO
	CREATE OR ALTER VIEW V_Top10CitedPublications_Indexed
	WITH SCHEMABINDING
	AS
	SELECT
		p.Id AS PublicationId,
		p.Title AS PublicationTitle,
		p.CitationCount,
		p.Type,
		pa.AuthorName,
		COUNT_BIG(*) AS AuthorCount
	FROM dbo.Publication p
	INNER JOIN dbo.PublicationAuthor pa
		ON p.Id = pa.PublicationId
	GROUP BY p.Id, p.Title, p.CitationCount, p.Type, pa.AuthorName;
GO

-- Create unique clustered index on the view
CREATE UNIQUE CLUSTERED INDEX IX_V_Top10CitedPublications
ON V_Top10CitedPublications_Indexed(CitationCount DESC, PublicationId, AuthorName)

-- Usage (must add ranking logic in query):
SELECT TOP 10
	PublicationId,
	PublicationTitle,
	CitationCount,
	Type,
	AuthorName
FROM V_Top10CitedPublications_Indexed
ORDER BY CitationCount DESC, PublicationId, AuthorName;


--------------------------------------------
-- COMPARISON TABLE: Pros and Cons (Brief) |
--------------------------------------------

-- OPTION A: Write Query Each Time
-- PROS:  No setup, flexible, real-time data
-- CONS:  Code duplication, hard to maintain, no caching
--
-- OPTION B: Create a View
-- PROS:  Single source of truth, easy to use, low overhead
-- CONS:  No caching, no parameters, users forget WHERE clause
--
-- OPTION C: Stored Procedure - RECOMMENDED
-- PROS:  Query plan caching, parameters, auto filtering, error handling
-- CONS:  Data always fresh (not cached), more code to maintain
--
-- OPTION D: Indexed View
-- PROS:  Fastest performance, pre-computed results
-- CONS:  Cannot use CTE, cannot use DENSE_RANK(), must use INNER JOIN

------------------------------------------------
-- RECOMMENDATION: OPTION C (Stored Procedure) |
------------------------------------------------
-- 
-- Why:
--  • Supports CTE and DENSE_RANK() fully
--  • Query plan caching for performance
--  • Parameters for flexibility
--  • Real-time citation data
--  • Easy maintenance
--
-- Why NOT Option D:
--  • Incompatible with CTE and DENSE_RANK()
--  • Real example: Unique index constraint fails with duplicate citations
