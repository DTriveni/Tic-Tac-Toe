# Run from the repository root with:  Rscript tests/test_tic_tac_toe.R
library(testthat)

options(tictactoe.no_autostart = TRUE)
source("TIC TAC TOE.R")

#' Build a board from three strings, using "." for an empty cell.
board_from <- function(...) {
  cells <- do.call(rbind, strsplit(c(...), ""))
  cells[cells == "."] <- NA
  dimnames(cells) <- list(1:3, 1:3)
  cells
}

test_that("every winning line is detected", {
  for (line in WINNING_LINES) {
    board <- new_board()
    board[line] <- USER
    expect_true(has_won(board, USER))
    expect_false(has_won(board, COMPUTER))
  }
})

test_that("moves are parsed and bad input is rejected", {
  expect_equal(parse_move("1,2"), c(1L, 2L))
  expect_equal(parse_move(" 3, 1 "), c(3L, 1L))
  for (bad in c("", "4,1", "1", "a,b", "1,2,3")) expect_null(parse_move(bad))
})

test_that("the computer wins before it blocks", {
  board <- computer_move(board_from("oo.", "xx.", "x.."))
  expect_equal(unname(board[1, 3]), COMPUTER)
})

test_that("the computer blocks a threat", {
  board <- computer_move(board_from("xx.", ".o.", "..."))
  expect_equal(unname(board[1, 3]), COMPUTER)
})

test_that("a full board is recognised", {
  expect_true(is_full(board_from("xox", "xxo", "oxo")))
  expect_false(is_full(new_board()))
})

#' Play every possible sequence of user moves and count the results.
play_all <- function(board) {
  total <- c(x = 0, o = 0, draw = 0)
  for (cell in which(is.na(board))) {
    next_board <- board
    next_board[cell] <- USER
    if (has_won(next_board, USER)) {
      total["x"] <- total["x"] + 1
    } else if (is_full(next_board)) {
      total["draw"] <- total["draw"] + 1
    } else {
      next_board <- computer_move(next_board)
      if (has_won(next_board, COMPUTER)) {
        total["o"] <- total["o"] + 1
      } else {
        total <- total + play_all(next_board)
      }
    }
  }
  total
}

test_that("every possible game reaches a result", {
  results <- play_all(new_board())
  cat("\nAll games: user wins", results["x"], "| computer wins", results["o"],
      "| draws", results["draw"], "\n")
  expect_gt(sum(results), 0)
})
