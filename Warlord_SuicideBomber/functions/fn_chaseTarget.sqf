/*
    File:
        fn_chaseTarget.sqf

    Author:
        Ya Boy Ken

    Description:
        Main suicide bomber pursuit loop.

        Behavior:
            - Searches inside Activation Distance
            - Locks onto nearest valid player
            - Sprints toward target
            - Updates movement every 0.35 seconds
            - Optionally requires continued line of sight
            - Detonates inside Detonation Distance

        Activation Distance is used for INITIAL acquisition.

        Once the bomber has acquired a target,
        leaving the activation radius does NOT
        automatically stop pursuit.
*/

params
[
    ["_bomber", objNull, [objNull]]
];


if (isNull _bomber) exitWith {};

if (!isServer) exitWith {};

if (!alive _bomber) exitWith {};


/*
    MAIN LOOP
*/

while
{
    !isNull _bomber
    &&
    {alive _bomber}
    &&
    {!(_bomber getVariable ["WSB_hasDetonated", false])}
}
do
{
    private _target =
        _bomber getVariable
        [
            "WSB_CurrentTarget",
            objNull
        ];


    /*
        VALIDATE CURRENT TARGET
    */

    private _targetValid =
        !isNull _target;


    if (_targetValid) then
    {
        if (!alive _target) then
        {
            _targetValid = false;
        };
    };


    if (_targetValid) then
    {
        if (!isPlayer _target) then
        {
            _targetValid = false;
        };
    };


    /*
        VERIFY TARGET SIDE

        Prevents a target from remaining valid if,
        for whatever reason, their side changes.
    */

    if (_targetValid) then
    {
        private _targetSideValue =
            _bomber getVariable
            [
                "WSB_TargetSide",
                1
            ];

        private _requiredSide =
            switch (_targetSideValue) do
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


        if !(side group _target isEqualTo _requiredSide) then
        {
            _targetValid = false;
        };
    };


    /*
        REQUIRE LINE OF SIGHT

        If enabled, LOS must be maintained.

        Once LOS is lost the bomber drops the target
        and will search for another valid visible target.
    */

    if (_targetValid) then
    {
        private _requireLOS =
            _bomber getVariable
            [
                "WSB_RequireLOS",
                false
            ];

        if (_requireLOS) then
        {
            private _bomberEye =
                eyePos _bomber;

            private _targetEye =
                eyePos _target;


            private _blocked =
                lineIntersects
                [
                    _bomberEye,
                    _targetEye,
                    _bomber,
                    _target
                ];


            if (_blocked) then
            {
                _targetValid = false;
            };
        };
    };


    /*
        DROP INVALID TARGET
    */

    if (!_targetValid) then
    {
        _bomber setVariable
        [
            "WSB_CurrentTarget",
            objNull,
            true
        ];

        _target = objNull;
    };


    /*
        ACQUIRE NEW TARGET

        fn_findTarget handles Activation Distance.

        Activation Distance is therefore only required
        when acquiring/reacquiring a target.
    */

    if (isNull _target) then
    {
        _target =
            [_bomber] call WSB_fnc_findTarget;


        if (!isNull _target) then
        {
            _bomber setVariable
            [
                "WSB_CurrentTarget",
                _target,
                true
            ];
        };
    };


    /*
        PURSUE TARGET
    */

    if (!isNull _target && {alive _target}) then
    {
        _bomber allowFleeing 0;

        _bomber setBehaviourStrong "CARELESS";
        _bomber setCombatMode "BLUE";
        _bomber setSpeedMode "FULL";


        private _detonationDistance =
            _bomber getVariable
            [
                "WSB_DetonationDistance",
                5
            ];


        private _distance =
            _bomber distance _target;


        /*
            DETONATE
        */

        if (_distance <= _detonationDistance) exitWith
        {
            [_bomber] call WSB_fnc_detonate;
        };


        /*
            CHASE CURRENT PLAYER POSITION
        */

        _bomber doMove
        (
            getPosATL _target
        );
    }
    else
    {
        /*
            No current target.

            Hold position while periodically searching.
        */

        doStop _bomber;
    };


    /*
        Movement / target update frequency.
    */

    sleep 0.35;
};


/*
    CLEANUP
*/

if (!isNull _bomber) then
{
    _bomber setVariable
    [
        "WSB_CurrentTarget",
        objNull,
        true
    ];
};