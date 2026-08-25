/*
    File:
        fn_initializeBomber.sqf

    Author:
        Ya Boy Ken

    Description:
        Initializes a synchronized AI unit as a suicide bomber.

        Stores module settings on the bomber, configures AI behavior,
        installs the killed event handler, and starts the chase logic.
*/

params
[
    ["_bomber", objNull, [objNull]],
    ["_activationDistance", 100, [0]],
    ["_detonationDistance", 5, [0]],
    ["_deathDetonationChance", 0.35, [0]],
    ["_targetSide", 1, [0]],
    ["_requireLOS", false, [true]]
];


/*
    Validation
*/

if (isNull _bomber) exitWith {};

if (!isServer) exitWith {};

if (!alive _bomber) exitWith {};

if !(_bomber isKindOf "CAManBase") exitWith {};

if (isPlayer _bomber) exitWith {};

if (_bomber getVariable ["WSB_Initialized", false]) exitWith {};


/*
    Mark unit as initialized immediately.

    This prevents another module or duplicate execution
    from initializing the same bomber twice.
*/

_bomber setVariable
[
    "WSB_Initialized",
    true,
    true
];


/*
    Initial detonation state.

    This variable is used by both proximity detonation
    and death detonation to prevent double explosions.
*/

_bomber setVariable
[
    "WSB_hasDetonated",
    false,
    true
];


/*
    Store bomber settings.
*/

_bomber setVariable
[
    "WSB_ActivationDistance",
    _activationDistance,
    true
];

_bomber setVariable
[
    "WSB_DetonationDistance",
    _detonationDistance,
    true
];

_bomber setVariable
[
    "WSB_DeathDetonationChance",
    _deathDetonationChance,
    true
];

_bomber setVariable
[
    "WSB_TargetSide",
    _targetSide,
    true
];

_bomber setVariable
[
    "WSB_RequireLOS",
    _requireLOS,
    true
];


/*
    Current target.

    objNull means the bomber has not yet acquired
    a valid player.
*/

_bomber setVariable
[
    "WSB_CurrentTarget",
    objNull,
    true
];


/*
    AI configuration.

    The bomber should prioritize reaching the target
    rather than stopping to fight normally.
*/

_bomber allowFleeing 0;

_bomber setBehaviourStrong "CARELESS";
_bomber setCombatMode "BLUE";
_bomber setSpeedMode "FULL";

_bomber disableAI "AUTOCOMBAT";
_bomber disableAI "SUPPRESSION";


/*
    Remove existing waypoints from the bomber's group.

    This prevents old Eden waypoints from competing
    with the bomber chase logic.
*/

private _group = group _bomber;

if (!isNull _group) then
{
    while
    {
        count waypoints _group > 0
    }
    do
    {
        deleteWaypoint
        [
            _group,
            0
        ];
    };
};


/*
    Death detonation event.

    When the bomber dies:
        - Check whether he has already detonated.
        - Roll the configured death-detonation chance.
        - Detonate if the roll succeeds.
*/

_bomber addEventHandler
[
    "Killed",
    {
        params
        [
            "_unit",
            "_killer",
            "_instigator",
            "_useEffects"
        ];

        if (!isServer) exitWith {};

        if (_unit getVariable ["WSB_hasDetonated", false]) exitWith {};

        private _chance =
            _unit getVariable
            [
                "WSB_DeathDetonationChance",
                0.35
            ];

        if ((random 1) <= _chance) then
        {
            [_unit] call WSB_fnc_detonate;
        };
    }
];


/*
    Start bomber chase behavior.

    Spawned so the module function itself does not
    remain blocked by the bomber's continuous logic.
*/

[_bomber] spawn WSB_fnc_chaseTarget;


diag_log format
[
    "[WSB] Initialized suicide bomber: %1",
    _bomber
];