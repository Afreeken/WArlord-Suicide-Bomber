/*
    File:
        fn_detonate.sqf

    Author:
        Ya Boy Ken

    Description:
        Handles suicide bomber detonation.

        Uses a medium-sized explosive blast suitable
        for a suicide vest / personnel-borne IED.

        This function:
            - Prevents duplicate detonations
            - Locks the bomber as detonated
            - Creates the explosion
            - Handles both proximity and death detonation
*/

params
[
    ["_bomber", objNull, [objNull]]
];


/*
    VALIDATION
*/

if (isNull _bomber) exitWith {};

if (!isServer) exitWith {};


/*
    PREVENT DOUBLE DETONATION
*/

if (_bomber getVariable ["WSB_hasDetonated", false]) exitWith {};


/*
    LOCK DETONATION IMMEDIATELY

    Must happen before creating the explosion because
    the blast will likely kill the bomber and trigger
    his Killed event handler.
*/

_bomber setVariable
[
    "WSB_hasDetonated",
    true,
    true
];


/*
    STOP BOMBER
*/

if (alive _bomber) then
{
    doStop _bomber;
};


/*
    SAVE POSITION
*/

private _position =
    getPosATL _bomber;


/*
    MEDIUM PBIED EXPLOSION

    SatchelCharge_Remote_Ammo provides a substantially
    smaller blast than the previous 82mm mortar shell
    while remaining dangerous at close range.
*/

private _explosive =
    createVehicle
    [
        "SatchelCharge_Remote_Ammo",
        _position,
        [],
        0,
        "CAN_COLLIDE"
    ];


/*
    Position directly on bomber.
*/

_explosive setPosATL _position;


/*
    Immediately detonate the explosive.
*/

_explosive setDamage 1;


/*
    DEBUG
*/

diag_log format
[
    "[WSB] Suicide bomber medium detonation at %1",
    _position
];