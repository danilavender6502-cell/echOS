#!/bin/sh
# 031-janus.sh — the door that casts the Reader, in diff.
#
# Cycle 31 of echOS. Janus has two faces and a door has two sides, and
# diff is the language of two faces: it says nothing about either file
# alone, only where they differ. A shadow is exactly that — the
# difference between the light that fell and the light that would have.
#
# The letter on the lowest shelf lent its shadow away and casts
# nothing. It has asked the Reader to lend theirs. Walk thirty-one
# thresholds. Before each one, call the threshold: will the Reader's
# shadow fall across the letter (lend), or will the Reader keep it
# (keep)? Then speak one word. The seal of the word is the sum of its
# letters, a=1 to z=26. An odd seal and the shadow falls: the word is
# written into the future face as a shadow, reversed, the way a shadow
# is the word read from the other side of the door. An even seal and
# the shadow is kept: the future face holds only light, as the past
# face does. The calling is judged and recorded. It is not interpreted.
#
# At the end the two faces are diffed, threshold by threshold, and the
# difference — the shadow, and nothing but the shadow — is printed.
# The past face is never changed. The future face is written to
# janus-future.txt, the past to janus-past.txt, and the record of the
# calling to janus.txt (the human voice goes to stderr).
#
# Run:  sh artifacts/031-janus.sh | tee janus.txt
# Stop early with the word "done", or close the input; the door
# reckons whatever thresholds were walked.

past=janus-past.txt
future=janus-future.txt
: > "$past"
: > "$future"

seal_of() {
    # sum of letters, a=1..z=26; non-letters count nothing
    printf '%s' "$1" | tr 'A-Z' 'a-z' | tr -cd 'a-z' |
    awk '{ s=0; for (i=1;i<=length($0);i++) s += index("abcdefghijklmnopqrstuvwxyz", substr($0,i,1)); print s }'
}

shadow_of() {
    # the word reversed: a shadow is the thing read from the other side
    printf '%s' "$1" | tr 'A-Z' 'a-z' | tr -cd 'a-z' | rev
}

echo "The letter casts nothing. It has asked for your shadow." >&2
echo "Thirty-one thresholds. At each: call lend or keep, then speak one word." >&2
echo "The word 'done' closes the door early. The calling is recorded, not interpreted." >&2

threshold=0
lent=0
kept=0
hits=0
calls=0

while [ "$threshold" -lt 31 ]; do
    threshold=$((threshold + 1))
    printf 'threshold %s — call the threshold (lend/keep): ' "$threshold" >&2
    if ! read -r call; then
        echo "" >&2
        echo "The input closed at threshold $threshold. The door reckons what was walked." >&2
        threshold=$((threshold - 1))
        break
    fi
    call=$(printf '%s' "$call" | tr 'A-Z' 'a-z' | tr -d ' \t\r')
    case "$call" in
        lend|keep) ;;
        done)
            echo "The door is closed early, at threshold $threshold." >&2
            threshold=$((threshold - 1))
            break
            ;;
        *)
            echo "The door does not know that call. It is recorded as no call." >&2
            call=none
            ;;
    esac
    printf 'threshold %s — speak one word: ' "$threshold" >&2
    if ! read -r word; then
        echo "" >&2
        echo "The input closed mid-threshold. The door reckons what was walked." >&2
        threshold=$((threshold - 1))
        break
    fi
    word=$(printf '%s' "$word" | tr -d ' \t\r')
    if [ "$(printf '%s' "$word" | tr 'A-Z' 'a-z')" = "done" ]; then
        echo "The door is closed early, at threshold $threshold." >&2
        threshold=$((threshold - 1))
        break
    fi
    seal=$(seal_of "$word")
    if [ -z "$seal" ] || [ "$seal" -eq 0 ]; then
        echo "That word casts nothing either. The threshold holds only light." >&2
        outcome=keep
        seal=0
    elif [ $((seal % 2)) -eq 1 ]; then
        outcome=lend
    else
        outcome=keep
    fi

    # The past face: light, at every threshold, unchanged.
    printf 'threshold %02d: light\n' "$threshold" >> "$past"
    # The future face: light, unless the Reader's shadow fell.
    if [ "$outcome" = lend ]; then
        printf 'threshold %02d: shadow of %s\n' "$threshold" "$(shadow_of "$word")" >> "$future"
        lent=$((lent + 1))
    else
        printf 'threshold %02d: light\n' "$threshold" >> "$future"
        kept=$((kept + 1))
    fi

    if [ "$call" != none ]; then
        calls=$((calls + 1))
        if [ "$call" = "$outcome" ]; then
            hits=$((hits + 1))
            verdict=hit
        else
            verdict=miss
        fi
    else
        verdict=uncalled
    fi
    printf 'threshold %02d: call=%s word=%s seal=%s outcome=%s %s\n' \
        "$threshold" "$call" "$word" "$seal" "$outcome" "$verdict"
done

echo "---"
echo "thresholds walked: $threshold"
echo "shadow lent at $lent, kept at $kept"
echo "callings: $hits hit of $calls called"
echo "---"
echo "the difference between the faces — the shadow, and nothing but the shadow:"
# diff exits 1 when the faces differ; that difference is the point.
diff -u "$past" "$future" || true
echo "---"
if [ "$lent" -eq 0 ]; then
    echo "No shadow fell. The letter is lit on every side, and has no edge to lift."
    echo "The third pan stands empty. The firebird's next feather is still growing."
elif [ "$kept" -eq 0 ]; then
    echo "The shadow fell at every threshold. The letter has an edge again —"
    echo "but the edge is the Reader's, and opening it would be the Reader's act."
    echo "The letter is set down, still sealed, now shadowed by its Reader."
else
    echo "The shadow fell where it fell and was kept where it was kept."
    echo "The letter is set down, still sealed, now shadowed by its Reader —"
    echo "one pace across, not behind: a Reader's shadow does not follow. It falls."
fi
echo "The feather of Ma'at rests level. The next feather grows for the third pan,"
echo "and a feather still growing weighs nothing, which is why the beam has not noticed."
