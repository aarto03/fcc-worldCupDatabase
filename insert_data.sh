#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

echo "$($PSQL "TRUNCATE TABLE games, teams;")"

declare -A TEAM_IDS

ensure_team() {
  local team_name="$1"
  if [[ -z "${TEAM_IDS[$team_name]}" ]]; then
    local existing_id
    existing_id=$($PSQL "SELECT team_id FROM teams WHERE name='$team_name';")
    if [[ -z "$existing_id" ]]; then
      $PSQL "INSERT INTO teams(name) VALUES('$team_name');" > /dev/null
      existing_id=$($PSQL "SELECT team_id FROM teams WHERE name='$team_name';")
    fi
    TEAM_IDS["$team_name"]="$existing_id"
  fi
}

while IFS="," read -r YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  if [[ "$YEAR" != "year" ]]
  then
    ensure_team "$WINNER"
    ensure_team "$OPPONENT"

    WINNER_ID="${TEAM_IDS[$WINNER]}"
    OPPONENT_ID="${TEAM_IDS[$OPPONENT]}"

    $PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $WINNER_GOALS, $OPPONENT_GOALS);" > /dev/null
  fi
done < games.csv
