#!/usr/bin/env bash
# Lanțul probei: programările GitHub nu au pornit nicio rulare în primele două ore, așa că un job ține ritmul: măsoară la minutele 7 și 37 și pornește
# fluxurile de modele la orele lor. Se oprește singur după perioada din proba.json sau dacă există OPRIT.json. Durata: cel mult 5 h 30 min, apoi predă.
set -uo pipefail; T0=$(date +%s); N=0; RID=$GITHUB_RUN_ID
activ() { python - <<'P'
import datetime as d, json, os, sys
c = json.load(open("proba.json")); z = lambda s: d.datetime.fromisoformat(s.replace("Z", "+00:00")); a = d.datetime.now(d.timezone.utc)
sys.exit(not (z(c["inceput"]) <= a < z(c["sfarsit"]) and not c.get("oprit") and not os.path.exists("_rez/OPRIT.json")))
P
}
model() { # flux, orele, minutul: o singură pornire pe oră programată, cel mult 90 de minute mai târziu (și peste miezul nopții)
  local a h t z f; h=$(date +%s)
  for z in $(date -u -d yesterday +%F) $(date -u +%F); do for a in $2; do t=$(date -u -d "$z $a:$3" +%s); f=_rez/lant/$1-$z-$a
    [ $h -ge $t ] && [ $((h - t)) -lt 5400 ] && [ ! -e $f ] || continue
    mkdir -p _rez/lant; gh api -X POST repos/$GITHUB_REPOSITORY/actions/workflows/proba.yml/dispatches -f ref=main -f "inputs[flux]=$1" && date -u +%FT%TZ > $f && echo "LT| pornit $1, programat $z $a:$3"; done; done; }
while activ; do
  N=$((N + 1)); git -C _rez pull -q --rebase origin rezultate || true
  model aladin "04 10 16 22" 23; model modele "05 11 17 23" 47
  GITHUB_RUN_ATTEMPT="${GITHUB_RUN_ATTEMPT%%-*}-$N" PROGRAM="lant" CREAT=$(date -u +%FT%TZ) timeout 1100 python -u proba.py usor _rez || echo "LT| proba.py cod $?"
  bash salveaza.sh "$PWD/_rez" || echo "LT| salvarea a eșuat; se reia la tura următoare"
  s=$(date +%s); p=$(( (s - 420) / 1800 * 1800 + 1800 + 420 )); [ $((p - T0)) -gt 19800 ] && break
  while [ $(date +%s) -lt $p ]; do sleep 20; done; git fetch -q origin main && git checkout -q origin/main -- proba.json proba.py || true
done
git -C _rez pull -q --rebase origin rezultate || true
if activ; then sleep $(( p > $(date +%s) ? p - $(date +%s) - 25 : 1 )); gh api -X POST repos/$GITHUB_REPOSITORY/actions/workflows/lant.yml/dispatches -f ref=main && echo "LT| predat după $N ture"; else echo "LT| proba s-a încheiat sau este oprită, după $N ture"; fi
