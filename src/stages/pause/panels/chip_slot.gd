class_name PauseChipSlot
extends Button
## One Upgrade Chip, gray while locked; none can be earned yet. Focusing it tells what it will do.

const ICON_SIZE := Vector2(52, 52)

var chip: ChipDefinition
## An unlocked chip takes its own color and loses the lock.
var unlocked := false
var _icon: Texture2D


func _init(definition: ChipDefinition) -> void:
	chip = definition
	_icon = _grayed(load(chip.icon_path) as Texture2D)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	custom_minimum_size = Vector2(118, 92)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL


## A locked chip shows its artwork without color.
static func _grayed(texture: Texture2D) -> Texture2D:
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()
	image.clear_mipmaps()
	image.convert(Image.FORMAT_LA8)
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


func _icon_tint() -> Color:
	var tint := chip.color if unlocked else Color("#bdc4cc")
	return tint.lightened(0.25) if has_focus() else tint


func _draw() -> void:
	var font := get_theme_default_font()
	var tint := PauseStyle.WARM if has_focus() else PauseStyle.MUTED
	if has_focus():
		draw_rect(Rect2(10, 8, 24, 3), PauseStyle.ACCENT)
		draw_rect(Rect2(10, 8, 3, 14), PauseStyle.ACCENT)
	draw_string(font, Vector2(0, size.y - 12), chip.name.to_upper(), HORIZONTAL_ALIGNMENT_CENTER, size.x, 14, tint)
	var origin := ((size - Vector2(0, 24) - ICON_SIZE) * 0.5).round()
	draw_texture_rect(_icon, Rect2(origin, ICON_SIZE), false, _icon_tint())
	if unlocked:
		return
	# Keep the lock separate so the artwork can also appear on its own.
	var lock := Vector2(size.x - 17, 15)
	draw_arc(lock, 4, PI, TAU, 12, tint, 2.0, true)
	draw_rect(Rect2(lock + Vector2(-7, 0), Vector2(14, 10)), tint)
	draw_circle(lock + Vector2(0, 4), 1.5, PauseStyle.PANEL)
