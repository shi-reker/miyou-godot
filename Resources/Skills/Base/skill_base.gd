extends Resource
class_name Skill_base

enum CastType {
	AIM,
	AUTOAIM,
	CHARGE
}

enum TargetType {
	SELF,
	ENEMY,
	ENV,
	ANY
}

@export var cd:float
@export var dur:float
@export var dmg:float
@export var maxCharge:int
@export var casting:CastType
@export var validTargets:TargetType
@export var pointer:Texture2D

var source:Player
var target:Variant
var prog = -1
var cdTimer = -1
var charge = maxCharge

func activate() -> void:
	pass

func tick(_delta: float) -> void:
	pass
