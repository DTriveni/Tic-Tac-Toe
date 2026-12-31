# Tic-Tac-Toe: play against the computer in the R console.
#
# You are "x" and move first; the computer is "o".
# The board is a 3 x 3 character matrix in which NA marks an empty cell.
#
# Run it with:   Rscript "TIC TAC TOE.R"
# Or, in R:      source("TIC TAC TOE.R"); play_Tic_Tac_Toe()

USER <- "x"
COMPUTER <- "o"

# The eight winning lines. Each entry holds the board indices of three cells.
# R numbers matrix cells down the columns, so column 1 is 1:3 and row 1 is
# c(1, 4, 7).
WINNING_LINES <- list(
  c(1, 4, 7), c(2, 5, 8), c(3, 6, 9), # rows
  c(1, 2, 3), c(4, 5, 6), c(7, 8, 9), # columns
  c(1, 5, 9), c(3, 5, 7)              # diagonals
)

#' Create an empty board.
#' @return A 3 x 3 character matrix filled with NA.
new_board <- function() {
  matrix(NA_character_, nrow = 3, ncol = 3, dimnames = list(1:3, 1:3))
}

#' Check whether a player holds a complete line.
#' @param board The current board.
#' @param player Either "x" or "o".
#' @return TRUE if the player has won, otherwise FALSE.
has_won <- function(board, player) {
  any(vapply(
    WINNING_LINES,
    function(line) all(board[line] %in% player),
    logical(1)
  ))
}

#' Check whether every cell is taken.
#' @param board The current board.
#' @return TRUE if no empty cell is left, otherwise FALSE.
is_full <- function(board) {
  !anyNA(board)
}

#' Find the cell that completes a line for a player.
#'
#' Called with "o" it finds a winning move for the computer. Called with "x" it
#' finds the cell the computer has to block.
#' @param board The current board.
#' @param player Either "x" or "o".
#' @return The index of the cell, or NA if no line is one move from complete.
find_completing_cell <- function(board, player) {
  for (line in WINNING_LINES) {
    cells <- board[line]
    if (sum(cells %in% player) == 2 && anyNA(cells)) {
      return(line[is.na(cells)])
    }
  }
  NA
}

#' Choose a cell when neither side is about to win.
#'
#' Takes the centre first. If the user holds two opposite corners it plays an
#' edge, because a corner there would let the user set up two threats at once.
#' Otherwise it takes the first free corner, then the first free edge.
#' @param board The current board, with at least one empty cell.
#' @return The index of the chosen cell.
choose_positional_cell <- function(board) {
  corners <- c(1, 7, 3, 9)
  edges <- c(4, 6, 2, 8)
  opposite_corners_held <-
    all(board[c(1, 9)] %in% USER) || all(board[c(3, 7)] %in% USER)

  if (opposite_corners_held) {
    preference <- c(5, edges, corners)
  } else {
    preference <- c(5, corners, edges)
  }
  preference[is.na(board[preference])][1]
}

#' Play the computer's move: win if possible, else block, else take position.
#' @param board The current board, with at least one empty cell.
#' @return The board with one "o" added.
computer_move <- function(board) {
  cell <- find_completing_cell(board, COMPUTER)
  if (is.na(cell)) cell <- find_completing_cell(board, USER)
  if (is.na(cell)) cell <- choose_positional_cell(board)
  board[cell] <- COMPUTER
  board
}

#' Turn typed text into a board position.
#' @param text Text such as "1,2", meaning row 1, column 2.
#' @return An integer vector c(row, column), or NULL if the text is not valid.
parse_move <- function(text) {
  text <- gsub("[[:space:]]", "", text)
  if (!grepl("^[1-3],[1-3]$", text)) {
    return(NULL)
  }
  as.integer(strsplit(text, ",")[[1]])
}

#' Read one line from the player.
#'
#' Uses readline() in an interactive session and standard input under Rscript,
#' where readline() does not wait for an answer.
#' @param prompt Text shown before the input.
#' @return The line that was typed. Stops if the input has ended.
read_input <- function(prompt) {
  if (interactive()) {
    return(readline(prompt))
  }
  cat(prompt)
  if (is.null(input$connection)) input$connection <- file("stdin", "r")
  line <- readLines(input$connection, n = 1)
  if (length(line) == 0) stop("No more input: the game was stopped.")
  line
}
input <- new.env()

#' Ask the user for a move until it is valid and the cell is free.
#' @param board The current board.
#' @return The board with one "x" added.
user_move <- function(board) {
  repeat {
    move <- parse_move(read_input("Enter row,column (for example 1,2): "))
    if (is.null(move)) {
      cat("Invalid position. Use two numbers from 1 to 3, such as 2,3.\n")
    } else if (!is.na(board[move[1], move[2]])) {
      cat("That position is already taken. Choose another one.\n")
    } else {
      board[move[1], move[2]] <- USER
      return(board)
    }
  }
}

#' Print the board, showing empty cells as dots.
#' @param board The current board.
show_board <- function(board) {
  board[is.na(board)] <- "."
  print(board, quote = FALSE)
  cat("\n")
}

#' Play one full game in the console.
#' @return Invisibly, the winner ("x" or "o"), or "draw".
play_Tic_Tac_Toe <- function() {
  board <- new_board()
  cat("You are x and I am o. You go first.\n")
  show_board(board)

  repeat {
    board <- user_move(board)
    if (has_won(board, USER)) {
      show_board(board)
      cat("Congratulations, you win!\n")
      return(invisible(USER))
    }
    if (is_full(board)) {
      show_board(board)
      cat("It is a draw!\n")
      return(invisible("draw"))
    }

    board <- computer_move(board)
    show_board(board)
    if (has_won(board, COMPUTER)) {
      cat("Sorry, you lost!\n")
      return(invisible(COMPUTER))
    }
  }
}

# Start a game when the file is run or sourced. The tests turn this off.
if (!isTRUE(getOption("tictactoe.no_autostart"))) {
  play_Tic_Tac_Toe()
}
