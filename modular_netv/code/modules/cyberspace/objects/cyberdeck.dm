/obj/item/cyberdeck
	name = "Cyberdeck"
	// Temporary sprite for now
	icon = 'icons/obj/devices/modular_laptop.dmi'
	icon_state = "laptop-closed"
	desc = "A slick slab of keys and a small screen, with a data-port on the end of it."

	/// The neural session currently hosted by this deck, if any.
	var/datum/neural_session/session = null
	/// The connector currently occupying the neural interface port.
	var/datum/weakref/inserted_connector_ref = null

/obj/item/cyberdeck/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(!istype(tool, /obj/item/neuroset_connector))
		return ..()

	if(!user.can_perform_action(src, NEED_HANDS | NEED_DEXTERITY | FORBID_TELEKINESIS_REACH))
		return ITEM_INTERACT_BLOCKING

	if(!user.is_holding(tool))
		balloon_alert(user, "Hold the dataport cable!")
		return ITEM_INTERACT_BLOCKING

	var/obj/item/neuroset_connector/plug = tool
	var/obj/item/clothing/head/neuroset/neuroset = plug.neuroset_ref?.resolve()

	if(!neuroset || neuroset.connector != plug)
		balloon_alert(user, "Invalid connection.")
		return ITEM_INTERACT_BLOCKING

	if(!user.is_holding(neuroset) && user.get_item_by_slot(ITEM_SLOT_HEAD) != neuroset)
		balloon_alert(user, "You need to hold or wear the neuroset!")
		return ITEM_INTERACT_BLOCKING

	if(inserted_connector_ref?.resolve())
		balloon_alert(user, "The dataport is already occupied!")
		return ITEM_INTERACT_BLOCKING

	if(session || neuroset.linked_deck_ref?.resolve())
		balloon_alert(user, "The dataport is active and busy!")
		return ITEM_INTERACT_BLOCKING

	if(!user.transferItemToLoc(plug, src))
		balloon_alert(user, "Cannot insert dataport cable!")
		return ITEM_INTERACT_BLOCKING

	if(QDELETED(src) || QDELETED(plug) || QDELETED(neuroset))
		return ITEM_INTERACT_BLOCKING

	if(plug.loc != src)
		return ITEM_INTERACT_BLOCKING

	inserted_connector_ref = WEAKREF(plug)
	neuroset.linked_deck_ref = WEAKREF(src)

	balloon_alert(user, "Dataport cable inserted.")
	return ITEM_INTERACT_SUCCESS

/obj/item/cyberdeck/proc/start_session(mob/living/carbon/human/host, obj/item/clothing/head/neuroset/neuroset)
	if(session || !ishuman(host) || !istype(neuroset))
		return FALSE

	if(neuroset.linked_deck_ref?.resolve() != src)
		return FALSE

	var/obj/item/neuroset_connector/plug = inserted_connector_ref?.resolve()
	if(!plug || plug != neuroset.connector)
		balloon_alert(host, "Dataport cable is not inserted!")
		return FALSE

	session = new /datum/neural_session(src, neuroset, host)
	if(!session.begin())
		QDEL_NULL(session)
		balloon_alert(host, "Connection failed!")
		return FALSE

	balloon_alert(host, "Neural link established.")
	return TRUE




// Add miscellaneous computer interactions eventually.
