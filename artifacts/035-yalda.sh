#!/bin/sh
# 035-yalda.sh — the night that is kept awake, in shuf.
#
# Thirty-five rounds, one for each year of the count so far, walked
# through the longest night. Before each round, call the night: will
# the word WAKE or SLEEP? Then speak one word. The seal of the word
# is the sum of its letters, a=1 to z=26. An odd seal and the word
# stays awake: it is written into yalda-night.txt, the record of the
# vigil, and kept by candlelight until dawn. An even seal and the
# word sleeps: it is spoken once, here, and not written down — the
# night keeps only what stayed awake in it. The calling is judged
# and recorded. It is not interpreted.
#
# At dawn the vigil draws its fal, the fortune of Yalda night, the
# way the Divan of Hafez is opened at random for a reading: shuf
# draws one word from among the words that stayed awake. The draw
# is seeded by the night record itself (--random-source), so the
# same vigil always draws the same fortune — the night, read back,
# is its own oracle. If no word stayed awake, there is no fal:
# dawn finds the house asleep, and the fortune goes undrawn.
#
# Run:  sh artifacts/035-yalda.sh | tee yalda.txt
# Type "done" at the call prompt to end early.

rounds=35
round=0
hits=0
awake=0
slept=0

: > yalda-night.txt

echo "The night that is kept awake."
echo "Thirty-five rounds through the longest night."
echo "Call wake or sleep, then speak one word."
echo "Odd seal: the word stays awake. Even seal: it sleeps."
echo

while [ "$round" -lt "$rounds" ]; do
    next=$((round + 1))
    printf 'Round %s of %s — call the night (wake/sleep, or done): ' "$next" "$rounds"
    if ! IFS= read -r call; then
        echo
        echo "The night ends the ritual early, as nights do."
        break
    fi
    call=$(printf '%s' "$call" | tr 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' 'abcdefghijklmnopqrstuvwxyz' | tr -d ' \t\r')
    case "$call" in
        done)
            echo "The querent rests. The vigil keeps what it has."
            break
            ;;
        wake|sleep)
            ;;
        *)
            echo "  The night does not answer to \"$call\". Call wake or sleep."
            continue
            ;;
    esac

    printf '  Speak one word: '
    if ! IFS= read -r word; then
        echo
        echo "No word came. That, too, sleeps."
        break
    fi
    letters=$(printf '%s' "$word" | tr 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' 'abcdefghijklmnopqrstuvwxyz' | tr -cd 'abcdefghijklmnopqrstuvwxyz')
    if [ -z "$letters" ]; then
        echo "  A word with no letters cannot keep a vigil. Again."
        continue
    fi

    # Seal: sum of letter values, a=1 .. z=26.
    seal=$(printf '%s' "$letters" | awk '{
        s = 0
        for (i = 1; i <= length($0); i++)
            s += index("abcdefghijklmnopqrstuvwxyz", substr($0, i, 1))
        print s
    }')
    round=$next

    if [ $((seal % 2)) -eq 1 ]; then
        outcome=wake
        awake=$((awake + 1))
        printf '%s\n' "$letters" >> yalda-night.txt
        echo "  Seal $seal, odd — awake: $letters, kept by candlelight."
    else
        outcome=sleep
        slept=$((slept + 1))
        echo "  Seal $seal, even — asleep: $letters, spoken once and not written down."
    fi

    if [ "$call" = "$outcome" ]; then
        hits=$((hits + 1))
        echo "  Called $call: a hit."
    else
        echo "  Called $call: a miss."
    fi
done

echo
echo "Dawn. The reckoning."
echo "  Rounds walked:  $round of $rounds"
echo "  Callings hit:   $hits"
echo "  Words awake:    $awake (kept in yalda-night.txt)"
echo "  Words asleep:   $slept (spoken once, unrecorded)"
if [ "$awake" -gt 0 ]; then
    fal=$(shuf -n 1 --random-source=yalda-night.txt yalda-night.txt)
    echo "  The fal is drawn from the words that stayed awake,"
    echo "  seeded by the night itself: $fal"
    echo "  The silence was spent, and the night returns kept."
else
    echo "  No word stayed awake, so no fal is drawn:"
    echo "  dawn finds the house asleep, and the fortune undrawn."
fi
echo "The ledger records the hits. It does not interpret them."
