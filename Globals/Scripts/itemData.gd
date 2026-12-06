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
@export var creditMult: float = 1.0
@export var stressMult: float = 1.0
@export var instantCreditMult: float = 1.0
@export var rollsD20: bool = false
@export var creditMultAfterYakuza: float = 1.0
@export var timeScale: float = 1.0
@export var shopDiscountMult: float = 1.0
@export var discountAllItems: bool = false
@export var useSound: String = ""
