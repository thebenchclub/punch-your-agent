#!/bin/bash

# ============================================================
# PUNCH YOUR AGENT — GitHub Deploy Script
# Run this once from your Downloads folder
# ============================================================

echo ""
echo "🥊 Punch Your Agent — Deploy to GitHub"
echo "======================================="
echo ""

# Ask for GitHub token
echo "Paste your GitHub Personal Access Token and press Enter:"
echo "(Get one at: github.com/settings/tokens → Generate new token → check 'repo')"
echo ""
read -s GITHUB_TOKEN

echo ""
echo "→ Creating repo structure..."

# Create folder
mkdir -p ~/punch-your-agent
cd ~/punch-your-agent

# Check for the HTML files in Downloads
if [ -f ~/Downloads/pya-fight-club-houston.html ]; then
  cp ~/Downloads/pya-fight-club-houston.html ./index.html
  echo "✓ Homepage copied"
else
  echo "⚠️  Could not find pya-fight-club-houston.html in Downloads"
  echo "   Download it from Claude and re-run this script"
  exit 1
fi

if [ -f ~/Downloads/pya-seo-copy-v2.html ]; then
  cp ~/Downloads/pya-seo-copy-v2.html ./seo-strategy.html
  echo "✓ SEO strategy copied"
fi

# README
cat > README.md << 'EOF'
# Punch Your Agent

Houston's funniest real estate storytelling podcast.

**Live:** https://punch-your-agent.pages.dev

## Pages
- `index.html` — Homepage
- `seo-strategy.html` — SEO & content strategy
EOF

echo "✓ README created"

# Git setup
git init -q
git config user.email "christy@thebenchclub.ai"
git config user.name "thebenchclub"
git add .
git commit -q -m "Initial commit — Punch Your Agent"
git branch -M main

echo ""
echo "→ Creating GitHub repo..."

# Create the repo via GitHub API
RESPONSE=$(curl -s -w "%{http_code}" \
  -H "Authorization: token $GITHUB_TOKEN" \
  -H "Accept: application/vnd.github.v3+json" \
  https://api.github.com/user/repos \
  -d '{"name":"punch-your-agent","description":"Houston real estate storytelling podcast","private":false}')

HTTP_CODE="${RESPONSE: -3}"

if [ "$HTTP_CODE" = "201" ]; then
  echo "✓ GitHub repo created: github.com/thebenchclub/punch-your-agent"
elif [ "$HTTP_CODE" = "422" ]; then
  echo "✓ Repo already exists — pushing to it"
else
  echo "⚠️  GitHub API returned $HTTP_CODE — check your token has 'repo' scope"
  exit 1
fi

# Push
git remote add origin https://thebenchclub:$GITHUB_TOKEN@github.com/thebenchclub/punch-your-agent.git 2>/dev/null || \
git remote set-url origin https://thebenchclub:$GITHUB_TOKEN@github.com/thebenchclub/punch-your-agent.git

echo ""
echo "→ Pushing to GitHub..."
git push -u origin main -q

echo ""
echo "============================================"
echo "✅ Done! Repo is live:"
echo "   github.com/thebenchclub/punch-your-agent"
echo ""
echo "NEXT: Connect Cloudflare Pages (2 min)"
echo "  1. dash.cloudflare.com"
echo "  2. Workers & Pages → Create application"
echo "  3. Pages → Connect to Git"
echo "  4. Select: thebenchclub/punch-your-agent"
echo "  5. Build command:        exit 0"
echo "  6. Build output dir:     /"
echo "  7. Save and Deploy"
echo ""
echo "Your live URL will be: punch-your-agent.pages.dev"
echo "============================================"
echo ""
