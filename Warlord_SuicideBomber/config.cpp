class CfgPatches
{
    class Warlord_SuicideBomber
    {
        name = "Warlord Suicide Bomber";
        author = "Ya Boy Ken";

        requiredVersion = 2.00;

        requiredAddons[] =
        {
            "A3_Modules_F"
        };

        units[] =
        {
            "WSB_ModuleSuicideBomber"
        };

        weapons[] = {};
    };
};


class CfgFactionClasses
{
    class NO_CATEGORY;

    class WSB_Modules : NO_CATEGORY
    {
        displayName = "Warlord Modules";
    };
};


class CfgFunctions
{
    class WSB
    {
        tag = "WSB";

        class SuicideBomber
        {
            file = "\Warlord_SuicideBomber\functions";

            class moduleSuicideBomber {};
            class initializeBomber {};
            class findTarget {};
            class chaseTarget {};
            class detonate {};
        };
    };
};


class CfgVehicles
{
    class Logic;

    class Module_F : Logic
    {
        class AttributesBase
        {
            class Default;
            class Edit;
            class Combo;
            class Checkbox;
            class ModuleDescription;
        };

        class ModuleDescription
        {
            class AnyAI;
        };
    };


    class WSB_ModuleSuicideBomber : Module_F
    {
        scope = 2;
        scopeCurator = 0;

        displayName = "Suicide Bomber";

        category = "WSB_Modules";

        icon = "\A3\Modules_F_Curator\Data\iconLightning_ca.paa";

        function = "WSB_fnc_moduleSuicideBomber";
        functionPriority = 1;

        /*
            Server-only.

            All bomber AI control and detonation logic
            is handled by the server.
        */
        isGlobal = 0;

        isTriggerActivated = 0;
        isDisposable = 0;

        curatorCanAttach = 0;


        class Attributes : AttributesBase
        {
            /*
                ACTIVATION DISTANCE
            */

            class ActivationDistance : Edit
            {
                property = "WSB_ActivationDistance";

                displayName = "Activation Distance";

                tooltip =
                    "Distance in meters at which the bomber initially detects and begins pursuing a valid target.";

                typeName = "NUMBER";

                defaultValue = "100";

                validate = "number";

                expression =
                    "_this setVariable ['WSB_ActivationDistance', _value];";
            };


            /*
                DETONATION DISTANCE
            */

            class DetonationDistance : Edit
            {
                property = "WSB_DetonationDistance";

                displayName = "Detonation Distance";

                tooltip =
                    "Distance in meters from the target at which the bomber detonates.";

                typeName = "NUMBER";

                defaultValue = "5";

                validate = "number";

                expression =
                    "_this setVariable ['WSB_DetonationDistance', _value];";
            };


            /*
                DEATH DETONATION CHANCE
            */

            class DeathDetonationChance : Edit
            {
                property = "WSB_DeathDetonationChance";

                displayName = "Death Detonation Chance";

                tooltip =
                    "Percentage chance that the bomber detonates when killed. Enter a value from 0 to 100.";

                typeName = "NUMBER";

                defaultValue = "35";

                validate = "number";

                expression =
                    "_this setVariable ['WSB_DeathDetonationChance', _value];";
            };


            /*
                TARGET SIDE
            */

            class TargetSide : Combo
            {
                property = "WSB_TargetSide";

                displayName = "Target Side";

                tooltip =
                    "Side containing the players the bomber will target.";

                typeName = "NUMBER";

                defaultValue = "1";

                expression =
                    "_this setVariable ['WSB_TargetSide', _value];";


                class Values
                {
                    class BLUFOR
                    {
                        name = "BLUFOR";
                        value = 1;
                        default = 1;
                    };

                    class OPFOR
                    {
                        name = "OPFOR";
                        value = 0;
                    };

                    class Independent
                    {
                        name = "Independent";
                        value = 2;
                    };
                };
            };


            /*
                REQUIRE LINE OF SIGHT
            */

            class RequireLOS : Checkbox
            {
                property = "WSB_RequireLOS";

                displayName = "Require Line of Sight";

                tooltip =
                    "When enabled, the bomber must maintain line of sight to its target. If sight is lost, the target is dropped.";

                typeName = "BOOL";

                defaultValue = "false";

                expression =
                    "_this setVariable ['WSB_RequireLOS', _value];";
            };


            /*
                ENABLED
            */

            class Enabled : Checkbox
            {
                property = "WSB_Enabled";

                displayName = "Enabled";

                tooltip =
                    "Enables or disables this Suicide Bomber module.";

                typeName = "BOOL";

                defaultValue = "true";

                expression =
                    "_this setVariable ['WSB_Enabled', _value];";
            };


            class ModuleDescription : ModuleDescription {};
        };


        class ModuleDescription : ModuleDescription
        {
            description =
                "Synchronize this module to one or more AI infantry units to turn those units into suicide bombers.";

            sync[] =
            {
                "AnyAI"
            };


            class AnyAI
            {
                description =
                    "One or more AI infantry units that will become suicide bombers.";

                displayName =
                    "Suicide Bomber AI";

                icon =
                    "iconMan";

                side = 4;

                /*
                    Allow multiple AI units to be
                    synchronized to one module.
                */
                duplicate = 1;

                synced[] = {};
            };
        };
    };
};