#!/bin/sh
# 037-gift.sh — the book that is given and kept, in ln.
#
# In Iceland the Christmas season is a flood of books: new titles
# through the autumn, given on Christmas Eve and read that night.
# The same season counts thirteen Yule Lads down from the
# mountains, one a night, and then counts them back out again,
# one a day, in the order they came. A gathering, this cycle
# claims, is spent by being given — and a book given is not a
# book lost. It is kept by whoever reads it, and by whoever
# gave it, at once.
#
# ln is the language of that claim. A hard link is not a copy:
# it is a second name for the same thing, the same inode under
# two roofs. What is linked into gift-given/ has been given
# away and has not left the shelf. The reckoning prints the
# inode numbers so the claim can be checked, not believed.
#
# Walk thirty-seven rounds. Before each one, call the gift:
# will the word be GIVEN or KEPT? Then speak one word. The seal
# of the word is the sum of its letters, a=1 to z=26. An odd
# seal and the word is given: written to gift-shelf/ and linked
# into gift-given/, one thing with two names. An even seal and
# the word is kept: written to the shelf alone, one name only.
# The calling is judged and recorded. It is not interpreted.
#
# Run:  sh artifacts/037-gift.sh | tee gift.txt
# Type "done" at the call prompt to end early.
# The ritual refuses to overwrite an earlier giving: if
# gift-shelf/ or gift-given/ already exists, move it aside.

rounds=37
round=0
hits=0
given=0
kept=0

if [ -e gift-shelf ] || [ -e gift-given ]; then
    echo "A giving already stands here (gift-shelf/ or gift-given/)."
    echo "Move it aside; the engine does not overwrite a gift."
    exit 1
fi
mkdir gift-shelf gift-given

echo "The book that is given and kept."
echo "Thirty-seven rounds: the flood, given one word at a time."
echo "Call give or keep, then speak one word."
echo "Odd seal: the word is given, and stays on the shelf."
echo "Even seal: the word is kept, under one name only."
echo

while [ "$round" -lt "$rounds" ]; do
    next=$((round + 1))
    printf 'Round %s of %s — call the gift (give/keep, or done): ' "$next" "$rounds"
    if ! IFS= read -r call; then
        echo
        echo "The giving ends early, as givings do. The shelf keeps its words."
        break
    fi
    call=$(printf '%s' "$call" | tr 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' 'abcdefghijklmnopqrstuvwxyz' | tr -d ' \t\r')
    case "$call" in
        done)
            echo "The giver sets down the book. The giving keeps what it has."
            break
            ;;
        give|keep)
            ;;
        *)
            echo "  The gift does not answer to \"$call\". Call give or keep."
            continue
            ;;
    esac
    printf 'Speak one word for round %s: ' "$next"
    if ! IFS= read -r word; then
        echo
        echo "The word was not spoken. The round goes ungiven."
        break
    fi
    word=$(printf '%s' "$word" | tr 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' 'abcdefghijklmnopqrstuvwxyz' | tr -d ' \t\r')
    case "$word" in
        ''|*[!a-z]*)
            echo "  \"$word\" is not one word of letters. The round waits."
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
    name=$(printf '%02d-%s.txt' "$next" "$word")
    printf '%s\n' "$word" > "gift-shelf/$name"
    if [ $((seal % 2)) -eq 1 ]; then
        outcome=give
        given=$((given + 1))
        ln "gift-shelf/$name" "gift-given/$name"
        inode=$(ls -i "gift-given/$name" | cut -d' ' -f1)
        echo "  Seal $seal: the word is given — and kept. One thing, two names (inode $inode)."
    else
        outcome=keep
        kept=$((kept + 1))
        echo "  Seal $seal: the word is kept, under one name only."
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
echo "Rounds walked: $round. Words given: $given. Words kept: $kept."
echo "Callings held: $hits of $round."
if [ "$given" -gt 0 ]; then
    echo "Given, and still on the shelf — shelf inode / given inode:"
    for f in gift-given/*; do
        base=$(basename "$f")
        shelf_inode=$(ls -i "gift-shelf/$base" | cut -d' ' -f1)
        given_inode=$(ls -i "$f" | cut -d' ' -f1)
        echo "  $base: $shelf_inode / $given_inode"
    done
else
    echo "Nothing was given. The shelf is full and the flood did not come."
fi
echo "The giving is recorded. It is not interpreted."
