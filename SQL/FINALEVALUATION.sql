USE DOOH_JECIKA;
GO



-- =============================================
-- Author      : Jecika Shrestha
-- Created     : 2026/03/11
-- Description : This procedure retrieves screen grid data with filtering and pagination
-- =============================================

/*
DECLARE @Json NVARCHAR(MAX) = N'{
    "Filter" : {
        "Name" : "Screen",
        "TenantId" : 1,
        "IsActive" : 0
    },
    "Offset" : 0,
    "PageSize" : 4
}';
EXEC inv.SpScreenGridSel @Json = @Json;
*/

CREATE OR ALTER PROCEDURE inv.SpScreenGridSel
(
    @Json NVARCHAR(MAX)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE 
        @Name NVARCHAR(50) = ISNULL(JSON_VALUE(@Json, '$.Filter.Name'),''),
        @TenantId INT = ISNULL(JSON_VALUE(@Json, '$.Filter.TenantId'),0),
        @IsActive BIT = ISNULL(JSON_VALUE(@Json, '$.Filter.IsActive') ,''),
        @Offset INT = ISNULL(JSON_VALUE(@Json, '$.Offset'),0),
        @PageSize INT = ISNULL(JSON_VALUE(@Json, '$.PageSize'),4),
        @PageNumber INT,
        @TotalRecord INT;

    SET @PageNumber = (@Offset / @PageSize) + 1;

    SELECT @TotalRecord = COUNT(1)
    FROM inv.Screen
    WHERE 
        (@Name IS NULL OR [Name] LIKE CONCAT('%', @Name, '%'))
        AND (@TenantId IS NULL OR TenantId = @TenantId)
        AND (@IsActive IS NULL OR IsActive = @IsActive);

	SELECT ISNULL(
			(
				SELECT
					JSON_QUERY(
						(
							SELECT
								Id,
								[Name],
								[Location],
								IsActive,
								TenantId,
								Orientation,
								Specification,
								PlacementType,
								AvgAudienceCount,
								OpenTime,
								CloseTime,
								CreatedAt,
								CreatedBy,
								UpdatedAt,
								UpdatedBy,
								IsDigital,
								PricePerContact
							FROM inv.Screen
							WHERE
								(@Name IS NULL OR [Name] LIKE CONCAT('%', @Name, '%'))
								AND (@TenantId IS NULL OR TenantId = @TenantId)
								AND (@IsActive IS NULL OR IsActive = @IsActive)
							ORDER BY Id
							OFFSET @Offset ROWS
							FETCH NEXT @PageSize ROWS ONLY
							FOR JSON PATH, INCLUDE_NULL_VALUES
						)
					) AS [Data],
					@TotalRecord AS TotalRows
				FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
			), '{}')

END
GO

-- =============================================
-- Author : Jecika Shrestha 
-- Created date : 2026/03/08
-- Description :This procedure inserts bulk data with related table 
-- =============================================


/*
  DECLARE @Json NVARCHAR(MAX) = N'
  [

	{
		"Name" : "Kriti",
		"Username" : "kriti06",
		"Password" : "Kriti@123",
		"IsActive" : 0,
		"TenantId" : 2,
		"CreatedBy" :1,
		"UserInfo" : {
					  "FirstName" : "Kriti",
					  "MiddleName" : null,
					  "LastName" : "Shrestha",
					  "Dob" : "2003-01-01",
					  "Gender" : 2,
					  "ContactNo" : "9876543210"
					  }
	}
]';
EXEC crm.SpUserBulkIns @Json = @Json OUTPUT;
SELECT @Json AS JSONOutput;

*/



CREATE OR ALTER PROCEDURE crm.SpUserBulkIns
(
	@Json NVARCHAR(MAX) OUTPUT
)
AS 
BEGIN 
 SET NOCOUNT ON;
 BEGIN TRY 
	    BEGIN TRANSACTION;
		
		CREATE TABLE #Inserted (
			Id INT NOT NULL,
			Username NVARCHAR(50) NOT NULL
			);

		CREATE TABLE #User (
			Id INT NULL,
			[Name] NVARCHAR(50) NOT NULL,
			Username NVARCHAR(50) NOT NULL,
			[Password] VARBINARY(60) NOT NULL,
			IsActive BIT,
			TenantId INT NOT NULL,
			CreatedBy INT NOT NULL,
			UserInfo NVARCHAR(MAX) NOT NULL
			);

		CREATE TABLE #UserInfo (
			UserId INT NOT NULL,
			FirstName NVARCHAR(50) NOT NULL,
			MiddleName NVARCHAR(50) NULL,
			LastName NVARCHAR(50) NOT NULL,
			Dob DATE NULL,
			Gender INT NULL,
			ContactNo NVARCHAR(20) NULL,
			CreatedBy INT NOT NULL
			);

		INSERT INTO #User 
		(
			[Name],
			Username,
			[Password],
			IsActive,
			TenantId,
			CreatedBy,
			UserInfo
		)
		SELECT 
			oj.[Name],
			oj.Username,
			CAST(oj.[Password] AS VARBINARY(60)),
			oj.IsActive,
			oj.TenantId,
			oj.CreatedBy,
			oj.UserInfo
		FROM OPENJSON(@Json)
		WITH 
		(
			[Name] NVARCHAR(50),
			Username NVARCHAR (50),
			[Password] NVARCHAR(60),
			IsActive BIT,
			TenantId INT, 
			CreatedBy INT, 
			UserInfo NVARCHAR(MAX) AS JSON
			) AS oj;

			--handle duplicate : skip user that already exists 
			IF EXISTS (
				SELECT 1
				FROM #User AS tu 
				INNER JOIN crm.[User] AS u 
				ON u.Username = tu.Username
				)
				BEGIN 
					RAISERROR('Duplicate Username found', 16,1);
				END
		INSERT INTO crm.[User]
		(
			[Name],
			Username,
			[Password],
			IsActive,
			TenantId,
			CreatedBy,
			CreatedAt
		)
		OUTPUT Inserted.Id, Inserted.Username
		INTO #Inserted(Id, Username)
		SELECT 
			[Name], 
			Username,
			[Password],
			IsActive,
			TenantId,
			CreatedBy,
			GETUTCDATE()
		FROM #User;

		UPDATE tu
		SET tu.Id = i.Id
		FROM #User AS tu
		INNER JOIN #Inserted AS i
			ON i.Username = tu.Username;

		INSERT INTO #UserInfo
			(
				UserId,
				FirstName,
				MiddleName,
				LastName,
				Dob,
				Gender,
				ContactNo,
				CreatedBy
			)
			SELECT 
			u.Id,
			uj.FirstName,
			uj.MiddleName,
			uj.LastName,
			uj.Dob,
			uj.Gender,
			uj.ContactNo,
			u.CreatedBy
		FROM #User AS u
		CROSS APPLY OPENJSON (u.UserInfo)
		WITH (
			FirstName NVARCHAR(50),
			MiddleName NVARCHAR(50),
			LastName NVARCHAR(50),
			Dob DATE,
			Gender INT,
			ContactNo NVARCHAR(20)
			) AS uj
		WHERE u.Id IS NOT NULL;

		INSERT INTO crm.UserInfo(
			UserId,
			FirstName,
			MiddleName,
			LastName,
			Dob,
			Gender,
			ContactNo,
			CreatedBy,
			CreatedAt
		)
		SELECT 
			UserId,
			FirstName,
			MiddleName,
			LastName,
			Dob,
			Gender,
			ContactNo,
			CreatedBy,
			GETUTCDATE()
		FROM #UserInfo;


		SELECT @Json = ISNULL (
						(
						SELECT 
							u.Id,
							u.Username,
							u.[Name],
							u.TenantId,
							u.IsActive,
							JSON_QUERY(
									(
									SELECT 
										ui.FirstName,
										ui.MiddleName,
										ui.LastName,
										ui.DOB,
										ui.Gender,
										ui.ContactNo
								FROM crm.UserInfo AS ui
								WHERE ui.UserId = u.Id
								FOR JSON PATH, INCLUDE_NULL_VALUES, WITHOUT_ARRAY_WRAPPER
								)
								) AS UserInfo
							FROM crm.[User] AS u
							INNER JOIN #Inserted AS i 
							ON u.Id = i.Id
							FOR JSON PATH, INCLUDE_NULL_VALUES
							),
							'[]'
							);

							COMMIT TRANSACTION;
							DROP TABLE IF EXISTS #Inserted;
							DROP TABLE IF EXISTS #User;
							DROP TABLE IF EXISTS #UserInfo;
					END TRY
					BEGIN CATCH 
						ROLLBACK TRANSACTION;

						SELECT @Json = (
							SELECT ERROR_MESSAGE() AS ErrorMessage
							FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
							);
							END CATCH
						END;
					GO

-- =============================================
-- Author : Jecika Shrestha 
-- Created date : 2026/03/08
-- Description :This procedure bulk update records in User Table and related UserInfo table 
-- =============================================

/*

DECLARE @Json NVARCHAR(MAX) = N'[
{
	"Id" : 1,
	"Username" : "jecika0007",
	"IsActive" : 0,
	"TenantId" : 2,
	"UpdatedBy": 1,
	"UserInfo" : {
				"ContactNo" : "9800000001",
				"UpdatedBy" : 1
	}
},

{
	"Id" : 2,
	"Username" : "ayushma012",
	"IsActive" : 0,
	"TenantId" : 1,
	"UpdatedBy": 2,
	"UserInfo" : {
				"ContactNo" : "9811111111",
				"UpdatedBy" : 2
				}
}
]';

EXEC crm.SpUsersUpd @Json = @Json OUTPUT;
SELECT @Json AS JSONOUTPUT;
*/

CREATE OR ALTER PROCEDURE crm.SpUsersUpd
(
	@Json NVARCHAR(MAX) OUTPUT
)
AS
BEGIN

SET NOCOUNT ON;

BEGIN TRY
BEGIN TRANSACTION;

CREATE TABLE #User
(
	Id INT NOT NULL,
	Username NVARCHAR(50) NOT NULL,
	IsActive BIT,
	TenantId INT NOT NULL,
	UpdatedBy INT NULL,
	UserInfo NVARCHAR(MAX) NOT NULL
);

CREATE TABLE #UserInfo
(
	UserId INT,
	ContactNo NVARCHAR(20) NULL,
	UpdatedBy INT NOT NULL
);

INSERT INTO #User (
	Id,
	Username,
	IsActive,
	TenantId,
	UpdatedBy,
	UserInfo
)
SELECT 
	oj.Id,
	oj.Username,
	oj.IsActive,
	oj.TenantId,
	oj.UpdatedBy,
	oj.UserInfo
FROM OPENJSON(@Json)
WITH
(
	Id INT,
	Username NVARCHAR(50),
	IsActive BIT,
	TenantId INT,
	UpdatedBy INT,
	UserInfo NVARCHAR(MAX) AS JSON
) AS oj;

--update main table 

UPDATE u 
SET 
	u.Username = tu.Username,
	u.TenantId = tu.TenantId,
	u.IsActive = tu.IsActive,
	u.UpdatedAt = GETUTCDATE(),
	u.UpdatedBy = tu.UpdatedBy
FROM crm.[User] AS u 
INNER JOIN #User AS tu 
ON u.Id = tu.Id;

INSERT INTO #UserInfo 
(
	UserId,
	ContactNo,
	UpdatedBy
)
SELECT 
	u.Id,
	uj.ContactNo,
	uj.UpdatedBy
FROM #User AS u 
CROSS APPLY OPENJSON(u.UserInfo)
WITH 
(
 ContactNo NVARCHAR(20),
 UpdatedBy INT
) AS uj;

UPDATE ui 
SET 
	ui.ContactNo = tu.ContactNo,
	ui.UpdatedAt = GETUTCDATE(),
	ui.UpdatedBy = tu.UpdatedBy
FROM crm.UserInfo AS ui 
INNER JOIN #UserInfo AS tu 
ON ui.UserId = tu.UserId;

SELECT @Json = ISNULL (
				(
					SELECT 
					u.Id,
					u.Username,
					u.TenantId,
					u.IsActive,
					u.UpdatedBy,
					JSON_QUERY(
						( 
							SELECT 
								ui.ContactNo,
								ui.UpdatedBy
							FROM crm.UserInfo AS ui 
							WHERE ui.UserId = u.Id
							FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
						)
					) AS UserInfo
				FROM crm.[User] AS u 
				INNER JOIN #User AS tu 
				ON u.Id = tu.Id
				FOR JSON PATH, INCLUDE_NULL_VALUES
				),
				'[]') ;

COMMIT TRANSACTION;

DROP TABLE IF EXISTS #User;
DROP TABLE IF EXISTS #UserInfo;

END TRY 

BEGIN CATCH
	IF @@TRANCOUNT > 0
    ROLLBACK TRANSACTION;

	SELECT @Json = (
	SELECT ERROR_MESSAGE() AS ErrorMessage
	FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
	);

	END CATCH
END
GO

-- =============================================
-- Author : Jecika Shrestha 
-- Created date : 2026/03/08
-- Description :This procedure bulk delete records in User Table and related UserInfo table 
-- =============================================

/*
	DECLARE @Json NVARCHAR(MAX) = N'[
			{ "Id": 1},
			{ "Id":2 }
	]';
	EXEC crm.SpUserSoftDel @Json = @Json OUTPUT;
	SELECT @Json;

*/
CREATE OR ALTER PROCEDURE crm.SpUserSoftDel
(
	@Json NVARCHAR(MAX) OUTPUT
)
AS 
BEGIN 
	SET NOCOUNT ON;
	BEGIN TRY 
	BEGIN TRANSACTION;

	CREATE TABLE #User
	(
		Id INT NOT NULL
	);

	INSERT INTO #User (id)
	SELECT oj.Id
	FROM OPENJSON(@Json)
	WITH(
	 Id INT
	) AS oj;

	UPDATE ui
	SET ui.IsDeleted = 1,
		ui.UpdatedAt = GETUTCDATE()
	FROM crm.UserInfo AS ui 
	INNER JOIN #User AS tu 
	ON ui.UserId = tu.Id;

	UPDATE u
	SET u.IsDeleted = 1,
		u.UpdatedAt = GETUTCDATE()
	FROM crm.[User] AS u 
	INNER JOIN #User AS tu 
	ON u.Id = tu.Id;

	SELECT @Json = (
			SELECT 
				u.Id,
				u.Username,
				u.IsActive,
				u.IsDeleted,
				u.UpdatedAt,
				JSON_QUERY((
						SELECT *
						FROM crm.UserInfo AS ui
						WHERE ui.UserId = u.Id
						FOR JSON PATH, INCLUDE_NULL_VALUES, WITHOUT_ARRAY_WRAPPER
						)
					) AS [UserInfo]
				FROM crm.[User] AS u 
				INNER JOIN #User AS tu
				ON u.Id = tu.id
				FOR JSON PATH, INCLUDE_NULL_VALUES
				);

				COMMIT TRANSACTION;
				DROP TABLE IF EXISTS #User;
	END TRY
	BEGIN CATCH
		IF @@TRANCOUNT > 0
			ROLLBACK TRANSACTION;

		SELECT @Json = (
			SELECT
            ERROR_NUMBER()    AS ErrorNumber,
            ERROR_MESSAGE()   AS ErrorMessage,
            ERROR_PROCEDURE() AS ErrorProcedure,
            ERROR_LINE()      AS ErrorLine
        FOR JSON PATH
		);
		END CATCH
	END;
	GO
-- =============================================
-- Author : Jecika Shrestha 
-- Created date : 2026/03/08
-- Description :This procedure performs Upsert (Insert or Update) operation.
-- =============================================


/*
DECLARE @JSON NVARCHAR(MAX) = N'[
    { "Id": 3, "Name": "Tenant C Updated", "Country": "Nepal", "IsActive": 1 },
    { "Id": 0, "Name": "Tenant E", "Country": "USA", "IsActive": 1 }
]';

EXEC crm.SpTenantTsk @JSON = @JSON OUTPUT;
SELECT @JSON AS JsonOutput;

*/
CREATE OR ALTER PROCEDURE crm.SpTenantTsk
	@JSON NVARCHAR(MAX) OUTPUT
AS 
BEGIN
BEGIN TRY 
BEGIN TRANSACTION

	CREATE TABLE #Inserted (
	Id INT
	);

	CREATE TABLE #Tenant(
	Id INT NULL,
	[Name] NVARCHAR(50),
	Country NVARCHAR(50),
	IsActive BIT
	);

	INSERT INTO #Tenant(
    Id,	[Name], Country, IsActive
	)

	SELECT 
		oj.Id,
		oj.[Name],
		oj.Country,
		oj.IsActive
	FROM OPENJSON (@Json)
	WITH (
		Id INT,
		[Name] NVARCHAR (50),
		Country NVARCHAR (50),
		IsActive BIT
		) AS oj;

	INSERT INTO crm.Tenant ([Name], Country, IsActive)
	OUTPUT inserted.Id INTO #Inserted (Id)
	SELECT ts.[Name], ts.Country, ts.IsActive
	FROM #Tenant AS ts 
	WHERE ts.Id IS NULL OR ts.Id = 0;

	UPDATE t 
	SET 
		t.[Name] = ts.[Name],
		t.Country = ts.Country, 
		t.IsActive = ts.IsActive, 
		t.UpdatedAt = GETUTCDATE()
	FROM crm.Tenant AS t 
	INNER JOIN #Tenant AS ts 
	ON t.Id = ts.Id
	WHERE ts.Id > 0;

	SELECT @Json = ISNULL 
				 (( SELECT t.Id,
						   t.[Name],
						   t.Country,
						   t.IsActive,
						   t.CreatedAt,
						   t.UpdatedAt
					FROM crm.Tenant AS t
					WHERE EXISTS (SELECT 1 FROM #Inserted AS i WHERE i.Id = t.Id)
					OR EXISTS (SELECT 1 FROM #Tenant AS ts WHERE ts.Id = t.Id AND ts.Id>0)
					FOR JSON PATH, INCLUDE_NULL_VALUES ),'[]');

					COMMIT TRANSACTION;
					DROP TABLE IF EXISTS #Inserted;
					DROP TABLE IF EXISTS #Tenant;
					
	END TRY 
	BEGIN CATCH 
	 IF @@TRANCOUNT > 0
		ROLLBACK TRANSACTION;

		SELECT @JSON = (SELECT
						ERROR_MESSAGE() AS ErrorMessage, 
						ERROR_SEVERITY()  AS ErrorSeverity,
						ERROR_STATE()     AS ErrorState,
						ERROR_PROCEDURE() AS ErrorProcedure,
						ERROR_LINE()      AS ErrorLine
						FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
						);

	THROW;
	END CATCH
	END;
	GO

-- =============================================
-- Author : Jecika Shrestha 
-- Created date : 2026/03/08
-- Description :This procedure fetch data for drop down list.
-- =============================================

/*
EXEC crm.SpTenantDropdownSel;
SELECT * FROM crm.Tenant;
*/
CREATE OR ALTER PROCEDURE crm.SpTenantDropdownSel
@JSON NVARCHAR(MAX) = NULL
AS 
BEGIN
SET NOCOUNT ON;

SELECT ISNULL(
		JSON_QUERY((
					SELECT 
					t.Id,
					t.[Name]
				FROM crm.Tenant AS t
				WHERE t.IsActive = 1
				ORDER BY t.[Name]
				FOR JSON PATH, INCLUDE_NULL_VALUES
				)),
				'[]'
			);
END
GO

-- =============================================
-- Author : Jecika Shrestha 
-- Created date : 2026/03/08
-- Description :This procedure retrieves data from table with optional parameters.
-- =============================================

/*
DECLARE @Json NVARCHAR(MAX) = N'{
                                "Filter" : {
                                    "Name"      : "Tenant",
                                    "StartDate" : "2026-01-01",
                                    "EndDate"   : "2026-03-14",
                                    "Status"    : 1
                                }
                              }';
EXEC crm.SpTenantSel @JSON = @Json OUTPUT;

*/
CREATE OR ALTER PROCEDURE crm.SpTenantSel
(
    @JSON NVARCHAR(MAX) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Name NVARCHAR(50) = ISNULL(JSON_VALUE(@JSON, '$.Filter.Name'),''),
            @StartDate DATETIME = ISNULL(JSON_VALUE(@JSON, '$.Filter.StartDate'),''),
            @EndDate DATETIME = ISNULL(JSON_VALUE(@JSON, '$.Filter.EndDate'),''),
            @Status BIT = ISNULL(JSON_VALUE(@JSON, '$.Filter.Status'),'');

    SELECT @JSON = ISNULL (
			   ( 
				SELECT
					t.Id,
					t.[Name],
					t.Country,
					t.IsActive,
					t.CreatedAt,
					t.UpdatedAt
				FROM crm.Tenant AS t
				WHERE
					(@Name IS NULL OR t.[Name] LIKE CONCAT('%', @Name, '%'))
				AND (@Status IS NULL OR t.IsActive = @Status)
				AND (@StartDate IS NULL OR t.CreatedAt >= @StartDate)
				AND (@EndDate IS NULL OR t.CreatedAt <= @EndDate)
				FOR JSON PATH, INCLUDE_NULL_VALUES
				), '[]');

				SELECT @JSON;
END;
GO


