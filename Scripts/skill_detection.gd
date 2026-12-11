extends Area2D
class_name SkillDetection

var enemies:Array = []
var objects:Array = []

signal update_targets(type:Skill_base.TargetType)

func _on_body_entered(body: Node2D) -> void:
	var i = 0
	if body is Enemy:
		enemies.append(body)
		i += 1
	if body is StaticBody2D:
		objects.append(body)
		i += 2
	update_targets.emit(i)

func _on_body_exited(body: Node2D) -> void:
	var i = 0
	if body is Enemy:
		enemies.erase(body)
		i += 1
	if body is StaticBody2D:
		objects.erase(body)
		i += 2
	update_targets.emit(i)

func GetEnemies():
	if !enemies.is_empty():
		return enemies

func GetObjects():
	if !objects.is_empty():
		return objects
