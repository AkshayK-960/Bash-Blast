#!/usr/bin/env bash

# ----------
# Variables
# ----------
ROWS=8
COLS=8
cursor_r=3
cursor_c=3
score=0
combo=0
last_points=0
help_chance=15
banner_text=""

# help chance percents: 0% is default, upto 50% is helpful 100% is impossbile to lose with correct moves


# **** make sure then adding new shapes to 
SHAPES=(
    "0,0" # dot
    "0,0 0,1" # horiontal domino 
    "0,0 1,0" # vertical domino

    "0,0 0,1 0,2"
    "0,0 1,0 2,0"
    "0,0 1,0 1,1"

    "0,0 0,1 1,0"

    "0,0 0,1 0,2 0,3"
    "0,0 1,0 2,0 3,0"
    "0,0 0,1 1,0 1,1"
    "0,0 0,1 0,2 1,1"
    "0,0 0,1 1,1 1,2"

    "0,0 0,2"

    "0,0 0,1 0,2 0,3 0,4"
    "0,0 1,0 2,0 3,0 4,0"
    "0,0 1,0 2,0 2,1 2,2"
    "0,0 0,1 0,2 1,0 2,0"
    "0,0 0,1 0,2 1,2 2,2"
    # large pieces/random pieces
    "0,0 1,0 2,0 3,0 4,0 5,0 6,0" # adding the long line up to 8,0 makes it break instantly
    "0,0 0,1 0,2 1,0 1,1 1,2 2,0 2,1 2,2" #3x3 cube
    "0,0 1,1 2,2"

)

current_shape=""
current_color=1

generate_helpful_shape() {
    local candidates=()

    for ((r=0; r<ROWS; r++)); do
        local empty_cols=()
        for ((c=0; c<COLS; c++)); do
            (( board[r * COLS + c] == 0 )) && empty_cols+=($c)
        done

        local gaps=${#empty_cols[@]}
        if (( gaps >= 1 && gaps <= 5 )); then
            local base_c=${empty_cols[0]}
            local shape="0,0"
            for ((i=1; i<gaps; i++)); do
                shape+=" 0,$(( empty_cols[i] - base_c ))"
            done
            candidates+=("$shape")
        fi
    done

    for ((c=0; c<COLS; c++)); do
        local empty_rows=()
        for ((r=0; r<ROWS; r++)); do
            (( board[r * COLS + c] == 0 )) && empty_rows+=($r)
        done

        local gaps=${#empty_rows[@]}
        if (( gaps >= 1 && gaps <= 5 )); then
            local base_r=${empty_rows[0]}
            local shape="0,0"
            for ((i=1; i<gaps; i++)); do
                shape+=" $(( empty_rows[i] - base_r )),0"
            done
            candidates+=("$shape")
        fi
    done

    for ((r=0; r<ROWS; r++)); do
        for ((c=0; c<COLS; c++)); do
            (( board[r * COLS + c] != 0 )) && continue

            local cells=()
            local count=0
            for ((cc=0; cc<COLS; cc++)); do
                if (( board[r * COLS + cc] == 0 )); then
                    cells+=("$r,$cc")
                    ((count++))
                fi
            done
            for ((rr=0; rr<ROWS; rr++)); do
                if (( rr != r && board[rr * COLS + c] == 0 )); then
                    cells+=("$rr,$c")
                    ((count++))
                fi
            done

            if (( count >= 2 && count <= 4 )); then
                local anchor_r=${cells[0]%,*}
                local anchor_c=${cells[0]#*,}
                for cell in "${cells[@]}"; do
                    local cr=${cell%,*}
                    local cc=${cell#*,}
                    if (( cr < anchor_r || (cr == anchor_r && cc < anchor_c) )); then
                        anchor_r=$cr
                        anchor_c=$cc
                    fi
                done

                local shape=""
                for cell in "${cells[@]}"; do
                    local cr=${cell%,*}
                    local cc=${cell#*,}
                    shape+="$(( cr - anchor_r )),$(( cc - anchor_c )) "
                done
                candidates+=("${shape% }")
                candidates+=("${shape% }")
            fi  
        done
    done

    if (( ${#candidates[@]} > 0 )); then
        local idx=$(( RANDOM % ${#candidates[@]} ))
        current_shape="${candidates[$idx]}"
        return 0
    fi
    return 1
}

pick_random_piece() {

    current_color=$(( (RANDOM % 6) + 1 ))
    if (( ( RANDOM % 100) < help_chance )) && generate_helpful_shape; then 
        return
    fi
    local rand_idx=$(( RANDOM % ${#SHAPES[@]} ))
    current_shape="${SHAPES[$rand_idx]}"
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

PURPLE="\033[48;5;215m \033[48;5;208m \033[48;5;202m \033[0m"
CYAN="\033[48;5;117m \033[48;5;39m \033[48;5;27m \033[0m"
YELLOW="\033[48;5;228m \033[48;5;214m \033[48;5;202m \033[0m"
GREEN="\033[48;5;121m \033[48;5;43m \033[48;5;29m \033[0m"
PINK="\033[48;5;211m \033[48;5;197m \033[48;5;125m \033[0m"
LIME="\033[48;5;156m \033[48;5;118m \033[48;5;34m \033[0m"
FLASH="\033[48;5;231m\033[38;5;232m * \033[0m"
FLASH_GOLD="\033[48;5;220m\033[38;5;232m + \033[0m"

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

    local cleared=$(( ${#full_rows[@]} + ${#full_cols[@]} ))
    if (( cleared > 0 )); then
        ((combo++))
        local base=$(( cleared * 100 * cleared ))
        last_points=$(( base * combo ))
        ((score += last_points))

        if (( combo >= 3 )); then
            banner_text="Multi Combo! Combo x$combo"
        elif (( cleared >= 2 )); then
            banner_text="Multi Clear! x$cleared"
        elif (( combo == 2 )); then
            banner_text="Combo x2!"
        else
            banner_text="Great!"
        fi

        for frame in 7 8 7; do
            for r in "${full_rows[@]}"; do
                for ((c=0; c<COLS; c++)); do
                    board[$((r * COLS + c))]=$frame
                done
            done
            for c in "${full_cols[@]}"; do
                for ((r=0; r<ROWS; r++)); do
                    board[$((r * COLS + c))]=$frame
                done
            done
            draw_grid 0
            sleep 0.08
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
    else
        combo=0
        last_points=0
        banner_text=""
    fi
}

# -----
# Grid
# -----
draw_grid() {
    local show_ghost=${1:-1}
    tput cup 0 0
    printf "BASH BLAST\033[K\n"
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
            if (( show_ghost == 1 )); then
                for offset in $current_shape; do
                    local dr=${offset%,*}
                    local dc=${offset#*,}
                    if (( cursor_r + dr == r && cursor_c + dc == c )); then
                        is_ghost=1
                        break
                    fi
                done
            fi

            if (( show_ghost == 1 && r == cursor_r && c == cursor_c )); then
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
                    4) printf "%b" "$GREEN" ;;
                    5) printf "%b" "$PINK" ;;
                    6) printf "%b" "$LIME" ;;
                    7) printf "%b" "$FLASH" ;;
                    8) printf "%b" "$FLASH_GOLD" ;;
                    *) printf "%b" "$EMPTY" ;;
                esac
            fi
        done
        printf "|\033[K\n"
    done
    if (( combo > 1 )); then
        printf "Score: %d  |  COMBO x%d (+%d)  %s\033[K\n" "$score" "$combo" "$last_points" "$banner_text"
    elif (( last_points > 0 )); then
        printf "Score: %d  (+%d)  %s\033[K\n" "$score" "$last_points" "$banner_text"
    else
        printf "Score: %d  (No combo)\033[K\n" "$score"
    fi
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
        printf "\nPress [Q] to quit..."
        sleep 2
        while read -rsn1 key; do
            [[ "$key" == [Qq] ]] && break 2
        done
    fi    



    IFS= read -rsn1 key
    if [[ "$key" == $'\x1b' ]]; then
        read -rsn2 -t 0.05 arrow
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
                    board[$idx]=7
                    ((score += 10))
                done
                draw_grid 0
                sleep 0.05
                for offset in $current_shape; do
                    dr=${offset%,*}
                    dc=${offset#*,}
                    idx=$(( (cursor_r + dr) * COLS + (cursor_c + dc) ))
                    board[$idx]=$current_color
                done
                clear_lines
                pick_random_piece
            fi
            ;;
        q|Q) break ;;
    esac
done