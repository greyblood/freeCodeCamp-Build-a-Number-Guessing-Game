#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Prompt for username
echo "Enter your username:"
read USERNAME

# Get user info from DB
USER_INFO=$($PSQL "SELECT user_id, games_played, best_game FROM users WHERE username='$USERNAME';")

if [[ -z $USER_INFO ]]
then
  # New user
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  # Insert user
  INSERT_USER=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME');")
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME';")
else
  # Existing user
  IFS="|" read USER_ID GAMES_PLAYED BEST_GAME <<< "$USER_INFO"
  
  # Print exactly as the database stores it (BEST_GAME can be NULL)
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Generate secret number 1–1000
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
NUM_GUESSES=0

echo "Guess the secret number between 1 and 1000:"

while true
do
  read GUESS

  # Validate integer
  if ! [[ $GUESS =~ ^[0-9]+$ ]]; then
    echo "That is not an integer, guess again:"
    continue
  fi

  NUM_GUESSES=$((NUM_GUESSES+1))

  if (( GUESS < SECRET_NUMBER )); then
    echo "It's higher than that, guess again:"
  elif (( GUESS > SECRET_NUMBER )); then
    echo "It's lower than that, guess again:"
  else
    # Correct guess
    echo "You guessed it in $NUM_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"

    # Update games played
    UPDATE_GAMES=$($PSQL "UPDATE users SET games_played = games_played + 1 WHERE user_id=$USER_ID;")

    # Update best game if NULL or better
    CURRENT_BEST=$($PSQL "SELECT best_game FROM users WHERE user_id=$USER_ID;")
    if [[ -z $CURRENT_BEST || $NUM_GUESSES -lt $CURRENT_BEST ]]; then
      UPDATE_BEST=$($PSQL "UPDATE users SET best_game=$NUM_GUESSES WHERE user_id=$USER_ID;")
    fi

    break
  fi 
done   