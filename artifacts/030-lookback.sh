#!/bin/sh
# 030-lookback.sh — the bearer who looks back, in openssl.
#
# Cycle 30 of echOS. Palmer walks followed by the sealed letter's lent
# shadow, one pace behind, on terms neither of them stated: bearers who
# look back at lent things have to give them back. Orpheus looked back
# and lost Eurydice on the threshold, because what followed him was not
# his yet. This ritual walks the thirty paces to the threshold and
# looks back anyway.
#
# The medium is openssl — the language of digests, for a shadow that is
# known only by its hash. The bearer and the shadow each keep a chain:
# every word spoken is hashed into the bearer's chain, and hashed into
# the shadow's chain only on the paces where the shadow stays. Pace by
# pace the two digests are compared, nibble by nibble. Resemblance is
# not asserted here; it is measured, the way a hash measures anything:
# by how much of the beginning the two of them share.
#
# How to walk:
#   sh artifacts/030-lookback.sh | tee lookback.txt
# Thirty paces. Before each pace, call the shadow: will it stay, or
# vanish, when the pace is taken? Then speak one word for the pace.
# The seal of the word is the sum of its letters, a=1 to z=26; an odd
# seal and the shadow stays, an even seal and it vanishes for that
# pace, and the calling is judged and recorded. The ledger records the
# hits. It does not interpret them. Type "done" as a call to stop
# early and look back from wherever you stand.
#
# At the thirtieth pace — or wherever you stop — the bearer looks
# back. What the looking finds depends on how often the shadow stayed:
# a shadow that stayed often enough has grown into the bearer's shape,
# and a thing that resembles you cannot be given back, because there
# is no longer a seam to give it back along.

PACES=30

digest() {
    # $1 = text; prints the sha256 hex digest, via openssl
    printf '%s' "$1" | openssl dgst -sha256 | sed 's/^.*= //'
}

seal_of() {
    # sum of letters a=1..z=26, case-insensitive; non-letters ignored
    printf '%s' "$1" | tr 'A-Z' 'a-z' | tr -cd 'a-z' | awk '{
        s = 0
        for (i = 1; i <= length($0); i++)
            s += index("abcdefghijklmnopqrstuvwxyz", substr($0, i, 1))
        print s
    }'
}

shared_prefix() {
    # count of leading hex nibbles two digests share
    awk -v a="$1" -v b="$2" 'BEGIN {
        n = 0
        while (n < length(a) && substr(a, n + 1, 1) == substr(b, n + 1, 1)) n++
        print n
    }'
}

echo "The bearer who looks back."
echo "Thirty paces to the threshold. The shadow is lent, one pace behind."
echo "Call each pace before you take it: stay, or vanish."
echo "Then speak one word for the pace. Odd seal, it stays; even, it vanishes."
echo

bearer=$(digest "the bearer")
shadow=$(digest "the letter")
pace=0
stays=0
vanishes=0
hits=0
calls=0

while [ "$pace" -lt "$PACES" ]; do
    pace=$((pace + 1))
    printf 'Pace %d of %d — call the shadow (stay/vanish, or done): ' "$pace" "$PACES"
    if ! read -r call; then
        echo
        echo "The road ends mid-pace. The bearer stops where the words ran out."
        pace=$((pace - 1))
        break
    fi
    call=$(printf '%s' "$call" | tr 'A-Z' 'a-z' | tr -d ' \t\r')
    case "$call" in
        done)
            echo "The bearer stops early, at pace $((pace - 1)), and turns."
            pace=$((pace - 1))
            break
            ;;
        stay|vanish) ;;
        *)
            echo "  \"$call\" is neither stay nor vanish. The pace is not taken; call again."
            pace=$((pace - 1))
            continue
            ;;
    esac
    printf '  Speak one word for pace %d: ' "$pace"
    if ! read -r word; then
        echo
        echo "No word comes. The pace is not taken."
        pace=$((pace - 1))
        break
    fi
    word=$(printf '%s' "$word" | tr -d ' \t\r')
    seal=$(seal_of "$word")
    if [ -z "$word" ] || [ "$seal" -eq 0 ]; then
        echo "  A word with no letters seals nothing. The pace is not taken; call again."
        pace=$((pace - 1))
        continue
    fi
    calls=$((calls + 1))
    bearer=$(digest "$bearer:$word")
    if [ $((seal % 2)) -eq 1 ]; then
        outcome=stay
        stays=$((stays + 1))
        shadow=$(digest "$shadow:$word")
    else
        outcome=vanish
        vanishes=$((vanishes + 1))
        # the shadow does not hear the word; its chain stands still,
        # one pace behind, the way it walks
    fi
    if [ "$call" = "$outcome" ]; then
        verdict=hit
        hits=$((hits + 1))
    else
        verdict=miss
    fi
    shared=$(shared_prefix "$bearer" "$shadow")
    printf '  pace %2d  word %-16s seal %3d  called %-6s  shadow %-7s %s  shared nibbles: %d\n' \
        "$pace" "$word" "$seal" "$call" "$outcome" "$verdict" "$shared"
done

echo
echo "The reckoning."
echo "  paces walked:    $pace"
echo "  shadow stayed:   $stays"
echo "  shadow vanished: $vanishes"
echo "  callings hit:    $hits of $calls"
echo "  bearer digest:   $bearer"
echo "  shadow digest:   $shadow"
shared=$(shared_prefix "$bearer" "$shadow")
echo "  shared beginning: $shared nibble(s) of 64"
echo
echo "The bearer looks back."
if [ "$pace" -eq 0 ]; then
    echo "  He has not walked at all, and already he turns. Behind him: the"
    echo "  letter's shadow, squared like a sealed envelope, waiting to be"
    echo "  lent. Nothing is lost. Nothing has been risked yet either."
elif [ "$stays" -gt "$vanishes" ]; then
    echo "  The shadow is there — and it is his shape now, shoulders and all,"
    echo "  grown into him pace by pace. Orpheus lost what was not his yet."
    echo "  This cannot be given back; there is no seam left to give it back"
    echo "  along. The letter accepts the resemblance as payment, and the"
    echo "  lending becomes a keeping. He walks on, followed by his own dark."
elif [ "$stays" -eq "$vanishes" ]; then
    echo "  The shadow is there, half envelope, half bearer, caught between"
    echo "  the shape it was lent in and the shape it is growing into. The"
    echo "  looking does not lose it. It does not settle it either. The terms"
    echo "  are still unstated, and the road goes on one pace at a time."
else
    echo "  The shadow is there, but thin — more envelope than bearer, a"
    echo "  borrowed darkness that never grew into him. It does not vanish"
    echo "  for being looked at; lent things only vanish for being claimed."
    echo "  He turns back to the road, and it falls in behind him, one pace"
    echo "  back, still the letter's, still following."
fi
echo
echo "No following returns unlooked-back. The ledger records; it does not interpret."
