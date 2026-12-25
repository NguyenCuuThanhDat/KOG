class_name ChessPiece
extends RefCounted

enum Kind { KING, QUEEN, ROOK, BISHOP, KNIGHT, PAWN }
enum Side { WHITE, BLACK }

var kind: int
var base_kind: int
var side: int
var moved: bool = false
var upgrade: String = ""
var armor: int = 0
var skill_used: bool = false
var extra_available: bool = false
# Generic per-battle use counter for limited active skills such as Sniper and Swap.
var skill_uses: int = 0
# Turn index after which the Swap ability becomes available again.
var swap_ready_turn: int = 0
# Uses of the Queen's non-jumping L move during this battle.
var queen_l_uses: int = 0
# Permanent deployment slot, independent of current battle position.
var lava_visits: int = 0
var lava_still_turns: int = 0
var lava_enter_turn: int = -100
var home_square: Vector2i = Vector2i(-1, -1)

func _init(new_kind: int, new_side: int, has_moved: bool = false) -> void:
    kind = new_kind
    base_kind = new_kind
    side = new_side
    moved = has_moved

func clone() -> ChessPiece:
    var copy := ChessPiece.new(kind, side, moved)
    copy.lava_visits = lava_visits
    copy.lava_still_turns = lava_still_turns
    copy.lava_enter_turn = lava_enter_turn
    copy.home_square = home_square
    copy.base_kind = base_kind
    copy.upgrade = upgrade
    copy.armor = armor
    copy.skill_used = skill_used
    copy.extra_available = extra_available
    copy.skill_uses = skill_uses
    copy.swap_ready_turn = swap_ready_turn
    copy.queen_l_uses = queen_l_uses
    return copy

func symbol() -> String:
    var white_symbols := ["♔", "♕", "♖", "♗", "♘", "♙"]
    var black_symbols := ["♚", "♛", "♜", "♝", "♞", "♟"]
    return white_symbols[kind] if side == Side.WHITE else black_symbols[kind]
