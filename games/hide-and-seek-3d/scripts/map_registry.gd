extends RefCounted
class_name OtkatMapRegistry
## Three playable atmospheric variants of the first abandoned-mall layout.

const MAPS := [
	{"id":"mall_abandoned","name":"Заброшенный ТЦ","description":"Базовая карта: холодный свет, пыль, закрытые магазины и северный выход.","lighting":"standard"},
	{"id":"mall_blackout","name":"ТЦ: отключение света","description":"Аварийное освещение, тёмные углы и ограниченная видимость.","lighting":"blackout"},
	{"id":"mall_neon","name":"ТЦ: неоновая ночь","description":"Цветные вывески и холодные неоновые акценты в пустом атриуме.","lighting":"neon"}
]

static func has_map(map_id: String) -> bool:
	for map_data in MAPS:
		if str(map_data.id) == map_id:
			return true
	return false

static func get_maps() -> Array:
	return MAPS.duplicate(true)

static func get_map(map_id: String) -> Dictionary:
	for map_data in MAPS:
		if str(map_data.id) == map_id:
			return map_data.duplicate(true)
	return MAPS[0].duplicate(true)

static func next_map(map_id: String) -> String:
	for i in range(MAPS.size()):
		if str(MAPS[i].id) == map_id:
			return str(MAPS[(i + 1) % MAPS.size()].id)
	return str(MAPS[0].id)
