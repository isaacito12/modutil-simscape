classdef uiUptodateTest_PhysicalValue < matlab.uitest.TestCase
  % UI up-to-date test for apps with class-based unit test

  % Overview of App Testing Framework
  % https://www.mathworks.com/help/matlab/matlab_prog/overview-of-app-testing-framework.html
  %
  % matlab.uitest.TestCase Class for testing apps
  % https://www.mathworks.com/help/matlab/ref/matlab.uitest.testcase-class.html
  %
  % Table of Verifications, Assertions, and Other Qualifications
  % https://www.mathworks.com/help/matlab/matlab_prog/types-of-qualifications.html
  %
  % Test Browser
  % https://www.mathworks.com/help/matlab/ref/testbrowser-app.html

  % Copyright 2024-2026 The MathWorks, Inc.

  properties
    % Some of the tests in this class run only if test is running locally under the LocalTopFolder.
    LocalTopFolder (1,1) pattern = mus2.TestUtil.getLocalTopFolder
  end  % properties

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
    % Functions in the Test section are the tests.
    % Before a function in this section runs, the functions defined in the TestMethodSetup section run.

    %% Screenshots

    function app_screenshot_dark_1(testcase)
      %%
      if mus2.TestUtil.isR2024bOrOlder || mus2.TestUtil.isNonLocal(testcase.LocalTopFolder)
        disp("!Skipping")

        return

      end  % if
      % R2025a or newer
      source = mus2.FileUtil.getFileFullPath("DemoApp_PhysicalValue_1_workspace");
      destination = fullfile(pwd, "screenshot-DemoApp_PhysicalValue_1_workspace-dark.png");

      if not(isfile(destination)) || mus2.FileUtil.sourceFileIsNewer(Source=source, Destination=destination)
        app = DemoApp_PhysicalValue_1_workspace;  % !screenshot-target
        app.Window.MainFigure.Theme = "dark";
        drawnow
        exportapp(app.Window.MainFigure, destination)
      else
        disp("Screenshot is up to date.")
      end  % if

      destination_is_newer = not(mus2.FileUtil.sourceFileIsNewer(Source=source, Destination=destination));
      verifyTrue(testcase, destination_is_newer)
    end  % function

    function app_screenshot_light_1(testcase)
      %%
      if mus2.TestUtil.isNonLocal(testcase.LocalTopFolder)
        disp("!Skipping")

        return

      end  % if
      source = mus2.FileUtil.getFileFullPath("DemoApp_PhysicalValue_1_workspace");
      if isMATLABReleaseOlderThan("R2025a")
        % R2024b
        destination = fullfile(pwd, "screenshot-DemoApp_PhysicalValue_1_workspace-24b.png");
      else
        % R2025a or newer
        destination = fullfile(pwd, "screenshot-DemoApp_PhysicalValue_1_workspace-light.png");
      end  % if

      if not(isfile(destination)) || mus2.FileUtil.sourceFileIsNewer(Source=source, Destination=destination)
        app = DemoApp_PhysicalValue_1_workspace;  % !screenshot-target
        app.Window.MainFigure.Theme = "light";
        drawnow
        exportapp(app.Window.MainFigure, destination)
      else
        disp("Screenshot is up to date.")
      end  % if

      destination_is_newer = not(mus2.FileUtil.sourceFileIsNewer(Source=source, Destination=destination));
      verifyTrue(testcase, destination_is_newer)
    end  % function

    % -------------------------------------------------------------------------

    function app_screenshot_dark_2(testcase)
      %%
      if mus2.TestUtil.isR2024bOrOlder || mus2.TestUtil.isNonLocal(testcase.LocalTopFolder)
        disp("!Skipping")

        return

      end  % if
      % R2025a or newer
      source = mus2.FileUtil.getFileFullPath("DemoApp_PhysicalValue_2_listener");
      destination = fullfile(pwd, "screenshot-DemoApp_PhysicalValue_2_listener-dark.png");

      if not(isfile(destination)) || mus2.FileUtil.sourceFileIsNewer(Source=source, Destination=destination)
        app = DemoApp_PhysicalValue_2_listener;  % !screenshot-target
        app.Window.MainFigure.Theme = "dark";
        drawnow
        exportapp(app.Window.MainFigure, destination)
      else
        disp("Screenshot is up to date.")
      end  % if

      destination_is_newer = not(mus2.FileUtil.sourceFileIsNewer(Source=source, Destination=destination));
      verifyTrue(testcase, destination_is_newer)
    end  % function

    function app_screenshot_light_2(testcase)
      %%
      if mus2.TestUtil.isNonLocal(testcase.LocalTopFolder)
        disp("!Skipping")

        return

      end  % if
      source = mus2.FileUtil.getFileFullPath("DemoApp_PhysicalValue_2_listener");
      if isMATLABReleaseOlderThan("R2025a")
        % R2024b
        destination = fullfile(pwd, "screenshot-DemoApp_PhysicalValue_2_listener-24b.png");
      else
        % R2025a or newer
        destination = fullfile(pwd, "screenshot-DemoApp_PhysicalValue_2_listener-light.png");
      end  % if

      if not(isfile(destination)) || mus2.FileUtil.sourceFileIsNewer(Source=source, Destination=destination)
        app = DemoApp_PhysicalValue_2_listener;  % !screenshot-target
        app.Window.MainFigure.Theme = "light";
        drawnow
        exportapp(app.Window.MainFigure, destination)
      else
        disp("Screenshot is up to date.")
      end  % if

      destination_is_newer = not(mus2.FileUtil.sourceFileIsNewer(Source=source, Destination=destination));
      verifyTrue(testcase, destination_is_newer)
    end  % function

  end  % methods
end  % classdef
