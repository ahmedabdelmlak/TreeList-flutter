@echo off
echo ========================================
echo  TreeList Project GitHub Upload Script
echo ========================================
echo.

REM Set Git path
set GIT_PATH="C:\Program Files\Git\bin\git.exe"
if not exist %GIT_PATH% (
    set GIT_PATH=git
)

REM Check if Git is installed
%GIT_PATH% --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Git is not installed or not in PATH
    echo Please install Git from https://git-scm.com/download/win
    echo Then restart this script
    pause
    exit /b 1
)

echo Git is available. Proceeding with upload...
echo.

REM Initialize repository if not already done
if not exist .git (
    echo Initializing Git repository...
    %GIT_PATH% init
    echo.
)

REM Add remote origin if not already added
%GIT_PATH% remote get-url origin >nul 2>&1
if %errorlevel% neq 0 (
    echo Adding remote repository...
    %GIT_PATH% remote add origin https://github.com/ahmedabdelmlak/TreeList.git
    echo.
) else (
    echo Remote origin already exists. Updating URL...
    %GIT_PATH% remote set-url origin https://github.com/ahmedabdelmlak/TreeList.git
    echo.
)

REM Create .gitignore if it doesn't exist
if not exist .gitignore (
    echo Creating .gitignore file...
    echo # Logs > .gitignore
    echo *.log >> .gitignore
    echo npm-debug.log* >> .gitignore
    echo yarn-debug.log* >> .gitignore
    echo yarn-error.log* >> .gitignore
    echo. >> .gitignore
    echo # OS generated files >> .gitignore
    echo .DS_Store >> .gitignore
    echo .DS_Store? >> .gitignore
    echo ._* >> .gitignore
    echo .Spotlight-V100 >> .gitignore
    echo .Trashes >> .gitignore
    echo ehthumbs.db >> .gitignore
    echo Thumbs.db >> .gitignore
    echo. >> .gitignore
    echo # IDE files >> .gitignore
    echo .vscode/ >> .gitignore
    echo .idea/ >> .gitignore
    echo *.swp >> .gitignore
    echo *.swo >> .gitignore
    echo. >> .gitignore
    echo # Temporary files >> .gitignore
    echo *.tmp >> .gitignore
    echo *.temp >> .gitignore
    echo.
)

REM Add all files
echo Adding files to Git...
%GIT_PATH% add .
echo.

REM Commit changes
echo Committing changes...
%GIT_PATH% commit -m "Initial commit - TreeList project upload"
echo.

REM Set default branch to main if needed
%GIT_PATH% branch -M main
echo.

REM Push to GitHub
echo Pushing to GitHub repository...
echo NOTE: You may be prompted for your GitHub credentials
echo If you have two-factor authentication enabled, use a Personal Access Token instead of your password
echo.
%GIT_PATH% push -u origin main

if %errorlevel% eq 0 (
    echo.
    echo ========================================
    echo  SUCCESS! Project uploaded to GitHub
    echo  Repository: https://github.com/ahmedabdelmlak/TreeList.git
    echo ========================================
) else (
    echo.
    echo ========================================
    echo  UPLOAD FAILED
    echo  Please check your credentials and try again
    echo ========================================
)

echo.
echo Press any key to exit...
pause >nul