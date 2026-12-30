class_name CsvTableLoader
extends RefCounted
## Reads a CSV file and converts each row into a typed dictionary according to a schema.
## Every problem is appended to `errors`; invalid rows are left out of the result.


static func load_table(file_path: String, schema: Array[ColumnSpec], errors: PackedStringArray) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var file_name := file_path.get_file()
	var file := FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		errors.append("%s: cannot open file (%s)." % [file_name, error_string(FileAccess.get_open_error())])
		return rows

	var header := file.get_csv_line()
	var column_indices := {}
	for index in header.size():
		var column := header[index].strip_edges()
		if column_indices.has(column):
			errors.append("%s: duplicate column '%s'." % [file_name, column])
		column_indices[column] = index

	var known := PackedStringArray()
	for spec in schema:
		known.append(spec.name)
		if not column_indices.has(spec.name):
			errors.append("%s: missing column '%s'." % [file_name, spec.name])
	for column: String in column_indices:
		if not known.has(column):
			errors.append("%s: unknown column '%s'." % [file_name, column])
	for spec in schema:
		if not column_indices.has(spec.name):
			return rows

	var seen_ids := {}
	var line_number := 1
	while not file.eof_reached():
		var values := file.get_csv_line()
		line_number += 1
		if values.size() == 1 and values[0].strip_edges().is_empty():
			continue
		if values.size() != header.size():
			errors.append("%s line %d: expected %d values, got %d." % [file_name, line_number, header.size(), values.size()])
			continue

		var row := {}
		var valid := true
		for spec in schema:
			var raw := values[column_indices[spec.name]].strip_edges()
			var context := "%s line %d, column '%s'" % [file_name, line_number, spec.name]
			var value: Variant = _convert(raw, spec, context, errors)
			if value == null:
				valid = false
				continue
			row[spec.name] = value
			if spec.type == ColumnSpec.Type.ID and spec.name == "id":
				if seen_ids.has(value):
					errors.append("%s: duplicate identifier '%s' (first on line %d)." % [context, value, seen_ids[value]])
					valid = false
				else:
					seen_ids[value] = line_number
		if valid:
			rows.append(row)

	if rows.is_empty():
		errors.append("%s: no valid rows." % file_name)
	return rows


## Reads a `key,value` file, one value per line, checked against the same column specs. Returns an
## empty dictionary when anything is wrong.
static func load_values(file_path: String, schema: Array[ColumnSpec], errors: PackedStringArray) -> Dictionary:
	var file_name := file_path.get_file()
	var file := FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		errors.append("%s: cannot open file (%s)." % [file_name, error_string(FileAccess.get_open_error())])
		return {}
	var previous := errors.size()
	if file.get_csv_line() != PackedStringArray(["key", "value"]):
		errors.append("%s: the header must be 'key,value'." % file_name)
	var specs := {}
	for spec in schema:
		specs[spec.name] = spec
	var values := {}
	var line_number := 1
	while not file.eof_reached():
		var line := file.get_csv_line()
		line_number += 1
		if line.size() == 1 and line[0].strip_edges().is_empty():
			continue
		var key := line[0].strip_edges()
		var context := "%s line %d, key '%s'" % [file_name, line_number, key]
		if line.size() != 2:
			errors.append("%s: expected a key and a value." % context)
		elif not specs.has(key):
			errors.append("%s: unknown key." % context)
		elif values.has(key):
			errors.append("%s: duplicate key." % context)
		else:
			values[key] = _convert(line[1].strip_edges(), specs[key], context, errors)
	for key: String in specs:
		if not values.has(key):
			errors.append("%s: missing key '%s'." % [file_name, key])
	return values if errors.size() == previous else {}


static func _convert(raw: String, spec: ColumnSpec, context: String, errors: PackedStringArray) -> Variant:
	if raw.is_empty():
		errors.append("%s: value is empty." % context)
		return null
	match spec.type:
		ColumnSpec.Type.INT:
			if not raw.is_valid_int():
				errors.append("%s: expected an integer, got '%s'." % [context, raw])
				return null
			return _check_minimum(raw.to_int(), spec, context, errors)
		ColumnSpec.Type.FLOAT:
			if not raw.is_valid_float():
				errors.append("%s: expected a number, got '%s'." % [context, raw])
				return null
			return _check_minimum(raw.to_float(), spec, context, errors)
		ColumnSpec.Type.RESOURCE_PATH:
			if not ResourceLoader.exists(raw):
				errors.append("%s: resource '%s' does not exist." % [context, raw])
				return null
		ColumnSpec.Type.CHOICE:
			if not spec.choices.has(raw):
				errors.append("%s: '%s' is not one of [%s]." % [context, raw, ", ".join(spec.choices)])
				return null
	return raw


static func _check_minimum(value: Variant, spec: ColumnSpec, context: String, errors: PackedStringArray) -> Variant:
	if value < spec.minimum:
		errors.append("%s: %s is below the minimum of %s." % [context, value, spec.minimum])
		return null
	return value
