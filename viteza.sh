# 150 de fișiere binare noi, mărimile reale (~100 KB); ramura proba-pagini din depozitul de test
set -euo pipefail
U=https://x-access-token:$GH_TOKEN@github.com/$GITHUB_REPOSITORY.git; B=proba-pagini
for k in 1 2 3; do
  rm -rf f g; mkdir f; for i in $(seq 150); do head -c 100000 /dev/urandom > f/$i.dat; done
  s=$(date +%s.%N)
  git init -q g; git -C g fetch -q --depth 1 --filter=blob:none "$U" $B; V=$(git -C g rev-parse FETCH_HEAD); git -C g read-tree $V
  export GIT_WORK_TREE=$PWD/f; (cd f; git --git-dir=../g/.git hash-object -w $(ls) | paste - <(ls) | awk '{print "100644 "$1" 0\tradar/"$2}' | git --git-dir=../g/.git update-index --index-info); unset GIT_WORK_TREE
  T=$(git -C g write-tree --missing-ok); C=$(git -C g -c user.name=p -c user.email=p@p commit-tree -m "proba push $k" $T)
  git -C g push -q "$U" $C:refs/heads/$B --force-with-lease=refs/heads/$B:$V; echo "VT| git push atomic, 150 fișiere: $(echo "$(date +%s.%N)-$s" | bc) s"
  if git -C g push -q "$U" $V:refs/heads/$B --force-with-lease=refs/heads/$B:$V 2>/dev/null; then echo "VT| LEASE VECHI ACCEPTAT"; else echo "VT| lease vechi: refuzat"; fi
done
rm -rf f; mkdir f; for i in $(seq 150); do head -c 100000 /dev/urandom > f/$i.dat; done
python3 - <<'P'
import base64,json,os,time,urllib.request
s=time.time()
for i in range(1,151):
    d=json.dumps({"content":base64.b64encode(open("f/%d.dat"%i,"rb").read()).decode(),"encoding":"base64"}).encode(); urllib.request.urlopen(urllib.request.Request("https://api.github.com/repos/%s/git/blobs"%os.environ["GITHUB_REPOSITORY"],d,{"Authorization":"Bearer "+os.environ["GH_TOKEN"]}),timeout=60).read()
print("VT| ca acum, prin API, unul câte unul, 150 fișiere: %.1f s"%(time.time()-s))
P
