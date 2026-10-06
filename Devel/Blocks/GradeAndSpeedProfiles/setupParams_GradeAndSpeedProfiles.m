% Run this script after edit to update the base workspace variables.

% Copyright 2026 The MathWorks, Inc.

GradeAndSpeedProfiles.HorizontalPosition    = simscape.Value([0 50 200 340 360 380 390.1], "m");
GradeAndSpeedProfiles.GradePercentProfile   =                [0 0  0   0   0   0   0    ];
GradeAndSpeedProfiles.SpeedReferenceProfile = simscape.Value([1 30 30  30  20  10  0    ], "km/hr");
GradeAndSpeedProfiles.LeftPosition = simscape.Value(0, "m");
initial.GradeAndSpeedProfiles_HorizontalPosition = simscape.Value(0, "m");

% -----------------------------------------------------------------------------

Vehicle.Mass = simscape.Value(2000, "kg");
Vehicle.TireRollingRadius = simscape.Value(0.34, "m");
Vehicle.TireRollingCoefficient = 0.013;
Vehicle.AirDragCoefficient = 0.34;
Vehicle.FrontalArea = simscape.Value(2.5, "m^2");
Vehicle.GravitationalAcceleration = simscape.Value(9.81, "m/s^2");
initial.Vehicle_Speed = simscape.Value(1, "km/hr");

Reducer.GearRatio = 9.1;

Motor.ElectricalEfficiencyPercent = 100;
Motor.MaxTorque = simscape.Value(200, "N*m");
Motor.MaxPower = simscape.Value(120, "kW");
Motor.TorqueControlTimeConstant = simscape.Value(20, "ms");
Motor.Inertia = simscape.Value(5*0.01^2, "kg*m^2");
Motor.DampingCoefficient = simscape.Value(1e-5, "N*m/(rad/s)");

Battery.TerminalResistance = simscape.Value(0.01, "Ohm");
Battery.TerminalVoltage = simscape.Value(380, "V");

SpeedController.Ki = simscape.Value(100, "N");
SpeedController.Kp = simscape.Value(2000, "N*s");
initial.SpeedController_Integrator = simscape.Value(0, "N*m");
