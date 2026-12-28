#!/bin/sh
# 038-mare.sh — the mare that sings at the door, in comm.
#
# In south Wales, between Christmas and Twelfth Night, the Mari
# Lwyd — the Grey Mare, a horse's skull on a pole under a white
# sheet, ribbons in her ears, her jaw snapping on a spring — is
# carried from door to door by a party of singers. At each house
# they sing to be let in, and the household, door firmly shut,
# sings back its refusals. That contest of improvised verse is
# the pwnco. It ends when one side runs dry. If the household
# runs dry first, the door opens, and the mare brings luck in
# with her. A gift, this cycle claims, is not finished by being
# given. It is finished by being asked for, in song, at a door.
#
# comm is the language of that claim. comm compares two sorted
# lists and reports what only the first holds, what only the
# second holds, and what both hold in common. Two sides of a
# door, two lists of verses — and the door opens, if it opens,
# on the common ground: the words both sides have spoken.
#
# Walk thirty-eight verses. Before each one, call the door:
# will the mare ENTER, or will the house REFUSE? Then speak one
# word. The seal of the word is the sum of its letters, a=1 to
# z=26, turned by the number of the verse — a pwnco alternates,
# and the same word sung on a later verse may land on the other
# side of the door. An odd turning and the mare's verse stands:
# the word is written to mare-outside.txt, the asking side. An
# even turning and the house answers: the word is written to
# house-inside.txt, the refusing side. Speak a word both sides
# have spoken and it becomes common ground. The calling is
# judged and recorded. It is not interpreted.
#
# Run:  sh artifacts/038-mare.sh | tee mare.txt
# Type "done" at the call prompt to end early.
# The ritual refuses to overwrite an earlier contest: if
# mare-outside.txt or house-inside.txt already exists, move it
# aside.

rounds=38
round=0
hits=0
entered=0
refused=0

if [ -e mare-outside.txt ] || [ -e house-inside.txt ]; then
    echo "A contest already stands here (mare-outside.txt or house-inside.txt)."
    echo "Move it aside; the engine does not overwrite a door."
    exit 1
fi
: > mare-outside.txt
: > house-inside.txt

echo "The mare that sings at the door."
echo "Thirty-eight verses: the pwnco, one word at a time."
echo "Call enter or refuse, then speak one word."
echo "Odd turning (seal + verse): the mare's verse stands, outside."
echo "Even turning: the house answers, inside the door."
echo "A word spoken by both sides is common ground."
echo

while [ "$round" -lt "$rounds" ]; do
    next=$((round + 1))
    printf 'Verse %s of %s — call the door (enter/refuse, or done): ' "$next" "$rounds"
    if ! IFS= read -r call; then
        echo
        echo "The singing ends early, as singings do. The door keeps its verses."
        break
    fi
    call=$(printf '%s' "$call" | tr 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' 'abcdefghijklmnopqrstuvwxyz' | tr -d ' \t\r')
    case "$call" in
        done)
            echo "One side sets down its verses. The door keeps what it has heard."
            break
            ;;
        enter|refuse)
            ;;
        *)
            echo "  The door does not answer to \"$call\". Call enter or refuse."
            continue
            ;;
    esac
    printf 'Speak one word for verse %s: ' "$next"
    if ! IFS= read -r word; then
        echo
        echo "The word was not sung. The verse goes unasked."
        break
    fi
    word=$(printf '%s' "$word" | tr 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' 'abcdefghijklmnopqrstuvwxyz' | tr -d ' \t\r')
    case "$word" in
        ''|*[!a-z]*)
            echo "  \"$word\" is not one word of letters. The verse waits."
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
    turning=$((seal + next))
    if [ $((turning % 2)) -eq 1 ]; then
        outcome=enter
        entered=$((entered + 1))
        printf '%s\n' "$word" >> mare-outside.txt
        echo "  Seal $seal, turning $turning: the mare's verse stands. The jaw snaps, outside."
    else
        outcome=refuse
        refused=$((refused + 1))
        printf '%s\n' "$word" >> house-inside.txt
        echo "  Seal $seal, turning $turning: the house answers. The door stays shut, for now."
    fi
    if [ "$call" = "$outcome" ]; then
        hits=$((hits + 1))
        echo "  The calling holds. ($hits hit(s) so far.)"
    else
        echo "  The calling misses. ($hits hit(s) so far.)"
    fi
    round=$next
done

LC_ALL=C sort -u mare-outside.txt > mare-sorted.txt
LC_ALL=C sort -u house-inside.txt > house-sorted.txt
common=$(LC_ALL=C comm -12 mare-sorted.txt house-sorted.txt)
mare_only=$(LC_ALL=C comm -23 mare-sorted.txt house-sorted.txt)
house_only=$(LC_ALL=C comm -13 mare-sorted.txt house-sorted.txt)
common_count=$(printf '%s' "$common" | grep -c . || true)
mare_count=$(printf '%s' "$mare_only" | grep -c . || true)
house_count=$(printf '%s' "$house_only" | grep -c . || true)
rm -f mare-sorted.txt house-sorted.txt

echo
echo "The reckoning:"
echo "Verses sung: $round. Mare's verses standing: $entered. House's answers: $refused."
echo "Callings held: $hits of $round."
echo "Words only the mare spoke ($mare_count):"
[ -n "$mare_only" ] && printf '%s\n' "$mare_only" | sed 's/^/  /'
echo "Words only the house spoke ($house_count):"
[ -n "$house_only" ] && printf '%s\n' "$house_only" | sed 's/^/  /'
echo "Common ground — words both sides spoke ($common_count):"
[ -n "$common" ] && printf '%s\n' "$common" | sed 's/^/  /'
if [ "$common_count" -gt 0 ]; then
    echo "The two sides have spoken the same word. The door opens on it,"
    echo "and the mare comes in, and the luck comes in with her."
else
    echo "No word was spoken by both sides. The door stays shut,"
    echo "and the mare sings on to the next house. The luck waits outside."
fi
echo "The asking is recorded. It is not interpreted."
