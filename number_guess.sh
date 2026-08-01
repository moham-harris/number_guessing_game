#!/bin/bash

#inputs are $ANSWER $TRIES $USERNAME
GUESS_GAME() {
  #echo -e "\npsssh the answer is $1"
  #echo -e "\nnumber of guesses so far: $2"
  read USER_GUESS
  #check if the input is not a number 
  if [[ ! $USER_GUESS =~ ^[0-9]+$ ]]
  then 
    echo That is not an integer, guess again:
    GUESS_GAME $1 $2 $3
  else
    #input is number. Check if correct
    if [[ $USER_GUESS -eq $1 ]]
    then
      echo "You guessed it in $(( $2 + 1 )) tries. The secret number was $1. Nice job!"
      #updating the database
      UPDATE_RESULT=$($PSQL "UPDATE users 
      SET best_game = LEAST($(( $2 + 1 )), best_game), 
          games_played = games_played+1
          WHERE username='$3'")
    #input is less than answer
    elif [[ $USER_GUESS -lt $1 ]]
    then
      echo "It's higher than that, guess again:"
      GUESS_GAME $1 $(( $2 + 1 )) $3 $4 
    #input is more than answer
    else    
      echo "It's lower than that, guess again:" 
      GUESS_GAME $1 $(( $2 + 1 )) $3 $4 
    fi
  fi
}


echo Enter your username:
read USERNAME_INPUT
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"
#check if USERNAME_EXIST
USERNAME_RESULT=$($PSQL "SELECT * FROM users WHERE username='$USERNAME_INPUT'")
#echo Hi $USERNAME_RESULT
#if not found
if [[ -z $USERNAME_RESULT ]]
then
  echo Welcome, $USERNAME_INPUT! It looks like this is your first time here.
  ADDING_RESULT=$($PSQL "INSERT INTO users(username, games_played) VALUES('$USERNAME_INPUT',0)")
  USERNAME=$USERNAME_INPUT
else
  #user name found
  IFS="|" read USERNAME GAMES_PLAYED BEST_GAME <<< "$USERNAME_RESULT"
  echo Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses.
  
fi

echo Guess the secret number between 1 and 1000:
ANSWER=$(( RANDOM % 1000 + 1 )) 
#echo "creating answer---$ANSWER"
#second input is number of guesses so far
GUESS_GAME $ANSWER 0 $USERNAME