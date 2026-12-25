class_name ShopWare extends RewardHolder

# Something for sale, lying in the open on a piece of counter or a rug, with its price in front. The pick up button
# asks whether to buy it

const SCALE = preload("res://assets/art/golden_scale/idle.png") # A strip
const SCALE_FRAME = Rect2(0, 0, 20, 20)
const PRICES = Vector2i(4, 12) # Lowest and highest in generated worlds, times PRICE_STEP. Placeholder
const PRICE_STEP = 10
const FONT = preload("res://assets/fonts/text.fnt")
const FONT_OUTLINED = preload("res://assets/fonts/text_outlined.fnt")
const FRAMES_PER_SECOND = 8.0
const DIGITS_WIDTH = 24 # Of the runner that hangs from the counter
const INK = Color(0.165, 0.102, 0.188)

@export var price := 50 # Golden scales, placeholder
@export var restocks := false # Can be bought again and again
@export var title := "" # The reward's own words without one
@export var picture: Texture2D # A strip of square frames. The reward's own without one
@export var ware_sprite: Sprite2D # Shows it. In the visual, so it lies on what is drawn there
@export var price_tag: Node2D
@export var is_on_white := true # What the price is seen against

var _age := 0.0


func _ready() -> void:
	price_tag.draw.connect(_draw_tag)
	_show_ware()


func is_usable() -> bool:
	return not is_taken


func be_used(user: Body, box: Control):
	var player := user as Player
	var dialog := box as Dialog
	var thing := title if title else reward.describe().capitalize() if reward else "Something from another world"
	if reward and not reward.is_useful_to(player):
		await dialog.say("", ["%s. You don't need that right now." % thing])
		return
	var no: Array[int] = []
	if player.scales < price: no.append(0)
	var words := "%s, for %d golden scale%s." % [thing, price, "" if price == 1 else "s"]
	if no: words += " You only have %d." % player.scales
	if await dialog.ask("", words, ["Buy it", "Leave it"], no) != 0: return
	player.add_scales(-price)
	Sound.play(&"buy")
	if reward: player.receive(reward)
	if restocks: return
	mark_collected()
	collected.emit()


func mark_collected():
	super()
	ware_sprite.hide()
	price_tag.hide()


# For a run, which decides itself what is sold here
func show_as(new_title: String, new_picture: Texture2D):
	title = new_title
	picture = new_picture
	_show_ware()


func _decide(delta: float):
	super(delta)
	_age += delta
	ware_sprite.frame = int(_age * FRAMES_PER_SECOND) % ware_sprite.hframes


func _show_ware():
	ware_sprite.texture = picture if picture else reward.picture() if reward else null
	if ware_sprite.texture: ware_sprite.hframes = maxi(1, ware_sprite.texture.get_width() / ware_sprite.texture.get_height())


# On a counter it is alone and in the middle, else next to a golden scale
func _draw_tag():
	if is_on_white:
		price_tag.draw_string(FONT, Vector2(-DIGITS_WIDTH / 2.0, 0), str(price), HORIZONTAL_ALIGNMENT_CENTER, DIGITS_WIDTH, MenuList.FONT_SIZE, INK)
		return
	price_tag.draw_texture_rect_region(SCALE, Rect2(Vector2.ZERO, SCALE_FRAME.size), SCALE_FRAME)
	price_tag.draw_string(FONT_OUTLINED, Vector2(17, 15), str(price), HORIZONTAL_ALIGNMENT_LEFT, -1, MenuList.FONT_SIZE, MenuList.PLAIN)


# It belongs to the counter
func can_be_lifted() -> bool:
	return false
