#!/bin/bash
# Watch list check: every thread prints state + updated_at; "*" = updated since SINCE, then its new comments,
# reviews, review comments and events. gh errors are printed (never swallowed). Threads: edit the two for-loops below.
# Then netdev patchwork (b53, bgmac, Northstar) and the 6.18/6.12 stable ChangeLogs since SINCE. Needs gh, curl, python3.
# Usage: watchlist.sh SINCE   (e.g. 2026-12-06T07:53:00Z = the time of the previous check)
SINCE=${1:?usage: $0 SINCE (ISO UTC, e.g. 2026-12-06T07:53:00Z)}
chk() { # repo num
  local r=$1 n=$2 out
  if ! out=$(gh api "repos/$r/issues/$n" --jq '[.state, .updated_at, .title[0:60], (.pull_request.merged_at // (if .pull_request then "-" else "issue" end))] | @tsv' 2>&1); then
    echo "ERROR $r#$n: $out"; return; fi
  IFS=$'\t' read -r st up ti mg <<<"$out"
  flag=" "; [[ "$up" > "$SINCE" ]] && flag="*"
  printf '%s %-22s #%-6s %-7s upd %s merged %s  %s\n' "$flag" "$r" "$n" "$st" "$up" "$mg" "$ti"
  if [[ $flag == "*" ]]; then
    gh api "repos/$r/issues/$n/comments?since=$SINCE&per_page=50" --jq '.[] | "    C \(.created_at) \(.user.login): \(.body[0:400] | gsub("\r?\n"; " / "))"' 2>&1 | sed 's/^/ /'
    [[ $mg != issue ]] && gh api "repos/$r/pulls/$n/reviews?per_page=100" --jq ".[] | select(.submitted_at > \"$SINCE\") | \"    R \(.submitted_at) \(.user.login) \(.state): \(.body[0:300] | gsub(\"\r?\n\"; \" / \"))\"" 2>&1
    [[ $mg != issue ]] && gh api "repos/$r/pulls/$n/comments?since=$SINCE&per_page=100" --jq '.[] | "    RC \(.created_at) \(.user.login) \(.path): \(.body[0:300] | gsub("\r?\n"; " / "))"' 2>&1
    gh api "repos/$r/issues/$n/events?per_page=100" --jq ".[] | select(.created_at > \"$SINCE\") | \"    E \(.created_at) \(.actor.login // \"-\") \(.event)\"" 2>&1
  fi
}
B=aleferri/b43-next
for n in 175 173 170 169 168 167 166 162 161 158 149 148 144 137 135 134 124 123 122 119 111 109 107 106 105 104 102 40 95 91 90 87 20 77 76 86 54 18; do chk $B $n; done
echo "--- b43-next other issues/PRs updated since $SINCE:"
gh api "repos/$B/issues?state=all&since=$SINCE&per_page=50" --jq '.[] | "  #\(.number) \(.state) \(.updated_at) \(.user.login) \(if .pull_request then "PR" else "issue" end): \(.title)"' 2>&1
echo "--- b43-next commits since $SINCE:"
gh api "repos/$B/commits?since=$SINCE&per_page=50" --jq '.[] | "  \(.sha[0:7]) \(.commit.committer.date) \(.commit.author.name): \(.commit.message | split("\n")[0])"' 2>&1
echo "--- b43-next main head:"; gh api repos/$B/commits/main --jq '"  \(.sha[0:7]) \(.commit.committer.date)"' 2>&1
# aleferri's OpenWrt fork (12-16: b43-next CALSTAT package option, default y, + START=11 init script on branch a4100n
# 24a98967a6; generic-x86 e202696dc8): commits since SINCE on every branch, to see if it moves towards #26717.
echo "--- aleferri/openwrt-dev, commits since SINCE per branch:"
if ! brs=$(gh api 'repos/aleferri/openwrt-dev/branches?per_page=100' --jq '.[].name' 2>&1); then echo "  ERROR: $brs"; else
  for br in $brs; do gh api "repos/aleferri/openwrt-dev/commits?sha=$br&since=$SINCE&per_page=30" --jq ".[] | \"  $br \(.sha[0:10]) \(.commit.committer.date): \(.commit.message | split(\"\\n\")[0])\"" 2>&1; done
fi
O=openwrt/openwrt
for n in 27550 26717 27237 27276 27206 27196 27148 26789 25131 26970 27092 26806 12904 25164; do chk $O $n; done

# --- netdev patchwork: patches (any state) submitted since SINCE whose name matches a term; errors printed.
PW_SINCE=${SINCE%Z}
echo "--- netdev patchwork since $SINCE (b53 / bgmac / Northstar):"
for q in b53 bgmac northstar bcm53xx bcm5301 bcm4708 "flow accelerator"; do
  url="https://patchwork.kernel.org/api/patches/?project=netdevbpf&q=$(printf %s "$q" | sed 's/ /%20/g')&since=$PW_SINCE&order=date&per_page=50"
  if ! js=$(curl -sfS --max-time 60 "$url" 2>&1); then echo "  ERROR patchwork q=$q: $js"; continue; fi
  printf '%s' "$js" | python3 -I -c '
import sys, json
q = sys.argv[1]
try:
    d = json.load(sys.stdin)
except Exception as e:
    print("  ERROR patchwork q=%s: bad JSON: %s" % (q, e)); sys.exit()
print("  q=%-16s %d new" % (q, len(d)))
for p in d:
    print("    %s %-18s %s | %s\n      %s" % (p["date"][:16], p["state"], p["submitter"]["name"], p["name"][:110], p["web_url"]))
' "$q"
done
# Latest matching patches regardless of date, so a broken query shows up as an empty or odd list:
echo "  (sanity: newest b53 patch) $(curl -sfS --max-time 60 'https://patchwork.kernel.org/api/patches/?project=netdevbpf&q=b53&order=-date&per_page=1' 2>&1 | python3 -I -c 'import sys,json
try: p=json.load(sys.stdin)[0]; print(p["date"][:16], p["name"][:90])
except Exception as e: print("ERROR", e)')"

# --- stable: every 6.18 / 6.12 stable released since SINCE; its ChangeLog subjects grepped for our areas.
echo "--- stable releases since $SINCE (ChangeLog subjects: b53 bgmac bcm53xx/5301x/4708 Northstar bcma ssb b43 nvram):"
since_s=$(date -ud "$SINCE" +%s)
if ! rel=$(curl -sfS --max-time 60 https://www.kernel.org/releases.json 2>&1); then echo "  ERROR releases.json: $rel"; else
  for br in 6.18 6.12; do
    latest=$(printf '%s' "$rel" | python3 -I -c 'import sys,json; br=sys.argv[1]
v=[r["version"] for r in json.load(sys.stdin)["releases"] if r["version"].startswith(br+".")]
print(v[0] if v else "")' $br)
    [[ -z $latest ]] && { echo "  ERROR: no $br in releases.json"; continue; }
    echo "  $br latest = $latest"
    lvl=${latest##*.}
    for ((k = lvl; k > lvl - 6 && k > 0; k--)); do
      v=$br.$k
      if ! cl=$(curl -sfS --max-time 120 "https://cdn.kernel.org/pub/linux/kernel/v6.x/ChangeLog-$v" 2>&1); then
        echo "  ERROR ChangeLog-$v: ${cl:0:200}"; break; fi
      d=$(printf '%s\n' "$cl" | sed -n '0,/^Date:/s/^Date: *//p')
      ds=$(date -d "$(awk '{print $2, $3, $5, $4, $6}' <<<"$d")" +%s 2>/dev/null) || { echo "  ERROR ChangeLog-$v: cannot parse date '$d'"; break; }
      (( ds <= since_s )) && break
      echo "  $v ($(date -ud "@$ds" +%F)):"
      hits=$(printf '%s\n' "$cl" | awk '/^Date:/{getline; getline; print}' | sed 's/^ *//' |
        grep -iE 'b53|bgmac|bcm53|bcm5301|bcm4708|northstar|\bbcma\b|\bssb\b|\bb43|brcm.?nvram|nvmem.*brcm' | sort -u)
      [[ -n $hits ]] && printf '    %s\n' "${hits//$'\n'/$'\n'    }" || echo "    (nothing for us)"
    done
  done
fi
