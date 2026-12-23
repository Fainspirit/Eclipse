extends BodyVisual

# Shows how far the pillar has risen


func _animate(body: Body):
	play_at("vines" if body.has_vines else "rise", (body as Pillar).progress())
