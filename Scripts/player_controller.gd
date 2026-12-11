extends Controller
class_name Player

@onready var rangeTexture:TextureRect = $"Skill Aiming System/TextureRect"

@export_group("Components")
@export var aimRay:RayCast2D
@export var skillRange:SkillDetection

@export_group("Skills & Buffs")
@export var skill1:Skill_processor
@export var skill2:Skill_processor
@export var skill3:Skill_processor
@export var skill4:Skill_processor
@export var passive:Skill_processor
@export var buffs:Node2D
@export var debuffs:Node2D

var interact

var currentWeapon:Weapon_base.WeaponTypes
var atkCD:float = 0
var xMoveBonus:float = 0
var dlt:float
var skillFunctions:Dictionary

const SKILL_ACTIONS: Array[String] = ["Skill 1", "Skill 2", "Skill 3", "Skill 4"]

func _ready() -> void:
	skillFunctions = {
		"Skill 1": skill1.ToggleAim,
		"Skill 2": skill2.ToggleAim,
		"Skill 3": skill3.ToggleAim,
		"Skill 4": skill4.ToggleAim
	}
	passive.InitPassive(self)
	Setup("res://Resources/Classes/Variants/no_class_res.tres", Weapon_base.WeaponTypes.FIREARM)

func Setup(classPath:String, wType:Weapon_base.WeaponTypes = currentWeapon):
	charClass = load(classPath)
	weapon.Setup(wType, charClass.type)
	weapon.stats.alignment = weapon.stats.Allegiance.FRIENDLY
	weapon.dmg *= charClass.dmgMulti
	currentWeapon = wType
	
	health = 100 * charClass.healthMulti
	defense = 20 * charClass.defMulti
	speed = 260 * charClass.spdMulti
	mana = 100 * charClass.manaMulti
	jumpHeight = -56

func _physics_process(delta: float) -> void:
	GetGrounded()
	xMove = Input.get_axis("Backwards", "Forward") * speed
	dlt = delta
	
	if !isGrounded:
		xMove *= 0.4
		Jump()
	else:
		yMove = 0
		
	xMove += xMomentum + xMoveBonus
	MoveChar()
	
	if Input.is_action_pressed("Attack") and !weapon.isAttacking:
		if atkCD >= weapon.atkSpeed:
			atkCD = 0
			weapon.DoAttack()
	atkCD += delta

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("Jump") and isGrounded:
		isJumping = true
		xMomentum = xMove
		Jump()
	
	for i in SKILL_ACTIONS.size():
		if Input.is_action_just_pressed(SKILL_ACTIONS[i]):
			skillFunctions[SKILL_ACTIONS[i]].call()
			break
	
	for i in SKILL_ACTIONS.size():
		if Input.is_action_just_released(SKILL_ACTIONS[i]):
			skillFunctions[SKILL_ACTIONS[i]].call()
			break

func Jump():
	if !isJumping:
		Fall()
	else:
		airTime += dlt
		if airTime < jumpTime and isGrounded:
			isGrounded = false
		elif airTime > jumpTime and !isGrounded:
			isJumping = false
			airTime = 0
		yMove = jumpHeight

func Fall():
	yMove = fallSpeed

func _on_detection_hitbox_area_entered(area: Area2D) -> void:
	if area is Weapon:
		if area.isAttacking and area.stats.alignment == area.stats.Allegiance.HOSTILE:
			var d = area.dmg
			TakeDamage(d)
	elif area is Projectile:
		if area.hostility == Weapon_base.Allegiance.HOSTILE:
			var d = area.damage
			TakeDamage(d)
