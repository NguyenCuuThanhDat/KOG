class_name GameManager
extends Node

signal state_changed
signal battle_ended(victory: bool, reason: String)
signal promotion_requested
signal skill_requested(kind: String)
signal visual_event(kind: String, square: Vector2i)
signal sfx_requested(name: String)
signal enemy_inspection_requested(details: String)

const PRICES := {ChessPiece.Kind.PAWN: 10, ChessPiece.Kind.KNIGHT: 25, ChessPiece.Kind.BISHOP: 25, ChessPiece.Kind.ROOK: 40, ChessPiece.Kind.QUEEN: 55}
# Merchant prices are keyed by the stable upgrade IDs, not their display names.
const UPGRADE_COSTS := {
    "guardian": 65, "spear": 60,
    "trample": 60, "knight_extra": 75,
    "armor": 90, "pierce": 65,
    "snipe": 85, "short_queen": 50,
    "swap": 60, "queen_knight": 60
}
const SPEAR_LIMIT_PER_BATTLE: int = 2
const SNIPE_LIMIT_PER_BATTLE: int = 2
const KNIGHT_EXTRA_LIMIT_PER_BATTLE: int = 2
const SWAP_LIMIT_PER_BATTLE: int = 2
const SWAP_COOLDOWN_TURNS: int = 2
# A single BLACK piece owns the enhancement; unlike player upgrades, it does
# not propagate to other pieces. Group odds apply only to battles 8–10.
const ENEMY_ELITE_BRANCHES := {
    ChessPiece.Kind.PAWN: ["guardian", "spear"],
    ChessPiece.Kind.KNIGHT: ["trample", "knight_extra"],
    ChessPiece.Kind.ROOK: ["armor", "pierce"],
    ChessPiece.Kind.BISHOP: ["snipe", "short_queen"],
    ChessPiece.Kind.QUEEN: ["swap", "queen_knight"]
}
const UPGRADE_LABELS := {
    "guardian": "Hộ vệ", "spear": "Lính giáo",
    "trample": "Mã giẫm đạp", "knight_extra": "Chiến mã",
    "armor": "Xe thiết giáp", "pierce": "Xe xuyên phá",
    "snipe": "Tượng bắn tỉa", "short_queen": "Đánh đổi",
    "swap": "Hoán đổi", "queen_knight": "Toàn năng"
}
const UPGRADE_DESCRIPTIONS := {
    "guardian": "Hy sinh để cứu một đồng minh không phải Tốt khỏi bị bắt.",
    "spear": "Bắt quân phía trước và cả hai ô chéo; vẫn tiến như Tốt.",
    "trample": "Bắt quân trên đường nhảy chữ L, chỉ một lần trong trận.",
    "knight_extra": "Toàn bộ Mã Chiến mã dùng chung 2 lượt kích hoạt trong mỗi trận.",
    "armor": "Một lớp giáp chặn đòn bắt, phản đẩy kẻ tấn công.",
    "pierce": "Bắt hai quân liên tiếp trên một đường thẳng, một lần trong trận.",
    "snipe": "Bắn quân địch đầu tiên trên đường chéo, không cần di chuyển, tối đa 2 lần trong trận.",
    "short_queen": "Đi tối đa hai ô theo tám hướng như Hậu.",
    "swap": "Hoán đổi chỗ với một đồng minh, tối đa 2 lần và hồi chiêu 2 lượt của cùng phe.",
    "queen_knight": "Được đi chữ L không nhảy, tối đa hai lần trong trận."
}

const REWARDS := {ChessPiece.Kind.PAWN: 5, ChessPiece.Kind.KNIGHT: 15, ChessPiece.Kind.BISHOP: 15, ChessPiece.Kind.ROOK: 25, ChessPiece.Kind.QUEEN: 45, ChessPiece.Kind.KING: 60}

var board: Dictionary = {}
var events: BattleEvents = BattleEvents.new()
# Practice event switch: false = off, true = random/selected.
var practice_event_enabled: bool = false
var practice_event_name: String = "random"

var advanced := false
var merchant_available := false
var merchant_bought := false
var upgrade_by_kind: Dictionary = {}
var spear_conversions_this_battle: int = 0
var knight_extra_uses_this_battle: int = 0
var white_turns_taken: int = 0
var black_turns_taken: int = 0
var elite_square := Vector2i(-1, -1)
# Number of turns taken with exactly one remaining unit; each side counts
# its OWN moves, including a forced AI pass. Cleared between battles.
const LONE_UNIT_TURN_LIMIT: int = 15
var lone_white_turns: int = 0
var lone_black_turns: int = 0
var ai_extra_knight_square: Vector2i = Vector2i(-1, -1)
var debug_run := false
var familiarization_run: bool = false
var familiarization_advanced: bool = true
var ai_difficulty_override: int = -1
# Stage 10 boss: Advanced uses two pawn substitutions and one fallen-piece resurrection.
const BOSS_SUBSTITUTIONS: int = 2
const BOSS_INITIAL_ARMY: int = 16
var boss_substitutions_used: int = 0
var boss_resurrection_used: bool = false
var boss_fallen: Array[ChessPiece] = []
var boss_enemies_defeated: int = 0
var guardian_unlocked := false
var guardian_home: Vector2i = Vector2i(-1, -1)
var skill_mode := ""
var extra_knight: ChessPiece
var extra_knight_square := Vector2i(-1, -1)
var knight_skill_armed := false
var tokens := 0
var level := 1
var selected := Vector2i(-1, -1)
var possible_moves: Array[Vector2i] = []
var placement_squares: Array[Vector2i] = []
var pending_kind := -1
var purchases_this_round: Array[Dictionary] = []
var phase := "idle" # idle, battle, promotion, ai_turn, preparation, finished
var message := ""
var promotion_origin := Vector2i(-1, -1)
var promotion_target := Vector2i(-1, -1)


func _begin_battle_event() -> void:
    var chosen: String = ""
    if familiarization_run:
        if practice_event_enabled:
            chosen = practice_event_name
            if chosen == "random":
                chosen = ["flood", "volcano", "bounty", "meteor"].pick_random()
    elif advanced and level >= 4 and randf() < 0.40:
        chosen = ["flood", "volcano", "bounty", "meteor"].pick_random()
    events.begin(self, chosen)

func _reset_boss_state() -> void:
    boss_substitutions_used = 0
    boss_resurrection_used = false
    boss_enemies_defeated = 0
    boss_fallen.clear()

func _is_l_jump(delta: Vector2i) -> bool:
    return (absi(delta.x) == 2 and absi(delta.y) == 1) or (absi(delta.x) == 1 and absi(delta.y) == 2)

func _record_boss_casualty(victim: ChessPiece) -> void:
    if not advanced or level != 10 or victim.side != ChessPiece.Side.BLACK:
        return
    if victim.base_kind == ChessPiece.Kind.KING:
        return
    boss_enemies_defeated += 1
    boss_fallen.append(victim.clone())

func _boss_substitute_king(at: Vector2i) -> bool:
    if boss_substitutions_used >= BOSS_SUBSTITUTIONS:
        return false
    var chosen_square := Vector2i(-1, -1)
    var best_distance := 999
    # Deterministic nearest pawn, using Manhattan distance. Resolve ties in file/rank order.
    for square in board.keys():
        var pawn: ChessPiece = board[square]
        if pawn.side != ChessPiece.Side.BLACK or pawn.kind != ChessPiece.Kind.PAWN:
            continue
        var dist: int = absi(square.x - at.x) + absi(square.y - at.y)
        if dist < best_distance or (dist == best_distance and (chosen_square.x < 0 or square.x < chosen_square.x or (square.x == chosen_square.x and square.y < chosen_square.y))):
            best_distance = dist
            chosen_square = square
    if chosen_square.x < 0:
        return false
    var consumed_pawn: ChessPiece = board[chosen_square]
    _record_boss_casualty(consumed_pawn)
    var new_king := ChessPiece.new(ChessPiece.Kind.KING, ChessPiece.Side.BLACK)
    new_king.home_square = Vector2i(4, 0)
    new_king.moved = true
    board[chosen_square] = new_king
    boss_substitutions_used += 1
    return true

func _boss_try_resurrection() -> bool:
    if not advanced or level != 10 or boss_resurrection_used:
        return false
    # >50% of the initial 16 enemies means at least 9 casualties.
    if boss_enemies_defeated <= BOSS_INITIAL_ARMY / 2:
        return false
    var candidates: Array[int] = []
    for index in range(boss_fallen.size()):
        var old: ChessPiece = boss_fallen[index]
        if MoveValidator.inside(old.home_square) and not board.has(old.home_square):
            candidates.append(index)
    if candidates.is_empty():
        return false # Try again on a subsequent casualty, not a lost activation.
    var index: int = candidates.pick_random()
    var revived: ChessPiece = boss_fallen[index].clone()
    revived.kind = revived.base_kind
    revived.moved = false
    revived.upgrade = ""
    revived.skill_used = false
    revived.skill_uses = 0
    revived.swap_ready_turn = 0
    revived.armor = 0
    revived.extra_available = false
    board[revived.home_square] = revived
    boss_fallen.remove_at(index)
    boss_resurrection_used = true
    return true

func _clear_black_army() -> void:
    for square in board.keys():
        var enemy: ChessPiece = board[square]
        if enemy.side == ChessPiece.Side.BLACK:
            board.erase(square)

func event_status() -> String:
    return events.label() if events != null else ""

func boss_status() -> String:
    if not advanced or level != 10:
        return ""
    var souls: int = BOSS_SUBSTITUTIONS - boss_substitutions_used
    var resurrection: String = "ĐÃ DÙNG" if boss_resurrection_used else "CHƯA DÙNG"
    return "VUA ĐEN · Thế thân: %d/2 · Hồi sinh: %s" % [souls, resurrection]

func reset_game(is_advanced: bool = false) -> void:
    advanced = is_advanced
    MoveValidator.flood_active = false
    practice_event_enabled = false
    practice_event_name = "random"
    events = BattleEvents.new()
    debug_run = false
    familiarization_run = false
    ai_difficulty_override = -1
    elite_square = Vector2i(-1, -1)
    _reset_lone_counters()
    upgrade_by_kind.clear()
    _reset_battle_skill_counters()
    _reset_boss_state()
    guardian_unlocked = false
    guardian_home = Vector2i(-1, -1)
    merchant_available = false
    merchant_bought = false
    skill_mode = ""
    extra_knight = null
    knight_skill_armed = false
    board = LevelManager.first_level()
    tokens = 50 if advanced else 0
    level = 1
    phase = "battle"
    pending_kind = -1
    purchases_this_round.clear()
    _clear_selection()
    message = "Màn 1: lượt của bạn. Bắt 3 Tốt địch tại C7, D7, E7."
    events.begin(self, "") # Bind BattleEvents even when no event is active.
    state_changed.emit()

# Draw ONE matching unit/upgrade pair each battle. At levels 5–7 only
# branches costing <=65 qualify. At 8–10 choose expensive (>65) 60% of
# the time, affordable (<=65) 40%. The group falls back if it has no candidates.
func _assign_enemy_elite() -> void:
    elite_square = Vector2i(-1, -1)
    if not advanced or level < 5:
        return
    var low: Array[Dictionary] = []
    var high: Array[Dictionary] = []
    for square in board.keys():
        var unit: ChessPiece = board[square]
        if unit.side != ChessPiece.Side.BLACK or not ENEMY_ELITE_BRANCHES.has(unit.base_kind):
            continue
        for branch in ENEMY_ELITE_BRANCHES[unit.base_kind]:
            var option: Dictionary = {"square": square, "upgrade": branch}
            if int(UPGRADE_COSTS[branch]) > 65:
                high.append(option)
            else:
                low.append(option)
    var prefer_high: bool = level >= 8 and randf() < 0.60
    var pool: Array[Dictionary] = high if prefer_high else low
    if pool.is_empty():
        pool = low if prefer_high else high
    if pool.is_empty():
        return
    var choice: Dictionary = pool.pick_random()
    elite_square = choice["square"]
    var elite: ChessPiece = board[elite_square]
    elite.upgrade = String(choice["upgrade"])
    elite.armor = 1 if elite.upgrade == "armor" else 0
    elite.skill_used = false
    elite.skill_uses = 0
    elite.swap_ready_turn = 0
    elite.queen_l_uses = 0
    elite.extra_available = false

func _reward_for_enemy(victim: ChessPiece) -> int:
    # Ordinary capture value, independent of all events.
    var reward: int = int(REWARDS.get(victim.kind, 0))
    return reward * 2 if _is_enemy_elite(victim) else reward

func _capture_token_reward(victim: ChessPiece) -> int:
    # A wanted target is recorded by the event system, but never paid on
    # capture. All other targets receive their ordinary token reward.
    # This routine works even when no event has been initialized.
    if events != null and events.register_bounty_capture(victim):
        return 0
    return _reward_for_enemy(victim)

func _completed_turns(side: int) -> int:
    return white_turns_taken if side == ChessPiece.Side.WHITE else black_turns_taken

func _complete_side_turn(side: int) -> void:
    if side == ChessPiece.Side.WHITE:
        white_turns_taken += 1
    else:
        black_turns_taken += 1
    if events != null and events.kind != "":
        events.on_turn_finished(side)

func _reset_battle_skill_counters() -> void:
    spear_conversions_this_battle = 0
    knight_extra_uses_this_battle = 0
    white_turns_taken = 0
    black_turns_taken = 0

func _count_units(side: int) -> int:
    var total: int = 0
    for unit in board.values():
        if unit.side == side:
            total += 1
    return total

func _reset_lone_counters() -> void:
    lone_white_turns = 0
    lone_black_turns = 0
    ai_extra_knight_square = Vector2i(-1, -1)

# Call only for the acting side, on a completed move or forced pass.
# A move that just REDUCES the opponent to one piece doesn't count against it.
func _record_lone_turn(side: int, was_alone: bool) -> bool:
    if _count_units(ChessPiece.Side.WHITE) != 1:
        lone_white_turns = 0
    if _count_units(ChessPiece.Side.BLACK) != 1:
        lone_black_turns = 0
    if not was_alone or _count_units(side) != 1:
        return false
    if side == ChessPiece.Side.WHITE:
        lone_white_turns += 1
        if lone_white_turns >= LONE_UNIT_TURN_LIMIT:
            _finish(false, "Hết 15 nước: phe Trắng chỉ còn một quân nhưng chưa kết thúc trận.")
            return true
    else:
        lone_black_turns += 1
        if lone_black_turns >= LONE_UNIT_TURN_LIMIT:
            _finish(true, "Hết 15 nước: phe Đen chỉ còn một quân nhưng chưa kết thúc trận.")
            return true
    return false

func endgame_status() -> String:
    var status: Array[String] = []
    if _count_units(ChessPiece.Side.WHITE) == 1:
        status.append("Trắng một quân: %d/15 nước" % lone_white_turns)
    if _count_units(ChessPiece.Side.BLACK) == 1:
        status.append("Đen một quân: %d/15 nước" % lone_black_turns)
    var result: String = ""
    for entry in status:
        if result != "":
            result += " · "
        result += entry
    return result

func _is_enemy_elite(unit: ChessPiece) -> bool:
    return unit.side == ChessPiece.Side.BLACK and unit.upgrade != ""

func inspect_enemy(square: Vector2i) -> bool:
    var unit: ChessPiece = MoveValidator.piece_at(board, square)
    if unit == null or unit.side != ChessPiece.Side.BLACK:
        return false
    var kind_names := {ChessPiece.Kind.KING: "Vua", ChessPiece.Kind.QUEEN: "Hoàng hậu", ChessPiece.Kind.ROOK: "Xe", ChessPiece.Kind.BISHOP: "Tượng", ChessPiece.Kind.KNIGHT: "Mã", ChessPiece.Kind.PAWN: "Tốt"}
    var elite: bool = _is_enemy_elite(unit)
    var upgrade_name: String = String(UPGRADE_LABELS.get(unit.upgrade, "Không")) if elite else "Không"
    var detail: String = String(UPGRADE_DESCRIPTIONS.get(unit.upgrade, "")) if elite else "Quân thường · không có kỹ năng nâng cấp."
    var uses: String = ""
    if unit.upgrade == "queen_knight":
        uses = "\nSố lần chữ L còn: %d/2" % maxi(0, 2 - unit.queen_l_uses)
    elif unit.upgrade == "snipe":
        uses = "\nBắn tỉa còn: %d/2" % maxi(0, SNIPE_LIMIT_PER_BATTLE - unit.skill_uses)
    elif unit.upgrade == "knight_extra":
        uses = "\nChiến mã còn: %d/2" % maxi(0, KNIGHT_EXTRA_LIMIT_PER_BATTLE - unit.skill_uses)
    elif unit.upgrade == "swap":
        var remaining_swaps: int = maxi(0, SWAP_LIMIT_PER_BATTLE - unit.skill_uses)
        var wait_turns: int = maxi(0, unit.swap_ready_turn - _completed_turns(unit.side))
        uses = "\nHoán đổi còn: %d/2" % remaining_swaps
        if wait_turns > 0:
            uses += " · Hồi chiêu: %d lượt" % wait_turns
    elif unit.upgrade in ["pierce", "trample"]:
        uses = "\nKỹ năng: " + ("Đã dùng" if unit.skill_used else "Còn 1 lần")
    elif unit.upgrade == "armor":
        uses = "\nGiáp còn: %d" % unit.armor
    var reward: int = _reward_for_enemy(unit)
    var bonus: String = " · THƯỞNG X2" if elite else ""
    enemy_inspection_requested.emit("%s · %s\nGiá trị khi tiêu diệt: %d TOKEN%s\nNâng cấp: %s\n\n%s%s" % [String(kind_names.get(unit.kind, "Quân địch")), square_name(square), reward, bonus, upgrade_name, detail, uses])
    return true

# DEV ONLY: skip to a selected level with a test army and ample token.
# This path does not affect normal campaign progression or history.
# User-facing practice: stage is selected before entering the Merchant.
# The player buys upgrades first, recruits a custom army, then enters this stage.
func start_familiarization(stage: int, is_advanced: bool, difficulty: int, enable_event: bool = false, selected_event: String = "random") -> void:
    reset_game(true) # Merchant purchases are enabled in both practice modes.
    debug_run = true
    familiarization_run = true
    familiarization_advanced = is_advanced
    practice_event_enabled = enable_event
    practice_event_name = selected_event
    ai_difficulty_override = clampi(difficulty, 0, 3)
    level = clampi(stage, 1, 10) - 1
    tokens = 500
    board.clear()
    for kind in [ChessPiece.Kind.KING, ChessPiece.Kind.QUEEN]:
        var home: Vector2i = LevelManager.HOME_SQUARES[kind][0]
        var unit := ChessPiece.new(kind, ChessPiece.Side.WHITE)
        unit.home_square = home
        board[home] = unit
    _reset_boss_state()
    _reset_lone_counters()
    _clear_selection()
    phase = "preparation"
    _reset_battle_skill_counters()
    purchases_this_round.clear()
    merchant_available = true
    merchant_bought = false
    message = "Làm quen cơ chế: tùy chọn nâng cấp, mua quân rồi vào màn %d." % (level + 1)
    state_changed.emit()

func start_debug_level(is_advanced: bool, stage: int) -> void:
    reset_game(is_advanced)
    debug_run = true
    level = clampi(stage, 1, 10)
    _reset_boss_state()
    _reset_lone_counters()
    board = LevelManager.enemy_board(level)
    for kind in LevelManager.HOME_SQUARES.keys():
        for square in LevelManager.HOME_SQUARES[kind]:
            var piece := ChessPiece.new(kind, ChessPiece.Side.WHITE)
            piece.home_square = square
            board[square] = piece
    tokens = 500
    if advanced:
        upgrade_by_kind[ChessPiece.Kind.ROOK] = "armor"
        for unit in board.values():
            if unit.side == ChessPiece.Side.WHITE:
                _apply_upgrade(unit)
    _assign_enemy_elite()
    _begin_battle_event()
    _clear_selection()
    phase = "battle"
    message = "[DEV] Test màn %d · 500 token · Xe trắng có giáp ở Nâng cao." % level
    state_changed.emit()

func _clear_selection() -> void:
    selected = Vector2i(-1, -1)
    possible_moves.clear()
    placement_squares.clear()

func square_name(square: Vector2i) -> String:
    return "ABCDEFGH"[square.x] + str(8 - square.y)

func click_square(square: Vector2i) -> void:
    if not MoveValidator.inside(square):
        return
    if phase == "preparation":
        if pending_kind >= 0 and square in placement_squares:
            _place_purchase(square)
        else:
            message = "Chọn quân trong cửa hàng rồi chọn ô xuất phát màu xanh."
            state_changed.emit()
        return
    if phase != "battle":
        return
    if skill_mode != "":
        _handle_skill_target(square)
        return
    if extra_knight != null:
        return
    if square in possible_moves:
        var piece := MoveValidator.piece_at(board, selected)
        if piece != null and piece.kind == ChessPiece.Kind.PAWN and square.y == 0:
            promotion_origin = selected
            promotion_target = square
            phase = "promotion"
            message = "Chọn quân phong cấp cho Tốt tại %s." % square_name(square)
            _clear_selection()
            state_changed.emit()
            promotion_requested.emit()
        else:
            _commit_move(selected, square)
        return
    var piece := MoveValidator.piece_at(board, square)
    if piece != null and piece.side == ChessPiece.Side.BLACK:
        inspect_enemy(square)
        return
    if selected != Vector2i(-1, -1):
        var current := MoveValidator.piece_at(board, selected)
        if current != null and current.extra_available:
            message = "Phải đi tiếp bằng Mã đã kích hoạt."
            state_changed.emit()
            return
    if piece != null and piece.side == ChessPiece.Side.WHITE:
        if selected != square:
            knight_skill_armed = false
        selected = square
        possible_moves = MoveValidator.legal_moves(board, square)
        message = "Đã chọn %s. Nhấp ô hợp lệ để đi." % square_name(square)
    else:
        _clear_selection()
        message = "Ô %s: hãy chọn một quân trắng." % square_name(square)
    state_changed.emit()

func choose_promotion(kind: int) -> void:
    if phase != "promotion" or not (kind in [ChessPiece.Kind.QUEEN, ChessPiece.Kind.ROOK, ChessPiece.Kind.BISHOP, ChessPiece.Kind.KNIGHT]):
        return
    var origin := promotion_origin
    var destination := promotion_target
    promotion_origin = Vector2i(-1, -1)
    promotion_target = Vector2i(-1, -1)
    phase = "battle"
    _commit_move(origin, destination, kind)

func _commit_move(origin: Vector2i, destination: Vector2i, promotion: int = ChessPiece.Kind.QUEEN) -> void:
    var piece := MoveValidator.piece_at(board, origin)
    if piece == null or not (destination in MoveValidator.legal_moves(board, origin)):
        return
    var uses_queen_l: bool = piece.kind == ChessPiece.Kind.QUEEN and piece.upgrade == "queen_knight" and _is_l_jump(destination - origin)
    var was_extra := piece.extra_available
    var use_knight_skill := knight_skill_armed and piece.kind == ChessPiece.Kind.KNIGHT and piece.upgrade == "knight_extra" and piece.side == ChessPiece.Side.WHITE and knight_extra_uses_this_battle < KNIGHT_EXTRA_LIMIT_PER_BATTLE
    knight_skill_armed = false
    if was_extra:
        piece.extra_available = false
    var captured := MoveValidator.piece_at(board, destination)
    var attacker_side: int = piece.side
    var was_lone_actor: bool = _count_units(attacker_side) == 1
    if captured != null and captured.side != attacker_side:
        if _try_guardian_save(captured):
            visual_event.emit("guardian", destination)
            _after_defended_attack(attacker_side, "Thiên thần hộ vệ đã hy sinh để cứu đồng minh!")
            return
        if captured.upgrade == "armor" and captured.armor > 0:
            captured.armor -= 1
            var displacement := destination - origin
            var step_back := Vector2i(signi(displacement.x), signi(displacement.y))
            var recoil := destination - step_back
            if recoil != origin and MoveValidator.inside(recoil) and not board.has(recoil):
                board.erase(origin)
                board[recoil] = piece
                piece.moved = true
                if events.kind == "volcano":
                    events.after_move(piece, recoil)
            _after_defended_attack(attacker_side, "Giáp Xe chặn đòn và đẩy lùi kẻ tấn công!")
            return
    var captured_boss_king: bool = captured != null and captured.kind == ChessPiece.Kind.KING and captured.side == ChessPiece.Side.BLACK and level == 10
    var substituted_king: bool = false
    var king_hearts_expended: bool = false
    if captured_boss_king and advanced:
        substituted_king = _boss_substitute_king(destination)
        king_hearts_expended = not substituted_king
    var pierced_square := Vector2i(-1, -1)
    if piece.kind == ChessPiece.Kind.ROOK and piece.upgrade == "pierce" and not piece.skill_used and captured != null:
        var travel := destination - origin
        var step_p := Vector2i(signi(travel.x), signi(travel.y))
        var behind := destination + step_p
        var second := MoveValidator.piece_at(board, behind)
        if second != null and second.side != piece.side and second.kind != ChessPiece.Kind.KING:
            pierced_square = behind
    var jumped: Array[Vector2i] = []
    if piece.kind == ChessPiece.Kind.KNIGHT and piece.upgrade == "trample" and not piece.skill_used and _is_l_jump(destination - origin):
        jumped = MoveValidator.knight_jump_victims(board, origin, destination, piece.side)
        if not jumped.is_empty():
            piece.skill_used = true # At most once per knight per battle.
            visual_event.emit("knight_eye", destination)
    board.erase(origin)
    board[destination] = piece
    if pierced_square != Vector2i(-1, -1):
        var second_victim: ChessPiece = board.get(pierced_square)
        if second_victim != null:
            if piece.side == ChessPiece.Side.WHITE: tokens += _capture_token_reward(second_victim)
            if second_victim.side == ChessPiece.Side.BLACK and level == 10:
                _record_boss_casualty(second_victim)
            board.erase(pierced_square)
            board.erase(destination)
            board[pierced_square] = piece
            destination = pierced_square
            piece.skill_used = true
    piece.moved = true
    if events.kind == "volcano":
        events.after_move(piece, destination)
    if uses_queen_l:
        piece.queen_l_uses += 1
    for hop in jumped:
        var victim: ChessPiece = board.get(hop)
        if victim != null:
            if attacker_side == ChessPiece.Side.WHITE: tokens += _capture_token_reward(victim)
            if victim.side == ChessPiece.Side.BLACK and level == 10:
                _record_boss_casualty(victim)
            board.erase(hop)
    var promoted := piece.kind == ChessPiece.Kind.PAWN and destination.y == (0 if piece.side == ChessPiece.Side.WHITE else 7)
    if promoted:
        piece.kind = promotion
    _clear_selection()
    message = "%s → %s" % [square_name(origin), square_name(destination)]
    if promoted:
        message += " | Phong cấp: %s" % _piece_name(promotion)
    if captured != null and captured.side == ChessPiece.Side.BLACK and level == 10 and not captured_boss_king:
        _record_boss_casualty(captured)
    if captured != null and piece.side == ChessPiece.Side.WHITE:
        # Substituted kings grant no repeated King bounty; final capture pays once.
        var reward: int = 0 if substituted_king else _capture_token_reward(captured)
        tokens += reward
        if reward > 0:
            message += " | +%d token" % reward
    if captured_boss_king:
        if not advanced or king_hearts_expended:
            # Both modes end immediately when the boss King is truly defeated.
            _clear_black_army()
            message += " | Vua đen thất thủ, toàn quân tan rã!"
        else:
            message += " | Vua THẾ THÂN! Còn %d lần thế thân." % (BOSS_SUBSTITUTIONS - boss_substitutions_used)
            visual_event.emit("boss_substitute", destination)
            if _boss_try_resurrection():
                message += " | Vua đen hồi sinh một quân!"
                visual_event.emit("boss_resurrect", Vector2i(4, 0))
    elif level == 10 and advanced:
        if _boss_try_resurrection():
            message += " | Vua đen hồi sinh một quân về ô xuất phát!"
            visual_event.emit("boss_resurrect", Vector2i(4, 0))
    sfx_requested.emit("capture" if captured != null else "move")
    if not was_extra:
        _complete_side_turn(attacker_side)
    if _check_end():
        return
    if attacker_side == ChessPiece.Side.BLACK and ai_extra_knight_square.x >= 0:
        ai_extra_knight_square = Vector2i(-1, -1)
    elif _record_lone_turn(attacker_side, was_lone_actor):
        return
    if piece.side == ChessPiece.Side.WHITE and piece.kind == ChessPiece.Kind.KNIGHT and piece.upgrade == "knight_extra" and captured != null and not was_extra and use_knight_skill and board.get(destination) == piece:
        extra_knight = piece
        extra_knight_square = destination
        visual_event.emit("knight_eye", destination)
        skill_requested.emit("knight_extra")
        return
    if piece.side == ChessPiece.Side.WHITE:
        phase = "ai_turn"
        message += " | AI đang suy nghĩ..."
        state_changed.emit()
        _schedule_ai()
    else:
        if piece.upgrade == "knight_extra" and piece.kind == ChessPiece.Kind.KNIGHT and captured != null and piece.skill_uses < KNIGHT_EXTRA_LIMIT_PER_BATTLE and board.get(destination) == piece:
            piece.skill_uses += 1
            ai_extra_knight_square = destination
            message += " | Chiến mã địch được đi thêm!"
            phase = "ai_turn"
            state_changed.emit()
            _schedule_ai()
            return
        phase = "battle"
        message += " | Đến lượt bạn."
        state_changed.emit()

func _piece_name(kind: int) -> String:
    return {ChessPiece.Kind.QUEEN:"Hậu", ChessPiece.Kind.ROOK:"Xe", ChessPiece.Kind.BISHOP:"Tượng", ChessPiece.Kind.KNIGHT:"Mã"}.get(kind, "Quân")

func _check_end() -> bool:
    var enemies := 0
    for piece in board.values():
        if piece.side == ChessPiece.Side.BLACK:
            enemies += 1
    if not MoveValidator.has_king(board, ChessPiece.Side.WHITE):
        _finish(false, "GAME OVER: Vua đã bị tiêu diệt.")
        return true
    if enemies == 0:
        _finish(true, "Hoàn thành màn %d!" % level)
        return true
    if not MoveValidator.has_legal_move(board, ChessPiece.Side.WHITE):
        _finish(false, "GAME OVER: Vua bị chiếu hết hoặc không còn nước đi hợp lệ.")
        return true
    # Enemy immobility is NOT a win. The enemy passes its turn; the player
    # must still capture every remaining enemy piece to clear the level.
    return false

func _finish(won: bool, reason: String) -> void:
    if phase == "finished":
        return
    phase = "finished"
    MoveValidator.flood_active = false
    if events != null and events.kind == "bounty":
        var bounty_award: int = events.finish_audit()
        tokens += bounty_award
        reason += " | Thưởng truy nã: +%d TOKEN" % bounty_award
    reason += " | Tổng TOKEN: %d" % tokens
    message = reason
    sfx_requested.emit("win" if won else "lose")
    state_changed.emit()
    battle_ended.emit(won, reason)

func _schedule_ai() -> void:
    _ai_after_delay()

func _ai_after_delay() -> void:
    await get_tree().create_timer(0.45).timeout
    if not is_inside_tree() or phase != "ai_turn":
        return
    var move: Dictionary = {}
    if ai_extra_knight_square.x >= 0:
        var legal_extra: Array[Vector2i] = MoveValidator.legal_moves(board, ai_extra_knight_square)
        if not legal_extra.is_empty():
            move = {"from": ai_extra_knight_square, "to": legal_extra.pick_random()}
        else:
            ai_extra_knight_square = Vector2i(-1, -1)
            phase = "battle"
            message = "Chiến mã địch không còn nước đi thêm. Đến lượt bạn."
            state_changed.emit()
            return
    else:
        var ai_level: int = level
        if ai_difficulty_override >= 0:
            ai_level = [1, 3, 5, 9][ai_difficulty_override]
        move = ChessAI.choose_move(board, ai_level, events.meteor_tiles(), events.lava_cells)
    if ai_extra_knight_square.x < 0 and _ai_try_elite_skill():
        return
    if move.is_empty():
        # A forced pass still counts as a turn when the enemy has one piece.
        _complete_side_turn(ChessPiece.Side.BLACK)
        if _check_end(): return
        if _record_lone_turn(ChessPiece.Side.BLACK, _count_units(ChessPiece.Side.BLACK) == 1):
            return
        phase = "battle"
        message = "Địch không có nước đi hợp lệ: bỏ lượt. Bạn tiếp tục đi."
        state_changed.emit()
        return
    _commit_move(move["from"], move["to"])

# Enemy elite active skills: AI uses its own ONE enhanced unit, not the entire
# enemy roster. Sniper fires first unobstructed diagonal target; swap is defensive.
func _ai_try_elite_skill() -> bool:
    elite_square = Vector2i(-1, -1)
    for square in board.keys():
        var unit: ChessPiece = board[square]
        if _is_enemy_elite(unit):
            elite_square = square
            break
    if not MoveValidator.inside(elite_square):
        return false
    var elite: ChessPiece = board[elite_square]
    if elite.upgrade == "snipe" and elite.skill_uses < SNIPE_LIMIT_PER_BATTLE:
        var targets: Array[Vector2i] = MoveValidator.bishop_snipe_targets(board, elite_square)
        if not targets.is_empty():
            var target_square: Vector2i = targets[0]
            var victim: ChessPiece = board[target_square]
            if _try_guardian_save(victim):
                elite.skill_uses += 1
                visual_event.emit("guardian", target_square)
                _after_defended_attack(ChessPiece.Side.BLACK, "Hộ vệ Trắng hy sinh chặn bắn tỉa!")
                return true
            var was_lone: bool = _count_units(ChessPiece.Side.BLACK) == 1
            board.erase(target_square)
            elite.skill_uses += 1
            _complete_side_turn(ChessPiece.Side.BLACK)
            if _check_end():
                return true
            if _record_lone_turn(ChessPiece.Side.BLACK, was_lone):
                return true
            phase = "battle"
            message = "Tượng tinh nhuệ đã bắn tỉa một quân Trắng!"
            sfx_requested.emit("skill")
            state_changed.emit()
            return true
    if elite.upgrade == "swap" and elite.skill_uses < SWAP_LIMIT_PER_BATTLE and _completed_turns(ChessPiece.Side.BLACK) >= elite.swap_ready_turn and MoveValidator.square_attacked(board, elite_square, ChessPiece.Side.WHITE):
        for square in board.keys():
            var ally: ChessPiece = board[square]
            if ally.side == ChessPiece.Side.BLACK and square != elite_square and not MoveValidator.square_attacked(board, square, ChessPiece.Side.WHITE):
                if events.kind == "flood" and not MoveValidator._flood_path_allowed(elite_square, square):
                    continue
                board[elite_square] = ally
                board[square] = elite
                elite.moved = true
                ally.moved = true
                if events.kind == "volcano":
                    events.after_move(elite, square)
                    events.after_move(ally, elite_square)
                elite.skill_uses += 1
                elite.swap_ready_turn = _completed_turns(ChessPiece.Side.BLACK) + SWAP_COOLDOWN_TURNS + 1
                elite_square = square
                _complete_side_turn(ChessPiece.Side.BLACK)
                if _check_end(): return true
                if _record_lone_turn(ChessPiece.Side.BLACK, false):
                    return true
                phase = "battle"
                message = "Hậu tinh nhuệ hoán đổi với đồng minh."
                sfx_requested.emit("skill")
                state_changed.emit()
                return true
    return false

func available_purchase_squares(kind: int) -> Array[Vector2i]:
    var result: Array[Vector2i] = []
    if not LevelManager.HOME_SQUARES.has(kind):
        return result
    if kind == ChessPiece.Kind.QUEEN:
        # Preparation after beating level 5 is preparation FOR level 6.
        if level + 1 < 6:
            return result
        for unit in board.values():
            if unit.side == ChessPiece.Side.WHITE and unit.base_kind == ChessPiece.Kind.QUEEN:
                return result
    for square in LevelManager.HOME_SQUARES[kind]:
        if not board.has(square):
            result.append(square)
    return result

func begin_purchase(kind: int) -> void:
    if phase != "preparation" or not PRICES.has(kind):
        return
    if kind == ChessPiece.Kind.QUEEN and level + 1 < 6:
        message = "Chỉ mở mua lại Hậu từ giai đoạn chuẩn bị màn 6."
        state_changed.emit()
        return
    pending_kind = -1
    placement_squares.clear()
    if tokens < PRICES[kind]:
        message = "Không đủ token để mua quân này."
    else:
        placement_squares = available_purchase_squares(kind)
        if placement_squares.is_empty():
            message = "Không còn ô xuất phát hợp lệ cho loại quân này."
        else:
            pending_kind = kind
            var squares := ""
            for square in placement_squares:
                squares += square_name(square) + " "
            message = "Chọn ô màu xanh: " + squares
    state_changed.emit()

func _place_purchase(square: Vector2i) -> void:
    if phase != "preparation" or pending_kind < 0 or not (square in available_purchase_squares(pending_kind)):
        return
    var kind := pending_kind
    if tokens < PRICES[kind]:
        return
    tokens -= PRICES[kind]
    var purchased := ChessPiece.new(kind, ChessPiece.Side.WHITE)
    purchased.home_square = square
    board[square] = purchased
    purchases_this_round.append({"square": square, "kind": kind, "piece": purchased, "price": int(PRICES[kind])})
    _apply_upgrade(purchased)
    # Guardian assignment is limited to one pawn, including newly purchased pawns.
    if guardian_unlocked and guardian_home == Vector2i(-1, -1):
        _assign_guardian()
    sfx_requested.emit("purchase")
    pending_kind = -1
    placement_squares.clear()
    message = "Đã mua quân tại %s. Còn %d token." % [square_name(square), tokens]
    state_changed.emit()

# Only troops purchased since entering the current preparation phase can be refunded.
# Survivors from earlier battles are deliberately absent from the ledger.
func undo_purchase(square: Vector2i) -> bool:
    if phase != "preparation":
        return false
    for i in range(purchases_this_round.size() - 1, -1, -1):
        var entry: Dictionary = purchases_this_round[i]
        if entry["square"] != square:
            continue
        if not board.has(square) or board[square] != entry["piece"]:
            return false
        board.erase(square)
        tokens += int(entry["price"])
        purchases_this_round.remove_at(i)
        pending_kind = -1
        _clear_selection()
        if guardian_unlocked:
            _assign_guardian()
        message = "Đã hoàn tác mua tại %s và hoàn %d TOKEN." % [square_name(square), int(entry["price"])]
        state_changed.emit()
        return true
    message = "Chỉ có thể hoàn tác quân được mua trong lượt chuẩn bị này."
    state_changed.emit()
    return false

func undo_last_purchase() -> bool:
    if purchases_this_round.is_empty():
        return false
    return undo_purchase(purchases_this_round.back()["square"])

func cancel_pending_purchase() -> void:
    if phase != "preparation":
        return
    pending_kind = -1
    _clear_selection()
    state_changed.emit()

func enter_preparation() -> void:
    if phase != "finished" or level >= 10:
        return
    phase = "preparation"
    events.begin(self, "") # End the previous battle's hazards and markers.
    purchases_this_round.clear()
    pending_kind = -1
    _clear_selection()
    var survivors: Dictionary = {}
    for current_square in board.keys():
        var piece: ChessPiece = board[current_square]
        if piece.side != ChessPiece.Side.WHITE:
            continue
        var home := piece.home_square
        var original_kind := piece.base_kind
        if not MoveValidator.inside(home) or not (home in LevelManager.HOME_SQUARES[original_kind]):
            push_error("Invalid original deployment square: %s" % str(home))
            continue
        if survivors.has(home):
            push_error("Duplicate home square: %s" % str(home))
            continue
        var restored := piece.clone()
        restored.kind = restored.base_kind # Promotion never persists between battles.
        restored.moved = false
        restored.skill_used = false
        restored.extra_available = false
        restored.skill_uses = 0
        restored.swap_ready_turn = 0
        restored.lava_visits = 0
        restored.lava_still_turns = 0
        restored.lava_enter_turn = -100
        restored.queen_l_uses = 0
        _apply_upgrade(restored)
        survivors[home] = restored
    board = survivors
    _assign_guardian()
    message = "CHUẨN BỊ MÀN %d: quân phong cấp đã trở về loại gốc." % (level + 1)
    state_changed.emit()

func next_level() -> void:
    if phase != "preparation" or level >= 10:
        return
    level += 1
    purchases_this_round.clear()
    if familiarization_run:
        advanced = familiarization_advanced
    _reset_boss_state()
    _reset_lone_counters()
    _reset_battle_skill_counters()
    merchant_available = false
    merchant_bought = false
    var survivors := board.duplicate()
    board = LevelManager.enemy_board(level)
    _assign_enemy_elite()
    for square in survivors.keys():
        if board.has(square):
            push_error("Deployment overlaps enemy at %s" % str(square))
            continue
        board[square] = survivors[square]
    _assign_guardian()
    _begin_battle_event()
    knight_skill_armed = false
    _clear_selection()
    pending_kind = -1
    phase = "battle"
    message = "Màn %d: lượt của bạn. AI đã hoạt động." % level
    if events.kind != "":
        message += " | SỰ KIỆN: " + BattleEvents.EVENT_NAMES[events.kind]
    if familiarization_run:
        message = "LUYỆN TẬP · Màn %d · AI: %s" % [level, ["Dễ", "Vừa", "Khó", "Rất khó"][ai_difficulty_override]]
    if elite_square.x >= 0:
        message += "\nCó 1 quân địch tinh nhuệ màu đỏ. Nhấn vào nó để xem nâng cấp."
    state_changed.emit()

func surrender() -> void:
    if phase != "battle" and phase != "ai_turn":
        return
    _finish(false, "Bạn đã đầu hàng ở màn %d." % level)


func roll_merchant() -> void:
    merchant_available = level == 1 or level == 9 or randf() < 0.20
    merchant_bought = false

func upgrade_options() -> Array[Dictionary]:
    # One permanent branch per piece TYPE, never per home square.
    # Merchant offers do not require owning a piece.
    var result: Array[Dictionary] = []
    var variants := {
        ChessPiece.Kind.PAWN: ["guardian", "spear"],
        ChessPiece.Kind.KNIGHT: ["trample", "knight_extra"],
        ChessPiece.Kind.ROOK: ["armor", "pierce"],
        ChessPiece.Kind.BISHOP: ["snipe", "short_queen"],
        ChessPiece.Kind.QUEEN: ["swap", "queen_knight"]
    }
    for kind in variants.keys():
        if upgrade_by_kind.has(kind):
            continue
        for upgrade in variants[kind]:
            result.append({"home": Vector2i(-1, -1), "kind": kind, "upgrade": upgrade})
    return result

func buy_upgrade(_home: Vector2i, kind: int, upgrade: String) -> bool:
    if not advanced or not merchant_available or (merchant_bought and not familiarization_run) or not UPGRADE_COSTS.has(upgrade) or tokens < int(UPGRADE_COSTS[upgrade]):
        return false
    if upgrade_by_kind.has(kind):
        return false
    var valid := false
    for option in upgrade_options():
        if option["kind"] == kind and option["upgrade"] == upgrade:
            valid = true
            break
    if not valid:
        return false
    tokens -= int(UPGRADE_COSTS[upgrade])
    upgrade_by_kind[kind] = upgrade
    guardian_unlocked = upgrade == "guardian" or guardian_unlocked
    for piece in board.values():
        if piece.side == ChessPiece.Side.WHITE and piece.base_kind == kind:
            _apply_upgrade(piece)
    if upgrade == "guardian":
        _assign_guardian()
    merchant_bought = not familiarization_run
    sfx_requested.emit("purchase")
    state_changed.emit()
    return true

func _apply_upgrade(piece: ChessPiece) -> void:
    if piece.side != ChessPiece.Side.WHITE:
        return
    var branch: String = String(upgrade_by_kind.get(piece.base_kind, ""))
    # Spearmen are an opt-in conversion, available to EVERY unmoved pawn.
    # Guardian is assigned separately to ONE random pawn each battle.
    if branch == "spear" or branch == "guardian":
        piece.upgrade = ""
    else:
        piece.upgrade = branch
        piece.skill_used = false
        piece.skill_uses = 0
        piece.swap_ready_turn = 0
        if branch == "armor":
            piece.armor = 1

# The guardian upgrade belongs to the run, but only ONE random active pawn
# carries the guardian mark per battle. Never create one without a pawn.
func _assign_guardian() -> void:
    guardian_home = Vector2i(-1, -1)
    for piece in board.values():
        if piece.side == ChessPiece.Side.WHITE and piece.upgrade == "guardian":
            piece.upgrade = ""
    if not guardian_unlocked:
        return
    var pawns: Array[ChessPiece] = []
    for piece in board.values():
        if piece.side == ChessPiece.Side.WHITE and piece.base_kind == ChessPiece.Kind.PAWN and piece.kind == ChessPiece.Kind.PAWN and piece.upgrade == "":
            pawns.append(piece)
    if pawns.is_empty():
        return
    var chosen: ChessPiece = pawns.pick_random()
    chosen.upgrade = "guardian"
    guardian_home = chosen.home_square

func _try_guardian_save(victim: ChessPiece) -> bool:
    if victim.kind == ChessPiece.Kind.PAWN: return false
    for square in board.keys():
        var guardian: ChessPiece = board[square]
        if guardian.side == victim.side and guardian.kind == ChessPiece.Kind.PAWN and guardian.upgrade == "guardian" and guardian != victim:
            if guardian.side == ChessPiece.Side.BLACK and _is_enemy_elite(guardian):
                tokens += _capture_token_reward(guardian)
            board.erase(square)
            return true
    return false

func _after_defended_attack(attacker_side: int, explanation: String) -> void:
    _complete_side_turn(attacker_side)
    _clear_selection()
    message = explanation
    sfx_requested.emit("shield")
    if _check_end(): return
    if _record_lone_turn(attacker_side, _count_units(attacker_side) == 1): return
    if attacker_side == ChessPiece.Side.WHITE:
        phase = "ai_turn"
        state_changed.emit()
        _schedule_ai()
    else:
        phase = "battle"
        state_changed.emit()

func selected_skill() -> String:
    if phase != "battle" or not advanced or not MoveValidator.inside(selected):
        return ""
    var piece := MoveValidator.piece_at(board, selected)
    if piece == null or piece.side != ChessPiece.Side.WHITE:
        return ""
    if spear_conversions_this_battle < SPEAR_LIMIT_PER_BATTLE and piece.kind == ChessPiece.Kind.PAWN and piece.base_kind == ChessPiece.Kind.PAWN and not piece.moved and piece.upgrade != "guardian" and String(upgrade_by_kind.get(ChessPiece.Kind.PAWN, "")) == "spear" and piece.upgrade != "spear":
        return "spear"
    if piece.upgrade == "knight_extra" and piece.kind == ChessPiece.Kind.KNIGHT and knight_extra_uses_this_battle < KNIGHT_EXTRA_LIMIT_PER_BATTLE:
        return "knight_extra"
    if piece.upgrade == "snipe" and piece.kind == ChessPiece.Kind.BISHOP and piece.skill_uses < SNIPE_LIMIT_PER_BATTLE:
        return "snipe"
    if piece.upgrade == "swap" and piece.kind == ChessPiece.Kind.QUEEN and piece.skill_uses < SWAP_LIMIT_PER_BATTLE and _completed_turns(piece.side) >= piece.swap_ready_turn:
        return "swap"
    return ""

func start_selected_skill() -> bool:
    var name := selected_skill()
    if name == "":
        return false
    return start_skill(name)

func start_skill(name: String) -> bool:
    if name != selected_skill():
        return false
    if name == "spear":
        var pawn: ChessPiece = MoveValidator.piece_at(board, selected)
        if pawn == null or pawn.kind != ChessPiece.Kind.PAWN or pawn.moved:
            return false
        if spear_conversions_this_battle >= SPEAR_LIMIT_PER_BATTLE:
            return false
        pawn.upgrade = "spear"
        spear_conversions_this_battle += 1
        possible_moves = MoveValidator.legal_moves(board, selected)
        message = "Lính giáo: ăn trước mặt hoặc chéo hai bên (%d/%d lần chuyển hóa trận này)." % [spear_conversions_this_battle, SPEAR_LIMIT_PER_BATTLE]
        sfx_requested.emit("skill")
        state_changed.emit()
        return true
    if name == "knight_extra":
        knight_skill_armed = not knight_skill_armed
        if knight_skill_armed:
            message = "Mã: kỹ năng đi thêm đã sẵn sàng. Hãy bắt một quân để kích hoạt (%d/%d lượt còn lại)." % [maxi(0, KNIGHT_EXTRA_LIMIT_PER_BATTLE - knight_extra_uses_this_battle), KNIGHT_EXTRA_LIMIT_PER_BATTLE]
        else:
            message = "Đã tắt kỹ năng đi thêm của Mã."
        state_changed.emit()
        return true
    knight_skill_armed = false
    skill_mode = name
    if name == "snipe":
        var sighted: Array[Vector2i] = MoveValidator.bishop_snipe_targets(board, selected)
        message = "Bắn tỉa: nhấp quân có TÂM NGẮM ĐỎ để bắn (%d mục tiêu, còn %d/%d lượt). Nhấn HỦY KỸ NĂNG để thoát." % [sighted.size(), maxi(0, SNIPE_LIMIT_PER_BATTLE - MoveValidator.piece_at(board, selected).skill_uses), SNIPE_LIMIT_PER_BATTLE]
    else:
        message = "Chọn mục tiêu cho kỹ năng " + name + " (nút HỦY để thoát)."
    state_changed.emit()
    return true

func cancel_skill() -> void:
    skill_mode = ""
    knight_skill_armed = false
    state_changed.emit()

func _handle_skill_target(square: Vector2i) -> void:
    var source := selected
    var piece := MoveValidator.piece_at(board, source)
    if piece == null:
        cancel_skill()
        return
    var target := MoveValidator.piece_at(board, square)
    if skill_mode == "swap" and target != null and target.side == piece.side and target != piece and piece.skill_uses < SWAP_LIMIT_PER_BATTLE and _completed_turns(piece.side) >= piece.swap_ready_turn:
        if events.kind == "flood" and not MoveValidator._flood_path_allowed(source, square):
            message = "Không thể hoán đổi vượt qua sông. Hãy di chuyển từng ô."
            state_changed.emit()
            return
        board[source] = target
        board[square] = piece
        piece.moved = true
        target.moved = true
        if events.kind == "volcano":
            events.after_move(piece, square)
            events.after_move(target, source)
        piece.skill_uses += 1
        piece.swap_ready_turn = _completed_turns(piece.side) + SWAP_COOLDOWN_TURNS + 1
    elif skill_mode == "snipe" and piece.skill_uses < SNIPE_LIMIT_PER_BATTLE and target != null and target.side != piece.side and square in MoveValidator.bishop_snipe_targets(board, source):
        if target.kind == ChessPiece.Kind.KING: return
        board.erase(square)
        tokens += _capture_token_reward(target)
        if level == 10:
            _record_boss_casualty(target)
            if advanced and _boss_try_resurrection():
                message = "Vua đen hồi sinh một quân về ô xuất phát!"
                visual_event.emit("boss_resurrect", Vector2i(4, 0))
        piece.skill_uses += 1
    else:
        message = "Mục tiêu không hợp lệ."
        state_changed.emit()
        return
    skill_mode = ""
    _complete_side_turn(piece.side)
    _clear_selection()
    sfx_requested.emit("skill")
    if _check_end(): return
    phase = "ai_turn"
    state_changed.emit()
    _schedule_ai()

func resolve_extra_knight(use_extra: bool) -> void:
    if extra_knight == null: return
    knight_extra_uses_this_battle += 1
    if use_extra and board.get(extra_knight_square) == extra_knight and not MoveValidator.legal_moves(board, extra_knight_square).is_empty():
        phase = "battle"
        selected = extra_knight_square
        possible_moves = MoveValidator.legal_moves(board, extra_knight_square)
        message = "Mã được đi thêm một lần."
        extra_knight.extra_available = true
    else:
        phase = "ai_turn"
        _schedule_ai()
    extra_knight = null
    state_changed.emit()
