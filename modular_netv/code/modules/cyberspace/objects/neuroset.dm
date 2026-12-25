/obj/item/clothing/head/neuroset
	name = "Neuroset"
	// Temporary appearance: Cyberpunk PI sprites from Eris
	icon = 'modular_skyrat/master_files/icons/obj/clothing/hats.dmi'
	icon_state = "cyberpunkgoggle"
	worn_icon = 'modular_skyrat/master_files/icons/mob/clothing/head.dmi'
	worn_icon_state = "cyberpunkgoggle"
	//Temporary desc
	desc = "A small brain-computer interface helmet, with an EEG connected to it. It looks like some kind of stupid prototype."
	// desc = "A pair of dermal electrodes that you're supposed to wear on your head. It allows you to interface with cyberspace and other neural systems."
	actions_types = list(
		/datum/action/item_action/toggle_neuroset_cable,
		/datum/action/item_action/enter_matrix,
		)
	action_slots = ITEM_SLOT_HANDS | ITEM_SLOT_HEAD

	/// The cyberdeck this Neuroset is linked to.
	var/datum/weakref/linked_deck_ref = null
	/// The reusable dataport cable belonging to this Neuroset.
	var/obj/item/neuroset_connector/connector = null

/obj/item/clothing/head/neuroset/Initialize(mapload)
	. = ..()

	connector = new /obj/item/neuroset_connector(src)
	connector.neuroset_ref = WEAKREF(src)

/obj/item/clothing/head/neuroset/Destroy()
	QDEL_NULL(connector)
	linked_deck_ref = null

	return ..()

/obj/item/clothing/head/neuroset/proc/extend_cable(mob/living/user)
	if(!istype(user) || QDELETED(user))
		return FALSE

	if(!user.can_perform_action(src, NEED_HANDS | NEED_DEXTERITY | FORBID_TELEKINESIS_REACH))
		return FALSE

	if(!user.is_holding(src) && user.get_item_by_slot(ITEM_SLOT_HEAD) != src)
		balloon_alert(user, "Hold or wear the neuroset!")
		return FALSE

	if(QDELETED(connector))
		balloon_alert(user, "Dataport cable missing!")
		return FALSE

	if(connector.neuroset_ref?.resolve() != src)
		return FALSE

	if(connector.loc != src)
		balloon_alert(user, "The dataport cable is already extended!")
		return FALSE

	for(var/hand_index in user.get_empty_held_indexes())
		if(user.put_in_hand(connector, hand_index))
			balloon_alert(user, "You pull the dataport cable out of the neuroset.")
			return TRUE

	balloon_alert(user, "You are unable to grab the dataport cable!")
	return FALSE

/obj/item/clothing/head/neuroset/proc/retract_cable()
	if(QDELETED(src) || QDELETED(connector))
		return FALSE

	if(connector.neuroset_ref?.resolve() != src)
		return FALSE

	if(connector.loc == src)
		return TRUE

	var/obj/item/cyberdeck/deck = linked_deck_ref?.resolve()
	if(deck)
		if(deck.session)
			return FALSE

		if(deck.inserted_connector_ref?.resolve() != connector)
			return FALSE

		if(connector.loc != deck)
			return FALSE

		if(!connector.forceMove(src))
			return FALSE

		deck.inserted_connector_ref = null
		linked_deck_ref = null
		return TRUE

	if(ismob(connector.loc))
		var/mob/holder = connector.loc
		if(!holder.is_holding(connector))
			return FALSE

		return holder.transferItemToLoc(connector, src)

	if(isturf(connector.loc))
		connector.forceMove(src)
		return connector.loc == src

	return FALSE
