#!/usr/bin/env bash

# ----------
# Variables
# ----------
ROWS=8
COLS=8
cursor_r=3
cursor_c=3
score=0
# **** make sure then adding new shapes
SHAPES=(
    "0,0" # dot
    "0,0 0,1" # horiontal domino 
    "0,0 1,0" # vertical domino

    "0,0 0,1 0,2" #
    "0,0 1,0 2,0"
    "0,0 1,0 1,1"

    "0,0 0,1 1,0"
    "0,0 1,0 1,1"
    "0,1 1,0 1,1" # this one might not render correctly

    "0,0 0,1 0,2 0,3"
    "0,0 1,0 2,0 3,0"
    "0,0 0,1 1,0 1,1"
    "0,0 0,1 0,2 1,1"
    "0,0 0,1 1,1 1,2"

    "0,0 0,1 0,2 0,3 0,4"
    "0,0 1,0 2,0 3,0 4,0"
    "0,0 1,0 2,0 2,1 2,2"
    "0,0 0,1 0,2 1,0 2,0"
    "0,0 0,1 0,2 1,2 2,2"
    # random/OP
    "0,0 1,0 2,0 3,0 4,0 5,0 6,0 7,0 8,0" # long line
    "0,0 1,0 2,0 3,0 4,0 5,0 6,0 7,0 8,0" # long line
    "0,0 1,0 2,0 3,0 4,0 5,0 6,0 7,0 8,0" # long line
    "0,0 1,0 2,0 3,0 4,0 5,0 6,0 7,0 8,0" # long line
    "0,0 0,1 0,2 1,0 1,1 1,2 2,0 2,1 2,2" #3x3 cube
    "0,0 1,1 2,2"

)

current_shape=""
current_color=1

pick_random_piece() {
    local rand_idx=$(( RANDOM % ${#SHAPES[@]} ))
    current_shape="${SHAPES[$rand_idx]}"
    current_color=$(( (RANDOM % 3) + 1 ))
}

can_place() {
    local r=$1
    local c=$2
    for offset in $current_shape; do
        local dr=${offset%,*}
        local dc=${offset#*,}
        local nr=$(( r + dr ))
        local nc=$(( c + dc ))

        # Check board boundaries
        if (( nr < 0 || nr >= ROWS || nc < 0 || nc >= COLS )); then
            return 1
        fi

        local idx=$(( nr * COLS + nc ))
        if (( board[idx] != 0 )); then
            return 1
        fi
    done
    return 0
}

has_valid_moves() {
    for((r=0; r<ROWS; r++)); do
        for((c=0; c<COLS; c++)); do
            if can_place "$r" "$c"; then
                return 0
            fi
        done
    done
    return 1 # check to see if it breaks!!!
}

# -------------------------
# Color Codes & Board Array
# -------------------------
RESET="\033[0m"
EMPTY=" . "
CURSOR="\e[1m\033[1;32m[✓]\033[0m\e[0m"
CURSOR_BAD="\e[1m\033[1;31m[x]\033[0m\e[0m"
GHOST_VALID="\033[1;32m[✓]\033[0m"
GHOST_INVALID="\033[1;31m[✗]\033[0m"

PURPLE="\033[45m   \033[0m"
CYAN="\033[46m   \033[0m"
YELLOW="\033[43m   \033[0m"

declare -a board
for ((i=0; i<ROWS*COLS; i++)); do
    board[$i]=0
done

# ----------------
# Cleanup Helpers
# ----------------
cleanup() {
    tput cnorm
    stty echo
    clear
    exit 0
}
trap cleanup EXIT INT TERM

tput civis
stty -echo
clear

clear_lines() {
    local full_rows=()
    local full_cols=()

    for ((r=0; r<ROWS; r++)); do
        local full=1
        for ((c=0; c<COLS; c++)); do
            if ((board[r * COLS + c] == 0)); then
                full=0
                break
            fi
        done
        ((full == 1)) && full_rows+=($r)
    done

    for ((c=0; c<COLS; c++)); do
        local full=1
        for ((r=0; r<ROWS; r++)); do
            if ((board[r * COLS + c] == 0)); then
                full=0
                break
            fi
        done
        ((full == 1)) && full_cols+=($c)
    done

    for r in "${full_rows[@]}"; do
        for ((c=0; c<COLS; c++)); do
            board[$((r * COLS + c))]=0
        done
    done

    for c in "${full_cols[@]}"; do
        for ((r=0; r<ROWS; r++)); do
            board[$((r * COLS + c))]=0
        done
    done

    local cleared=$(( ${#full_rows[@]} + ${#full_cols[@]} ))
    if ((cleared > 0)); then
        ((score += cleared * 100 * cleared))
    fi
}

# -----
# Grid
# -----
draw_grid() {
    tput cup 0 0
    printf "BLOCK BASH\033[K\n"
    printf "Score: %d\033[K\n" "$score"
    printf "Cursor at: (%d, %d)\033[K\n" "$cursor_r" "$cursor_c"

    local valid_move=0
    if can_place "$cursor_r" "$cursor_c"; then
        valid_move=1
    fi

    for ((r=0; r<ROWS; r++)); do
        printf "|"
        for ((c=0; c<COLS; c++)); do
            idx=$((r * COLS + c))
            val=${board[$idx]}

            local is_ghost=0
            for offset in $current_shape; do
                local dr=${offset%,*}
                local dc=${offset#*,}
                if (( cursor_r + dr == r && cursor_c + dc == c )); then
                    is_ghost=1
                    break
                fi
            done

            if (( r == cursor_r && c == cursor_c )); then
                if (( valid_move == 1 )); then
                    printf "%b" "$CURSOR"
                else
                    printf "%b" "$CURSOR_BAD"
                fi
            elif (( is_ghost == 1 )); then
                if (( valid_move == 1 )); then
                    printf "%b" "$GHOST_VALID"
                else
                    printf "%b" "$GHOST_INVALID"
                fi
            else
                case $val in
                    1) printf "%b" "$PURPLE" ;;
                    2) printf "%b" "$CYAN" ;;
                    3) printf "%b" "$YELLOW" ;;
                    *) printf "%b" "$EMPTY" ;;
                esac
            fi
        done
        printf "|\033[K\n"
    done

    printf "\033[K\n"
    printf "[WASD/Arrows] Move  [Space] Place  [N] Next Piece  [Q] Quit\033[K\n"
}

# ----------
# Main Loop
# ----------
pick_random_piece

while true; do
    draw_grid

    if ! has_valid_moves; then 
        printf "GAME OVER! Final Score: $score"
        printf "Press [Q] to quit..."
        read -rsn1 key; [[ "$key" == [Qq] ]] && echo "Quitting..."
        break
    fi    

    IFS= read -rsn1 key
    if [[ "$key" == $'\x1b' ]]; then
        read -rsn2 -t 0.01 arrow
        key+="$arrow"
    fi

    case "$key" in
        w|W|$'\x1b[A') ((cursor_r > 0)) && ((cursor_r--)) ;;
        s|S|$'\x1b[B') ((cursor_r < ROWS - 1)) && ((cursor_r++)) ;;
        a|A|$'\x1b[D') ((cursor_c > 0)) && ((cursor_c--)) ;;
        d|D|$'\x1b[C') ((cursor_c < COLS - 1)) && ((cursor_c++)) ;;
        n|N) pick_random_piece ;;
        " ")
            if can_place "$cursor_r" "$cursor_c"; then
                for offset in $current_shape; do
                    dr=${offset%,*}
                    dc=${offset#*,}
                    idx=$(( (cursor_r + dr) * COLS + (cursor_c + dc) ))
                    board[$idx]=$current_color
                    ((score += 10))
                done
                clear_lines
                pick_random_piece
            fi
            ;;
        q|Q) break ;;
    esac
done