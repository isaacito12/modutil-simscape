# Modeling Utility for Simscape™

This is a collection of MATLAB® apps and APIs to streamline
modeling workflows with Simscape.

The latest release of this utility is available at the following site:

- https://github.com/isaacito12/modutil-simscape/releases

## Set up

To use this utility, put the `ModelingUtilityForSimscape` folder
in a desired location in your computer and add the folder to the MATLAB path.

## Apps for physical systems

### Vehicle 1d force app

<img src="ModelingUtilityForSimscape/media/screenshot-Vehicle1DForceApp-light-1.png"
 alt="Vehicle 1d force app" width="800"/>

### Abstract motor efficiency app

<img src="ModelingUtilityForSimscape/media/screenshot-AbstractMotorEfficiencyApp-light-1.png"
 alt="Abstract motor efficiency app" width="800"/>

### Rotational friction torque app

Use `mus2_RotationalFrictionTorqueApp` to understand the friction model
and its parameters used in the Rotational Friction block in Simscape.

<img src="ModelingUtilityForSimscape/media/screenshot-RotationalFrictionTorqueApp-light-1.png"
 alt="Rotational friction torque app" width="800"/>

## **SignalUtil** - Design signals for simulation

### `mus2_SignalDesignApp`

Use `mus2_SignalDesignApp` to create input signals for simulation.

The app can transfer the signal parameters to Lookup Table blocks
in Simscape or in Simulink.
The app can also get signal parameters from existing Lookup Table blocks.

<img src="ModelingUtilityForSimscape/media/screenshot-SignalDesignAppMain-light-1.png"
 alt="Signal design app" width="700"/><!-- w=860px -->

### `mus2_TraceGeneratorApp`

Use `mus2_TraceGeneratorApp` to generate signal traces from high-level signal properties
and a random number generator.

<img src="ModelingUtilityForSimscape/media/screenshot-TraceGeneratorAppMain-light-1.png"
 alt="Trace generator app" width="720"/><!-- w=900px -->

### `mus2_SpeedProfileApp`

Use `mus2_SpeedProfileApp` to convert a speed profile over position, v(x),
to a speed profile over time, v(t), for example as the speed reference of a vehicle model.
Where the speed is zero, the profile is split into zones, and the vehicle stops between them.

The app can transfer the profile over time to a PS Lookup Table (1D) block
or a Simulink 1-D Lookup Table block.
The sample parameters are in `SpeedProfile_SampleParams1.m`,
and `SpeedProfileApp_SampleModel` has both kinds of lookup table blocks.

<img src="ModelingUtilityForSimscape/media/screenshot-SpeedProfileAppMain-light-1.png"
 alt="Speed profile app" width="800"/><!-- w=1500px -->
 
## **ModelUtil** - Lookup table visualization

Use `mus2_LookupTable1DBlockPlotApp` to find and visualize
Simscape PS Lookup Table (1D) blocks and Simulink 1-D Lookup Table blocks
in models.

<img src="ModelingUtilityForSimscape/media/screenshot-LookupTable1DBlockPlotApp-light-1.png"
 alt="Lookup table 1d block plot app" width="700"/><!-- w=800px -->

## **SearchUtil** - Text search and replace

Use the `SearchUtil` API for complex search and replace operations.

Use `mus2_TextSearchApp` and `mus2_TextSearchResultApp` to search
and replace text in files and models.



<img src="ModelingUtilityForSimscape/media/screenshot-TextSearchAppMain-light-1.png"
 alt="Text search app" width="500"/><!-- w=600px -->

<img src="ModelingUtilityForSimscape/media/screenshot-TextSearchResultAppMain-light-1.png"
 alt="Text search result app" width="600"/><!-- w=800px -->



<img src="ModelingUtilityForSimscape/media/screenshot-FileSearchAppMain-light-1.png"
 alt="File search app" width="500"/><!-- w=600px -->

<img src="ModelingUtilityForSimscape/media/screenshot-FileSearchResultAppMain-light-1.png"
 alt="File search result app" width="660"/><!-- w=800px -->



<img src="ModelingUtilityForSimscape/media/screenshot-FolderSearchAppMain-light-1.png"
 alt="Folder search app" width="500"/><!-- w=600px -->

<img src="ModelingUtilityForSimscape/media/screenshot-FolderSearchResultAppMain-light-1.png"
 alt="Folder search result app" width="660"/><!-- w=800px -->



<hr/>

## **AppUtil** - Build apps for physical systems

Use the `AppUtil` API to build apps for physical systems.
The API supports using base workspace variables.

- Components such as `PhysicalValueWithUnitDropDown`
  can use variables in the base workspace.
- Variables in the base workspace can be numeric, struct, or `simscape.Value`.

The API uses the `uifigure` and `uigridlayout` functions
and is fully compatible with all UI components that work
with `uifigure` and `uigridlayout`.
The default settings of the API's components are configured
to nicely fit and align to each other.
The API makes it easy to align components vertically or horizontally.

All of the apps included in this utility are built with the API.

## Development of the utility

The development repository is hosted in GitHub:

https://github.com/isaacito12/modutil-simscape

## License

See `license.txt` for details.

_Copyright 2025-2026 The MathWorks, Inc._
