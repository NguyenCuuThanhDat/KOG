class_name UpgradeIcons
extends RefCounted

# UI-only mapping. Branch IDs and gameplay rules are intentionally unchanged.
const ICONS := {
    "guardian": preload("res://assets/upgrades/icons/guardian.png"),
    "spear": preload("res://assets/upgrades/icons/spear.png"),
    "trample": preload("res://assets/upgrades/icons/trample.png"),
    "knight_extra": preload("res://assets/upgrades/icons/knight_extra.png"),
    "armor": preload("res://assets/upgrades/icons/armor.png"),
    "pierce": preload("res://assets/upgrades/icons/pierce.png"),
    "snipe": preload("res://assets/upgrades/icons/snipe.png"),
    "short_queen": preload("res://assets/upgrades/icons/short_queen.png"),
    "swap": preload("res://assets/upgrades/icons/swap.png"),
    "queen_knight": preload("res://assets/upgrades/icons/queen_knight.png")
}

static func get_icon(branch: String) -> Texture2D:
    return ICONS.get(branch, null)
