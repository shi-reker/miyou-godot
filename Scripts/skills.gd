extends Node2D
class_name Skill_processor

enum SkillType {ACTIVE, PASSIVE}

@export var skill:Skill_base
@export var pasiveSkills:Array[Skill_base] = []
@export var player:Player
@export var skillType:SkillType

var isExecuting:bool = false
var onCooldown:bool = false
var isAiming:bool = false
var dlt:float
var to:Variant
var loop:Dictionary[SkillType, Callable] = {}
var aimType:Dictionary[Skill_base.CastType, Callable] = {}

func _ready() -> void:
	loop = {
		SkillType.ACTIVE: ActiveLoop,
		SkillType.PASSIVE: PassiveLoop
	}
	aimType = {
		Skill_base.CastType.AIM: AimCast,
		Skill_base.CastType.AUTOAIM: AutoAimCast,
		Skill_base.CastType: ChargeCast
	}
	if skillType == SkillType.ACTIVE:
		skill.source = player
		skill.charge = skill.maxCharge
	
	InitPassive(player)
	player.skillRange.update_targets.connect(GetTarget)
	GetTarget(skill.validTargets)

func InitPassive(s, t = null):
	ActivateSkill(s, t)

func _process(delta: float) -> void:
	dlt = delta
	if isAiming:
		aimType[skill.casting].call()
	loop[skillType].call()

func ActiveLoop():
	if skill.prog < 0 and skill.cdTimer < 0:
		pass
	elif skill.prog >= 0:
		skill.prog += dlt
		ProgressSkill()
	else:
		if skill.cdTimer == skill.cd:
			skill.cdTimer -= dlt
			isExecuting = false
			onCooldown = true
			print_debug("CD")
		elif skill.cdTimer > 0:
			skill.cdTimer -= dlt
			CheckCooldown()

func PassiveLoop():
	ProgressSkill()

func ToggleAim():
	if isExecuting or skill.charge <= 0 or onCooldown:
		return
	if !isAiming:
		isAiming = true
		player.rangeTexture.show()
	else:
		isAiming = false
		player.rangeTexture.hide()
		aimType[skill.casting].call()

func AimCast():
	if isAiming:
		pass
	else:
		ReleaseSkill()

func AutoAimCast():
	if isAiming:
		pass
	else:
		ReleaseSkill()

func ChargeCast():
	if isAiming:
		pass
	else:
		ReleaseSkill()

func ReleaseSkill():
	match skill.validTargets:
		skill.TargetType.SELF:
			ActivateSkill(player, player)
		_:
			ActivateSkill(player, to)

func GetTarget(type:Skill_base.TargetType):
	if skill.validTargets == Skill_base.TargetType.SELF:
		return
	if skill.validTargets != type:
		return
	
	match type:
		Skill_base.TargetType.ENEMY:
			to = player.skillRange.GetEnemies()
		Skill_base.TargetType.ENV:
			to = player.skillRange.GetObjects()
		Skill_base.TargetType.ANY:
			to = (player.skillRange.GetEnemies() + player.skillRange.GetObjects())

func CheckCooldown():
	if skill.cdTimer <= 0:
		onCooldown = false
		skill.prog = -1
		skill.cdTimer = -1
		print_debug("refresh")

func ActivateSkill(s:Variant, t:Variant):
	#print_debug("1")
	print_debug(isExecuting, onCooldown, skill.charge)
	if skillType == SkillType.PASSIVE:
		for passive in pasiveSkills:
			passive.source = s
			passive.target = t
			passive.activate()
		return
	
	if isExecuting or skill.charge <= 0 or onCooldown:
		return
	#print_debug("2")
	skill.source = s
	skill.target = t
	skill.activate()
	isExecuting = true

func ProgressSkill():
	skill.tick(dlt)
