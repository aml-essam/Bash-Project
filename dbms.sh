#!/bin/bash
cd "$(dirname "$0")" || exit
mkdir -p databases

source ./lib/common.sh
source ./lib/db.sh
source ./lib/table.sh

insert_row()  { echo "Not ready yet"; }
select_rows() { echo "Not ready yet"; }
delete_row()  { echo "Not ready yet"; }
update_row()  { echo "Not ready yet"; }
[[ -f ./lib/data.sh ]] && source ./lib/data.sh

PS3="Choose: "
select choice in "Create Database" "List Databases" "Connect" "Drop Database" "Exit"
do
  case $REPLY in
    1) create_db ;;
    2) list_dbs ;;
    3) connect_db ;;
    4) drop_db ;;
    5) break ;;
    *) echo "Wrong choice" ;;
  esac
done
