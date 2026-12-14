/* =============================================================================
   00_create_database.sql
   Project : BrewRoots - Retail Sales and Customer Analytics (SQL Server / T-SQL)
   Purpose : Creates the database (only if it does not already exist).
   Note    : Uses the server's default file locations. No existing DB is dropped.
   ============================================================================= */
IF DB_ID(N'BrewRootsDB') IS NULL
BEGIN
    CREATE DATABASE BrewRootsDB;
END
GO

USE BrewRootsDB;
GO
