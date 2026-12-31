# From `antt print --json` of a checked Schema.antt, the module that says its records field by field, as rel_laws/specs/Described.antt reads them.
# Only names are taken from here. What a field is antt finds by its type, and it refuses one of a type that no schema has.
.interface.globals as $all
| [$all | to_entries[] | select(.value.kind == "record")] as $records
| "-- Written by tools/plans.sh from \($schema): each record's fields by their names.\n",
  "from \($schema) use \([$records[].value.name] | join(", "))",
  "from Rattle.rel_laws.specs.Described use and-then, Described, Marked, Schema, end, field, fields, into, marked, marked-as, marks, said, schema-of, says-column, says-rows, marks-column, marks-rows",
  "from Rattle.q3spec_programs.specs.Empty use marks-key, marks-order, marks-reference, says-key, says-order, says-reference",
  "from Rattle.rel.specs.Typed use Obj",
  "from std.Option use some",
  ($records[] | .key as $of | .value.name as $name
    | [$all[] | select((.kind | type) == "object" and .kind.field == $of)] | sort_by(.kind.index) | map(.scope_name) as $names
    # A record's parameter is the object of the rows of its table.
    | [range($records[] | select(.key == $of) | .value.telescope | length) | "Row\(.)"] as $rows
    | "\ninstance abbrev pub says-\($name) : \($rows | map("{\(.) : Obj} → ") | add // "")Described (\([$name] + $rows | join(" ")))",
      "says-\($name) = record { said = λ r. fields (\($names | map("field \"\(.)\" (said r.\(.)) (") | add // "")end\($names | map(")") | add // "")) }",
      "\ninstance abbrev pub marks-\($name) : \($rows | map("{\(.) : Obj} → ") | add // "")Marked (\([$name] + $rows | join(" ")))",
      "marks-\($name) = record { marked = λ way. \($names | to_entries | map("and-then (marked (into way \(.key))) λ \(.value). ") | add // "")some (record { \($names | map("\(.) = \(.)") | join("; ")) }) }"),
  "\n-- The tables as marks, and what the schema says of them. Each of its laws holds of them, or `tt` fails.",
  "abbrev pub db : Db",
  "db = marked-as marks tt",
  "\nabbrev pub schema : Schema",
  "schema = schema-of db"
