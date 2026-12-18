# Bash-Blast

A terminal block puzzle written in Bash, similar to Block Blast! and 1010!

![Screenshot](screenshot.png)

## Features
* Fully coded in Bash, has minimal dependencies (check dependencies section for more information)
* Piece Assistance: Customizable `help_chance` mechanic, which can make the game easier (or harder!) to your liking
* Ghost pieces to check piece placement
* Multi clear bonuses
* 20+ set piece types and generated `helpful_blocks` to complete rows easier
* and more!

## Requirements
To run this program, you need: 
* Bash 4.0 or higher
* Terminal with 256 color ANSI escape codes
* Unicodes for `✓` and `✗`

## How to Run
1. Save the script as `bash_blast.sh`.
2. Make it executable and run using:
```
chmod +x bash_blast.sh
./bash_blast.sh
```

## How to play & Scoring
* place blocks using space bar and move using arrow keys / WASD key
* **+10 points** every time you place a block
* Place blocks down using space bar
* If the block is not allowing to place even if it should be possible, it is most likely because there are other pices to the left or down. for example:

```
[][]             []

```
you can oftentimes move it around and clear a row with it.

**Scoring:**
$$
\text{points} = (\text{lines cleared})^2 \times 100 \times \text{combo}
$$

## Configuration
You can tweak the game settings directly in code at the top of the script.

* `ROWS`/`COLS` Controls grid dimensions (Default is 8x8)
* `help_chance` Percentage chance from 1 to 100 hat the next piece is generated to match gaps on the current board. (Default value 15)
* `SHAPES` Add or remove shapes from the shape pool