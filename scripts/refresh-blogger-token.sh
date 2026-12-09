#!/bin/bash -x

# Create a new token
cd ~/fragments-and-unity
BLOGGER_CLIENT_ID="$(node -p 'require("./.blogger-credentials.json").client_id')" \
BLOGGER_CLIENT_SECRET="$(node -p 'require("./.blogger-credentials.json").client_secret')" \
./scripts/setup-linux.sh npm run blogger:auth

# Update the GitHub secrets
R=Warwick-Allen/fragments-and-unity
for k in client_id client_secret refresh_token; do
  node -p "require('./.blogger-credentials.json').$k" \
    | gh secret set "BLOGGER_${k^^}" -R "$R"
done

# Check it works
./scripts/setup-linux.sh npm run sync:blogger -- --dry-run      # local copy
gh workflow run sync-blogger.yml -R Warwick-Allen/fragments-and-unity   # Actions copy
gh run watch -R Warwick-Allen/fragments-and-unity
