class_name KOGTutorialBoard
extends Control

signal cell_pressed(cell: Vector2i)

const CELL: float = 68.0
const OFFSET: float = 30.0
const BOARD_WIDTH: float = CELL * 8.0
const LIGHT := Color("a79b85")
const DARK := Color("444b4b")
const GOLD := Color("c9a15e")
const PIECES := {
    "P": preload("res://assets/pieces/white_pawn.png"),
    "N": preload("res://assets/pieces/white_knight.png"),
    "B": preload("res://assets/pieces/white_bishop.png"),
    "R": preload("res://assets/pieces/white_rook.png"),
    "Q": preload("res://assets/pieces/white_queen.png"),
    "K": preload("res://assets/pieces/white_king.png"),
    "p": preload("res://assets/pieces/black_pawn.png"),
    "n": preload("res://assets/pieces/black_knight.png"),
    "b": preload("res://assets/pieces/black_bishop.png"),
    "r": preload("res://assets/pieces/black_rook.png"),
    "q": preload("res://assets/pieces/black_queen.png"),
    "k": preload("res://assets/pieces/black_king.png"),
    "S": preload("res://assets/pieces/white_pawn.png")
}
var pieces: Dictionary = {}
var selected: Vector2i = Vector2i(-1, -1)
var hints: Array[Vector2i] = []
var focus: Vector2i = Vector2i(-1, -1)
var font: Font

func _ready() -> void:
    custom_minimum_size = Vector2(604, 604)
    font = SystemFont.new()
    font.font_names = PackedStringArray(["Noto Sans", "DejaVu Sans", "Segoe UI"])
    mouse_filter = Control.MOUSE_FILTER_STOP

func _gui_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        var pos: Vector2 = event.position - Vector2(OFFSET, OFFSET)
        var cell: Vector2i = Vector2i(floori(pos.x / CELL), floori(pos.y / CELL))
        if cell.x >= 0 and cell.x < 8 and cell.y >= 0 and cell.y < 8:
            cell_pressed.emit(cell)
            accept_event()

func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO, Vector2(604, 604)), Color("151b20"))
    draw_rect(Rect2(OFFSET - 8, OFFSET - 8, BOARD_WIDTH + 16, BOARD_WIDTH + 16), Color("5f4830"))
    draw_rect(Rect2(OFFSET - 5, OFFSET - 5, BOARD_WIDTH + 10, BOARD_WIDTH + 10), GOLD, false, 2.0)
    for y in range(8):
        for x in range(8):
            var cell: Vector2i = Vector2i(x, y)
            var rect := Rect2(OFFSET + x * CELL, OFFSET + y * CELL, CELL, CELL)
            draw_rect(rect, LIGHT if (x+y) % 2 == 0 else DARK)
            if cell == focus:
                draw_rect(rect.grow(-3), Color("d9ac62", 0.32))
            if cell == selected:
                draw_rect(rect.grow(-3), Color("eec36e", 0.45))
            if cell in hints:
                draw_circle(rect.get_center(), 11, Color("78c8a2", 0.8))
            if pieces.has(cell):
                var symbol: String = String(pieces[cell])
                if PIECES.has(symbol):
                    var art: Texture2D = PIECES[symbol]
                    draw_texture_rect(art, rect.grow(-5), false)
                    if symbol == "S":
                        draw_arc(rect.get_center(), 25, 0, TAU, 24, GOLD, 2.0)
    for i in range(8):
        var letter: String = "ABCDEFGH".substr(i, 1)
        draw_string(font, Vector2(OFFSET + i * CELL + 27, 19), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, GOLD)
        draw_string(font, Vector2(OFFSET + i * CELL + 27, 592), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, GOLD)
        var number := str(8 - i)
        draw_string(font, Vector2(8, OFFSET + i * CELL + 39), number, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, GOLD)
        draw_string(font, Vector2(582, OFFSET + i * CELL + 39), number, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, GOLD)
