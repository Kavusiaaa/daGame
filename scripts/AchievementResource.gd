extends Resource
class_name AchievementResource

@export var id: String = ""
@export var title: String = ""
@export_multiline var description: String = ""
@export var icon: Texture2D
@export var unlocked: bool = false

@export_range(0, 999, 5) var reward_coins: int = 0
