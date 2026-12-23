#!/bin/sh
# 036-nines.sh — the days that are counted back, in factor.
#
# After Dongzhi, the winter solstice, the old Chinese custom of
# shujiu — "counting the nines" — marks the eighty-one days to
# spring as nine sets of nine. A plum branch of eighty-one petals
# is painted one petal a day; when the branch is coloured, spring
# has arrived. This ritual walks the first thirty-six of those
# days: four nines, the count Palmer keeps inside the archive.
#
# Before each day, call the light: will the day GROW or REST?
# Then speak one word. The seal of the word is the sum of its
# letters, a=1 to z=26, and factor divides the seal into its
# primes — the day, broken into the pieces it is made of. An odd
# seal and the day grows: a petal is painted, and one minute of
# light is gathered into nines-light.txt. An even seal and the
# day rests: the petal stays white, and nothing is gathered, and
# the resting is recorded too, because a count that only counts
# the growing days is not a count. The calling is judged and
# recorded. It is not interpreted.
#
# At the end the branch is shown: four rows of nine, painted and
# white, and the days remaining to spring are counted aloud —
# eighty-one less the days walked, however many were walked.
#
# Run:  sh artifacts/036-nines.sh | tee nines.txt
# Type "done" at the call prompt to end early.

days=36
day=0
hits=0
grown=0
rested=0
chart=""

: > nines-light.txt

echo "The days that are counted back."
echo "Thirty-six days: four nines of the eighty-one to spring."
echo "Call grow or rest, then speak one word."
echo "Odd seal: the day grows, a petal is painted. Even seal: it rests."
echo

while [ "$day" -lt "$days" ]; do
    next=$((day + 1))
    nine=$(( (next - 1) / 9 + 1 ))
    printf 'Day %s of %s (nine %s) — call the light (grow/rest, or done): ' "$next" "$days" "$nine"
    if ! IFS= read -r call; then
        echo
        echo "The count ends early, as counts do. The branch keeps its petals."
        break
    fi
    call=$(printf '%s' "$call" | tr 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' 'abcdefghijklmnopqrstuvwxyz' | tr -d ' \t\r')
    case "$call" in
        done)
            echo "The counter sets down the brush. The count keeps what it has."
            break
            ;;
        grow|rest)
            ;;
        *)
            echo "  The light does not answer to \"$call\". Call grow or rest."
            continue
            ;;
    esac
    printf 'Speak one word for day %s: ' "$next"
    if ! IFS= read -r word; then
        echo
        echo "The word was not spoken. The day goes uncounted."
        break
    fi
    word=$(printf '%s' "$word" | tr 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' 'abcdefghijklmnopqrstuvwxyz' | tr -d ' \t\r')
    case "$word" in
        ''|*[!a-z]*)
            echo "  \"$word\" is not one word of letters. The day waits."
            continue
            ;;
    esac
    seal=0
    rest_word=$word
    while [ -n "$rest_word" ]; do
        ch=$(printf '%s' "$rest_word" | cut -c1)
        rest_word=$(printf '%s' "$rest_word" | cut -c2-)
        n=$(printf '%s' "$ch" | od -An -tu1 | tr -d ' ')
        seal=$((seal + n - 96))
    done
    pieces=$(factor "$seal" | cut -d' ' -f2-)
    if [ $((seal % 2)) -eq 1 ]; then
        outcome=grow
        grown=$((grown + 1))
        chart="${chart}●"
        printf 'day %s: %s (seal %s = %s) — one minute of light gathered\n' \
            "$next" "$word" "$seal" "$pieces" >> nines-light.txt
        echo "  Seal $seal ($pieces): the day grows. A petal is painted; one minute of light is gathered."
    else
        outcome=rest
        rested=$((rested + 1))
        chart="${chart}○"
        echo "  Seal $seal ($pieces): the day rests. The petal stays white; the resting is counted."
    fi
    if [ "$call" = "$outcome" ]; then
        hits=$((hits + 1))
        echo "  The calling holds. ($hits hit(s) so far.)"
    else
        echo "  The calling misses. ($hits hit(s) so far.)"
    fi
    day=$next
    if [ $((day % 9)) -eq 0 ] && [ "$day" -lt "$days" ]; then
        chart="${chart}
"
    fi
    if [ $((day % 9)) -eq 0 ]; then
        echo "  — nine $((day / 9)) complete: $grown petal(s) painted, $rested white. —"
    fi
done

echo
echo "The branch, as counted:"
if [ "$day" -eq 0 ]; then
    echo "  (no days walked; the branch is all white, and unbegun)"
else
    printf '%s\n' "$chart" | sed 's/^/  /'
fi
echo "Days walked: $day. Petals painted: $grown. Days rested: $rested."
echo "Callings held: $hits of $day."
echo "Light gathered: $grown minute(s), kept in nines-light.txt."
echo "Days remaining to spring: $((81 - day)) of the eighty-one."
echo "The count is recorded. It is not interpreted."
