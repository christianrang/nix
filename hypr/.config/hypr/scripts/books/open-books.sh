#!/usr/bin/env bash

BOOKS_PATH="/home/crang/books/"
BOOK_FILE=`fd .epub -p $BOOKS_PATH | wofi --dmenu --matching fuzzy`

if [[ -z $BOOK_FILE ]]; then
    exit 0
fi

zathura $BOOK_FILE
