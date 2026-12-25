/datum/neural_session
	var/session_state = NEURAL_SESSION_NOT_IMMERSED
	var/datum/weakref/host_ref
	var/datum/weakref/avatar_ref
	var/datum/weakref/deck_ref
	var/datum/weakref/neuroset_ref
	var/datum/action/exit_matrix/exit_action

/datum/neural_session/New(obj/item/cyberdeck/deck, obj/item/clothing/head/neuroset/neuroset, mob/living/carbon/human/host)
	deck_ref = WEAKREF(deck)
	neuroset_ref = WEAKREF(neuroset)
	host_ref = WEAKREF(host)

/// CentCom is already loaded. Observer start is the debug landmark on that z level.
/datum/neural_session/proc/find_test_turf()
	for(var/obj/effect/landmark/observer_start/landmark as anything in GLOB.landmarks_list)
		if(!is_centcom_level(landmark.z))
			continue
		var/turf/spot = get_turf(landmark)
		if(!spot.density)
			return spot
		for(var/turf/open/neighbor in orange(1, spot))
			return neighbor
		return spot

	var/list/centcom_levels = SSmapping.levels_by_trait(ZTRAIT_CENTCOM)
	if(!length(centcom_levels))
		return null
	return locate(round(world.maxx * 0.5), round(world.maxy *0.5), centcom_levels[1])

/datum/neural_session/proc/spawn_avatar(mob/living/carbon/human/host, turf/destination)
	var/mob/living/carbon/human/avatar = new(destination)

	avatar.fully_replace_character_name(null, host.dna.real_name)
	host.copy_clothing_prefs(avatar)
	avatar.age = host.age
	avatar.voice = host.voice
	avatar.pitch = host.pitch
	avatar.physique = host.physique
	host.dna.copy_dna(avatar.dna, COPY_DNA_SE | COPY_DNA_SPECIES | COPY_DNA_MUTATIONS)

	for(var/datum/quirk/original as anything in host.quirks)
		avatar.add_quirk(original.type, override_client = host.client, announce = FALSE)

	for(var/personality_type in host.personalities)
		avatar.add_personality(personality_type)

	var/list/feature_keys = list(
			"flavor_text",
			"ooc_notes",
			"custom_species",
			"custom_species_lore",
			"taste",
			"smell",
			"headshot",
			"art_ref",
	)
	for(var/feature_key in feature_keys)
		avatar.dna.features[feature_key] = host.dna.features[feature_key]

	avatar.temporary_flavor_text = host.temporary_flavor_text
	avatar.set_mob_height(host.get_base_mob_height())
	avatar.updateappearance(mutcolor_update = TRUE, mutations_overlay_update = TRUE)
	avatar.update_size(host.current_size)
	return avatar

/datum/neural_session/proc/begin()
	if(session_state != NEURAL_SESSION_NOT_IMMERSED)
		return FALSE

	session_state = NEURAL_SESSION_ENTERING

	var/mob/living/carbon/human/host = host_ref?.resolve()
	if(!ishuman(host) || QDELETED(host) || !host.mind || !host.client || !host.dna)
		session_state = NEURAL_SESSION_NOT_IMMERSED
		return FALSE

	var/turf/destination = find_test_turf()
	if(!isturf(destination))
		session_state = NEURAL_SESSION_NOT_IMMERSED
		return FALSE

	var/mob/living/carbon/human/avatar = spawn_avatar(host, destination)
	avatar_ref = WEAKREF(avatar)

	ADD_TRAIT(host, TRAIT_IMMOBILIZED, REF(src))
	ADD_TRAIT(host, TRAIT_HANDS_BLOCKED, REF(src))
	ADD_TRAIT(host, TRAIT_MIND_TEMPORARILY_GONE, REF(src))
	ADD_TRAIT(avatar, TRAIT_NO_MINDSWAP, REF(src))

	host.mind.transfer_to(avatar, force_key_move = TRUE)

	exit_action = new(src)
	exit_action.Grant(avatar)
	avatar.add_mood_event(MOOD_CATEGORY_CYBERSPACE_IMMERSION, /datum/mood_event/cyberspace_immersed)

	RegisterSignal(host, COMSIG_LIVING_DEATH, PROC_REF(on_connection_lost))
	RegisterSignal(avatar, COMSIG_LIVING_DEATH, PROC_REF(on_connection_lost))
	RegisterSignal(deck_ref?.resolve(), COMSIG_QDELETING, PROC_REF(on_connection_lost))
	RegisterSignal(neuroset_ref?.resolve(), COMSIG_QDELETING, PROC_REF(on_connection_lost))
	RegisterSignal(neuroset_ref?.resolve()?.connector, COMSIG_QDELETING, PROC_REF(on_connection_lost))

	session_state = NEURAL_SESSION_IMMERSED
	return TRUE

/datum/neural_session/proc/on_connection_lost(datum/source)
	SIGNAL_HANDLER
	if(session_state != NEURAL_SESSION_IMMERSED)
		return
	addtimer(CALLBACK(src, PROC_REF(exit)), 0)

/datum/neural_session/proc/exit()
	if(session_state == NEURAL_SESSION_EXITING || session_state == NEURAL_SESSION_NOT_IMMERSED)
		return

	session_state = NEURAL_SESSION_EXITING

	var/mob/living/carbon/human/host = host_ref?.resolve()
	var/mob/living/carbon/human/avatar = avatar_ref?.resolve()
	var/obj/item/cyberdeck/deck = deck_ref?.resolve()
	var/obj/item/clothing/head/neuroset/neuroset = neuroset_ref?.resolve()

	if(host)
		REMOVE_TRAIT(host, TRAIT_IMMOBILIZED, REF(src))
		REMOVE_TRAIT(host, TRAIT_HANDS_BLOCKED, REF(src))
		REMOVE_TRAIT(host, TRAIT_MIND_TEMPORARILY_GONE, REF(src))
		UnregisterSignal(host, COMSIG_LIVING_DEATH)

	if(avatar)
		avatar.clear_mood_event(MOOD_CATEGORY_CYBERSPACE_IMMERSION)
		REMOVE_TRAIT(avatar, TRAIT_NO_MINDSWAP, REF(src))
		UnregisterSignal(avatar, COMSIG_LIVING_DEATH)

	if(deck)
		UnregisterSignal(deck, COMSIG_QDELETING)
	if(neuroset)
		UnregisterSignal(neuroset, COMSIG_QDELETING)
		if(neuroset.connector)
			UnregisterSignal(neuroset?.connector, COMSIG_QDELETING)

	if(exit_action)
		exit_action.Remove(exit_action.owner)
		QDEL_NULL(exit_action)

	if(avatar?.mind && host)
		avatar.mind.transfer_to(host, force_key_move = TRUE)

	avatar_ref = null
	if(!QDELETED(avatar))
		qdel(avatar)

	if(deck?.session == src)
		deck.session = null

	session_state = NEURAL_SESSION_NOT_IMMERSED
	qdel(src)

/datum/mood_event/cyberspace_immersed
	description = "I am immersed in the NET."
	mood_change = 1
	timeout = 0
