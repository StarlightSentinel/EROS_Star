/datum/action/item_action/toggle_neuroset_cable
	name = "Toggle Dataport Cable"
	desc = "Extend or retract the Neuroset's dataport cable."

/datum/action/item_action/toggle_neuroset_cable/do_effect(trigger_flags)
	var/obj/item/clothing/head/neuroset/neuroset = target
	var/mob/living/user = owner

	if(!istype(neuroset) || QDELETED(neuroset))
		return FALSE

	if(!istype(user) || QDELETED(user))
		return FALSE

	if(!user.is_holding(neuroset) && user.get_item_by_slot(ITEM_SLOT_HEAD) != neuroset)
		return FALSE

	if(!user.can_perform_action(neuroset, NEED_HANDS | NEED_DEXTERITY | FORBID_TELEKINESIS_REACH))
		return FALSE

	if(QDELETED(neuroset.connector))
		neuroset.balloon_alert(user, "connector missing!")
		return FALSE

	if(neuroset.connector.loc == neuroset)
		return neuroset.extend_cable(user)

	if(!neuroset.retract_cable())
		neuroset.balloon_alert(user, "cannot retract cable!")
		return FALSE

	neuroset.balloon_alert(user, "cable retracted")
	return TRUE

/datum/action/item_action/enter_matrix
	name = "Enter Matrix"
	desc = "Dive into the cyberdeck through the connected Neuroset."

/datum/action/item_action/enter_matrix/do_effect(trigger_flags)
	var/obj/item/clothing/head/neuroset/neuroset = target
	var/mob/living/carbon/human/user = owner
	if(!istype(neuroset) || !ishuman(user) || QDELETED(user))
		return FALSE

	if(!user.is_holding(neuroset) && user.get_item_by_slot(ITEM_SLOT_HEAD) != neuroset)
		return FALSE

	if(!user.can_perform_action(neuroset, NEED_HANDS | NEED_DEXTERITY | FORBID_TELEKINESIS_REACH))
		return FALSE

	var/obj/item/cyberdeck/deck = neuroset.linked_deck_ref?.resolve()
	if(!deck)
		neuroset.balloon_alert(user, "Cyberdeck not linked!")
		return FALSE

	return deck.start_session(user, neuroset)

/datum/action/exit_matrix
	name = "Exit Matrix"
	desc = "Leave the avatar and return to your body."
	check_flags = NONE

/datum/action/exit_matrix/Trigger(mob/clicker, trigger_flags)
	. = ..()
	if(!.)
		return FALSE

	var/datum/neural_session/session = target
	if(!istype(session))
		return FALSE

	session.exit()
	return TRUE
