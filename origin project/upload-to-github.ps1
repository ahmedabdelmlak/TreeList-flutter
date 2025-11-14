#!/usr/bin/env powershell

Write-Host "========================================" -ForegroundColor Green
Write-Host " TreeList Project GitHub Upload Script" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

# Check if Git is installed
try {
    git --version | Out-Null
    Write-Host "Git is available. Proceeding with upload..." -ForegroundColor Green
    Write-Host ""
} catch {
    Write-Host "ERROR: Git is not installed or not in PATH" -ForegroundColor Red
    Write-Host "Please install Git from https://git-scm.com/download/win" -ForegroundColor Yellow
    Write-Host "Then restart this script" -ForegroundColor Yellow
    Read-Host "Press Enter to exit"
    exit 1
}

# Initialize repository if not already done
if (-not (Test-Path ".git")) {
    Write-Host "Initializing Git repository..." -ForegroundColor Yellow
    git init
    Write-Host ""
}

# Add remote origin if not already added
try {
    git remote get-url origin | Out-Null
    Write-Host "Remote origin already exists. Updating URL..." -ForegroundColor Yellow
    git remote set-url origin https://github.com/ahmedabdelmlak/TreeList.git
    Write-Host ""
} catch {
    Write-Host "Adding remote repository..." -ForegroundColor Yellow
    git remote add origin https://github.com/ahmedabdelmlak/TreeList.git
    Write-Host ""
}

# Create .gitignore if it doesn't exist
if (-not (Test-Path ".gitignore")) {
    Write-Host "Creating .gitignore file..." -ForegroundColor Yellow
    
    $gitignoreContent = @"
# Logs
*.log
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# OS generated files
.DS_Store
.DS_Store?
._*
.Spotlight-V100
.Trashes
ehthumbs.db
Thumbs.db

# IDE files
.vscode/
.idea/
*.swp
*.swo

# Temporary files
*.tmp
*.temp
"@
    
    $gitignoreContent | Out-File -FilePath ".gitignore" -Encoding UTF8
    Write-Host ""
}

# Add all files
Write-Host "Adding files to Git..." -ForegroundColor Yellow
git add .
Write-Host ""

# Commit changes
Write-Host "Committing changes..." -ForegroundColor Yellow
git commit -m "Initial commit - TreeList project upload"
Write-Host ""

# Set default branch to main if needed
git branch -M main
Write-Host ""

# Push to GitHub
Write-Host "Pushing to GitHub repository..." -ForegroundColor Yellow
Write-Host "NOTE: You may be prompted for your GitHub credentials" -ForegroundColor Cyan
Write-Host "If you have two-factor authentication enabled, use a Personal Access Token instead of your password" -ForegroundColor Cyan
Write-Host ""

try {
    git push -u origin main
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host " SUCCESS! Project uploaded to GitHub" -ForegroundColor Green
    Write-Host " Repository: https://github.com/ahmedabdelmlak/TreeList.git" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
} catch {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Red
    Write-Host " UPLOAD FAILED" -ForegroundColor Red
    Write-Host " Please check your credentials and try again" -ForegroundColor Red
    Write-Host "========================================" -ForegroundColor Red
}

Write-Host ""
Read-Host "Press Enter to exit"