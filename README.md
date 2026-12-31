# Tic-Tac-Toe in R

A console game of Tic-Tac-Toe in which you play against the computer. You are `x` and move first; the computer is `o`. It is written in base R, so there is nothing to install beyond R itself.

## Run it

```bash
git clone https://github.com/DTriveni/Tic-Tac-Toe.git
cd Tic-Tac-Toe
Rscript "TIC TAC TOE.R"
```

In RStudio, open `TIC TAC TOE.R` and click **Source**. Call `play_Tic_Tac_Toe()` to play again.

## How to play

Type your move as `row,column`, with both numbers from 1 to 3. The game rejects positions that are malformed or already taken and asks again.

```text
You are x and I am o. You go first.
  1 2 3
1 . . .
2 . . .
3 . . .

Enter row,column (for example 1,2): 1,1
  1 2 3
1 x . .
2 . o .
3 . . .
```

The game ends when either side completes a row, column or diagonal, or when the board is full.

## How the computer chooses a move

It applies these rules in order and plays the first one that fits:

1. **Win:** complete its own line of three.
2. **Block:** fill the cell that would complete your line.
3. **Take position:** the centre, then a corner, then an edge. If you hold two opposite corners, it plays an edge instead, because a corner would let you create two threats at once.

This is a rule-based strategy, not a full search, so the computer can be beaten. The test suite plays all 489 possible games against it: the computer wins 354, 127 are draws and you win 8.

## Code guide

Everything is in `TIC TAC TOE.R`. The board is a 3 × 3 character matrix in which `NA` marks an empty cell.

| Function | Purpose |
| --- | --- |
| `play_Tic_Tac_Toe()` | Runs one full game |
| `user_move()`, `parse_move()`, `read_input()` | Read and check your move |
| `computer_move()` | Applies the win, block and position rules |
| `find_completing_cell()` | Finds the cell that completes a line for either player |
| `choose_positional_cell()` | Picks a cell when nobody is about to win |
| `has_won()`, `is_full()` | Detect the end of the game |
| `show_board()` | Prints the board |

## Tests

```bash
Rscript -e 'install.packages("testthat")'   # once
Rscript tests/test_tic_tac_toe.R
```

The tests cover win detection, input checking, the win and block rules, and every possible game from start to finish.

## Author

Triveni Dhamdhere · [Portfolio](https://dtriveni.github.io) · [GitHub](https://github.com/DTriveni)
