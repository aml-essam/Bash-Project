create_db() {
  read -r -p "Database name: " name
  valid_name "$name" || { echo "Invalid name"; return; }
  [[ -d databases/$name ]] && { echo "Database already exists"; return; }
  mkdir "databases/$name" && echo "Created"
}
list_dbs() {
  if [[ -z $(ls -A databases) ]]; then
    echo "No databases"
  else
    ls databases
  fi
}
connect_db() {
  read -r -p "Database name: " db
  valid_name "$db" && [[ -d databases/$db ]] || { echo "Database not found"; return; }
  local PS3="$db> "
  select op in "Create Table" "List Tables" "Drop Table" "Insert" "Select" "Delete" "Update" "Back"
  do
    case $REPLY in
      1) create_table ;;
      2) list_tables ;;
      3) drop_table ;;
      4) insert_row ;;
      5) select_rows ;;
      6) delete_row ;;
      7) update_row ;;
      8) return ;;
      *) echo "Wrong choice" ;;
    esac
  done
}
drop_db() {
  read -r -p "Database name: " name
  valid_name "$name" && [[ -d databases/$name ]] || { echo "Database not found"; return; }
  read -r -p "Are you sure? (y/n): " ans
  if [[ $ans == y ]]; then
    rm -r "databases/$name" && echo "Deleted"
  else
    echo "Cancelled"
  fi
}
