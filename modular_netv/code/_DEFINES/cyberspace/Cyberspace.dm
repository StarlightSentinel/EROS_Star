/// ICON / RUNNER STATUS
#define RUNNER_STATUS_ACTIVE 0
#define RUNNER_STATUS_IDLE 1
#define RUNNER_STATUS_INCAPACITATED 2
#define RUNNER_STATUS_DEREZZED 3

/// Neural Session State
#define NEURAL_SESSION_NOT_IMMERSED 0
#define NEURAL_SESSION_ENTERING 1
#define NEURAL_SESSION_IMMERSED 2
#define NEURAL_SESSION_EXITING 3

/// Deck Network Connection Type
#define DECK_CONNECTION_WIRELESS 0
#define DECK_CONNECTION_WIRED 1

/// Deck Network Connection State
#define DECK_CONNECTION_OFFLINE 0
#define DECK_CONNECTION_CONNECTING 1
#define DECK_CONNECTION_ONLINE 2
#define DECK_CONNECTION_DISCONNECTING 3

/// Node Security Level (What the current node is doing in response to being fucked with)
#define NODE_SECURITY_OFFLINE 0
#define NODE_SECURITY_NORMAL 1
#define NODE_SECURITY_ALERT 2
#define NODE_SECURITY_LOCKDOWN 3
#define NODE_SECURITY_CRITICAL 4
#define NODE_SECURITY_EMERGENCY 5

/// Node Stress (How badly the system is being fucked with)
#define NODE_STRESS_NONE 0
#define NODE_STRESS_LOW 1
#define NODE_STRESS_MEDIUM 2
#define NODE_STRESS_HIGH 3
#define NODE_STRESS_CRITICAL 4
#define NODE_STRESS_EMERGENCY 5

/// Default Firewall Activation Threshold
#define FIREWALL_ACTIVATION_THRESHOLD NODE_STRESS_HIGH

/// Placeholder mood category for an active neural dive; cleared when the session ends.
#define MOOD_CATEGORY_CYBERSPACE_IMMERSION "cyberspace_immersion"
