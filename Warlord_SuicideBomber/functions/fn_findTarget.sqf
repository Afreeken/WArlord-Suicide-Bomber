/*
    File:
        fn_findTarget.sqf

    Author:
        Ya Boy Ken

    Description:
        Finds the nearest valid player target for the bomber.

        Returns:
            OBJECT - nearest valid player
            objNull - no valid target found
*/

params
[
    ["_bomber", objNull, [objNull]]
];

if (isNull _bomber) exitWith
{
    objNull
};

if (!alive _bomber) exitWith
{
    objNull
};


/*
    Read bomber settings.
*/

private _activationDistance =
    _bomber getVariable
    [
        "WSB_ActivationDistance",
        100
    ];

private _targetSideValue =
    _bomber getVariable
    [
        "WSB_TargetSide",
        1
    ];

private _requireLOS =
    _bomber getVariable
    [
        "WSB_RequireLOS",
        false
    ];


/*
    Convert the Eden numeric side value
    into an actual Arma side.
*/

private _targetSide = switch (_targetSideValue) do
{
    case 0:
    {
        east
    };

    case 1:
    {
        west
    };

    case 2:
    {
        independent
    };

    default
    {
        west
    };
};


/*
    Build list of valid player targets.

    Requirements:
        - Must be a player
        - Must be alive
        - Must be on configured target side
        - Must be within activation range
*/

private _validTargets = allPlayers select
{
    private _target = _x;

    alive _target
    &&
    {side group _target isEqualTo _targetSide}
    &&
    {_bomber distance _target <= _activationDistance}
};


/*
    No valid players in activation range.
*/

if (_validTargets isEqualTo []) exitWith
{
    objNull
};


/*
    Optional Line of Sight filtering.

    We check visibility approximately from the bomber's
    upper body/head area to the player's upper body.

    If Require Line of Sight is disabled, this entire
    section is skipped.
*/

if (_requireLOS) then
{
    _validTargets = _validTargets select
    {
        private _target = _x;

        private _bomberEye =
            eyePos _bomber;

        private _targetEye =
            eyePos _target;

        private _intersections =
            lineIntersectsSurfaces
            [
                _bomberEye,
                _targetEye,
                _bomber,
                _target,
                true,
                1,
                "VIEW",
                "NONE"
            ];

        _intersections isEqualTo []
    };
};


/*
    If line-of-sight filtering removed every target,
    return objNull.
*/

if (_validTargets isEqualTo []) exitWith
{
    objNull
};


/*
    Find nearest target.

    Start with first valid player,
    then compare every remaining player.
*/

private _nearestTarget =
    _validTargets select 0;

private _nearestDistance =
    _bomber distance _nearestTarget;


{
    private _distance =
        _bomber distance _x;

    if (_distance < _nearestDistance) then
    {
        _nearestTarget = _x;
        _nearestDistance = _distance;
    };

} forEach _validTargets;


/*
    Return nearest player.
*/

_nearestTarget