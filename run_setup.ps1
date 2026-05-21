# CareTrack Pro — Hospital Operations & Clinical Workflow Database
# run_setup.ps1: Automated Windows PowerShell Orchestration Utility
# Sequentially deploys cleanup, DDL, partitioning, indexes, views, triggers, security policies, and loads seed data.

$ErrorActionPreference = "Stop"

# Emojis for beautiful console logging
$sparkles = [char]0x2728
$rocket = [char]0x1F680
$shield = [char]0x1F6E1
$chart = [char]0x1F4C8
$check = [char]0x2705
$warn = [char]0x26A0

# 1. Title Banner
Clear-Host
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "    $sparkles CareTrack Pro — Hospital Operations DB Installer $sparkles" -ForegroundColor Cyan -Bold
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "This script deploys the complete CareTrack Pro database schema," -ForegroundColor Gray
Write-Host "triggers, stored procedures, RLS policies, and seeds test data." -ForegroundColor Gray
Write-Host ""

# 2. Database Connection Variables
$PgHost = $env:PGHOST -or "localhost"
$PgPort = $env:PGPORT -or "5432"
$PgUser = $env:PGUSER -or "postgres"
$PgDb   = $env:PGDATABASE -or "caretrack_pro"

Write-Host "Target Configuration:" -ForegroundColor White -Bold
Write-Host "  Host:      $PgHost" -ForegroundColor DarkCyan
Write-Host "  Port:      $PgPort" -ForegroundColor DarkCyan
Write-Host "  User:      $PgUser" -ForegroundColor DarkCyan
Write-Host "  Database:  $PgDb" -ForegroundColor DarkCyan
Write-Host ""

# Check if psql is in PATH
if (-not (Get-Command "psql" -ErrorAction SilentlyContinue)) {
    Write-Host "$warn WARNING: 'psql' CLI utility was not found in your system's PATH." -ForegroundColor Yellow -Bold
    Write-Host "Please ensure PostgreSQL client tools are installed and added to PATH." -ForegroundColor Gray
    Write-Host "You can still review all database code directly in the workspace!" -ForegroundColor Gray
    Write-Host ""
    Exit 1
}

# 3. Create Database if it does not exist
Write-Host "$rocket Initializing target database '$PgDb'..." -ForegroundColor White
$dbCheckCmd = "psql -h $PgHost -p $PgPort -U $PgUser -lqt"
try {
    $dbList = Invoke-Expression $dbCheckCmd
    if ($dbList -notmatch "\b$PgDb\b") {
        Write-Host "Database '$PgDb' not found. Creating database..." -ForegroundColor Yellow
        & psql -h $PgHost -p $PgPort -U $PgUser -c "CREATE DATABASE $PgDb;" | Out-Null
        Write-Host "$check Database '$PgDb' created successfully." -ForegroundColor Green
    } else {
        Write-Host "$check Database '$PgDb' already exists. Re-using." -ForegroundColor Green
    }
} catch {
    Write-Host "$warn ERROR: Failed to connect to PostgreSQL. Please check that:" -ForegroundColor Red -Bold
    Write-Host "  1. Your local PostgreSQL service is running." -ForegroundColor Gray
    Write-Host "  2. The username '$PgUser' has trust authentication or PGPASSWORD is set." -ForegroundColor Gray
    Write-Host "  Error details: $_" -ForegroundColor DarkRed
    Write-Host ""
    Exit 1
}

# Helper to execute SQL files safely
function Run-SqlFile {
    param (
        [string]$FilePath,
        [string]$Description
    )
    Write-Host "  $Description... " -NoNewline -ForegroundColor Gray
    try {
        $result = & psql -h $PgHost -p $PgPort -U $PgUser -d $PgDb -f $FilePath 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "[SUCCESS]" -ForegroundColor Green -Bold
        } else {
            Write-Host "[FAILED]" -ForegroundColor Red -Bold
            Write-Host "  Details: $result" -ForegroundColor DarkRed
            throw "SQL execution failed for $FilePath"
        }
    } catch {
        Write-Host "[ERROR]" -ForegroundColor Red -Bold
        Write-Host "  $_" -ForegroundColor DarkRed
        throw $_
    }
}

# 4. Sequential Schema Deployment
Write-Host "`n$rocket Deploying Database Schema and Relational Architecture..." -ForegroundColor White -Bold

try {
    Run-SqlFile -FilePath "schema\01_cleanup.sql" -Description "Executing clean database resets"
    Run-SqlFile -FilePath "schema\02_ddl_tables.sql" -Description "Creating relational tables & DOMAIN constraints"
    Run-SqlFile -FilePath "schema\03_partitioning.sql" -Description "Deploying audit log declarative partitioning"
    Run-SqlFile -FilePath "schema\04_indexes.sql" -Description "Building optimized indexes (B-Tree, Partial, GIN)"
    Run-SqlFile -FilePath "schema\05_views.sql" -Description "Compiling reporting and analytical viewpoints"
    Run-SqlFile -FilePath "schema\06_security_rbac.sql" -Description "Enforcing RBAC and Row-Level Security (RLS)"
    
    Write-Host "`n$shield Deploying Procedural Integrity Controls (Triggers & Procedures)..." -ForegroundColor White -Bold
    Run-SqlFile -FilePath "procedures\01_conflict_triggers.sql" -Description "Injecting scheduling conflict prevention triggers"
    Run-SqlFile -FilePath "procedures\02_audit_triggers.sql" -Description "Registering JSONB-based clinical audit triggers"
    Run-SqlFile -FilePath "procedures\03_workflow_procedures.sql" -Description "Installing atomic multi-table stored procedures"

    Write-Host "`n$chart Loading High-Fidelity Clinical Mock Seeding Data..." -ForegroundColor White -Bold
    Run-SqlFile -FilePath "data\02_seed_data.sql" -Description "Importing test data corpus (Patients, Doctors, Treatments)"

    # 5. Run Performance Benchmarks if Python is available
    Write-Host "`n==========================================================" -ForegroundColor Green
    Write-Host "    $check CareTrack Pro Setup Completed Successfully! $check" -ForegroundColor Green -Bold
    Write-Host "==========================================================" -ForegroundColor Green
    Write-Host "All relational layers, procedural code, security policies," -ForegroundColor Gray
    Write-Host "and test data profiles are fully operational." -ForegroundColor Gray
    Write-Host ""
    
    if (Get-Command "python" -ErrorAction SilentlyContinue) {
        Write-Host "Python detected. Running query benchmarking engine..." -ForegroundColor Yellow
        & python benchmarks\query_benchmark.py
    } else {
        Write-Host "Note: Python not found in system PATH. Skipping automated query benchmark." -ForegroundColor Gray
        Write-Host "You can read the pre-compiled performance analysis report at:" -ForegroundColor Gray
        Write-Host "  benchmarks\performance_report.md" -ForegroundColor Cyan
    }
    Write-Host ""
    
} catch {
    Write-Host "`n$warn Installation Aborted: One or more deployment scripts encountered a fatal error." -ForegroundColor Red -Bold
    Write-Host "Please check the database error logs printed above." -ForegroundColor Gray
    Write-Host ""
    Exit 1
}
