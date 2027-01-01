insert_row() {
  read -r -p "Table name: " table
  if ! table_exists "$table"
  then
    echo "Table not found"
    return
  fi

  typeset row="" line col type value
  typeset -i n=0

  # each line in .meta looks like  name:type
  for line in $(cat "databases/$db/$table.meta")
  do
    n=n+1
    col=$(echo "$line" | awk -F: '{print $1}')
    type=$(echo "$line" | awk -F: '{print $2}')

    while true
    do
      read -r -p "$col ($type): " value
      if ! valid_value "$value" "$type"
      then
        echo "Invalid value"
      elif [ $n -eq 1 ] && pk_exists "$table" "$value"
      then
        echo "Primary key already exists"
      else
        break
      fi
    done

    if [ $n -eq 1 ]
    then
      row="$value"
    else
      row="$row:$value"
    fi
  done

  echo "$row" >> "databases/$db/$table.data"
  echo "Row inserted"
}

select_rows() {
  read -r -p "Table name: " table
  if ! table_exists "$table"
  then
    echo "Table not found"
    return
  fi

  typeset data="databases/$db/$table.data" header choice key
  if [ -z "$(cat "$data")" ]
  then
    echo "Table is empty"
    return
  fi

  header=$(awk -F: '{print $1}' "databases/$db/$table.meta" | paste -sd:)

  read -r -p "1) All rows  2) One row : " choice
  case $choice in
    1)
      echo "$header" > select.tmp
      cat "$data" >> select.tmp
      ;;
    2)
      read -r -p "Primary key: " key
      if ! pk_exists "$table" "$key"
      then
        echo "Row not found"
        return
      fi
      echo "$header" > select.tmp
      awk -F: -v k="$key" '{if (($1 "") == k) print $0}' "$data" >> select.tmp
      ;;
    *)
      echo "Wrong choice"
      return
      ;;
  esac

  column -t -s: select.tmp
  rm select.tmp
}

delete_row() {
  read -r -p "Table name: " table
  if ! table_exists "$table"
  then
    echo "Table not found"
    return
  fi

  typeset data="databases/$db/$table.data" key
  read -r -p "Primary key: " key
  if ! pk_exists "$table" "$key"
  then
    echo "Row not found"
    return
  fi

  # keep every row except the one with this key
  awk -F: -v k="$key" '{if (($1 "") != k) print $0}' "$data" > delete.tmp
  mv delete.tmp "$data"
  echo "Row deleted"
}

update_row() {
  read -r -p "Table name: " table
  if ! table_exists "$table"
  then
    echo "Table not found"
    return
  fi

  typeset data="databases/$db/$table.data" key column line col type value
  typeset -i n=0 number=0

  read -r -p "Primary key: " key
  if ! pk_exists "$table" "$key"
  then
    echo "Row not found"
    return
  fi

  # find the column number and its type
  read -r -p "Column: " column
  for line in $(cat "databases/$db/$table.meta")
  do
    n=n+1
    col=$(echo "$line" | awk -F: '{print $1}')
    if [ "$col" = "$column" ]
    then
      number=n
      type=$(echo "$line" | awk -F: '{print $2}')
    fi
  done

  if [ $number -eq 0 ]
  then
    echo "Column not found"
    return
  fi

  read -r -p "New value: " value
  if ! valid_value "$value" "$type"
  then
    echo "Invalid value"
    return
  fi

  if [ $number -eq 1 ] && [ "$value" != "$key" ] && pk_exists "$table" "$value"
  then
    echo "Primary key already exists"
    return
  fi

  awk -F: -v k="$key" -v n="$number" -v v="$value" \
    'BEGIN{OFS=":"} {if (($1 "") == k) $n = v; print $0}' "$data" > update.tmp
  mv update.tmp "$data"
  echo "Row updated"

}
