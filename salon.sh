#!/bin/bash

DB_NAME="salon"

PSQL="psql -X --username=freecodecamp --dbname=$DB_NAME --tuples-only -c"

echo -e "\n~~~~~ CutZ n CurlZ Salon ~~~~~\n"

MAIN () {
 
  if [[ $1 ]]
  then
    MAIN_SELECTION_ERROR_MSG=$1
    echo -e "\n$MAIN_SELECTION_ERROR_MSG\n"
  fi

  # get available services
  AVAILABLE_SERVICES=$($PSQL "SELECT service_id, name FROM services")

  # if no services in the db
  if [[ -z $AVAILABLE_SERVICES ]]
  then
    echo -e "Sorry! No services available\n"
    # Exit from programme or to add in the future Send to add services menu
    exit 1
  fi

  echo -e "\nWelcome to My Salon, how can I help you?"

  # List the available services
  echo "$AVAILABLE_SERVICES" | while read SERVICE_ID BAR NAME
  do
    echo "$SERVICE_ID) $NAME"
  done
  
  read SERVICE_ID_SELECTED

  # Check if user input is a number
  if [[ ! $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
  then
    # If input isnt a number display a helpful message and options again
    MAIN "INVALID INPUT!!! Please input a number from the list below"
    return
  fi

  SERVICE_NAME_SELECTED=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")

  # Check inputed number is a valid service_id
  if [[ -z $SERVICE_NAME_SELECTED ]]
  then
    # If input isnt a valid service_id display a helpful message and options again
    MAIN "#$SERVICE_ID_SELECTED is not in the list !!! Please input a number from the list below"
    return
  fi

  # Get customers phone number
  echo -e "\nWhat is your phone number?"
  read CUSTOMER_PHONE

  # Get customer_id
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")

  if [[ $CUSTOMER_ID ]]
  then
    CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE customer_id = $CUSTOMER_ID")
    echo -e "\nHello $CUSTOMER_NAME, nice to see you again"
  else
    # If they are a new customer
    echo -e "\nIt's your first time with us, can I take your name?"
    read CUSTOMER_NAME

    # Insert new customer into the DB
    INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
    
    # Get reated customer_id
    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
  fi
  
  # Get the apointment time
  SET_APPOINTMENT_TIME $SERVICE_NAME_SELECTED $CUSTOMER_NAME
}

SET_APPOINTMENT_TIME () {

  SERVICE_NAME_SELECTED=$1
  CUSTOMER_NAME=$2

  # Get the apointment time
  echo -e "\nWhat time would you like your $SERVICE_NAME_SELECTED appointment, $CUSTOMER_NAME?"
  read SERVICE_TIME  
  
  if [[ $SERVICE_TIME ]]
  then
    APPOINTMENT_INSERT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")
    else
    SET_APPOINTMENT_TIME $SERVICE_NAME_SELECTED $CUSTOMER_NAME
  fi

  if [[ $APPOINTMENT_INSERT_RESULT == "INSERT 0 1" ]]
  then
    echo -e "\nI have put you down for a $SERVICE_NAME_SELECTED at $SERVICE_TIME, $CUSTOMER_NAME."
  fi
  
}

MAIN