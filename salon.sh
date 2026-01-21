#! /bin/bash

PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -c"

echo -e "\n~~~~~ MY SALON ~~~~~\n"
echo -e "Welcome to My Salon, how can I help you?\n"

MAIN_MENU() {
  #Verificar si pasaron un argumento
  if [[ $1 ]]
  then
    echo -e "\n$1"
  fi
  # Obtener servicios
  SERVICES="$($PSQL "SELECT * FROM services")"
  # Listar servicios
  echo "$SERVICES" | while IFS="|" read SERVICE_ID SERVICE_NAME
  do
    echo "$SERVICE_ID) $SERVICE_NAME"
  done
  # Leer servicio escogido
  read SERVICE_ID_SELECTED

  VALIDATE_SERVICE_CHOSEN $SERVICE_ID_SELECTED
}

VALIDATE_SERVICE_CHOSEN() {
  # Verificar si no es un número
  if [[ ! $1 =~ ^[0-9]+$ ]]
  then
    # Enviar al menú
    MAIN_MENU "I could not find that service. What would you like today?"
  else
    # Obtener ID del servicio en la BD
    SERVICE_ID=$($PSQL "SELECT service_id FROM services WHERE service_id = $1")
    if [[ -z $SERVICE_ID ]]
    then
      # Si el servicio no existe
      MAIN_MENU "I could not find that service. What would you like today?"
    else 
      # Si el servicio existe
      MAKE_APPOINTMENT $1
    fi
  fi
}

MAKE_APPOINTMENT() {
  # Pedir número de cliente
  echo -e "\nWhat's your phone number?"
  read CUSTOMER_PHONE

  # Obtener nombre de cliente por número
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")

  # Si el cliente no existe
  if [[ -z $CUSTOMER_NAME ]]
  then
    # Pedirle su nombre
    echo -e "\nI don't have a record for that phone number, what's your name?"
    read CUSTOMER_NAME

    # Insertar cliente nuevo en BD
    INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers (name, phone) VALUES ('$CUSTOMER_NAME', '$CUSTOMER_PHONE')")
  fi

  # Obtener ID del cliente
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")

  # Pedir hora
  echo -e "\nWhat time would you like your cut, $CUSTOMER_NAME?"
  read SERVICE_TIME

  # Insertar cita
  INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments (customer_id, service_id, time) VALUES ($CUSTOMER_ID, $1, '$SERVICE_TIME')")

  # Obtener nombre de servicio
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $1")

  # Mensaje de confirmación
  echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
}

MAIN_MENU