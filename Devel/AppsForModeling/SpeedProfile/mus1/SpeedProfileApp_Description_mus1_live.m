%[text] # Speed Profile App
%[text] Use the speed profile app to convert a speed profile over position, $v(x)$, to a speed profile over time, $v(t)$. The app shows both profiles next to the parameters and updates them when a parameter changes. The computation is that of `mus1.sim.SpeedProfile.getTimedProfile`.
%[text] ## Parameters
%[text] - **Horizontal position, x** and **Speed, v**: the specified points of the profile. The positions must be strictly ascending. Where the speed is zero, the profile is split into zones: the vehicle stops there.
%[text] - **Zero speed threshold**: a speed whose magnitude is below this value counts as a stop.
%[text] - **Maximum step**: the largest distance between two refined points. It sets only where the profile is sampled, not the times of the specified points.
%[text] - **Zone timing**: how the zones are placed in time. With **Stop duration**, each zone starts the stop duration after the previous zone ends. With **Zone start time**, each zone starts at the given time. The checkbox icon next to the field of the selected mode is checked, and only that field is used. To select a mode, choose it in the drop down or click the checkbox icon of its field. The other field stays editable, so you can prepare its value before you switch the mode. If the value of a field is invalid, its icon shows the error instead of the checkbox. \
%[text] Each field accepts a MATLAB expression, which can refer to variables in the base workspace.
%[text] ## Derived parameters
%[text] - **Number of zones**, **Zone start times**, **Zone end times**, and **Total time**: the zones of the profile over time.
%[text] - **Number of time points**: the number of points of the refined profile.
%[text] - **Maximum speed** and **Average speed**: the maximum speed of the refined profile, and the distance divided by the total time (stops included).
%[text] ## Plots
%[text] - **Speed over position, v(x)**: the refined profile, the specified points, and the boundaries between zones.
%[text] - **Speed over time, v(t)**: the refined profile, the specified points at their times, and the stops between zones (shaded). \
%[text] Use **Open in figure window** to show both plots in a figure window. To make the same plot in a script, use `mus1.sim.SpeedProfile.plotTimedProfile`.
%[text] ## Status
%[text] The **Status** area shows the result of the last update: OK, or an error message. You can select and copy the text. If the parameters are invalid, for example if the interpolated speed becomes negative between two specified points, the plots and the derived parameters keep the last valid result. The limitations are listed in the help of `mus1.sim.SpeedProfile.getTimedProfile`.
%[text] ## Parameters from the base workspace
%[text] The app can get all parameters at once from a struct, or an object, in the base workspace. The field names are those of the class `mus1.sim.SpeedProfile.SpeedProfileAppParameters`, which also provides the default values and tab completion. The sample script `SpeedProfile_SampleParams1.m` creates the variable `SpeedParams` of this class.
%[text] - **Parameter file**: click **Select file...** to choose a script that defines the parameters. The script runs in the base workspace when it is selected. Click **Edit** to open it.
%[text] - **Variable name**: the name of the struct or object, such as `SpeedParams`, or a field path such as `Params.Speed`. Click **Get** to load the parameters, or **Open** to open the variable in the Variables Editor. \
%[text] After **Get**, each field refers to the base workspace, for example **Maximum step** shows `SpeedParams.MaxStep`. A struct with only some of the fields loads only these fields, and the other fields keep their values. Unknown fields are ignored. **Zone timing** accepts the value in any letter case and a unique partial name, such as `"stop"`. The **Status** area reports what was loaded and lists the fields that were not found. **Get** always updates the plots, also when **Auto update** is off.
%[text] To open the app with a parameter file and a struct, use for example `mus1_SpeedProfileApp(AppParameterFileName=which("SpeedProfile_SampleParams1.m"), AppParameterStructName="SpeedParams")`. A file name without a folder refers to the current folder. The app always opens. If the file is not found, cannot run, or is given without a struct name, the app shows a warning in the Command Window and the message in the **Status** area.
%[text]
%[text] *Copyright 2026 The MathWorks, Inc.*

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"inline"}
%---
