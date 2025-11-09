#!/bin/bash

# Script to help with releasing new versions

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== Modern Hosts Editor - Release Script ===${NC}\n"

# Check if version argument is provided
if [ -z "$1" ]; then
    echo -e "${RED}Error: Version number is required${NC}"
    echo "Usage: ./release.sh <version>"
    echo "Example: ./release.sh 1.2.0"
    exit 1
fi

VERSION=$1

# Validate semantic versioning format
if ! [[ $VERSION =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo -e "${RED}Error: Invalid version format${NC}"
    echo "Version must follow semantic versioning (e.g., 1.2.0)"
    exit 1
fi

echo -e "${YELLOW}Preparing release for version ${VERSION}${NC}\n"

# Check if git working directory is clean
if [[ -n $(git status -s) ]]; then
    echo -e "${RED}Error: Git working directory is not clean${NC}"
    echo "Please commit or stash your changes first"
    exit 1
fi

# Update version in package.json
echo -e "${GREEN}1. Updating version in package.json...${NC}"
npm version $VERSION --no-git-tag-version

# Build the application
echo -e "\n${GREEN}2. Building application...${NC}"
npm run build:renderer

# Create git commit
echo -e "\n${GREEN}3. Creating git commit...${NC}"
git add package.json package-lock.json
git commit -m "chore: bump version to ${VERSION}"

# Create git tag
echo -e "\n${GREEN}4. Creating git tag v${VERSION}...${NC}"
git tag -a "v${VERSION}" -m "Release version ${VERSION}"

# Push changes
echo -e "\n${GREEN}5. Pushing changes to remote...${NC}"
read -p "Push to remote repository? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    git push origin main
    git push origin "v${VERSION}"
    echo -e "${GREEN}✓ Pushed to remote${NC}"
else
    echo -e "${YELLOW}⚠ Skipped pushing to remote${NC}"
    echo -e "${YELLOW}  Don't forget to push manually:${NC}"
    echo -e "  git push origin main"
    echo -e "  git push origin v${VERSION}"
fi

# Build and publish release
echo -e "\n${GREEN}6. Building release packages...${NC}"
read -p "Build and publish to GitHub Releases? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    if [ -z "$GH_TOKEN" ]; then
        echo -e "${RED}Error: GH_TOKEN environment variable is not set${NC}"
        echo "Please set your GitHub token:"
        echo "export GH_TOKEN=your_github_token"
        exit 1
    fi
    
    npm run builder -- --publish always
    echo -e "${GREEN}✓ Release published${NC}"
else
    npm run builder
    echo -e "${YELLOW}⚠ Built packages without publishing${NC}"
    echo -e "${YELLOW}  You can publish manually later with:${NC}"
    echo -e "  npm run builder -- --publish always"
fi

echo -e "\n${GREEN}=== Release process completed! ===${NC}"
echo -e "\nRelease Summary:"
echo -e "  Version: ${GREEN}${VERSION}${NC}"
echo -e "  Tag: ${GREEN}v${VERSION}${NC}"
echo -e "  Packages: ${GREEN}release/${NC}"
echo -e "\nNext steps:"
echo -e "  1. Check GitHub Releases page"
echo -e "  2. Edit release notes if needed"
echo -e "  3. Test auto-update with installed app"
