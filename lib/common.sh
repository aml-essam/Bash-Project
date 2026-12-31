valid_name() { [[ $1 =~ ^[a-zA-Z][a-zA-Z0-9_]*$ ]]; }
valid_value() {   # $1=value  $2=type
  if [[ $2 == int ]]; then
    [[ $1 =~ ^-?[0-9]+$ ]]
  else
    [[ -n $1 && $1 != *:* && $1 != *\\* ]]
  fi
}
table_exists() { valid_name "$1" && [[ -f databases/$db/$1.meta ]]; }
pk_exists() {     # $1=table  $2=value
  cut -d: -f1 "databases/$db/$1.data" | grep -Fxq -- "$2"
}
