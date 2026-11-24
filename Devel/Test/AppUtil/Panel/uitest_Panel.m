classdef uitest_Panel < matlab.uitest.TestCase
  % Class-based unit test for app

  % Overview of App Testing Framework
  % https://www.mathworks.com/help/matlab/matlab_prog/overview-of-app-testing-framework.html
  %
  % Table of Verifications, Assertions, and Other Qualifications
  % https://www.mathworks.com/help/matlab/matlab_prog/types-of-qualifications.html

  % Copyright 2024-2025 The MathWorks, Inc.

  properties
    % Do not specify the class name for a property to hold a handle to an app.
    % For class-based test apps, the class name is the app name, making
    % it difficult to use a common teardown if the class name is specified here.
    App (1,1)
  end  % properties

  methods (TestMethodSetup)
    % Functions in this "TestMethodSetup" section always run before
    % each test defined in the "Test" section runs.

    function test_method_setup(testcase)
      %%
      function closeAll
        % Delete the app's figure object from memory.
        if class(testcase.App) ~= "double"
          if isstruct(testcase.App) && not(isfield(testcase.App, "Window"))
            % Function-based app with no window to delete.

            return

          end  % if
          delete(testcase.App.MainFigure)
        end  % if
        close all
        bdclose all
      end  % nested function

      % addTeardown adds a function which always runs after each test.
      % Even if the execution of a test ends with an error, the teardown function runs.
      addTeardown(testcase, @closeAll)

      close all
      bdclose all
    end  % function

  end  % methods

  methods (Test)
    % Functions in the Test section are the tests.
    % Before a function in this section runs, the functions defined in the TestMethodSetup section run.

    %% Minimum quality check
    % Check that models, scripts, functions, and classes run right out of the box.

    % Warnings can be displayed even when the app opens and starts working seemingly normally.
    % Make sure there is no warning when opening an app.

    function app_launches_without_warnings_1(testcase)
      verifyWarningFree(testcase, @() target())
      function target()
        testcase.App = apptest_Panel_1_simplest;  % !test-target
      end  % nested function
    end  % function

    function app_launches_without_warnings_2(testcase)
      verifyWarningFree(testcase, @() target())
      function target()
        testcase.App = apptest_Panel_2_tiledlayout;  % !test-target
      end  % nested function
    end  % function

    function app_launches_without_warnings_3(testcase)
      verifyWarningFree(testcase, @() target())
      function target()
        testcase.App = apptest_Panel_3_heatmap;  % !test-target
      end  % nested function
    end  % function

    function app_launches_without_warnings_4(testcase)
      verifyWarningFree(testcase, @() target())
      function target()
        testcase.App = apptest_Panel_4_heatmap_in_tiledlayout;  % !test-target
      end  % nested function
    end  % function

    function app_launches_without_warnings_5(testcase)
      verifyWarningFree(testcase, @() target())
      function target()
        testcase.App = apptest_Panel_5_stackedplot;  % !test-target
      end  % nested function
    end  % function

    function app_launches_without_warnings_6(testcase)
      verifyWarningFree(testcase, @() target())
      function target()
        testcase.App = apptest_Panel_6_parallelplot;  % !test-target
      end  % nested function
    end  % function

    function app_launches_without_warnings_7(testcase)
      verifyWarningFree(testcase, @() target())
      function target()
        testcase.App = apptest_Panel_7_piechart_donutchart;  % !test-target
      end  % nested function
    end  % function

    function app_launches_without_warnings_8(testcase)
      verifyWarningFree(testcase, @() target())
      function target()
        testcase.App = apptest_Panel_8_scatterhistogram;  % !test-target
      end  % nested function
    end  % function

    %% Repeatability
    % The plotted data must not be random, so that the screenshots below are repeatable.

    function Data_is_repeatable(testcase)
      demo_functions = {
        @apptest_Panel_3_heatmap
        @apptest_Panel_5_stackedplot
        @apptest_Panel_6_parallelplot
        };

      for demo_k = 1 : numel(demo_functions)
        app_1 = demo_functions{demo_k}();
        data_1 = app_1.Data;
        delete(app_1.MainFigure)

        app_2 = demo_functions{demo_k}();
        data_2 = app_2.Data;
        delete(app_2.MainFigure)

        verifyEqual(testcase, data_2, data_1, "The data of " + func2str(demo_functions{demo_k}) + " are not repeatable.")
      end  % for
    end  % function

    %% Color theme
    % Take screenshots of the app. Visually inspect the saved images.

    function LightTheme_1(testcase)
      testcase.App = apptest_Panel_1_simplest;
      drawnow
      if not(isMATLABReleaseOlderThan("R2025a"))
        testcase.App.MainFigure.Theme = "light";
      end  % if
      save_path = fullfile(pwd, "screenshot-testing-light-1.png");
      exportapp(testcase.App.MainFigure, save_path)
    end  % function

    function DarkTheme_1(testcase)
      if isMATLABReleaseOlderThan("R2025a")

        return

      end  % if
      testcase.App = apptest_Panel_1_simplest;
      drawnow
      testcase.App.MainFigure.Theme = "dark";
      save_path = fullfile(pwd, "screenshot-testing-dark-1.png");
      exportapp(testcase.App.MainFigure, save_path)
    end  % function

    function LightTheme_2(testcase)
      testcase.App = apptest_Panel_2_tiledlayout;
      drawnow
      if not(isMATLABReleaseOlderThan("R2025a"))
        testcase.App.MainFigure.Theme = "light";
      end  % if
      save_path = fullfile(pwd, "screenshot-testing-light-2.png");
      exportapp(testcase.App.MainFigure, save_path)
    end  % function

    function DarkTheme_2(testcase)
      if isMATLABReleaseOlderThan("R2025a")

        return

      end  % if
      testcase.App = apptest_Panel_2_tiledlayout;
      drawnow
      testcase.App.MainFigure.Theme = "dark";
      save_path = fullfile(pwd, "screenshot-testing-dark-2.png");
      exportapp(testcase.App.MainFigure, save_path)
    end  % function

    function LightTheme_3(testcase)
      testcase.App = apptest_Panel_3_heatmap;
      drawnow
      if not(isMATLABReleaseOlderThan("R2025a"))
        testcase.App.MainFigure.Theme = "light";
      end  % if
      save_path = fullfile(pwd, "screenshot-testing-light-3.png");
      exportapp(testcase.App.MainFigure, save_path)
    end  % function

    function DarkTheme_3(testcase)
      if isMATLABReleaseOlderThan("R2025a")

        return

      end  % if
      testcase.App = apptest_Panel_3_heatmap;
      drawnow
      testcase.App.MainFigure.Theme = "dark";
      save_path = fullfile(pwd, "screenshot-testing-dark-3.png");
      exportapp(testcase.App.MainFigure, save_path)
    end  % function

    function LightTheme_4(testcase)
      testcase.App = apptest_Panel_4_heatmap_in_tiledlayout;
      drawnow
      if not(isMATLABReleaseOlderThan("R2025a"))
        testcase.App.MainFigure.Theme = "light";
      end  % if
      save_path = fullfile(pwd, "screenshot-testing-light-4.png");
      exportapp(testcase.App.MainFigure, save_path)
    end  % function

    function DarkTheme_4(testcase)
      if isMATLABReleaseOlderThan("R2025a")

        return

      end  % if
      testcase.App = apptest_Panel_4_heatmap_in_tiledlayout;
      drawnow
      testcase.App.MainFigure.Theme = "dark";
      save_path = fullfile(pwd, "screenshot-testing-dark-4.png");
      exportapp(testcase.App.MainFigure, save_path)
    end  % function

    function LightTheme_5(testcase)
      testcase.App = apptest_Panel_5_stackedplot;
      drawnow
      if not(isMATLABReleaseOlderThan("R2025a"))
        testcase.App.MainFigure.Theme = "light";
      end  % if
      save_path = fullfile(pwd, "screenshot-testing-light-5.png");
      exportapp(testcase.App.MainFigure, save_path)
    end  % function

    function DarkTheme_5(testcase)
      if isMATLABReleaseOlderThan("R2025a")

        return

      end  % if
      testcase.App = apptest_Panel_5_stackedplot;
      drawnow
      testcase.App.MainFigure.Theme = "dark";
      save_path = fullfile(pwd, "screenshot-testing-dark-5.png");
      exportapp(testcase.App.MainFigure, save_path)
    end  % function

    function LightTheme_6(testcase)
      testcase.App = apptest_Panel_6_parallelplot;
      drawnow
      if not(isMATLABReleaseOlderThan("R2025a"))
        testcase.App.MainFigure.Theme = "light";
      end  % if
      save_path = fullfile(pwd, "screenshot-testing-light-6.png");
      exportapp(testcase.App.MainFigure, save_path)
    end  % function

    function DarkTheme_6(testcase)
      if isMATLABReleaseOlderThan("R2025a")

        return

      end  % if
      testcase.App = apptest_Panel_6_parallelplot;
      drawnow
      testcase.App.MainFigure.Theme = "dark";
      save_path = fullfile(pwd, "screenshot-testing-dark-6.png");
      exportapp(testcase.App.MainFigure, save_path)
    end  % function

    function LightTheme_7(testcase)
      testcase.App = apptest_Panel_7_piechart_donutchart;
      drawnow
      if not(isMATLABReleaseOlderThan("R2025a"))
        testcase.App.MainFigure.Theme = "light";
      end  % if
      save_path = fullfile(pwd, "screenshot-testing-light-7.png");
      exportapp(testcase.App.MainFigure, save_path)
    end  % function

    function DarkTheme_7(testcase)
      if isMATLABReleaseOlderThan("R2025a")

        return

      end  % if
      testcase.App = apptest_Panel_7_piechart_donutchart;
      drawnow
      testcase.App.MainFigure.Theme = "dark";
      save_path = fullfile(pwd, "screenshot-testing-dark-7.png");
      exportapp(testcase.App.MainFigure, save_path)
    end  % function

    function LightTheme_8(testcase)
      testcase.App = apptest_Panel_8_scatterhistogram;
      drawnow
      if not(isMATLABReleaseOlderThan("R2025a"))
        testcase.App.MainFigure.Theme = "light";
      end  % if
      save_path = fullfile(pwd, "screenshot-testing-light-8.png");
      exportapp(testcase.App.MainFigure, save_path)
    end  % function

    function DarkTheme_8(testcase)
      if isMATLABReleaseOlderThan("R2025a")

        return

      end  % if
      testcase.App = apptest_Panel_8_scatterhistogram;
      drawnow
      testcase.App.MainFigure.Theme = "dark";
      save_path = fullfile(pwd, "screenshot-testing-dark-8.png");
      exportapp(testcase.App.MainFigure, save_path)
    end  % function

  end  % methods
end  % classdef
