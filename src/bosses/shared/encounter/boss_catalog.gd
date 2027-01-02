class_name BossCatalog
## The bosses that are built, by unit id, and which stage each one waits in.

const UNITS_PATH := "res://gamedata/bosses/shared/encounter/units.csv"
## Stage 00's boss. That stage is built by hand, so units.csv has no row for it.
const STAGE_00 := {"unit": "landcrusher", "name": "LANDCRUSHER", "chip": "-"}
## What CHORUS turns out to be once its head is destroyed, in the last stage's arena. A second phase,
## so no stage row names it.
const FINAL_FORM := {"unit": "chorus_final", "name": "CHORUS", "chip": "-"}


static func create(unit: String) -> Boss:
	match unit:
		"bulwark":
			return Bulwark.new()
		"relay":
			return Relay.new()
		"arclight":
			return Arclight.new()
		"stockpile":
			return Stockpile.new()
		"switchman":
			return Switchman.new()
		"foreman":
			return Foreman.new()
		"archivist":
			return Archivist.new()
		"custodian":
			return Custodian.new()
		"portcullis":
			return Portcullis.new()
		"despair":
			return Despair.new()
		"chorus":
			return Chorus.new()
		"chorus_final":
			return ChorusFinal.new()
	return Landcrusher.new()


static func visual(unit: String) -> EnemyVisual:
	match unit:
		"bulwark":
			return BulwarkVisual.new()
		"relay":
			return RelayVisual.new()
		"arclight":
			return ArclightVisual.new()
		"stockpile":
			return StockpileVisual.new()
		"switchman":
			return SwitchmanVisual.new()
		"foreman":
			return ForemanVisual.new()
		"archivist":
			return ArchivistVisual.new()
		"custodian":
			return CustodianVisual.new()
		"portcullis":
			return PortcullisVisual.new()
		"despair":
			return DespairVisual.new()
		"chorus":
			return ChorusVisual.new()
		"chorus_final":
			return ChorusFinalVisual.new()
	return LandcrusherVisual.new()


## Names of the attacks of `unit`, in the order its visual numbers them.
static func attack_names(unit: String) -> Array[String]:
	var looks := visual(unit)
	var names: Array[String] = looks.call("attack_names")
	looks.free()
	return names


## The row of `stage` (two digits): unit, name and chip ("-" for none). Empty if it has no boss yet.
static func unit_of(stage: String) -> Dictionary:
	var schema: Array[ColumnSpec] = [ColumnSpec.id("id"), ColumnSpec.text("unit"), ColumnSpec.text("name"),
		ColumnSpec.text("chip")]
	var errors: PackedStringArray = []
	var rows := CsvTableLoader.load_table(UNITS_PATH, schema, errors)
	for message in errors:
		push_error("Configuration error: " + message)
	for row: Dictionary in rows:
		if row["id"] == "stage_" + stage:
			return row
	return {}
