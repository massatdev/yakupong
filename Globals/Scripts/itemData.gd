class_name ItemData
extends Resource

enum ItemType { CONSUMABLE, PERMANENT }

@export var id: String
@export var displayName: String
@export var type: ItemType
@export var price: int
@export var icon: Texture2D
@export_multiline var description: String
@export var effect: ItemEffect
@export var durationDays: int = 1
@export var maxCharges: int = 0
@export var refillsItemId: String = ""   # kalau diisi, item ini ngisi ulang item permanen dengan ID itu
