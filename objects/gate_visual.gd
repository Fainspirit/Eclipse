extends BodyVisual

# Shows how far the gate has opened


func _animate(body: Body):
	var openness := (body as Gate).openness
	if openness > 0.0: play_at("open", openness)
	else: play("closed")
