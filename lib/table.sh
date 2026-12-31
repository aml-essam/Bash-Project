create_table() {
  local table count cname ctype i
  local names=() cols=()
  read -r -p "Table name: " table
  valid_name "$table" || { echo "Invalid name"; return; }
  table_exists "$table" && { echo "Table already exists"; return; }
  read -r -p "Number of columns: " count
  [[ $count =~ ^[1-9][0-9]*$ ]] || { echo "Invalid number"; return; }
  echo "Column 1 is the Primary Key"
  for (( i = 1; i <= count; i++ )); do
    while true; do
      read -r -p "Column $i name: " cname || return
      valid_name "$cname" || { echo "Invalid name"; continue; }
      [[ " ${names[*]} " == *" $cname "* ]] && { echo "Duplicate column"; continue; }
      break
    done
    while true; do
      read -r -p "Column $i type (int/string): " ctype || return
      [[ $ctype == int || $ctype == string ]] && break
      echo "Type must be int or string"
    done
    names+=("$cname")
    cols+=("$cname:$ctype")
  done
  printf '%s\n' "${cols[@]}" > "databases/$db/$table.meta"
  touch "databases/$db/$table.data"
  echo "Table created"
}
list_tables() {
  local f found=0
  for f in "databases/$db/"*.meta; do
    [[ -e $f ]] || continue
    basename "$f" .meta
    found=1
  done
  (( found )) || echo "No tables"
}
drop_table() {
  local table ans
  read -r -p "Table name: " table
  table_exists "$table" || { echo "Table not found"; return; }
  read -r -p "Are you sure? (y/n): " ans
  if [[ $ans == y ]]; then
    rm "databases/$db/$table.meta" "databases/$db/$table.data" && echo "Deleted"
  else
    echo "Cancelled"
  fi
}
