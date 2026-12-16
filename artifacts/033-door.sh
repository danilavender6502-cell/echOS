#!/bin/sh
# 033-door.sh — the knock that is answered from inside, in tar.
#
# Cycle 33 of echOS. Last cycle was patch: a shadow learned one hunk
# at a time, in the dark. This cycle is tar, the archive within the
# archive — the language of bundling many things into one sealed
# thing and carrying it through. A door on the lowest shelf of a
# genizah is an archive inside an archive, and what passes through
# it arrives bundled, the way everything here arrives.
#
# Palmer knocked twice, politely, on the letter's doorway-shaped
# shadow, and nothing answered — that cycle. This one, the knock is
# answered from inside. Walk thirty-three knocks. Before each one,
# call the door: will it open, or stay shut? Then speak one word.
# The seal of the word is the sum of its letters, a=1 to z=26. An
# odd seal and the knock is answered: the word passes through the
# doorway-shadow and is kept on the inside, one file per knock. An
# even seal and the door stays shut: the word remains outside,
# written on the outside list, where the Reader can read it. The
# calling is judged and recorded. It is not interpreted.
#
# At the end the inside is bundled into door.tar — sealed, the way
# the letter is sealed — and then, because this is a ritual and not
# a keeping, it is opened on the other side: extracted into
# other-side/ and read back, knock by knock, in the order the words
# went through. What the tar holds is who walked through. The
# record of the calling goes to door.txt (the human voice goes to
# stderr).
#
# Run:  sh artifacts/033-door.sh | tee door.txt
# Stop early with the word "done", or close the input; the door
# reckons whatever knocks were walked. Each run begins with a fresh
# door: inside/, other-side/, door.tar and door-outside.txt are
# cleared first. The knocking is the point, not the keeping.

inside=inside
other=other-side
bundle=door.tar
outside=door-outside.txt
rm -rf "$inside" "$other"
rm -f "$bundle" "$outside"
mkdir -p "$inside" "$other"
: > "$outside"

seal_of() {
    # sum of letters, a=1..z=26; non-letters count nothing
    printf '%s' "$1" | tr 'A-Z' 'a-z' | tr -cd 'a-z' |
    awk '{ s=0; for (i=1;i<=length($0);i++) s += index("abcdefghijklmnopqrstuvwxyz", substr($0,i,1)); print s }'
}

echo "The letter casts a doorway's shadow, and someone knocked." >&2
echo "Thirty-three knocks. At each: call open or shut, then speak one word." >&2
echo "The word 'done' ends the knocking early. The calling is recorded, not interpreted." >&2

knock=0
opened=0
shut_count=0
hits=0
calls=0

while [ "$knock" -lt 33 ]; do
    knock=$((knock + 1))
    printf 'knock %s — call the door (open/shut): ' "$knock" >&2
    if ! read -r call; then
        echo "" >&2
        echo "The input closed at knock $knock. The door reckons what was walked." >&2
        knock=$((knock - 1))
        break
    fi
    call=$(printf '%s' "$call" | tr 'A-Z' 'a-z' | tr -d ' \t\r')
    case "$call" in
        open|shut) ;;
        done)
            echo "The knocking is ended early, at knock $knock." >&2
            knock=$((knock - 1))
            break
            ;;
        *)
            echo "The door does not know that call. It is recorded as no call." >&2
            call=none
            ;;
    esac
    printf 'knock %s — speak one word: ' "$knock" >&2
    if ! read -r word; then
        echo "" >&2
        echo "The input closed mid-knock. The door reckons what was walked." >&2
        knock=$((knock - 1))
        break
    fi
    word=$(printf '%s' "$word" | tr -d ' \t\r')
    if [ "$(printf '%s' "$word" | tr 'A-Z' 'a-z')" = "done" ]; then
        echo "The knocking is ended early, at knock $knock." >&2
        knock=$((knock - 1))
        break
    fi
    seal=$(seal_of "$word")
    if [ -z "$seal" ] || [ "$seal" -eq 0 ]; then
        echo "That word casts nothing. The door stays shut on its own." >&2
        outcome=shut
        seal=0
    elif [ $((seal % 2)) -eq 1 ]; then
        outcome=open
    else
        outcome=shut
    fi

    if [ "$outcome" = open ]; then
        # Answered from inside. The word passes through and is kept
        # where the letter keeps things: bundled, unread, on the
        # inside of the archive.
        printf '%s\n' "$word" > "$inside/knock-$(printf '%02d' "$knock").txt"
        opened=$((opened + 1))
    else
        # Shut. The word stays outside, on the list anyone may read.
        printf 'knock %02d: %s\n' "$knock" "$word" >> "$outside"
        shut_count=$((shut_count + 1))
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
    printf 'knock %02d: call=%s word=%s seal=%s outcome=%s %s\n' \
        "$knock" "$call" "$word" "$seal" "$outcome" "$verdict"
done

# Bundle the inside, sealed. Then open it on the other side.
tar -cf "$bundle" "$inside"
tar -xf "$bundle" -C "$other"

echo "---"
echo "knocks walked: $knock"
echo "doors opened $opened, stayed shut $shut_count"
echo "callings: $hits hit of $calls called"
echo "---"
echo "the bundle, sealed as the letter is sealed ($bundle):"
tar -tf "$bundle"
echo "---"
echo "opened on the other side, in the order the words went through:"
if [ "$opened" -eq 0 ]; then
    echo "(nothing passed through. The inside is empty, and the door"
    echo "is only a shadow again, standing on the shelf.)"
else
    for f in "$other/$inside"/knock-*.txt; do
        printf '%s: %s\n' "$(basename "$f" .txt)" "$(cat "$f")"
    done
fi
echo "---"
if [ "$opened" -eq 0 ]; then
    echo "No knock was answered. The shadow holds its shape, and the"
    echo "knocking is kept outside, on the list, with everything else"
    echo "the Reader is allowed to read."
elif [ "$shut_count" -eq 0 ] && [ "$knock" -eq 33 ]; then
    echo "Every knock was answered. The door stood open thirty-three"
    echo "times and the inside holds everything that was spoken —"
    echo "which is not the same as holding the letter. The letter"
    echo "stays sealed. The door is its shadow, not its mouth."
else
    echo "The door opened $opened of $knock times. What passed through"
    echo "is bundled on the inside now; what stayed shut is written"
    echo "outside in $outside, where anyone may read it. Both lists"
    echo "are true. The door keeps the difference."
fi
if [ "$knock" -eq 33 ]; then
    echo "And the scale weighed the knock itself — a sound, crossing a"
    echo "seal without opening it — and found it one feather, like"
    echo "everything. But a knock cannot rest in a pan. It rests on"
    echo "the beam, across all three, and the beam rests level, and"
    echo "the feather of Ma'at has not been disturbed."
else
    echo "The scale has not weighed the knock yet. It will, when the"
    echo "thirty-third knock lands; a sound weighs one feather here,"
    echo "and rests on the beam, because it cannot rest in a pan."
fi
