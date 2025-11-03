extends Node
#
#signal player_warning(position:Vector2, message:String)
#signal ramen_arrived_at_cooking_position(rcp:RamenCookingPosition)
#signal ramen_leaved_from_cooking_position(rcp:RamenCookingPosition)
#
#signal ramen_updateed(ramen:Ramen)
#
#signal put_ramen_parts(parts:RamenParts)
#
#signal combo_activate(combo:Combo)
#signal combo_deactivate(combo:Combo)
#
#signal combo_await_parts(combo:Combo, parts_id:String)
#signal combo_await_parts_reset()
#
#signal hand_interect_Interectable(hand:Hand, type:Interactable.INTERACT_TYPE, item:Interactable)
#signal hand_release_Interectable(hand:Hand, item:Interactable)
#signal hand_trash_Interectable(hand:Hand, item:Interactable)
##signal hand_push_Interectable(hand:Hand, item:Interactable)
#
signal interactable_notice_action(interectable:Interactable, actin_list)
signal interactable_denotice_action(interectable:Interactable, actin_list)
#
#signal customer_incoming(customer:Customer)
#signal customer_ramen_served(customer:Customer)
#signal customer_exit(customer:Customer)
#signal customer_finish_eat(customer:Customer)
#
#signal update_player_score(score_type, score_diff, total_score)
#signal update_stage_score(score_type, score_diff, total_score)
##signal update_player_score_local_cred(location_id, diff, total_score)
#signal update_player_cred_level(cred_level, diff)
#
#signal stage_result_end(stage_result_window_node:Node)
#
#signal main_scene_changed(new_min_scene_type:GameState.State, new_main_scene:Node)
#
#signal showing__update_cred_level(source, diff)
## EventBus.emit_signal("player_warning", ramen.global_position - Vector2(0,padding), "WARNING_NO_MEN_AND_SOUP")
## EventBus.player_warning.connect(_on_player_warning)
#
#signal soup_cube_Notice(_soup_cube)
#signal soup_cube_Notice_end(_soup_cube)
#
#signal serif_box_closed(speaker_name:String, message:String)
#signal serif_box_completed_show_message(effect_name:String, param:Dictionary)
#
#signal increment_scenario_event_stage(event_id:String, stage_id)
#
#signal owned_parts_added(parts_id:String)

#signal interactable_clicked(interectable:Interactable, actin_list)

signal draggable_clicked(card: Node, info)
signal button_clicked(card: Node, info)
signal interaction__packbutton_clicked(pack: Node, info)
#signal mode_changed(mode: Mode)              # 例：除去ボタン→REMOVE
#signal turn_changed(is_player_turn: bool)    # ターン管理から通知

signal kitchen__update_ramen(ramen:Ramen)
signal interaction__cooking_start_button_clicked(button)

signal finish_card_play(go_to_scoreing:bool)

signal stage_score_updated(stage:Stage, key:String, delta)
signal stage_initialized()
signal stage_ui_setup()

signal interaction__delete_button_clicked()

signal send_system_message(message:String, duration:float)

signal card_plaied(card)
signal cash_update(delta)

signal stage_start()
signal customer_incoming(cd:CustomerData)
signal customer_approaching(cd:CustomerData)
signal customer_exit(cd:CustomerData)

signal try_to_buy(selling_item)

signal find_draggable_destination(area, draggable)
signal remove_draggable_destination(area, draggable)

signal card_move_finished(card)
signal skill_added(skill_id)
signal skill_removed(skill_id)
signal skill_updated(skill_id)

signal start_fever()

signal fly_to(sprite, destination:String, duration:float)
signal fly_to_position(sprite, destination:Vector2, duration:float)

signal ramen_incoming()
signal ramen_exit()

signal pointer_hold_item(item)
signal pointer_release_item(item)

signal end_stage()

signal open_deck_window()
signal open_pack_swap_window()
signal open_click_stopper(source,is_open:bool)
signal ramen_effect_added(ramen)
signal interaction_state_change(state)

signal click_somewhere()

signal serif_selected(selection_id, serif_idx)
signal click_for_event()

signal game_state_change(state)
signal card_trashed()

signal show_overlay_effect_icon()

signal order_remove_holding_pack_view(item)

signal pointer_clicked(node)
