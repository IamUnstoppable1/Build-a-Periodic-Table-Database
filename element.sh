#!/bin/bash

# ตัวแปรสำหรับเชื่อมต่อฐานข้อมูล (ปรับ flags ตามที่โจทย์แนะนำ)
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# 1. ตรวจสอบว่ามี Argument ส่งมาหรือไม่
if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
  exit
fi

# 2. ตรวจสอบว่า Input เป็นตัวเลข หรือ ตัวอักษร
if [[ $1 =~ ^[0-9]+$ ]]
then
  # ถ้าเป็นตัวเลข ให้หาจาก atomic_number
  ELEMENT_DATA=$($PSQL "SELECT atomic_number, name, symbol, type, atomic_mass, melting_point_celsius, boiling_point_celsius FROM elements JOIN properties USING(atomic_number) JOIN types USING(type_id) WHERE atomic_number = $1")
else
  # ถ้าเป็นตัวอักษร ให้หาจาก symbol หรือ name
  ELEMENT_DATA=$($PSQL "SELECT atomic_number, name, symbol, type, atomic_mass, melting_point_celsius, boiling_point_celsius FROM elements JOIN properties USING(atomic_number) JOIN types USING(type_id) WHERE symbol = '$1' OR name = '$1'")
fi

# 3. ตรวจสอบว่าพบข้อมูลหรือไม่
if [[ -z $ELEMENT_DATA ]]
then
  echo "I could not find that element in the database."
else
  # 4. แยกข้อมูล (Parse data) และแสดงผลตาม Format ที่โจทย์กำหนด
  echo "$ELEMENT_DATA" | while IFS="|" read ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELTING BOILING
  do
    echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."
  done
fi

# test commit