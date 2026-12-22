#!/usr/bin/env bash

BOOKS_PATH="${BOOKS_DIR:-$HOME/books}"

if [[ ! -d $BOOKS_PATH ]]; then
    echo "open-books: $BOOKS_PATH does not exist" >&2
    exit 1
fi

BOOK_FILE=$(fd .epub -p "$BOOKS_PATH" | wofi --dmenu --matching fuzzy)

if [[ -z $BOOK_FILE ]]; then
    exit 0
fi

zathura "$BOOK_FILE"
