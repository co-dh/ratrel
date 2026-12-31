# From `antt print --json` of a checked Schema.antt, the module that says its records field by field, as tpch/specs/Plan/Described.antt reads them.
# Only names are taken from here. What a field is antt finds by its type, and it refuses one of a type that no schema has.
def fields($of): .kind.field? == $of;
.interface.globals as $all
| [$all | to_entries[] | select(.value.kind == "record")] as $records
| "-- Written by tools/plans.sh from \($schema): each record's fields by their names.\n",
  "from \($schema) use \([$records[].value.name] | join(", "))",
  "from Rattle.q3spec_programs.specs.Plan.Described use blank-column, blank-pair, blank-table, Described, Marked, Schema, end, field, fields, into, marked, marks, rows, said, schema-of, says-column, says-key, says-order, says-reference, says-rows, marks-column, marks-key, marks-order, marks-reference, marks-rows",
  "from Rattle.rel.specs.Typed use Obj",
  ($records[] | .key as $of | .value.name as $name
    | [$all[] | select((.kind | type) == "object" and .kind.field == $of)] | sort_by(.kind.index) | map(.scope_name) as $names
    # A record's parameter is the object of the rows of its table.
    | [range($records[] | select(.key == $of) | .value.telescope | length) | "Row\(.)"] as $rows
    | "\ninstance abbrev pub says-\($name) : \($rows | map("{\(.) : Obj} → ") | add // "")Described (\([$name] + $rows | join(" ")))",
      "says-\($name) = record { said = λ r. fields (\($names | map("field \"\(.)\" (said r.\(.)) (") | add // "")end\($names | map(")") | add // "")) }",
      "\ninstance abbrev pub marks-\($name) : Marked (\([$name] + ($rows | map("rows")) | join(" ")))",
      "marks-\($name) = record { marked = λ way. record { \($names | to_entries | map("\(.value) = marked (into way \(.key))") | join("; ")) } }"),
  "\n-- The tables as marks, and what the schema says of them.",
  "abbrev pub db : Db",
  "db = marks",
  "\nabbrev pub schema : Schema",
  "schema = schema-of db"
