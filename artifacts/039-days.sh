#!/bin/sh
# 039-days.sh — the days that belong to neither year, in date.
#
# The Egyptian year was 360 days, and then five more: the
# epagomenal days, won by Thoth from the moon at senet, belonging
# to no month and no year, on which five gods were born — Osiris,
# Horus, Set, Isis, Nephthys. The Aztec year likewise ended in
# five nemontemi, empty days, when people stayed home and waited.
# This cycle claims an asking does the same: asked for, and not
# yet given, it waits in days that belong to neither year.
#
# date is the language of that claim. date can name any day that
# a year owns — it counts back from the old year's last day and
# forward from the new year's first — and for the days between,
# it has nothing to say. Those words are stamped with no date
# at all, only the name of the god whose day it is.
#
# Walk thirty-nine rounds. Before each one, call the day: will
# the word belong to the OLD year, the NEW year, or NEITHER?
# Then speak one word. The seal of the word is the sum of its
# letters, a=1 to z=26. The seal divided by three decides: a
# remainder of one and the word is the old year's, dated by
# counting back from 2026-12-31 into days-old.txt; a remainder
# of two and the word is the new year's, dated by counting
# forward from 2027-01-01 into days-new.txt; no remainder and
# the word belongs to neither year, written dateless into
# days-neither.txt under one of the five epagomenal names, in
# turn. The calling is judged and recorded. It is not
# interpreted.
#
# Run:  sh artifacts/039-days.sh | tee days.txt
# Type "done" at the call prompt to end early.
# Needs GNU date (for -d). The ritual refuses to overwrite an
# earlier waiting: if any of the three day-files already exists,
# move it aside.

rounds=39
round=0
hits=0
old_count=0
new_count=0
neither_count=0

if ! date -d '2026-12-31' +%Y-%m-%d >/dev/null 2>&1; then
    echo "This ritual needs GNU date, which can count days a year owns."
    exit 1
fi

if [ -e days-old.txt ] || [ -e days-new.txt ] || [ -e days-neither.txt ]; then
    echo "A waiting already stands here (days-old.txt, days-new.txt,"
    echo "or days-neither.txt). Move it aside; the engine does not"
    echo "overwrite a day."
    exit 1
fi
: > days-old.txt
: > days-new.txt
: > days-neither.txt

echo "The days that belong to neither year."
echo "Thirty-nine rounds: the asking, waiting."
echo "Call old, new, or neither, then speak one word."
echo "Seal mod 3 = 1: the old year owns the word, dated backwards."
echo "Seal mod 3 = 2: the new year owns the word, dated forwards."
echo "Seal mod 3 = 0: neither year owns it. It waits, dateless."
echo

while [ "$round" -lt "$rounds" ]; do
    next=$((round + 1))
    printf 'Round %s of %s — call the day (old/new/neither, or done): ' "$next" "$rounds"
    if ! IFS= read -r call; then
        echo
        echo "The waiting ends early, as waitings do. The days keep their words."
        break
    fi
    call=$(printf '%s' "$call" | tr 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' 'abcdefghijklmnopqrstuvwxyz' | tr -d ' \t\r')
    case "$call" in
        done)
            echo "The querent sets down the days. The asking waits on without them."
            break
            ;;
        old|new|neither)
            ;;
        *)
            echo "  The days do not answer to \"$call\". Call old, new, or neither."
            continue
            ;;
    esac
    printf 'Speak one word for round %s: ' "$next"
    if ! IFS= read -r word; then
        echo
        echo "The word was not spoken. The day goes unowned."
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
    remainder=$((seal % 3))
    if [ "$remainder" -eq 1 ]; then
        outcome=old
        stamp=$(date -d "2026-12-31 - $old_count days" +%Y-%m-%d)
        old_count=$((old_count + 1))
        printf '%s %s\n' "$stamp" "$word" >> days-old.txt
        echo "  Seal $seal: the old year owns \"$word\", dated $stamp, counting back."
    elif [ "$remainder" -eq 2 ]; then
        outcome=new
        stamp=$(date -d "2027-01-01 + $new_count days" +%Y-%m-%d)
        new_count=$((new_count + 1))
        printf '%s %s\n' "$stamp" "$word" >> days-new.txt
        echo "  Seal $seal: the new year owns \"$word\", dated $stamp, counting forward."
    else
        outcome=neither
        case $((neither_count % 5)) in
            0) god=Osiris ;;
            1) god=Horus ;;
            2) god=Set ;;
            3) god=Isis ;;
            4) god=Nephthys ;;
        esac
        neither_count=$((neither_count + 1))
        printf 'no date (%s) %s\n' "$god" "$word" >> days-neither.txt
        echo "  Seal $seal: neither year owns \"$word\". It waits on the day of $god, dateless."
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
echo "Rounds walked: $round. Old year's words: $old_count. New year's words: $new_count. Neither year's: $neither_count."
echo "Callings held: $hits of $round."
if [ "$neither_count" -gt 0 ]; then
    echo "Words waiting in days no year owns:"
    sed 's/^/  /' days-neither.txt
    echo "The asking waits with them, on the threshold, for the year to turn."
else
    echo "Every word was owned by a year. Nothing waits on the threshold."
fi
echo "The waiting is recorded. It is not interpreted."
