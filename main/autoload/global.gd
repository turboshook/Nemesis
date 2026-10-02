extends Node

class PlayerConstants:
	const BASE_MOVE_SPEED: float = 72.0
	const MOVE_ACCELERATION: float = BASE_MOVE_SPEED * 12.0
	const AIRBORNE_ACCELERATION: float = BASE_MOVE_SPEED * 4.0
	const MOVE_FRICTION: float = BASE_MOVE_SPEED * 8.0
	const AIRBORNE_FRICTION: float = BASE_MOVE_SPEED * 2.0
	const JUMP_HEIGHT: float = 48.0
	const JUMP_PEAK_TIME: float = 0.5
	const JUMP_DESCENT_TIME: float = 0.4
	const JUMP_VELOCITY: float = -((2.0 * JUMP_HEIGHT) / JUMP_PEAK_TIME)
	const JUMP_GRAVITY: float = -((-2.0 * JUMP_HEIGHT) / (JUMP_PEAK_TIME * JUMP_PEAK_TIME))
	const FALL_GRAVITY: float = -((-2.0 * JUMP_HEIGHT) / (JUMP_DESCENT_TIME * JUMP_DESCENT_TIME))
	const MAX_FALL_SPEED: float = -(JUMP_VELOCITY * 2.0)
	const HARD_LANDING_THRESHOLD: float = 320.0 # Player will hard land if falling more than 12 tiles 
	const SHORT_HOP_VELOCITY: float = JUMP_VELOCITY * 0.4
	const MAX_THROW_FORCE: float = 250.0
	const MAX_THROW_CHARGE_TIME: float = 0.6

enum EventKeys {
	ALTAR_LIT
}

const INTERACTION_STRING: String = "ourladyislost"
