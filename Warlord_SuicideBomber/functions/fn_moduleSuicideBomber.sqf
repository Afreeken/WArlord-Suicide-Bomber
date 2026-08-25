/*
    File:
        fn_moduleSuicideBomber.sqf

    Author:
        Ya Boy Ken

    Description:
        Entry point for the Warlord Suicide Bomber module.

        Reads Eden module attributes,
        finds synchronized AI infantry,
        and initializes each bomber.
*/

params
[
    ["_logic", objNull, [objNull]],
    ["_units", [], [[]]],
    ["_activated", true, [true]]
];


if (isNull _logic) exitWith
{
    false
};

if (!_activated) exitWith
{
    false
};

if (!isServer) exitWith
{
    false
};


/*
    ENABLED
*/

private _enabled =
    _logic getVariable
    [
        "WSB_Enabled",
        true
    ];

if (!_enabled) exitWith
{
    false
};


/*
    READ MODULE SETTINGS
*/

private _activationDistance =
    _logic getVariable
    [
        "WSB_ActivationDistance",
        100
    ];

private _detonationDistance =
    _logic getVariable
    [
        "WSB_DetonationDistance",
        5
    ];

private _deathDetonationChance =
    _logic getVariable
    [
        "WSB_DeathDetonationChance",
        35
    ];

private _targetSide =
    _logic getVariable
    [
        "WSB_TargetSide",
        1
    ];

private _requireLOS =
    _logic getVariable
    [
        "WSB_RequireLOS",
        false
    ];


/*
    SAFETY CONVERSION

    Normally these should already be numbers because
    config.cpp uses typeName = NUMBER.

    This also protects against unexpected string values.
*/

if (_activationDistance isEqualType "") then
{
    _activationDistance =
        parseNumber _activationDistance;
};

if (_detonationDistance isEqualType "") then
{
    _detonationDistance =
        parseNumber _detonationDistance;
};

if (_deathDetonationChance isEqualType "") then
{
    _deathDetonationChance =
        parseNumber _deathDetonationChance;
};

if (_targetSide isEqualType "") then
{
    _targetSide =
        parseNumber _targetSide;
};


/*
    SANITIZE VALUES
*/

_activationDistance =
    _activationDistance max 0;

_detonationDistance =
    _detonationDistance max 0;

_deathDetonationChance =
    (_deathDetonationChance max 0) min 100;


/*
    Convert percentage:

        35 -> 0.35
        50 -> 0.50
        100 -> 1.00
*/

_deathDetonationChance =
    _deathDetonationChance / 100;


/*
    FIND SYNCHRONIZED OBJECTS
*/

private _syncedObjects =
    synchronizedObjects _logic;


/*
    Only valid AI infantry may become bombers.
*/

private _bombers =
    _syncedObjects select
    {
        !isNull _x
        &&
        {_x isKindOf "CAManBase"}
        &&
        {alive _x}
        &&
        {!isPlayer _x}
        &&
        {!(_x getVariable ["WSB_Initialized", false])}
    };


if (_bombers isEqualTo []) exitWith
{
    diag_log format
    [
        "[WSB] Module at %1 has no valid synchronized AI infantry.",
        getPosATL _logic
    ];

    false
};


/*
    INITIALIZE EACH BOMBER
*/

{
    [
        _x,
        _activationDistance,
        _detonationDistance,
        _deathDetonationChance,
        _targetSide,
        _requireLOS
    ] call WSB_fnc_initializeBomber;

} forEach _bombers;


/*
    DEBUG
*/

diag_log format
[
    "[WSB] Initialized %1 bomber(s). Activation: %2m | Detonation: %3m | Death Chance: %4%% | Target Side: %5 | LOS: %6",
    count _bombers,
    _activationDistance,
    _detonationDistance,
    (_deathDetonationChance * 100),
    _targetSide,
    _requireLOS
];


true