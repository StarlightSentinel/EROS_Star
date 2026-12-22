/turf/cyberspace/datawall/blue
	name = "Blue Datawall"
	icon_state = "datawall_blue"
	density = TRUE
	desc = "A logical datawall designed to protect computer nodes from intrusion. It is often used to secure sensitive data and systems within cyberspace."
	opacity = TRUE
	var/status = DATAWALL_STATUS_INTACT
	// Program-only damage handling remains to be implemented.
	uses_integrity = TRUE
	max_integrity = DATAWALL_INTEGRITY_MAX_BLUE
	var/resistance = DATAWALL_RESISTANCE_LOW
