class_name InventoryUI
extends Control

#PARAMS
@export var inventory_slot_scene:PackedScene
@export var min_slots: int = 10

@export_group("Inventory Positions")
@export var max_rows:int = 3
@export var horizontal = true
@export var max_columns:int = 2

@export_group("Nodes")
@export var inventory:Inventory
@export var slots:Array[CardSlot]
@export var grid_container:GridContainer
@export var scroll_container:ScrollContainer
@export var bg:TextureRect
@export var bg2:SpriteAnimator
@export var bg3:SpriteAnimator
@export var bg4:SpriteAnimator
@export_subgroup("Sorting")
@export var sort_menu:SpriteAnimator
@export var big_sort_menu:SpriteAnimator
@export var toggle_sort_menu_button:ButtonUI
@export var tags_dropdown:ScrollContainer
@export var tags_dropdown2:ScrollContainer
@export var country_dropdown:ScrollContainer
@export var country_dropdown2:ScrollContainer
@export var search_box:TextEdit
@export var search_box2:TextEdit
@export_subgroup("Filter Buttons")
@export var tags_button_dairy:ButtonUI
@export var tags_button_drink:ButtonUI
@export var tags_button_egg:ButtonUI
@export var tags_button_ferment:ButtonUI
@export var tags_button_fish:ButtonUI
@export var tags_button_fruit:ButtonUI
@export var tags_button_grains:ButtonUI
@export var tags_button_leaf:ButtonUI
@export var tags_button_meat:ButtonUI
@export var tags_button_monster:ButtonUI
@export var tags_button_oil:ButtonUI
@export var tags_button_pastry:ButtonUI
@export var tags_button_spice:ButtonUI
@export var tags_button_sweets:ButtonUI
@export var tags_button_vegetable:ButtonUI
@export var tags_button_leftovers:ButtonUI
#Top Buttons
@export var tags_button_dairy2:ButtonUI
@export var tags_button_drink2:ButtonUI
@export var tags_button_egg2:ButtonUI
@export var tags_button_ferment2:ButtonUI
@export var tags_button_fish2:ButtonUI
@export var tags_button_fruit2:ButtonUI
@export var tags_button_grains2:ButtonUI
@export var tags_button_leaf2:ButtonUI
@export var tags_button_meat2:ButtonUI
@export var tags_button_monster2:ButtonUI
@export var tags_button_oil2:ButtonUI
@export var tags_button_pastry2:ButtonUI
@export var tags_button_spice2:ButtonUI
@export var tags_button_sweets2:ButtonUI
@export var tags_button_vegetable2:ButtonUI
@export var tags_button_leftovers2:ButtonUI
#Country
@export var country_button_medi:ButtonUI
@export var country_button_nord:ButtonUI
@export var country_button_meso:ButtonUI
@export var country_button_asia:ButtonUI
@export var country_button_medi2:ButtonUI
@export var country_button_nord2:ButtonUI
@export var country_button_meso2:ButtonUI
@export var country_button_asia2:ButtonUI

#CACHED COMPS
var event_manager
var large_view

#STATE
var data_bk
var large_view_active = false
var negative_slots:Array[CardSlot]
var is_open = false
var is_big = false
var sort_menu_open = false

#Sorting
var tags_dropdown_open = false
var tag_filter_active:Array[GlobalEnums.Tags] = []
var country_dropdown_open = false
var country_filter_active:Array[GlobalEnums.Country] = []

func init_ui():
	large_view = get_tree().get_first_node_in_group("card_large_view")
	event_manager = get_tree().get_first_node_in_group("event_manager")
	for i in slots:
		init_slot(i)
	await get_tree().process_frame
	#Connect Buttons
	if tags_dropdown != null:
		search_box.text_changed.connect(apply_search_filter)
		search_box2.text_changed.connect(apply_search_filter)
		toggle_sort_menu_button.left_clicked.connect(toggle_sort_menu)
		
		tags_button_dairy.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.DAIRY))
		tags_button_drink.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.DRINK))
		tags_button_egg.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.EGG))
		tags_button_ferment.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.FERMENT))
		tags_button_fish.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.FISH))
		tags_button_fruit.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.FRUIT))
		tags_button_grains.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.GRAINS))
		tags_button_leaf.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.LEAF))
		tags_button_meat.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.MEAT))
		tags_button_monster.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.MONSTER))
		tags_button_oil.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.OIL))
		tags_button_pastry.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.PASTRY))
		tags_button_spice.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.SPICE))
		tags_button_sweets.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.SWEETS))
		tags_button_vegetable.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.VEGETABLE))
		tags_button_leftovers.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.LEFTOVERS))
		
		tags_button_dairy2.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.DAIRY))
		tags_button_drink2.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.DRINK))
		tags_button_egg2.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.EGG))
		tags_button_ferment2.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.FERMENT))
		tags_button_fish2.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.FISH))
		tags_button_fruit2.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.FRUIT))
		tags_button_grains2.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.GRAINS))
		tags_button_leaf2.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.LEAF))
		tags_button_meat2.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.MEAT))
		tags_button_monster2.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.MONSTER))
		tags_button_oil2.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.OIL))
		tags_button_pastry2.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.PASTRY))
		tags_button_spice2.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.SPICE))
		tags_button_sweets2.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.SWEETS))
		tags_button_vegetable2.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.VEGETABLE))
		tags_button_leftovers2.left_clicked.connect(_on_tags_filter_left_clicked.bind(GlobalEnums.Tags.LEFTOVERS))
		
		country_button_asia.left_clicked.connect(_on_countries_filter_left_clicked.bind(GlobalEnums.Country.ASIAN))
		country_button_asia2.left_clicked.connect(_on_countries_filter_left_clicked.bind(GlobalEnums.Country.ASIAN))
		country_button_medi.left_clicked.connect(_on_countries_filter_left_clicked.bind(GlobalEnums.Country.MEDITERRANEAN))
		country_button_medi2.left_clicked.connect(_on_countries_filter_left_clicked.bind(GlobalEnums.Country.MEDITERRANEAN))
		country_button_meso.left_clicked.connect(_on_countries_filter_left_clicked.bind(GlobalEnums.Country.JUNGLE))
		country_button_meso2.left_clicked.connect(_on_countries_filter_left_clicked.bind(GlobalEnums.Country.JUNGLE))
		country_button_nord.left_clicked.connect(_on_countries_filter_left_clicked.bind(GlobalEnums.Country.NORDIC))
		country_button_nord2.left_clicked.connect(_on_countries_filter_left_clicked.bind(GlobalEnums.Country.NORDIC))
func adjust_grid_columns():
	if (!is_big):
		var grid_container_active_children:int = 0
		for i in grid_container.get_children():
			if i.visible:
				grid_container_active_children += 1
		var new_columns = ceili(float(grid_container_active_children)/float(max_rows))
		if new_columns <= 0:
			new_columns = 1
		grid_container.columns = new_columns
	else:
		grid_container.columns = max_columns

#Drag and drop not outside window
func _notification(what: int) -> void:
	if what == Node.NOTIFICATION_DRAG_BEGIN:
		data_bk = get_viewport().gui_get_drag_data()
	if what == Node.NOTIFICATION_DRAG_END:
		if not is_drag_successful():
			if data_bk:
				data_bk.item_visual.show()
				data_bk = null

func open():
	scroll_container.visible = true
	is_open = true
	large_view.reset_large_view()
	update_slots()
	if bg:
		bg.visible = true

func close():
	large_view.reset_large_view()
	scroll_container.visible = false
	is_open = false
	if bg:
		bg.visible = false

func toggle_big():
	if is_big:
		#Send signal to enable other buttons again
		event_manager.big_inventory_toggle(false)
		is_big = false
		bg2.move_to_start_position(1)
		bg3.move_to_start_position(1)
		bg4.move_to_start_position(1)
		scroll_container.position = Vector2(0,776.0)
		scroll_container.custom_maximum_size = Vector2(1920, 280)
		scroll_container.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		min_slots = 8
		
		toggle_big_sort_menu(false)
	else:
		#Send signal to disable other buttons
		event_manager.big_inventory_toggle(true)
		is_big = true
		bg2.start_moving_to_destination(Vector2(0, -224), 0.77)
		bg3.start_moving_to_destination(Vector2(0, -448), 0.77)
		bg4.start_moving_to_destination(Vector2(0, -672), 0.77)
		scroll_container.position = Vector2(0,104.0)
		scroll_container.custom_maximum_size = Vector2(1920, 952)
		scroll_container.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		min_slots = 32
		
		#Hide side sort
		if sort_menu_open:
			sort_menu.move_to_start_position(0.5)
			clear_filter()
			sort_menu_open = false
		toggle_big_sort_menu(true)
	update_slots()

func toggle_big_sort_menu(value):
	if !value:
		big_sort_menu.move_to_start_position(0.5)
		if tags_dropdown_open:
			toggle_tags_dropdown(false)
		clear_filter()
		sort_menu.show()
	else:
		sort_menu.hide()
		big_sort_menu.start_moving_to_destination(Vector2(312,-440), 0.5)

func toggle_sort_menu():
	if sort_menu_open:
		sort_menu.move_to_start_position(0.5)
		if tags_dropdown_open:
			toggle_tags_dropdown(false)
		clear_filter()
		sort_menu_open = false
	else:
		sort_menu.start_moving_to_destination(Vector2(1800,696), 0.5)
		sort_menu_open = true

#region Sorting // Filtering
func get_slots_cards_list() -> Array[Card]:
	var card_order:Array[Card] = []
	for slot in slots:
		if slot.card != null:
			card_order.append(slot.card)
	return card_order
func update_slots_order():
	var slot_order: Array[Card] = get_slots_cards_list()
	# Reorder current_cards to match the visual slot order
	# Only if the slot order differs from current_cards
	if slot_order.size() > 0 and slot_order.size() == inventory.current_cards.size():
		var needs_reorder = false
		for i in range(slot_order.size()):
			if slot_order[i] != inventory.current_cards[i]:
				needs_reorder = true
				break
		if needs_reorder:
			inventory.current_cards = slot_order
#region Sorts
func sort_inventory_alphabetically():
	inventory.current_cards.sort_custom(sort_by_name)
	update_slots()
func sort_inventory_by_rarity():
	inventory.current_cards.sort_custom(sort_by_rarity)
	update_slots()
func sort_inventory_by_uses():
	inventory.current_cards.sort_custom(sort_by_uses)
	update_slots()
func sort_inventory_by_flavour(flavour:GlobalEnums.Flavour):
	inventory.current_cards.sort_custom(sort_by_flavour.bind(flavour))
	update_slots()
func sort_inventory_by_nutrition():
	inventory.current_cards.sort_custom(sort_by_nutrition)
	update_slots()

func sort_by_rarity(a,b):
	if not a or not b:
		return false
	if not a.committed_stats or not b.committed_stats:
		return false
	if a.committed_stats.rarity < b.committed_stats.rarity:
		return false
	if a.committed_stats.rarity > b.committed_stats.rarity:
		return true
	return sort_by_uses(a,b)

func sort_by_uses(a,b):
	if not a or not b:
		return false
	if not a.committed_stats or not b.committed_stats:
		return false
	if a.committed_stats.uses < b.committed_stats.uses:
		return false
	if a.committed_stats.uses > b.committed_stats.uses:
		return true
	return sort_by_name(a,b)

func sort_by_name(a, b): 
	if not a or not b:
		return false
	if not a.committed_stats or not b.committed_stats:
		return false
	var cmp:int = a.committed_stats.name.naturalnocasecmp_to(b.committed_stats.name)
	if cmp != 0:
		return cmp < 0
	return a.committed_stats.uses > b.committed_stats.uses


func sort_by_flavour(a,b, flavour:GlobalEnums.Flavour):
	if not a or not b:
		return false
	if not a.committed_stats or not b.committed_stats:
		return false
	if a.committed_stats.flavours[flavour] < b.committed_stats.flavours[flavour]:
		return false
	if a.committed_stats.flavours[flavour] > b.committed_stats.flavours[flavour]:
		return true
	return sort_by_rarity(a,b)

func sort_by_nutrition(a,b):
	if not a or not b:
		return false
	if not a.committed_stats or not b.committed_stats:
		return false
	if a.committed_stats.nutrition < b.committed_stats.nutrition:
		return false
	if a.committed_stats.nutrition > b.committed_stats.nutrition:
		return true
	return sort_by_rarity(a,b)

func sort_by_tag(a,b, tag:GlobalEnums.Tags):
	if not a or not b:
		return false
	if not a.committed_stats or not b.committed_stats:
		return false
	if a.committed_stats.tags.has(tag) and !b.committed_stats.tags.has(tag):
		return true
	if !a.committed_stats.tags.has(tag):
		return false
	return sort_by_uses(a,b)

func sort_by_country(a,b, country:GlobalEnums.Country):
	if not a or not b:
		return false
	if not a.committed_stats or not b.committed_stats:
		return false
	if a.committed_stats.country.has(country) and !b.committed_stats.country.has(country):
		return true
	if !a.committed_stats.country.has(country):
		return false
	return sort_by_uses(a,b)

func sort_by_search(a,b,search:String):
	#Sort by name and then description (prefering name)
	if not a or not b:
		return false
	if not a.committed_stats or not b.committed_stats:
		return false
	#Sort by names
	if a.committed_stats.name.containsn(search) and !b.committed_stats.name.containsn(search):
		return true
	if a.committed_stats.name.containsn(search) and b.committed_stats.name.containsn(search):
		return sort_by_name(a,b)
	if !a.committed_stats.name.containsn(search) and b.committed_stats.name.containsn(search):
		return false
	#Sort by Description
	if a.committed_stats.description.containsn(search) and b.committed_stats.description.containsn(search):
		return sort_by_name(a,b)
	if a.committed_stats.description.containsn(search) and !b.committed_stats.description.containsn(search):
		return true
	if !a.committed_stats.description.containsn(search) and b.committed_stats.description.containsn(search):
		return false
	return sort_by_name(a,b)
#endregion
#region Dropdown
func toggle_tags_dropdown(value):
	if value:
		if is_big:
			tags_dropdown2.show()
		else:
			tags_dropdown.show()
	else:
		tags_dropdown2.hide()
		tags_dropdown.hide()
func toggle_countries_dropdown(value):
	if value:
		if is_big:
			country_dropdown2.show()
		else:
			country_dropdown.show()
	else:
		country_dropdown2.hide()
		country_dropdown.hide()

#endregion
#region Filter
func clear_filter():
	tag_filter_active.clear()
	for slot in slots:
		slot.toggle_icon_bg_negative(false)

func apply_tag_filter(tag:GlobalEnums.Tags):
	search_box.text = ""
	search_box2.text = ""
	clear_filter()
	inventory.current_cards.sort_custom(sort_by_tag.bind(tag))
	tag_filter_active.append(tag)
	update_slots()
	for slot in slots:
		if not slot.card.committed_stats.tags.has(tag):
			slot.toggle_icon_bg_negative(true)

func apply_country_filter(country:GlobalEnums.Country):
	search_box.text = ""
	search_box2.text = ""
	clear_filter()
	inventory.current_cards.sort_custom(sort_by_country.bind(country))
	country_filter_active.append(country)
	update_slots()
	for slot in slots:
		if not slot.card.committed_stats.country.has(country):
			slot.toggle_icon_bg_negative(true)

func apply_search_filter():
	var search:String = ""
	if search_box.text != "":
		search = search_box.text
	else:
		search = search_box2.text
	if search == "":
		clear_filter()
		return
	clear_filter()
	inventory.current_cards.sort_custom(sort_by_search.bind(search))
	update_slots()
	for slot in slots:
		if not slot.card.committed_stats.name.containsn(search) and not slot.card.committed_stats.description.containsn(search):
			slot.toggle_icon_bg_negative(true)
#endregion

#endregion

#region Slots
func init_slot(slot):
	slot.init_slot(self)
	slot.large_view_clicked.connect(large_view.button_pressed)
	slot.dragged.connect(card_dragged)
	slot.stop_drag.connect(card_drag_ended)
	slot.button_mouse_entered.connect(large_view.on_start_hover)
	slot.button_mouse_exited.connect(large_view.on_stop_hover)
func add_slot():
	var temp = inventory_slot_scene.instantiate()
	grid_container.add_child(temp)
	slots.append(temp)
	init_slot(temp)

func remove_slots(amount):
	var i = 0
	while i < amount:
		i += 1
		slots.back().queue_free()
		slots.remove_at(-1)

func update_slots():
	#check slot amount
	var slots_to_remove = 0
	while inventory.current_cards.size() > slots.size():
		add_slot()
	for i in range(slots.size()):
		#update slots with items
		if (inventory.current_cards.size() > i):
			slots[i].update(inventory.current_cards[i])
		else:
			if i > min_slots - 1:
				slots_to_remove += 1
			else:
				slots[i].update(null)
		slots[i].showcase = !inventory.can_drag_cards
	remove_slots(slots_to_remove)
	
	#if bottom adjust column amount
	adjust_grid_columns()
		#Scrollbar
	scroll_container._call_deferred_update_hints()
	

func set_slot_negative(slot, value):
	slot.toggle_icon_bg_negative(value)
	if value == true:
		negative_slots.append(slot)
	else:
		negative_slots.erase(slot)
func set_all_slots_negative(value):
	for slot in slots:
		slot.toggle_icon_bg_negative(value)
		if value == true:
			negative_slots.append(slot)
		else:
			negative_slots.erase(slot)
func get_card_slot(card):
	if card == null:
		printerr("Card is null , cant find slot")
		return null
	for slot in slots:
		if slot.card == card:
			return slot
	printerr("Slot for Card: " + str(card.name) + " not found.")
	return null

#endregion

#region Ability UI
func card_dragged(card):
	inventory.set_card_drag(card)
func card_drag_ended(_card):
	inventory.stop_card_drag()
#endregion

#region Button Inputs
func _on_big_inv_button_left_clicked() -> void:
	toggle_big()

func _on_rarity_button_left_clicked() -> void:
	sort_inventory_by_rarity()

func _on_alphabet_button_left_clicked() -> void:
	sort_inventory_alphabetically()

func _on_uses_button_left_clicked() -> void:
	sort_inventory_by_uses()

func _on_sweet_button_left_clicked() -> void:
	sort_inventory_by_flavour(GlobalEnums.Flavour.SWEET)

func _on_spicy_button_left_clicked() -> void:
	sort_inventory_by_flavour(GlobalEnums.Flavour.SPICY)

func _on_hearty_button_left_clicked() -> void:
	sort_inventory_by_flavour(GlobalEnums.Flavour.HEARTY)

func _on_fresh_button_left_clicked() -> void:
	sort_inventory_by_flavour(GlobalEnums.Flavour.FRESH)

func _on_nutrition_button_left_clicked() -> void:
	sort_inventory_by_nutrition()
	
func _on_tags_filter_left_clicked(tag:GlobalEnums.Tags):
	if tag_filter_active.has(tag):
		clear_filter()
	else:
		apply_tag_filter(tag)
func _on_countries_filter_left_clicked(country:GlobalEnums.Country):
	if country_filter_active.has(country):
		clear_filter()
	else:
		apply_country_filter(country)


func _on_tags_dropdown_button_left_clicked() -> void:
	if tags_dropdown_open:
		toggle_tags_dropdown(false)
		clear_filter()
	else:
		toggle_tags_dropdown(true)
	tags_dropdown_open = !tags_dropdown_open

func _on_countries_dropdown_button_left_clicked() -> void:
	if country_dropdown_open:
		toggle_countries_dropdown(false)
		clear_filter()
	else:
		toggle_countries_dropdown(true)
	country_dropdown_open = !country_dropdown_open

#endregion
