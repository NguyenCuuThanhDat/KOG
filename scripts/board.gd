class_name ChessBoard
extends Control

signal square_clicked(square: Vector2i)
signal square_right_clicked(square: Vector2i)

const TILE := 76.0
const BOARD_SIZE := 608.0
const MARGIN := 32.0
const LIGHT := Color("a79b85")
const DARK := Color("444b4b")
const GOLD := Color("c9a15e")
const RED := Color("db6573")
const RIVER_FANTASY: Texture2D = preload("res://assets/events/river_fantasy_chess.png")
const MAGMA_STONE: Texture2D = preload("res://assets/events/magma_stone.png")
const METEOR_RUNE: Texture2D = preload("res://assets/events/meteor_rune.png")
const METEOR_FALLING: Texture2D = preload("res://assets/events/meteor_falling.png")
const METEOR_IMPACT: Texture2D = preload("res://assets/events/meteor_impact.png")
const METEOR_CRATER: Texture2D = preload("res://assets/events/meteor_crater.png")

var game: GameManager
const PIECE_ART := {
    ChessPiece.Side.WHITE: {
        ChessPiece.Kind.PAWN: preload("res://assets/pieces/white_pawn.png"),
        ChessPiece.Kind.KNIGHT: preload("res://assets/pieces/white_knight.png"),
        ChessPiece.Kind.BISHOP: preload("res://assets/pieces/white_bishop.png"),
        ChessPiece.Kind.ROOK: preload("res://assets/pieces/white_rook.png"),
        ChessPiece.Kind.QUEEN: preload("res://assets/pieces/white_queen.png"),
        ChessPiece.Kind.KING: preload("res://assets/pieces/white_king.png")
    },
    ChessPiece.Side.BLACK: {
        ChessPiece.Kind.PAWN: preload("res://assets/pieces/black_pawn.png"),
        ChessPiece.Kind.KNIGHT: preload("res://assets/pieces/black_knight.png"),
        ChessPiece.Kind.BISHOP: preload("res://assets/pieces/black_bishop.png"),
        ChessPiece.Kind.ROOK: preload("res://assets/pieces/black_rook.png"),
        ChessPiece.Kind.QUEEN: preload("res://assets/pieces/black_queen.png"),
        ChessPiece.Kind.KING: preload("res://assets/pieces/black_king.png")
    }
}
var fx_kind := ""
var fx_square := Vector2i(-1, -1)
var fx_progress := 0.0
var chess_font: Font
var previous: Dictionary = {}
var previous_phase := ""
var animating := false
var animation_from := Vector2i(-1, -1)
var animation_to := Vector2i(-1, -1)
var animation_piece: ChessPiece
var animation_capture: ChessPiece
var animation_progress := 1.0
var last_from := Vector2i(-1, -1)
var last_to := Vector2i(-1, -1)
var capture_flash := 0.0

func _ready() -> void:
    custom_minimum_size = Vector2(BOARD_SIZE + MARGIN * 2.0, BOARD_SIZE + MARGIN * 2.0)
    mouse_filter = Control.MOUSE_FILTER_STOP
    chess_font = SystemFont.new()
    chess_font.font_names = PackedStringArray(["DejaVu Sans", "Segoe UI Symbol", "Noto Sans Symbols 2", "Arial Unicode MS"])
    if game != null:
        previous = _snapshot()
        previous_phase = game.phase
        game.state_changed.connect(_on_state_changed)
        game.visual_event.connect(_on_visual_event)

func _snapshot() -> Dictionary:
    var result := {}
    for square in game.board:
        result[square] = game.board[square]
    return result

func _on_state_changed() -> void:
    var current := _snapshot()
    # Track a move by object identity; selection changes do not animate.
    var origin := Vector2i(-1, -1)
    var target := Vector2i(-1, -1)
    var mover: ChessPiece
    if previous_phase in ["battle", "ai_turn", "promotion"] and game.phase in ["battle", "ai_turn", "finished"]:
        for sq in previous:
            var p: ChessPiece = previous[sq]
            if p.side == ChessPiece.Side.WHITE or p.side == ChessPiece.Side.BLACK:
                if not current.has(sq) or current[sq] != p:
                    for dst in current:
                        if current[dst] == p and dst != sq:
                            origin = sq
                            target = dst
                            mover = p
                            break
            if mover != null:
                break
    if mover != null and not animating:
        animation_from = origin
        animation_to = target
        animation_piece = mover
        animation_capture = previous.get(target) as ChessPiece
        last_from = origin
        last_to = target
        animating = true
        animation_progress = 0.0
        capture_flash = 1.0 if animation_capture != null else 0.0
        var tween := create_tween()
        tween.set_parallel(true)
        tween.tween_method(_set_animation_progress, 0.0, 1.0, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
        tween.tween_method(_set_capture_flash, capture_flash, 0.0, 0.34)
        tween.finished.connect(func():
            animating = false
            animation_piece = null
            animation_capture = null
            queue_redraw()
        )
    previous = current
    previous_phase = game.phase
    queue_redraw()

func _set_animation_progress(value: float) -> void:
    animation_progress = value
    queue_redraw()

func _set_capture_flash(value: float) -> void:
    capture_flash = value
    queue_redraw()

func _piece_center(square: Vector2i) -> Vector2:
    return Vector2(MARGIN, MARGIN) + Vector2(square) * TILE + Vector2.ONE * TILE * 0.5

func _on_visual_event(kind: String, square: Vector2i) -> void:
    fx_kind = kind
    fx_square = square
    fx_progress = 0.0
    var tween := create_tween()
    var duration := 1.35 if kind == "meteor_impact" else (0.95 if kind == "guardian" else 0.65)
    tween.tween_method(_set_fx_progress, 0.0, 1.0, duration)
    tween.finished.connect(func() -> void:
        fx_kind = ""
        queue_redraw()
    )

func _set_fx_progress(value: float) -> void:
    fx_progress = value
    queue_redraw()

func _draw_piece(piece: ChessPiece, center: Vector2, scale_value: float = 1.0, alpha: float = 1.0) -> void:
    var art: Texture2D = PIECE_ART[piece.side][piece.kind]
    var side_length := 67.0 * scale_value
    var rect := Rect2(center - Vector2.ONE * side_length * 0.5, Vector2.ONE * side_length)
    # Enemy elite units retain their original sprite details, with a crimson
    # heraldic tint and a red diamond badge to distinguish the special unit.
    var tint := Color(1.0, 0.43, 0.42, alpha) if piece.side == ChessPiece.Side.BLACK and piece.upgrade != "" else Color(1, 1, 1, alpha)
    draw_texture_rect(art, rect, false, tint)
    if piece.upgrade != "":
        var icon: Texture2D = UpgradeIcons.get_icon(piece.upgrade)
        if icon != null:
            var badge_size := 23.0 * scale_value
            var badge_rect := Rect2(center + Vector2(-34, 10) * scale_value, Vector2.ONE * badge_size)
            draw_rect(badge_rect.grow(1.4 * scale_value), Color(0.1, 0.07, 0.07, alpha * 0.95))
            draw_texture_rect(icon, badge_rect, false, Color(1.0, 1.0, 1.0, alpha))
            draw_rect(badge_rect, Color(0.91, 0.71, 0.39, alpha), false, maxf(1.0, scale_value))
    if piece.side == ChessPiece.Side.BLACK and piece.upgrade != "":
        var corner: Vector2 = center + Vector2(23, -25) * scale_value
        var diamond := PackedVector2Array([
            corner + Vector2(0, -8) * scale_value,
            corner + Vector2(7, 0) * scale_value,
            corner + Vector2(0, 8) * scale_value,
            corner + Vector2(-7, 0) * scale_value
        ])
        draw_colored_polygon(diamond, Color(0.78, 0.10, 0.16, alpha))
        for j in range(4):
            draw_line(diamond[j], diamond[(j + 1) % 4], Color(1.0, 0.68, 0.48, alpha), 1.5)
    if piece.upgrade == "guardian":
        var holy_center := center + Vector2(23, -18) * scale_value
        var holy_shield := PackedVector2Array([
            holy_center + Vector2(-10, -11) * scale_value,
            holy_center + Vector2(10, -11) * scale_value,
            holy_center + Vector2(9, 2) * scale_value,
            holy_center + Vector2(0, 14) * scale_value,
            holy_center + Vector2(-9, 2) * scale_value
        ])
        draw_colored_polygon(holy_shield, Color(0.86, 0.68, 0.21, 0.92 * alpha))
        for j in range(holy_shield.size()):
            draw_line(holy_shield[j], holy_shield[(j + 1) % holy_shield.size()], Color(1.0, 0.92, 0.70, alpha), 2.0)
        draw_line(holy_center + Vector2(0, -6) * scale_value, holy_center + Vector2(0, 7) * scale_value, Color(1.0, 0.98, 0.84, alpha), 2.0)
        draw_line(holy_center + Vector2(-5, 0) * scale_value, holy_center + Vector2(5, 0) * scale_value, Color(1.0, 0.98, 0.84, alpha), 2.0)
    elif piece.upgrade == "armor" and piece.armor > 0:
        # Small pale-blue SHIELD rather than the old circular aura.
        var shield_center := center + Vector2(23, -18) * scale_value
        var shield := PackedVector2Array([
            shield_center + Vector2(-10, -11) * scale_value,
            shield_center + Vector2(10, -11) * scale_value,
            shield_center + Vector2(9, 3) * scale_value,
            shield_center + Vector2(0, 13) * scale_value,
            shield_center + Vector2(-9, 3) * scale_value
        ])
        draw_colored_polygon(shield, Color(0.40, 0.67, 0.88, 0.90 * alpha))
        for j in range(shield.size()):
            draw_line(shield[j], shield[(j + 1) % shield.size()], Color(0.81, 0.93, 1.0, alpha), 2.0)
        draw_line(shield_center + Vector2(-5, -3) * scale_value, shield_center + Vector2(0, 3) * scale_value, Color(0.92, 0.97, 1.0, alpha), 2.0)
        draw_line(shield_center + Vector2(0, 3) * scale_value, shield_center + Vector2(6, -5) * scale_value, Color(0.92, 0.97, 1.0, alpha), 2.0)

# Show attack markers only while the player has actively armed the Bishop's
# one-use sniper skill. The targets are computed by the same validator used to
# execute the ability, so the UI cannot advertise an illegal shot.
func _active_sniper_targets() -> Array[Vector2i]:
    var empty: Array[Vector2i] = []
    if game == null or game.phase != "battle" or game.skill_mode != "snipe":
        return empty
    if not MoveValidator.inside(game.selected):
        return empty
    var bishop: ChessPiece = MoveValidator.piece_at(game.board, game.selected)
    if bishop == null or bishop.side != ChessPiece.Side.WHITE or bishop.kind != ChessPiece.Kind.BISHOP:
        return empty
    if bishop.upgrade != "snipe" or bishop.skill_uses >= 2:
        return empty
    return MoveValidator.bishop_snipe_targets(game.board, game.selected)

func _draw_sniper_reticle(center: Vector2) -> void:
    # A translucent red center lets the piece art remain recognizable.
    var outer := Color(0.18, 0.02, 0.03, 0.55)
    var red := Color(1.0, 0.17, 0.19, 0.97)
    var bright := Color(1.0, 0.64, 0.54, 0.96)
    draw_circle(center, 28.0, Color(0.75, 0.06, 0.10, 0.16))
    draw_arc(center, 25.0, 0, TAU, 48, outer, 7.0)
    draw_arc(center, 25.0, 0, TAU, 48, red, 3.5)
    draw_arc(center, 15.0, 0, TAU, 40, bright, 2.2)
    # Four sight marks and a tiny central dot, painted over the enemy sprite.
    for direction in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
        draw_line(center + direction * 19.0, center + direction * 33.0, outer, 5.0)
        draw_line(center + direction * 19.0, center + direction * 33.0, red, 2.8)
    draw_circle(center, 3.4, outer)
    draw_circle(center, 1.8, bright)

func _draw_special_fx() -> void:
    if fx_kind == "" or not MoveValidator.inside(fx_square):
        return
    var center := _piece_center(fx_square)
    var fade := 1.0 - fx_progress
    if fx_kind == "guardian":
        var shield := PackedVector2Array([
            center + Vector2(-25, -30), center + Vector2(25, -30),
            center + Vector2(22, 10), center + Vector2(0, 34), center + Vector2(-22, 10)
        ])
        draw_colored_polygon(shield, Color(0.31, 0.52, 0.67, fade * 0.7))
        for i in range(shield.size()):
            draw_line(shield[i], shield[(i + 1) % shield.size()], Color(1.0, 0.81, 0.37, fade), 3.0)
        if fx_progress > 0.26:
            var crack := clampf((fx_progress - 0.26) * 2.0, 0.0, 1.0)
            draw_line(center + Vector2(-4, -28), center + Vector2(7, -8), Color(0.08, 0.1, 0.17, fade), 2.0 + crack)
            draw_line(center + Vector2(7, -8), center + Vector2(-7, 5), Color(0.08, 0.1, 0.17, fade), 2.0 + crack)
            draw_line(center + Vector2(-7, 5), center + Vector2(10, 23), Color(0.08, 0.1, 0.17, fade), 2.0 + crack)
        draw_arc(center, 38.0 + fx_progress * 22.0, 0.0, TAU, 36, Color(1, 0.73, 0.31, fade * 0.8), 3.0)
    elif fx_kind == "meteor_impact":
        # A weighty three-stage impact: descending bolide, expanding explosion,
        # then a fading crater.  All art is drawn above the chess pieces.
        if fx_progress < 0.34:
            var drop_t: float = fx_progress / 0.34
            var falling_y: float = center.y - 235.0 * pow(1.0 - drop_t, 2.0)
            var flying_size := Vector2(126.0, 140.0)
            draw_texture_rect(METEOR_FALLING, Rect2(Vector2(center.x - 63.0, falling_y - 72.0), flying_size), false, Color(1.0, 1.0, 1.0, 0.95))
            draw_circle(center, 19.0 + drop_t * 31.0, Color(0.72, 0.32, 1.0, 0.14 + drop_t * 0.22))
        elif fx_progress < 0.84:
            var blast_t: float = (fx_progress - 0.34) / 0.50
            var blast_size: float = 160.0 + 155.0 * blast_t
            var blast_alpha: float = 1.0 - blast_t * 0.72
            var glow: Color = Color(0.72, 0.42, 1.0, blast_alpha * 0.5)
            draw_circle(center, 25.0 + blast_t * 94.0, glow)
            draw_texture_rect(METEOR_IMPACT, Rect2(center - Vector2.ONE * blast_size * 0.5, Vector2.ONE * blast_size), false, Color(1.0, 1.0, 1.0, blast_alpha))
            draw_arc(center, 24.0 + blast_t * 129.0, 0.0, TAU, 72, Color(0.97, 0.70, 1.0, blast_alpha), 6.5 - blast_t * 3.0)
            for j in range(12):
                var angle: float = TAU * float(j) / 12.0 + 0.16
                var direction := Vector2(cos(angle), sin(angle))
                var distance: float = 35.0 + blast_t * 110.0
                draw_line(center + direction * (distance - 18.0), center + direction * (distance + 13.0), Color(1.0, 0.61, 0.27, blast_alpha), 3.0)
        else:
            var crater_t: float = (fx_progress - 0.84) / 0.16
            var crater_size := 186.0
            draw_texture_rect(METEOR_CRATER, Rect2(center - Vector2.ONE * crater_size * 0.5, Vector2.ONE * crater_size), false, Color(1.0, 1.0, 1.0, 1.0 - crater_t))
    elif fx_kind == "boss_substitute":
        draw_arc(center, 20.0 + 43.0 * fx_progress, 0.0, TAU, 48, Color(0.9, 0.15, 0.2, fade), 5.0)
        draw_circle(center, 15.0 * (1.0 - fx_progress), Color(1.0, 0.45, 0.15, fade * 0.45))
    elif fx_kind == "boss_resurrect":
        draw_arc(center, 19.0 + 49.0 * fx_progress, 0.0, TAU, 48, Color(0.75, 0.4, 0.94, fade), 4.0)
    elif fx_kind == "knight_eye":
        var eye := center + Vector2(0, -10)
        draw_circle(eye + Vector2(-7, 0), 4.5 + 3.0 * fx_progress, Color(1.0, 0.12, 0.13, fade))
        draw_circle(eye + Vector2(7, 0), 4.5 + 3.0 * fx_progress, Color(1.0, 0.12, 0.13, fade))
        draw_arc(center, 27.0 + 12.0 * fx_progress, 0.0, TAU, 32, Color(0.94, 0.1, 0.16, fade), 2.0)

func _draw() -> void:
    if game == null:
        return
    # Medieval carved-stone frame with aged brass inlay.
    draw_rect(Rect2(Vector2(0, 0), Vector2.ONE * (BOARD_SIZE + MARGIN * 2.0)), Color("171c20"))
    draw_rect(Rect2(Vector2(MARGIN - 12, MARGIN - 12), Vector2.ONE * (BOARD_SIZE + 24)), Color("4d3b2b"))
    draw_rect(Rect2(Vector2(MARGIN - 9, MARGIN - 9), Vector2.ONE * (BOARD_SIZE + 18)), GOLD.darkened(0.23), false, 2.0)
    draw_rect(Rect2(Vector2(MARGIN - 5, MARGIN - 5), Vector2.ONE * (BOARD_SIZE + 10)), Color("171e22"))
    for corner in [Vector2(MARGIN - 8, MARGIN - 8), Vector2(MARGIN + BOARD_SIZE + 8, MARGIN - 8), Vector2(MARGIN - 8, MARGIN + BOARD_SIZE + 8), Vector2(MARGIN + BOARD_SIZE + 8, MARGIN + BOARD_SIZE + 8)]:
        draw_circle(corner, 4.0, Color("e4c17b"))
        draw_circle(corner, 1.6, Color("4e2f1b"))
    for y in range(8):
        for x in range(8):
            var sq := Vector2i(x, y)
            var rect := Rect2(Vector2(MARGIN, MARGIN) + Vector2(x, y) * TILE, Vector2.ONE * TILE)
            var base: Color = LIGHT if (x + y) % 2 == 0 else DARK
            draw_rect(rect, base)
            # Subtle stone grain, bevels and mortar lines. Keep pieces readable.
            draw_line(rect.position + Vector2(2, 2), rect.position + Vector2(TILE - 3, 2), base.lightened(0.105), 1.0)
            draw_line(rect.position + Vector2(2, 2), rect.position + Vector2(2, TILE - 3), base.lightened(0.075), 1.0)
            draw_line(rect.position + Vector2(2, TILE - 2), rect.position + Vector2(TILE - 2, TILE - 2), base.darkened(0.19), 1.0)
            draw_line(rect.position + Vector2(TILE - 2, 2), rect.position + Vector2(TILE - 2, TILE - 2), base.darkened(0.16), 1.0)
            if (x * 13 + y * 7) % 4 == 0:
                draw_line(rect.position + Vector2(13, 17), rect.position + Vector2(27, 17), Color(0.15, 0.13, 0.11, 0.095), 1.0)
            if (x + y) % 2 == 0:
                draw_circle(rect.position + Vector2(8, 8), 1.4, Color(0.38, 0.29, 0.16, 0.26))
            _draw_event_tile(sq, rect)
            if sq == last_from or sq == last_to:
                draw_rect(rect, Color(0.84, 0.67, 0.38, 0.19))
            if sq in game.placement_squares:
                draw_rect(rect.grow(-4), Color("65bba5"), false, 3)
            if sq == game.selected:
                draw_rect(rect.grow(-3), GOLD, false, 4)
            if sq in game.possible_moves:
                var victim := MoveValidator.piece_at(game.board, sq)
                if victim != null:
                    draw_arc(rect.get_center(), 28, 0, TAU, 40, RED, 4)
                else:
                    draw_circle(rect.get_center(), 10, Color(0.85, 0.67, 0.38, 0.68))
            var piece := MoveValidator.piece_at(game.board, sq)
            if piece != null and not (animating and sq == animation_to and piece == animation_piece):
                _draw_piece(piece, rect.get_center())
    if animating and animation_piece != null:
        if animation_capture != null:
            var fade := maxf(0.0, 1.0 - animation_progress * 2.5)
            if fade > 0.0:
                _draw_piece(animation_capture, _piece_center(animation_to), maxf(0.25, 1.0 - animation_progress), fade)
        var pos := _piece_center(animation_from).lerp(_piece_center(animation_to), animation_progress)
        _draw_piece(animation_piece, pos, 1.0 + 0.07 * sin(animation_progress * PI))
        if capture_flash > 0.0:
            draw_arc(_piece_center(animation_to), 31 + (1.0 - capture_flash) * 16.0, 0, TAU, 48, Color(0.93, 0.26, 0.33, capture_flash), 4)
    _draw_bounty_marks()
    # Draw reticles above chess sprites, never underneath them. Both selection
    # changes and cancel_skill() emit state_changed, which clears these markers.
    for sniper_square in _active_sniper_targets():
        _draw_sniper_reticle(_piece_center(sniper_square))
    _draw_special_fx()
    # Thin ornamental perimeter, always above board highlights.
    draw_rect(Rect2(Vector2(MARGIN, MARGIN), Vector2.ONE * BOARD_SIZE), Color("8b6a3c"), false, 2.0)
    for x in range(8):
        var letter := "ABCDEFGH"[x]
        draw_string(chess_font, Vector2(MARGIN + x * TILE + 30, 23), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, GOLD)
        draw_string(chess_font, Vector2(MARGIN + x * TILE + 30, MARGIN + BOARD_SIZE + 23), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, GOLD)
    for y in range(8):
        var number := str(8 - y)
        draw_string(chess_font, Vector2(8, MARGIN + y * TILE + 44), number, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, GOLD)
        draw_string(chess_font, Vector2(MARGIN + BOARD_SIZE + 10, MARGIN + y * TILE + 44), number, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, GOLD)

func _draw_event_tile(sq: Vector2i, rect: Rect2) -> void:
    if game == null or game.events == null:
        return
    var event_name: String = game.events.kind
    if event_name == "flood" and sq.y in [3, 4]:
        # One shared 8x2 artwork sampled as 16 tile-sized regions. This keeps
        # the flow continuous with no seams, while preserving all per-square
        # move/capture outlines and drawing pieces ABOVE the water.
        var region := Rect2(Vector2(float(sq.x) * 256.0, float(sq.y - 3) * 256.0), Vector2(256.0, 256.0))
        draw_texture_rect_region(RIVER_FANTASY, rect, region, Color(1.0, 1.0, 1.0, 0.97))
        # Fine translucent border makes the river obey the chessboard grid.
        draw_rect(rect.grow(-0.6), Color(0.71, 0.79, 0.83, 0.17), false, 0.7)
    elif event_name == "volcano" and game.events.lava_cells.has(sq):
        # Stone crust and incandescent cracks: one square of the reference texture
        # per occupied lava tile, so the piece art remains readable above it.
        draw_texture_rect(MAGMA_STONE, rect.grow(-1.0), false, Color(1.0, 0.94, 0.89, 0.96))
        draw_rect(rect.grow(-2), Color(1.0, 0.46, 0.08, 0.80), false, 1.8)
    elif event_name == "meteor" and sq in game.events.meteor_tiles():
        draw_rect(rect, Color(0.51, 0.15, 0.75, 0.15))
        draw_rect(rect.grow(-3), Color(0.76, 0.47, 1.0, 0.96), false, 3.4)
        if sq == game.events.meteor_center:
            var rune_size := Vector2(66, 66)
            draw_texture_rect(METEOR_RUNE, Rect2(rect.get_center() - rune_size * 0.5, rune_size), false, Color(1.0, 1.0, 1.0, 0.97))
            var comet_size := Vector2(46, 48)
            draw_texture_rect(METEOR_FALLING, Rect2(rect.get_center() - comet_size * 0.5, comet_size), false, Color(1.0, 1.0, 1.0, 0.94))

func _draw_bounty_marks() -> void:
    if game == null or game.events == null or game.events.kind != "bounty":
        return
    for sq in game.board.keys():
        var piece: ChessPiece = game.board[sq]
        if not game.events.is_wanted(piece):
            continue
        var center := _piece_center(sq)
        draw_arc(center, 27, 0, TAU, 36, Color(0.99, 0.11, 0.17, 0.96), 3)
        for direction in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
            draw_line(center + direction * 20, center + direction * 31, Color(1.0, 0.15, 0.18, 0.96), 3)
        draw_circle(center + Vector2(22, -22), 11, Color(0.25, 0.10, 0.05, 0.92))
        draw_string(chess_font, center + Vector2(16, -16), "$", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(1.0, 0.80, 0.28))

func _gui_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT] and event.pressed:
        var square := Vector2i(int(floor((event.position.x - MARGIN) / TILE)), int(floor((event.position.y - MARGIN) / TILE)))
        if MoveValidator.inside(square):
            if event.button_index == MOUSE_BUTTON_RIGHT:
                square_right_clicked.emit(square)
            else:
                square_clicked.emit(square)
            accept_event()
