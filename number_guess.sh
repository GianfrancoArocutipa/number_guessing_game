#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read USERNAME

# Obtener datos del usuario
USER_INFO=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_INFO ]]
then
  # Mensaje exacto para usuario nuevo
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  INSERT_USER_RESULT=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
else
  # Mensaje exacto para usuario existente usando IFS para separar valores
  echo "$USER_INFO" | while IFS="|" read GAMES_PLAYED BEST_GAME
  do
    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  done
fi

# Generar número aleatorio
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
echo "Guess the secret number between 1 and 1000:"
TRIES=0

while true
do
  read GUESS
  ((TRIES++))

  # Validar que sea un número entero
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  elif [[ $GUESS -eq $SECRET_NUMBER ]]
  then
    # Mensaje de victoria exacto
    echo "You guessed it in $TRIES tries. The secret number was $SECRET_NUMBER. Nice job!"
    break
  elif [[ $GUESS -gt $SECRET_NUMBER ]]
  then
    echo "It's lower than that, guess again:"
  else
    echo "It's higher than that, guess again:"
  fi
done

# --- Actualizar Base de Datos ---
USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")

# Incrementar juegos jugados
$PSQL "UPDATE users SET games_played = games_played + 1 WHERE user_id = $USER_ID" > /dev/null

# Actualizar el mejor juego (menor número de intentos)
BEST_VAL=$($PSQL "SELECT best_game FROM users WHERE user_id = $USER_ID")
if [[ -z $BEST_VAL || $TRIES -lt $BEST_VAL ]]
then
  $PSQL "UPDATE users SET best_game = $TRIES WHERE user_id = $USER_ID" > /dev/null
fi
# final check
# 2
# 3
# 4
# 5
