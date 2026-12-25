extends BodyVisual

# Lies under everything that stands on it, also at its northern edge


func show_body(body: Body, surface_height: float):
	super(body, surface_height)
	var further := body.footprint.y / 2.0
	_sorted.position.y -= further
	_picture.position.y += further
