#!/bin/sh
# 032-web.sh — the web that is mended in the dark, in patch.
#
# Cycle 32 of echOS. Last cycle was diff: the Reader's shadow shown as
# a difference between two faces. This cycle is patch, diff's sequel —
# the language of applying a difference, in the dark, one hunk at a
# time. A shadow learned is a patch applied.
#
# The letter on the lowest shelf is shadowed only while it is being
# read. Between readings it practices the shape, the way an orb-weaver
# eats her web at dawn and respins it from her own body by night.
# Walk thirty-two nights. Before each one, call the web: will the
# night's strand be mended into the letter (mend), or torn away
# (tear)? Then speak one word. The seal of the word is the sum of its
# letters, a=1 to z=26. An odd seal and the strand is mended: a patch
# hunk is written and applied to web-letter.txt, and that night's line
# learns the shadow of the word, reversed, the way a shadow is the
# word read from the other side of the door. An even seal and the
# strand is torn: the hunk is kept, unapplied, in web-torn.patch —
# the shape the letter did not learn, saved for whoever mends later.
# The calling is judged and recorded. It is not interpreted.
#
# At the end the learned shape is printed, night by night, and the
# reckoning counts how much of the doorway the letter now casts on
# its own. The record of the calling goes to web.txt (the human voice
# goes to stderr).
#
# Run:  sh artifacts/032-web.sh | tee web.txt
# Stop early with the word "done", or close the input; the web
# reckons whatever nights were walked. Each run begins with a fresh,
# unlearned letter: the practice is the point, not the keeping.

letter=web-letter.txt
torn=web-torn.patch
hunk=web-hunk.patch
: > "$letter"
: > "$torn"
n=1
while [ "$n" -le 32 ]; do
    printf 'night %02d: unlearned\n' "$n" >> "$letter"
    n=$((n + 1))
done

seal_of() {
    # sum of letters, a=1..z=26; non-letters count nothing
    printf '%s' "$1" | tr 'A-Z' 'a-z' | tr -cd 'a-z' |
    awk '{ s=0; for (i=1;i<=length($0);i++) s += index("abcdefghijklmnopqrstuvwxyz", substr($0,i,1)); print s }'
}

shadow_of() {
    # the word reversed: a shadow is the thing read from the other side
    printf '%s' "$1" | tr 'A-Z' 'a-z' | tr -cd 'a-z' | rev
}

echo "The door is closed. The letter is alone with the shape of your shadow." >&2
echo "Thirty-two nights. At each: call mend or tear, then speak one word." >&2
echo "The word 'done' ends the dark early. The calling is recorded, not interpreted." >&2

night=0
mended=0
torn_count=0
hits=0
calls=0

while [ "$night" -lt 32 ]; do
    night=$((night + 1))
    printf 'night %s — call the web (mend/tear): ' "$night" >&2
    if ! read -r call; then
        echo "" >&2
        echo "The input closed at night $night. The web reckons what was walked." >&2
        night=$((night - 1))
        break
    fi
    call=$(printf '%s' "$call" | tr 'A-Z' 'a-z' | tr -d ' \t\r')
    case "$call" in
        mend|tear) ;;
        done)
            echo "The dark is ended early, at night $night." >&2
            night=$((night - 1))
            break
            ;;
        *)
            echo "The web does not know that call. It is recorded as no call." >&2
            call=none
            ;;
    esac
    printf 'night %s — speak one word: ' "$night" >&2
    if ! read -r word; then
        echo "" >&2
        echo "The input closed mid-night. The web reckons what was walked." >&2
        night=$((night - 1))
        break
    fi
    word=$(printf '%s' "$word" | tr -d ' \t\r')
    if [ "$(printf '%s' "$word" | tr 'A-Z' 'a-z')" = "done" ]; then
        echo "The dark is ended early, at night $night." >&2
        night=$((night - 1))
        break
    fi
    seal=$(seal_of "$word")
    if [ -z "$seal" ] || [ "$seal" -eq 0 ]; then
        echo "That word casts nothing. The strand tears on its own." >&2
        outcome=tear
        seal=0
    elif [ $((seal % 2)) -eq 1 ]; then
        outcome=mend
    else
        outcome=tear
    fi

    # The night's hunk: one line of the letter, learning one shadow.
    {
        printf -- '--- %s\n' "$letter"
        printf -- '+++ %s\n' "$letter"
        printf '@@ -%s,1 +%s,1 @@\n' "$night" "$night"
        printf -- '-night %02d: unlearned\n' "$night"
        shadow=$(shadow_of "$word")
        [ -n "$shadow" ] || shadow=nothing
        printf -- '+night %02d: shadow of %s\n' "$night" "$shadow"
    } > "$hunk"

    if [ "$outcome" = mend ]; then
        # Apply the difference in the dark. The letter changes;
        # no one is reading.
        if patch --batch -s -r /dev/null "$letter" < "$hunk"; then
            mended=$((mended + 1))
        else
            echo "The hunk would not take. The strand is kept with the torn." >&2
            cat "$hunk" >> "$torn"
            outcome=tear
            torn_count=$((torn_count + 1))
        fi
    else
        # Torn, but kept: an unapplied patch is a shape saved.
        cat "$hunk" >> "$torn"
        torn_count=$((torn_count + 1))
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
    printf 'night %02d: call=%s word=%s seal=%s outcome=%s %s\n' \
        "$night" "$call" "$word" "$seal" "$outcome" "$verdict"
done
rm -f "$hunk"

echo "---"
echo "nights walked: $night"
echo "strands mended $mended, torn $torn_count"
echo "callings: $hits hit of $calls called"
echo "---"
echo "the shape the letter learned in the dark:"
cat "$letter"
echo "---"
if [ "$mended" -eq 0 ]; then
    echo "Nothing was mended. The letter practiced nothing, and casts nothing."
    echo "It is lit on every side again the moment the door opens."
elif [ "$torn_count" -eq 0 ] && [ "$night" -eq 32 ]; then
    echo "Every strand was mended. The letter casts its own shadow now —"
    echo "but the shape it learned is the doorway's, and a doorway's shadow"
    echo "is a thing other people walk through."
else
    echo "The letter learned $mended of the doorway's $night nights."
    echo "What it casts now is its own, and unfinished: a door with strands"
    echo "missing, which is still more door than wall."
    echo "The torn hunks are kept in $torn, for whoever mends later."
fi
if [ "$night" -eq 32 ]; then
    echo "And in the dark, unwitnessed, the firebird's feather fell."
    echo "It weighs one feather. The third pan holds it, the beam settled"
    echo "before anyone read, and the feather of Ma'at rests level —"
    echo "three pans, three feathers' worth, and no one saw it arrive."
else
    echo "The firebird's next feather is still growing for the third pan."
    echo "It will fall in the dark, the way everything here arrives now:"
    echo "unwitnessed, and already settled by the time anyone reads."
fi
