classdef unittest_SpeedProfileApp < matlab.unittest.TestCase
  % Class-based unit test

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html
  %
  % matlab.unittest.TestCase Class
  % https://www.mathworks.com/help/matlab/ref/matlab.unittest.testcase-class.html
  %
  % Test Browser
  % https://www.mathworks.com/help/matlab/ref/testbrowser-app.html

  % Copyright 2026 The MathWorks, Inc.

  methods (TestMethodSetup)
    % Functions in this "TestMethodSetup" section always run before
    % each test defined in the "Test" section runs.

    function test_method_setup_1(testcase)
      %%
      % Close all before test
      close all
      bdclose all
      evalin("base", "clearvars")

      % addTeardown adds a function which always runs after each test.
      % Even if the execution of a test ends with an error, the teardown function runs.
      addTeardown(testcase, @closeAllAfterTest)
      function closeAllAfterTest
        % Close/delete all figure windows. This closes/deletes not only the test targets but also
        % all the other figure windows too to provide clean state for the next test.
        figs = findall(0, Type="Figure");
        if not(any(isempty(figs)))
          disp("Deleting figures (" + numel(figs) + ")")
          delete(figs)
        end  % if

        bdclose all

        % Do not clear variables in the base workspace at the end of a test
        % to make it easy to debug after test if necessary.

      end  % nested function
    end  % function

  end  % methods

  methods (Test)

    function test_wrapper_passesArguments(testcase)
      %%
      % The wrapper passes its name-value arguments to the parameter fields.
      app = mus2_SpeedProfileApp( ...
        HorizontalPosition = "0:4", SpeedProfile = "[0 2 2 2 0]", ...
        ZeroSpeedThreshold = "1e-3", MaxStep = "1/6", ...
        ZoneTiming = "ZoneStartTime", StopDuration = "3", ZoneStartTime = "2");

      verifyEqual(testcase, app.HorizontalPositionUI.ValueText, "0:4")
      verifyEqual(testcase, app.SpeedProfileUI.ValueText, "[0 2 2 2 0]")
      verifyEqual(testcase, app.ZeroSpeedThresholdUI.ValueText, "1e-3")
      verifyEqual(testcase, app.MaxStepUI.ValueText, "1/6")
      verifyEqual(testcase, app.ZoneTimingUI.Value, "ZoneStartTime")
      verifyEqual(testcase, app.StopDurationUI.ValueText, "3")
      verifyEqual(testcase, app.ZoneStartTimeUI.ValueText, "2")
      verifyEqual(testcase, app.ZoneData.Table1.TDerived(1), 2, AbsTol=1e-12)

    end  % function

    function test_wrapper_passesParameterFileAndStruct(testcase)
      %%
      % The wrapper passes the parameter file and the struct name.
      sample_file = mus2.FileUtil.getFileFullPath("SpeedProfile_SampleParams1.m");

      app = mus2_SpeedProfileApp(AppParameterFileName=sample_file, AppParameterStructName="SpeedParams");

      verifyEqual(testcase, app.MaxStepUI.ValueText, "SpeedParams.MaxStep")
      verifyEqual(testcase, app.ZoneTimingUI.Value, "ZoneStartTime")
      verifyEqual(testcase, app.AppParameterStructName, "SpeedParams")

    end  % function

    function test_wrapper_passesBlockPath(testcase)
      %%
      % The wrapper passes the block path to the block selector.
      block = "SpeedProfileApp_SampleModel/PS Lookup Table (1D)";

      app = mus2_SpeedProfileApp(BlockPath=block);

      verifyEqual(testcase, app.SelectorUI.BlockPath, block)

    end  % function

    function test_wrapper_setsAppSourceName(testcase)
      %%
      % The window header shows the name of the wrapper.
      app = mus2_SpeedProfileApp();

      verifyEqual(testcase, app.Window.HeaderUI.AppSourceName, "mus2_SpeedProfileApp")

    end  % function

    function test_wrapper_noOutputWithoutAssignment(testcase)
      %%
      % Without an output argument, the wrapper returns nothing, but the app opens.
      figs_before = findall(groot, Type="figure");

      mus2_SpeedProfileApp();

      verifyNumElements(testcase, setdiff(findall(groot, Type="figure"), figs_before), 1)

    end  % function

    function test_noBinaryFiles(testcase)
      %%
      % Constraint of the app: no binary live scripts (.mlx) and no binary models (.slx).
      app_folder = fileparts(fileparts(mfilename("fullpath")));

      verifyEmpty(testcase, dir(fullfile(app_folder, "**", "*.mlx")))
      verifyEmpty(testcase, dir(fullfile(app_folder, "**", "*.slx")))

    end  % function

    function test_descriptionIsPlainTextLiveScript(testcase)
      %%
      % The source of the description page is a plain text live script, and the HTML page
      % that the app opens exists next to it.
      source_file = mus2.FileUtil.getFileFullPath("SpeedProfileApp_Description_mus2_live.m");

      verifyTrue(testcase, mus2.FileUtil.isPlainTextLiveScript(source_file))
      verifyTrue(testcase, isfile(fullfile(fileparts(source_file), "SpeedProfileApp_Description_mus2.html")))

    end  % function

  end  % methods
end  % classdef
