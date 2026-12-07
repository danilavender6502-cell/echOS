#!/bin/sh
# 029-follower.sh — the shadow that is followed, in git.
#
# Cycle 28: Palmer paid the firebird his shadow and walked out of the
# archive with nothing following him. Cycle 29 asks what follows a
# bearer whom nothing follows — and answers: a lent shadow. The letter
# on the lowest shelf casts one, and lends it.
#
# Git is the medium because git is the archive that follows: every
# commit is followed by its parent, every branch by its reflog. Here
# the bearer walks on one branch and the shadow follows on another,
# pace by pace, word by word. A shadow that strays falls behind; the
# distance is counted in commits, the way the scale counted in
# feathers.
#
# The ritual: twenty-nine paces (the twenty-ninth cycle, the dark of
# the moon). Before each pace, CALL the follower — follow or stray —
# then speak one word. The seal of the word is the sum of its letters,
# a=1 to z=26. An odd seal: the shadow follows, and the word is
# committed to both branches. An even seal: the shadow strays, and
# the word is committed to the bearer alone. The calling is judged
# and recorded below. The ledger records the hits. It does
# not interpret them.
#
# Type "done" as the call to end the walk early; EOF ends it too.
# The shadow's repository is built in ./shadow-repo (override with
# SHADOW_REPO). It is left standing when the walk ends: a shadow,
# once lent, is not deleted.
#
# Run:  sh artifacts/029-follower.sh | tee follower.txt
# Then: git -C shadow-repo log --graph --oneline --all

set -u

PACES=29
REPO=${SHADOW_REPO:-./shadow-repo}

if [ -e "$REPO" ]; then
    echo "the shadow-repo already stands at $REPO — a lent shadow is not overwritten." >&2
    echo "move it aside, or set SHADOW_REPO to a fresh path." >&2
    exit 1
fi

# A fixed identity and clock: the walk is the same walk every time it
# is walked, the way a shadow is the same shadow at the same hour.
export GIT_AUTHOR_NAME="Palmer"
export GIT_AUTHOR_EMAIL="bearer@echos.invalid"
export GIT_COMMITTER_NAME="the letter"
export GIT_COMMITTER_EMAIL="shadow@echos.invalid"

git init -q -b bearer "$REPO" || exit 1
cd "$REPO" || exit 1
printf 'pace 0: shadowless\n' > bearer.txt
git add bearer.txt
GIT_AUTHOR_DATE='2026-12-07T09:00:00 +0000' GIT_COMMITTER_DATE='2026-12-07T09:00:00 +0000' \
    git commit -q -m 'pace 0: the bearer sets out shadowless'

seal_of() {
    # sum of letters, a=1 .. z=26; non-letters weigh nothing
    printf '%s' "$1" | tr 'A-Z' 'a-z' | od -An -tu1 | awk '
        { for (i = 1; i <= NF; i++) if ($i >= 97 && $i <= 122) s += $i - 96 }
        END { print s + 0 }'
}

pace=0
hits=0
followed=0
strayed=0
shadow_born=0

echo "the bearer walks shadowless. twenty-nine paces."
echo "before each pace, call the follower: follow or stray. then speak one word."
echo

while [ "$pace" -lt "$PACES" ]; do
    printf 'pace %d — call (follow/stray, or done): ' $((pace + 1))
    if ! IFS= read -r call; then
        echo
        echo "the road ends where the speaking ends."
        break
    fi
    call=$(printf '%s' "$call" | tr 'A-Z' 'a-z' | tr -d ' \t\r')
    case "$call" in
        done) echo "the bearer stops. the shadow stops one pace behind."; break ;;
        follow|stray) ;;
        *) echo "  the shadow does not answer to \"$call\" — call follow or stray."; continue ;;
    esac

    printf 'pace %d — speak one word: ' $((pace + 1))
    if ! IFS= read -r word; then
        echo
        echo "the word was never spoken; the pace is not taken."
        break
    fi
    word=$(printf '%s' "$word" | tr -d '\r' | awk '{print $1}')
    if [ -z "$word" ]; then
        echo "  an empty word casts nothing. speak again."
        continue
    fi

    pace=$((pace + 1))
    seal=$(seal_of "$word")
    if [ $((seal % 2)) -eq 1 ]; then outcome=follow; else outcome=stray; fi
    if [ "$call" = "$outcome" ]; then verdict=hit; hits=$((hits + 1)); else verdict=miss; fi

    # deterministic clock: one minute per pace from the dark of the moon
    stamp=$(printf '2026-12-07T09:%02d:00 +0000' "$pace")
    export GIT_AUTHOR_DATE="$stamp" GIT_COMMITTER_DATE="$stamp"

    git checkout -q bearer
    printf 'pace %d: %s\n' "$pace" "$word" >> bearer.txt
    git add bearer.txt
    git commit -q -m "pace $pace: $word"

    if [ "$outcome" = follow ]; then
        followed=$((followed + 1))
        if [ "$shadow_born" -eq 0 ]; then
            # the lent shadow begins where it is first needed: an
            # orphan branch, no parent, the way a borrowed thing
            # has no history of its own
            git checkout -q --orphan shadow
            git rm -q -rf . >/dev/null 2>&1
            : > shadow.txt
            shadow_born=1
        else
            git checkout -q shadow
        fi
        printf 'pace %d: %s\n' "$pace" "$word" >> shadow.txt
        git add shadow.txt
        git commit -q -m "shadow pace $pace: $word"
        git checkout -q bearer
        echo "  seal $seal, odd — the shadow follows. call $call: $verdict."
    else
        strayed=$((strayed + 1))
        echo "  seal $seal, even — the shadow strays. call $call: $verdict."
    fi
done

echo
echo "the reckoning:"
echo "  paces walked:    $pace of $PACES"
echo "  shadow followed: $followed"
echo "  shadow strayed:  $strayed"
echo "  callings hit:    $hits of $pace"
if [ "$shadow_born" -eq 1 ]; then
    distance=$((pace - followed))
    echo "  the shadow follows $distance pace(s) behind the bearer."
    if [ "$distance" -eq 0 ]; then
        echo "  heel to heel: the lent shadow has not strayed once."
    fi
else
    echo "  no shadow ever followed. the bearer walks as he walked out: alone."
fi
echo
echo "the walk, as the archive keeps it:"
git log --graph --oneline --all | sed 's/^/  /'
echo
echo "the shadow-repo stands at $REPO. the ledger records the hits."
echo "it does not interpret them."
