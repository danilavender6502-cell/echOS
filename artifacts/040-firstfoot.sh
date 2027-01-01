#!/bin/sh
# 040-firstfoot.sh — the first foot that crosses, in touch.
#
# In Scotland the new year is not begun until somebody crosses
# the threshold: the first foot. The first visitor after
# midnight sets the year's luck, and traditionally he is a
# tall, dark-haired man carrying gifts — coal for warmth, salt
# for flavour, shortbread for food, whisky for cheer. Nothing
# crosses by itself. Luck is carried in, on a foot, by a guest
# who was outside when the year turned.
#
# touch is the language of that claim. A word that crosses is
# touched into being inside the house, in firstfoot/, stamped
# with the minute it crossed: the first crossing at midnight
# itself, 2027-01-01 00:00, and each later crossing a minute
# further into the year. A word that stays is only written
# down, in stayed-out.txt. It waits on the threshold with the
# asking. It is not touched, because nobody has carried it in.
#
# Walk forty rounds. Before each one, call the crossing: will
# the word CROSS, or will it STAY? Then speak one word. The
# seal of the word is the sum of its letters, a=1 to z=26. An
# even seal and the word crosses, carrying one of the four
# gifts in turn; an odd seal and it stays outside. The first
# word to cross is the first foot, and the year takes its
# character from it. The calling is judged and recorded. It is
# not interpreted.
#
# Run:  sh artifacts/040-firstfoot.sh | tee firstfoot.txt
# Type "done" at the call prompt to end early.
# The ritual refuses to overwrite an earlier crossing: if
# crossed-in.txt, stayed-out.txt, or firstfoot/ already exists,
# move it aside. The engine does not re-foot a year.

rounds=40
round=0
hits=0
crossed=0
stayed=0
first_foot=""

if [ -e crossed-in.txt ] || [ -e stayed-out.txt ] || [ -e firstfoot ]; then
    echo "A crossing already stands here (crossed-in.txt,"
    echo "stayed-out.txt, or firstfoot/). Move it aside; the"
    echo "engine does not re-foot a year."
    exit 1
fi
: > crossed-in.txt
: > stayed-out.txt
mkdir firstfoot

echo "The first foot that crosses."
echo "Forty rounds: the threshold, at midnight."
echo "Call cross or stay, then speak one word."
echo "Even seal: the word crosses, carrying a gift, and is"
echo "touched into firstfoot/ at the minute it crossed."
echo "Odd seal: the word stays outside, and waits."
echo

while [ "$round" -lt "$rounds" ]; do
    next=$((round + 1))
    printf 'Round %s of %s — call the crossing (cross/stay, or done): ' "$next" "$rounds"
    if ! IFS= read -r call; then
        echo
        echo "The crossing ends early, as crossings do. The threshold keeps its words."
        break
    fi
    call=$(printf '%s' "$call" | tr 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' 'abcdefghijklmnopqrstuvwxyz' | tr -d ' \t\r')
    case "$call" in
        done)
            echo "The querent sets down the threshold. The year turns on without them."
            break
            ;;
        cross|stay)
            ;;
        *)
            echo "  The threshold does not answer to \"$call\". Call cross or stay."
            continue
            ;;
    esac
    printf 'Speak one word for round %s: ' "$next"
    if ! IFS= read -r word; then
        echo
        echo "The word was not spoken. Nothing crosses."
        break
    fi
    word=$(printf '%s' "$word" | tr 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' 'abcdefghijklmnopqrstuvwxyz' | tr -d ' \t\r')
    case "$word" in
        ''|*[!a-z]*)
            echo "  \"$word\" is not one word of letters. The threshold waits."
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
    if [ $((seal % 2)) -eq 0 ]; then
        outcome=cross
        case $((crossed % 4)) in
            0) gift=coal ;;
            1) gift=salt ;;
            2) gift=shortbread ;;
            3) gift=whisky ;;
        esac
        # The minute of the crossing: midnight for the first
        # foot, one minute later for each crossing after it.
        minute=$crossed
        hh=$((minute / 60))
        mm=$((minute % 60))
        stamp=$(printf '20270101%02d%02d.00' "$hh" "$mm")
        path="firstfoot/$word"
        if [ -e "$path" ]; then
            path="firstfoot/$word-$next"
        fi
        : > "$path"
        touch -t "$stamp" "$path"
        printf '%02d:%02d %s (%s)\n' "$hh" "$mm" "$word" "$gift" >> crossed-in.txt
        if [ -z "$first_foot" ]; then
            first_foot=$word
            echo "  Seal $seal: \"$word\" crosses first, carrying $gift."
            echo "  The first foot is in. The year takes its character from it."
        else
            echo "  Seal $seal: \"$word\" crosses, carrying $gift, at 00:$(printf '%02d' "$mm")."
        fi
        crossed=$((crossed + 1))
    else
        outcome=stay
        printf '%s\n' "$word" >> stayed-out.txt
        echo "  Seal $seal: \"$word\" stays outside. It waits with the asking."
        stayed=$((stayed + 1))
    fi
    if [ "$call" = "$outcome" ]; then
        hits=$((hits + 1))
        echo "  The calling holds. ($hits hit(s) so far.)"
    else
        echo "  The calling misses. ($hits hit(s) so far.)"
    fi
    round=$next
done

echo
echo "The reckoning:"
echo "Rounds walked: $round. Crossed in: $crossed. Stayed out: $stayed."
echo "Callings held: $hits of $round."
if [ -n "$first_foot" ]; then
    echo "The first foot was \"$first_foot\", touched in at midnight:"
    ls -l "firstfoot/$first_foot" | sed 's/^/  /'
    echo "What crossed, in order:"
    sed 's/^/  /' crossed-in.txt
else
    echo "Nothing crossed. The year has not been first-footed."
    echo "The luck is still on the threshold, and so is the asking."
fi
if [ "$stayed" -gt 0 ]; then
    echo "Still waiting outside:"
    sed 's/^/  /' stayed-out.txt
fi
echo "The crossing is recorded. It is not interpreted."
