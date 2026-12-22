/obj/item/neuroset_connector
	name = "neuroset connector"
	desc = "A dataport plug tethered to a Neuroset by a retractable cable."
	// Placeholder sprite for now
	icon = 'icons/obj/clothing/modsuit/mod_modules.dmi'
	icon_state = "shooting_assistant"

	/// The Neuroset this connector belongs to.
	var/datum/weakref/neuroset_ref = null

/obj/item/neuroset_connector/Destroy()
	var/obj/item/clothing/head/neuroset/neuroset = neuroset_ref?.resolve()
	var/obj/item/cyberdeck/deck = neuroset?.linked_deck_ref?.resolve()

	// A deleting deck no longer resolves through a weak reference.
	if(!deck && istype(loc, /obj/item/cyberdeck))
		deck = loc

	if(deck && IS_WEAKREF_OF(src, deck.inserted_connector_ref))
		deck.inserted_connector_ref = null

	if(neuroset && neuroset.connector == src)
		neuroset.connector = null
		neuroset.linked_deck_ref = null

	neuroset_ref = null
	return ..()

/obj/item/neuroset_connector/dropped(mob/user, silent = FALSE)
	. = ..()

	if(QDELETED(src) || !isturf(loc))
		return

	var/obj/item/clothing/head/neuroset/neuroset = neuroset_ref?.resolve()
	if(!neuroset || neuroset.connector != src)
		return

	neuroset.retract_cable()
