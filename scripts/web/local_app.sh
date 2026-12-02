#!/usr/bin/env bash
# un-testers: starts the app of SOURCE_REPO on this runner, for web personas on http://localhost:5173.
# UnFuel, UnMoney and UnSplit only have Google sign-in, which a tester cannot drive. So the app runs
# here on a local Convex backend with its test-only password sign-in on (E2E_AUTH, see the app's
# convex/auth.ts: it exists on a local deployment only), and scripts/web/browser.py signs the
# persona up. Nothing here reaches the real deployment or its data.
# Only start repos you trust: the app runs in the job that later holds the Claude token.
set -euo pipefail
: "${SOURCE_REPO:?source_repo is missing: the app to start (owner/name)}"
APP="${RUNNER_TEMP:-/tmp}/app"   # outside the checkout: the tester can read files there, not the app's source
git clone -q --depth 1 ${REF:+--branch "$REF"} "https://github.com/$SOURCE_REPO" "$APP"   # REF: a branch or a tag
cd "$APP"
if [ -f bun.lock ]; then npm install -g --silent bun && bun install --frozen-lockfile; else npm ci --silent; fi

export CONVEX_AGENT_MODE=anonymous   # a local backend, no Convex account
nohup npx convex dev > convex.log 2>&1 &
for _ in $(seq 1 240); do grep -qi 'functions ready' convex.log && break; sleep 1; done
grep -qi 'functions ready' convex.log || { tail -40 convex.log; echo "::error::The Convex backend of $SOURCE_REPO did not start"; exit 1; }

# The keys Convex Auth signs sessions with (what the apps' scripts/gen-auth-keys.mjs makes), made
# here because UnMoney has no such script. Their values never reach the log.
node -e '
const { generateKeyPairSync } = require("crypto"), { execFileSync } = require("child_process");
const { privateKey, publicKey } = generateKeyPairSync("rsa", { modulusLength: 2048 });
const set = (k, v) => execFileSync("npx", ["convex", "env", "set", k, "--", v], { stdio: ["ignore", "ignore", "inherit"] });
set("JWT_PRIVATE_KEY", privateKey.export({ type: "pkcs8", format: "pem" }).trimEnd().replace(/\n/g, " "));
set("JWKS", JSON.stringify({ keys: [{ use: "sig", ...publicKey.export({ format: "jwk" }) }] }));
'
npx convex env set SITE_URL http://localhost:5173 > /dev/null
npx convex env set E2E_AUTH 1 > /dev/null

# The production build, as users get it, plus the sign-in hook (VITE_E2E_AUTH)
VITE_E2E_AUTH=1 npx vite build > build.log 2>&1 || { tail -40 build.log; echo "::error::$SOURCE_REPO did not build"; exit 1; }
nohup npx vite preview --port 5173 --strictPort > preview.log 2>&1 &
for _ in $(seq 1 60); do curl -sf -o /dev/null http://localhost:5173 && { echo "$SOURCE_REPO is up on http://localhost:5173"; exit 0; }; sleep 1; done
tail -20 preview.log; echo "::error::$SOURCE_REPO did not answer on http://localhost:5173"; exit 1
