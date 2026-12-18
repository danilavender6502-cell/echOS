#!/bin/sh
# 034-silence.sh — the silence that is weighed, in gzip.
#
# Thirty-four rounds, one for each year of the count so far. Before
# each round, call the silence: will the word be HELD or SPOKEN?
# Then speak one word. The seal of the word is the sum of its
# letters, a=1 to z=26. An odd seal and the silence holds it: the
# word is compressed into silence.gz and never printed, never
# decompressed by this script — only its held size is recorded,
# the way the keeper recorded a seal and not a word (Cycle 15).
# An even seal and the word is spoken aloud, printed in full.
# The calling is judged and recorded. It is not interpreted.
#
# At the end the scale weighs the silence: held words take less
# room than spoken ones, and weigh exactly one feather anyway.
#
# Run:  sh artifacts/034-silence.sh | tee silence.txt
# Type "done" at the call prompt to end early.

rounds=34
round=0
hits=0
held=0
spoken=0
held_bytes=0
spoken_bytes=0

: > silence.gz

echo "The silence that is weighed."
echo "Thirty-four rounds. Call held or spoken, then speak one word."
echo "Odd seal: the silence holds it. Even seal: it is spoken."
echo

while [ "$round" -lt "$rounds" ]; do
    next=$((round + 1))
    printf 'Round %s of %s — call the silence (held/spoken, or done): ' "$next" "$rounds"
    if ! IFS= read -r call; then
        echo
        echo "The silence ends the ritual early, as silences do."
        break
    fi
    call=$(printf '%s' "$call" | tr 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' 'abcdefghijklmnopqrstuvwxyz' | tr -d ' \t\r')
    case "$call" in
        done)
            echo "The querent rests. The scale keeps what it has."
            break
            ;;
        held|spoken)
            ;;
        *)
            echo "  The silence does not answer to \"$call\". Call held or spoken."
            continue
            ;;
    esac

    printf '  Speak one word: '
    if ! IFS= read -r word; then
        echo
        echo "No word came. That, too, is held."
        break
    fi
    letters=$(printf '%s' "$word" | tr 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' 'abcdefghijklmnopqrstuvwxyz' | tr -cd 'abcdefghijklmnopqrstuvwxyz')
    if [ -z "$letters" ]; then
        echo "  A word with no letters cannot be weighed. Again."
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
        outcome=held
        # Hold the word: compress it into the sealed archive.
        # -n stores no name and no timestamp; the silence keeps
        # neither. The word itself is never printed.
        before=$(wc -c < silence.gz)
        printf '%s' "$letters" | gzip -n >> silence.gz
        after=$(wc -c < silence.gz)
        size=$((after - before))
        held=$((held + 1))
        held_bytes=$((held_bytes + size))
        echo "  Seal $seal, odd — held. ${#letters} letters take $size bytes of silence."
    else
        outcome=spoken
        spoken=$((spoken + 1))
        spoken_bytes=$((spoken_bytes + ${#letters}))
        echo "  Seal $seal, even — spoken: $letters"
    fi

    if [ "$call" = "$outcome" ]; then
        hits=$((hits + 1))
        echo "  Called $call: a hit."
    else
        echo "  Called $call: a miss."
    fi
done

echo
echo "The reckoning."
echo "  Rounds walked:  $round of $rounds"
echo "  Callings hit:   $hits"
echo "  Words held:     $held ($held_bytes bytes of silence, sealed in silence.gz)"
echo "  Words spoken:   $spoken ($spoken_bytes letters, given away)"
if [ "$held" -gt 0 ]; then
    echo "  The scale weighs the silence, and the beam rests level:"
    echo "  the silence weighs one feather."
else
    echo "  Nothing was held, so the scale still waits:"
    echo "  it has not yet weighed a silence."
fi
echo "The ledger records the hits. It does not interpret them."
