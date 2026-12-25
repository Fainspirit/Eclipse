extends BodyVisual

# Shows how high the weight hangs


func _animate(body: Body):
	play_at("sink", 1.0 - (body as Counterweight).height)
