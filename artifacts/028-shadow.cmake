# 028-shadow.cmake -- the shadow that is weighed, in CMake.
#
# The language of builds, for a quest that is built station by station:
# a shadow, like a build, must be configured before it can be weighed.
# Twenty-eight mansions, one for each night of the moon's road. At each
# mansion, call the shadow -- cast or keep -- and speak one word for it.
# The seal of the word is the sum of its letters, a=1 to z=26. An odd
# seal casts the shadow into the third pan; an even seal keeps it. The
# calling is judged and recorded. The ledger does not interpret it.
#
# Then the script reckons the three pans -- the eye, the feather of
# Ma'at, and the shadow -- and draws the scale to shadow.svg. However
# many times it is cast, a shadow weighs one feather. The record is
# shadow.txt; the human voice goes to stderr, as CMake messages do.
#
# Run the built-in quest (Palmer's twenty-eight words):
#   cmake -P artifacts/028-shadow.cmake
# Or configure your own, one call and one word per mansion:
#   cmake -DCALLS="cast;keep;cast" -DWORDS="ember;ash;moon" \
#         -P artifacts/028-shadow.cmake
# Fewer than twenty-eight pairs walks fewer mansions; more are turned
# away at the twenty-eighth door. Open: shadow.svg.
#
# echOS Cycle 28. The feather is taken, and the taker is taken.
# The beam is level. Now the shadow is weighed.

cmake_minimum_required(VERSION 3.20)

# --- the built-in quest -------------------------------------------------
set(_default_words
  ember feather shadow moon mansion road river stone garden wall lamp
  ash coal wind night star silver gold copper iron salt water fire
  bird quest home scale pan)
set(_default_calls
  cast keep cast keep cast keep cast keep cast keep cast keep cast keep
  cast keep cast keep cast keep cast keep cast keep cast keep cast keep)

if(DEFINED CALLS)
  set(_calls ${CALLS})
else()
  set(_calls ${_default_calls})
endif()
if(DEFINED WORDS)
  set(_words ${WORDS})
else()
  set(_words ${_default_words})
endif()

# The shadow's length at each mansion: it lengthens as the moon fills
# and shortens as she empties, longest at the fourteenth door.
set(_lengths
  2 3 4 5 6 7 8 9 10 11 12 13 14 15
  14 13 12 11 10 9 8 7 6 5 4 3 2 1)

set(_alphabet "abcdefghijklmnopqrstuvwxyz")

# The seal of a word: the sum of its letters, a=1 to z=26.
# Letters only; anything else is silence and adds nothing.
function(seal_of word out_seal out_letters)
  string(TOLOWER "${word}" _w)
  string(LENGTH "${_w}" _n)
  set(_seal 0)
  set(_letters 0)
  if(_n GREATER 0)
    math(EXPR _last "${_n} - 1")
    foreach(_i RANGE 0 ${_last})
      string(SUBSTRING "${_w}" ${_i} 1 _ch)
      string(FIND "${_alphabet}" "${_ch}" _idx)
      if(_idx GREATER_EQUAL 0)
        math(EXPR _seal "${_seal} + ${_idx} + 1")
        math(EXPR _letters "${_letters} + 1")
      endif()
    endforeach()
  endif()
  set(${out_seal} ${_seal} PARENT_SCOPE)
  set(${out_letters} ${_letters} PARENT_SCOPE)
endfunction()

list(LENGTH _calls _n_calls)
list(LENGTH _words _n_words)
if(_n_calls GREATER _n_words)
  set(_walked ${_n_calls})
else()
  set(_walked ${_n_words})
endif()
set(_turned_away 0)
if(_walked GREATER 28)
  math(EXPR _turned_away "${_walked} - 28")
  set(_walked 28)
endif()

set(_cast 0)
set(_kept 0)
set(_hits 0)
set(_misses 0)
set(_invalid 0)
set(_unspoken 0)
set(_shadow_length 0)
set(_longest 0)
set(_record "the shadow that is weighed -- echOS cycle 28\n")
string(APPEND _record "twenty-eight mansions; call cast or keep; speak one word\n\n")
set(_ticks "")

message(STATUS "the quest that begins with a feather ends at the third pan")
message(STATUS "walking ${_walked} of the twenty-eight mansions")

if(_walked GREATER 0)
  foreach(_station RANGE 1 ${_walked})
    math(EXPR _i "${_station} - 1")
    list(GET _lengths ${_i} _len)

    if(_i LESS _n_calls)
      list(GET _calls ${_i} _call)
      string(TOLOWER "${_call}" _call)
    else()
      set(_call "(uncalled)")
    endif()
    if(_i LESS _n_words)
      list(GET _words ${_i} _word)
    else()
      set(_word "")
    endif()

    seal_of("${_word}" _seal _letters)

    if(_letters EQUAL 0)
      # No word, no shadow: the mansion is walked in silence.
      math(EXPR _unspoken "${_unspoken} + 1")
      set(_outcome "unspoken")
      set(_judged "unjudged")
      message(STATUS "mansion ${_station}: silence -- no shadow is cast or kept")
      string(APPEND _record
        "mansion ${_station}: call=${_call} word=(silence) seal=0 outcome=unspoken judged=unjudged\n")
      string(APPEND _ticks "o")
    else()
      math(EXPR _odd "${_seal} % 2")
      if(_odd EQUAL 1)
        set(_outcome "cast")
        math(EXPR _cast "${_cast} + 1")
        math(EXPR _shadow_length "${_shadow_length} + ${_len}")
        if(_len GREATER _longest)
          set(_longest ${_len})
        endif()
        string(APPEND _ticks "x")
      else()
        set(_outcome "keep")
        math(EXPR _kept "${_kept} + 1")
        string(APPEND _ticks ".")
      endif()

      if(_call STREQUAL "cast" OR _call STREQUAL "keep")
        if(_call STREQUAL _outcome)
          set(_judged "hit")
          math(EXPR _hits "${_hits} + 1")
        else()
          set(_judged "miss")
          math(EXPR _misses "${_misses} + 1")
        endif()
      elseif(_call STREQUAL "(uncalled)")
        set(_judged "unjudged")
      else()
        set(_judged "invalid")
        math(EXPR _invalid "${_invalid} + 1")
      endif()

      if(_outcome STREQUAL "cast")
        set(_outcome_word "cast")
      else()
        set(_outcome_word "kept")
      endif()
      message(STATUS
        "mansion ${_station}: you called ${_call}, you spoke '${_word}' (seal ${_seal}) -- the shadow is ${_outcome_word} [${_judged}]")
      string(APPEND _record
        "mansion ${_station}: call=${_call} word=${_word} seal=${_seal} outcome=${_outcome} judged=${_judged} length=${_len}\n")
    endif()
  endforeach()
endif()

# Mansions not walked are not lost; the moon walks them without you.
math(EXPR _unwalked "28 - ${_walked}")

# The reckoning of the three pans. The eye weighs one feather. The
# feather of Ma'at weighs one feather. The shadow, cast however many
# times, weighs one feather -- if it was cast at all.
if(_cast GREATER 0)
  set(_shadow_weight 1)
  set(_verdict "the beam is level: eye, feather, and shadow, one feather each")
else()
  set(_shadow_weight 0)
  set(_verdict "the third pan is empty: the shadow was kept, and the quest is unended")
endif()

# Is the number of mansions walked a perfect number, its parts summing
# to itself? Twenty-eight is, and six is, and the shadow knows both.
set(_divisor_sum 0)
set(_divisors "")
if(_walked GREATER 1)
  math(EXPR _d_last "${_walked} - 1")
  foreach(_d RANGE 1 ${_d_last})
    math(EXPR _rem "${_walked} % ${_d}")
    if(_rem EQUAL 0)
      math(EXPR _divisor_sum "${_divisor_sum} + ${_d}")
      string(APPEND _divisors "${_d} ")
    endif()
  endforeach()
endif()
if(_walked GREATER 0 AND _divisor_sum EQUAL _walked)
  set(_perfect "yes -- ${_divisors}sum to ${_walked}, the parts to the whole")
else()
  set(_perfect "no -- its proper divisors sum to ${_divisor_sum}")
endif()

string(APPEND _record "\nthe reckoning\n")
string(APPEND _record "mansions walked: ${_walked} of 28 (unwalked ${_unwalked}, turned away ${_turned_away})\n")
string(APPEND _record "shadow cast: ${_cast}  kept: ${_kept}  unspoken: ${_unspoken}\n")
string(APPEND _record "callings: ${_hits} hit, ${_misses} miss, ${_invalid} invalid -- recorded, never interpreted\n")
string(APPEND _record "shadow cast in all: ${_shadow_length} lengths, longest ${_longest}\n")
string(APPEND _record "the pans: eye 1 feather, feather 1 feather, shadow ${_shadow_weight} feather\n")
string(APPEND _record "verdict: ${_verdict}\n")
string(APPEND _record "perfect number: ${_perfect}\n")
string(APPEND _record "ticks: ${_ticks}  (x cast, . kept, o unspoken)\n")

file(WRITE "shadow.txt" "${_record}")

# --- draw the scale -------------------------------------------------------
# Three pans hang from one beam; each pan rests lower the heavier it is.
math(EXPR _eye_y "250 + 1 * 24")
math(EXPR _feather_y "250 + 1 * 24")
math(EXPR _shadow_y "250 + ${_shadow_weight} * 24")
math(EXPR _eye_bowl "${_eye_y} + 34")
math(EXPR _feather_bowl "${_feather_y} + 34")
math(EXPR _shadow_bowl "${_shadow_y} + 34")
math(EXPR _shadow_rx "26 + ${_cast} * 3")
if(_shadow_rx GREATER 92)
  set(_shadow_rx 92)
endif()
if(_cast GREATER 0)
  set(_shadow_opacity "0.85")
else()
  set(_shadow_opacity "0.12")
endif()
# The moon: her lit face slides with the mansions walked.
math(EXPR _moon_shift "${_walked} * 2")

set(_svg "<svg xmlns='http://www.w3.org/2000/svg' width='640' height='480' viewBox='0 0 640 480'>\n")
string(APPEND _svg "<rect x='0' y='0' width='640' height='480' fill='#10131f'/>\n")
string(APPEND _svg "<text x='320' y='44' fill='#e8e4d8' font-family='serif' font-size='22' text-anchor='middle'>the shadow that is weighed</text>\n")
string(APPEND _svg "<text x='320' y='68' fill='#9aa3b8' font-family='serif' font-size='13' text-anchor='middle'>twenty-eight mansions, three pans, one feather each</text>\n")
# the moon over the quest
string(APPEND _svg "<circle cx='566' cy='64' r='26' fill='#e8e4d8'/>\n")
string(APPEND _svg "<circle cx='${_moon_shift}' cy='64' r='24' fill='#10131f' transform='translate(510 0)'/>\n")
# the post and the beam
string(APPEND _svg "<line x1='320' y1='110' x2='320' y2='400' stroke='#c9a86a' stroke-width='5'/>\n")
string(APPEND _svg "<line x1='110' y1='130' x2='530' y2='130' stroke='#c9a86a' stroke-width='5'/>\n")
string(APPEND _svg "<circle cx='320' cy='122' r='9' fill='#c9a86a'/>\n")
string(APPEND _svg "<line x1='262' y1='400' x2='378' y2='400' stroke='#c9a86a' stroke-width='6'/>\n")

# pan one: the eye
string(APPEND _svg "<line x1='140' y1='130' x2='96' y2='${_eye_y}' stroke='#9aa3b8' stroke-width='2'/>\n")
string(APPEND _svg "<line x1='140' y1='130' x2='184' y2='${_eye_y}' stroke='#9aa3b8' stroke-width='2'/>\n")
string(APPEND _svg "<path d='M 88 ${_eye_y} Q 140 ${_eye_bowl} 192 ${_eye_y}' fill='none' stroke='#c9a86a' stroke-width='4'/>\n")
math(EXPR _eye_cy "${_eye_y} - 16")
string(APPEND _svg "<ellipse cx='140' cy='${_eye_cy}' rx='30' ry='17' fill='#e8e4d8'/>\n")
string(APPEND _svg "<circle cx='140' cy='${_eye_cy}' r='9' fill='#2b4c7e'/>\n")
string(APPEND _svg "<circle cx='140' cy='${_eye_cy}' r='4' fill='#10131f'/>\n")
math(EXPR _eye_label "${_eye_y} + 34")
string(APPEND _svg "<text x='140' y='${_eye_label}' fill='#e8e4d8' font-family='serif' font-size='14' text-anchor='middle'>the eye</text>\n")

# pan two: the feather of Ma'at
string(APPEND _svg "<line x1='320' y1='130' x2='276' y2='${_feather_y}' stroke='#9aa3b8' stroke-width='2'/>\n")
string(APPEND _svg "<line x1='320' y1='130' x2='364' y2='${_feather_y}' stroke='#9aa3b8' stroke-width='2'/>\n")
string(APPEND _svg "<path d='M 268 ${_feather_y} Q 320 ${_feather_bowl} 372 ${_feather_y}' fill='none' stroke='#c9a86a' stroke-width='4'/>\n")
math(EXPR _feather_cy "${_feather_y} - 30")
string(APPEND _svg "<ellipse cx='320' cy='${_feather_cy}' rx='11' ry='34' fill='#f2c14e' transform='rotate(18 320 ${_feather_cy})'/>\n")
math(EXPR _feather_label "${_feather_y} + 34")
string(APPEND _svg "<text x='320' y='${_feather_label}' fill='#e8e4d8' font-family='serif' font-size='14' text-anchor='middle'>the feather</text>\n")

# pan three: the shadow
string(APPEND _svg "<line x1='500' y1='130' x2='456' y2='${_shadow_y}' stroke='#9aa3b8' stroke-width='2'/>\n")
string(APPEND _svg "<line x1='500' y1='130' x2='544' y2='${_shadow_y}' stroke='#9aa3b8' stroke-width='2'/>\n")
string(APPEND _svg "<path d='M 448 ${_shadow_y} Q 500 ${_shadow_bowl} 552 ${_shadow_y}' fill='none' stroke='#c9a86a' stroke-width='4'/>\n")
math(EXPR _shadow_cy "${_shadow_y} - 12")
string(APPEND _svg "<ellipse cx='500' cy='${_shadow_cy}' rx='${_shadow_rx}' ry='15' fill='#05070d' opacity='${_shadow_opacity}'/>\n")
math(EXPR _shadow_label "${_shadow_y} + 34")
string(APPEND _svg "<text x='500' y='${_shadow_label}' fill='#e8e4d8' font-family='serif' font-size='14' text-anchor='middle'>the shadow</text>\n")

# the twenty-eight mansions along the road home
foreach(_station RANGE 1 28)
  math(EXPR _i "${_station} - 1")
  math(EXPR _x "66 + ${_i} * 19")
  if(_station LESS_EQUAL _walked)
    string(SUBSTRING "${_ticks}" ${_i} 1 _tick)
    if(_tick STREQUAL "x")
      set(_fill "#05070d")
      set(_stroke "#e8e4d8")
    elseif(_tick STREQUAL ".")
      set(_fill "#e8e4d8")
      set(_stroke "#e8e4d8")
    else()
      set(_fill "#9aa3b8")
      set(_stroke "#9aa3b8")
    endif()
  else()
    set(_fill "#10131f")
    set(_stroke "#9aa3b8")
  endif()
  string(APPEND _svg "<circle cx='${_x}' cy='442' r='6' fill='${_fill}' stroke='${_stroke}' stroke-width='1'/>\n")
endforeach()
string(APPEND _svg "<text x='320' y='468' fill='#9aa3b8' font-family='serif' font-size='12' text-anchor='middle'>cast ${_cast} -- kept ${_kept} -- ${_hits} callings hit of ${_walked} mansions walked</text>\n")
string(APPEND _svg "</svg>\n")

file(WRITE "shadow.svg" "${_svg}")

message(STATUS "the reckoning: cast ${_cast}, kept ${_kept}, unspoken ${_unspoken}; ${_hits} callings hit, ${_misses} missed")
message(STATUS "${_verdict}")
message(STATUS "record written to shadow.txt; the scale is drawn in shadow.svg")
if(_cast GREATER 0)
  message(STATUS "Palmer walks out of the archive without his shadow. It rests in the third pan, weighing one feather.")
else()
  message(STATUS "the shadow is kept, and the firebird is still waiting to be paid.")
endif()
