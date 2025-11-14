#!/bin/bash

echo "========================================"
echo " TreeList Project GitHub Upload Script"
echo "========================================"
echo ""

# Check if Git is installed
if ! command -v git &> /dev/null; then
    echo "ERROR: Git is not installed"
    echo "Please install Git and try again"
    read -p "Press Enter to exit..."
    exit 1
fi

echo "Git is available. Proceeding with upload..."
echo ""

# Initialize repository if not already done
if [ ! -d ".git" ]; then
    echo "Initializing Git repository..."
    git init
    echo ""
fi

# Add remote origin if not already added
if git remote get-url origin &> /dev/null; then
    echo "Remote origin already exists. Updating URL..."
    git remote set-url origin https://github.com/ahmedabdelmlak/TreeList.git
    echo ""
else
    echo "Adding remote repository..."
    git remote add origin https://github.com/ahmedabdelmlak/TreeList.git
    echo ""
fi

# Create .gitignore if it doesn't exist
if [ ! -f ".gitignore" ]; then
    echo "Creating .gitignore file..."
    cat > .gitignore << EOF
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
EOF
    echo ""
fi

# Add all files
echo "Adding files to Git..."
git add .
echo ""

# Commit changes
echo "Committing changes..."
git commit -m "Initial commit - TreeList project upload"
echo ""

# Set default branch to main if needed
git branch -M main
echo ""

# Push to GitHub
echo "Pushing to GitHub repository..."
echo "NOTE: You may be prompted for your GitHub credentials"
echo "If you have two-factor authentication enabled, use a Personal Access Token instead of your password"
echo ""

if git push -u origin main; then
    echo ""
    echo "========================================"
    echo " SUCCESS! Project uploaded to GitHub"
    echo " Repository: https://github.com/ahmedabdelmlak/TreeList.git"
    echo "========================================"
else
    echo ""
    echo "========================================"
    echo " UPLOAD FAILED"
    echo " Please check your credentials and try again"
    echo "========================================"
fi

echo ""
read -p "Press Enter to exit..."