class_name Emptied extends Trigger

# On once what a chest or pedestal held is taken, so a way can open behind her. Can't be seen

@export var holder: Body # A RewardHolder, or a Pickup that is gone once taken


func _decide(_delta: float):
	is_on = not is_instance_valid(holder) or holder.is_queued_for_deletion() or holder.get("is_taken") == true
