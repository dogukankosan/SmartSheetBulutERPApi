/* =============================================================================
   SmartSheet License API - SQL Server setup script (schema only, no data)
   Usage  : Run in SSMS. Safe to re-run (objects are created only if missing).
   Matches: Services/DatabaseService.cs (Licenses SELECT / UPDATE / COUNT)
   Flow   : Create a license row with LicenseKey only (HardwareId NULL).
            The desktop app activates it via /api/license/activate, which fills
            HardwareId, CompanyName, ActivationDate and sets ExpiryDate = +1 year.
   ============================================================================= */

IF DB_ID(N'SmartSheetLicense') IS NULL
    CREATE DATABASE SmartSheetLicense;
GO

USE SmartSheetLicense;
GO

IF OBJECT_ID(N'dbo.Licenses', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Licenses
    (
        Id             INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Licenses PRIMARY KEY,
        LicenseKey     NVARCHAR(100)     NOT NULL,
        CompanyName    NVARCHAR(200)     NULL,
        HardwareId     NVARCHAR(200)     NULL,
        ActivationDate DATETIME          NULL,
        ExpiryDate     DATETIME          NULL,
        IsActive       BIT               NOT NULL CONSTRAINT DF_Licenses_IsActive    DEFAULT (1),
        MaxUsers       INT               NOT NULL CONSTRAINT DF_Licenses_MaxUsers    DEFAULT (1),
        CreatedDate    DATETIME          NOT NULL CONSTRAINT DF_Licenses_CreatedDate DEFAULT (GETDATE()),
        LastCheckDate  DATETIME          NULL
    );

    CREATE UNIQUE INDEX UX_Licenses_LicenseKey ON dbo.Licenses (LicenseKey);
    CREATE INDEX        IX_Licenses_IsActive   ON dbo.Licenses (IsActive);
END
GO

/* ---------------------------------------------------------------------------
   Optional: least-privilege login for the API.
   Replace <STRONG_PASSWORD> and uncomment.
   --------------------------------------------------------------------------- */
-- CREATE LOGIN smartsheet_license_api WITH PASSWORD = N'<STRONG_PASSWORD>', CHECK_POLICY = ON;
-- CREATE USER  smartsheet_license_api FOR LOGIN smartsheet_license_api;
-- GRANT SELECT, UPDATE ON dbo.Licenses TO smartsheet_license_api;
-- GO

/* ---------------------------------------------------------------------------
   Optional: create an unactivated license key (replace value, then uncomment)
   --------------------------------------------------------------------------- */
-- INSERT INTO dbo.Licenses (LicenseKey) VALUES (N'XXXX-XXXX-XXXX-XXXX');
-- GO
