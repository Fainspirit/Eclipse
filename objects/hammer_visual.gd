extends BodyVisual

# Shows how high the hammer hangs, and the ground it will strike. Its picture stands on the south edge of that ground

const HANGS_AT = 76.0 # Pixels above the ground
const SORTING = 15.0 # Pixels further south while it hangs, so who walks below it is behind its head
const SEEN_THROUGH = 0.55 # While somebody is there
const BLOW_ALPHA = 0.4 # Of its shadow when it is down

var _hammer: Hammer


func show_body(body: Body, surface_height: float):
	super(body, surface_height)
	_hammer = body as Hammer
	var height := _hammer.lift * HANGS_AT
	if _hammer.lift > 0.0:
		_sorted.position.y += SORTING
		_picture.position.y -= SORTING
	_sprite.position = art_offset - Vector2(0, height)
	_picture.modulate.a = SEEN_THROUGH if _hammer.lift > 0.0 and not _hammer._below().is_empty() else 1.0


func _draw_shadow():
	if not _hammer or _hammer.lift <= 0.0: return
	var area := _hammer.bounds()
	area.position -= _hammer.global_position + Vector2(0, _shadow.position.y)
	_shadow.draw_rect(area.grow(-lerpf(0.0, 8.0, _hammer.lift)), Color(0, 0, 0, lerpf(BLOW_ALPHA, SHADOW_COLOR.a * 0.7, _hammer.lift)))
