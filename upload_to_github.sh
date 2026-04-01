#!/bin/bash
# ============================================================
#  GitHub Upload Script — UVM Verification Project (Final)
#  Run this script from inside the Modified_compressed folder
# ============================================================

TOKEN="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"
USERNAME="basselmahmoud1"
GIT_NAME="Bassel Mahmoud Ahmed"
GIT_EMAIL="basselmahmoud1@gmail.com"
REPO_NAME="UVM-Verification-RAM-SPI"
DESCRIPTION="UVM-based functional verification of RAM and SPI Slave with Wrapper integration using SystemVerilog"

# ── Step 1: Create the repository ───────────────────────────
echo "📦 Creating repository: $REPO_NAME ..."
curl -s -X POST \
  -H "Authorization: token $TOKEN" \
  -H "Accept: application/vnd.github.v3+json" \
  -H "Content-Type: application/json" \
  https://api.github.com/user/repos \
  -d "{
    \"name\": \"$REPO_NAME\",
    \"description\": \"$DESCRIPTION\",
    \"private\": false,
    \"auto_init\": false
  }" | python3 -c "
import sys, json
d = json.load(sys.stdin)
if 'html_url' in d:
    print('✅ Repo created:', d['html_url'])
else:
    print('⚠️ ', d.get('message', 'Unknown response'))
"

# ── Step 2: Configure git identity ──────────────────────────
echo ""
echo "🔧 Configuring git identity..."
git config --global user.name "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"
echo "✅ Identity set: $GIT_NAME <$GIT_EMAIL>"

# ── Step 3: Initialize git and push ─────────────────────────
echo ""
echo "🚀 Pushing files to GitHub..."

if [ ! -f "README.md" ]; then
  echo "❌ ERROR: README.md not found."
  echo "   Make sure you copied README.md into this folder and run the script from inside Modified_compressed/"
  exit 1
fi

git init
git add .
git commit -m "Initial commit — UVM Verification Project (RAM + SPI Slave + Wrapper)"
git branch -M main

# Remove existing remote if any
git remote remove origin 2>/dev/null

git remote add origin "https://$USERNAME:$TOKEN@github.com/$USERNAME/$REPO_NAME.git"
git push -u origin main

echo ""
echo "🎉 Done! Your project is live at:"
echo "   https://github.com/$USERNAME/$REPO_NAME"