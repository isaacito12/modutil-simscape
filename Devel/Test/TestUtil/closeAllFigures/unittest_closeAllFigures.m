classdef unittest_closeAllFigures < matlab.unittest.TestCase
  % Class-based unit test

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html

  % Copyright 2026 The MathWorks, Inc.

  methods (Test)

    function Test_deletes_figures_including_uifigure(testcase)
      % A uifigure has HandleVisibility "off", so "close all" does not close it.
      before = numel(findall(0, Type="Figure"));
      ui_figure = uifigure(Visible="off");
      plain_figure = figure(Visible="off");
      addTeardown(testcase, @() delete([ui_figure(isvalid(ui_figure)), plain_figure(isvalid(plain_figure))]))

      close all
      verifyTrue(testcase, isvalid(ui_figure))

      mus2.TestUtil.closeAllFigures

      verifyFalse(testcase, isvalid(ui_figure))
      verifyFalse(testcase, isvalid(plain_figure))
      verifyLessThanOrEqual(testcase, numel(findall(0, Type="Figure")), before)
    end  % function

    function Test_no_figures(testcase)
      mus2.TestUtil.closeAllFigures
      verifyEmpty(testcase, findall(0, Type="Figure"))
      mus2.TestUtil.closeAllFigures  % does not error when there is nothing to close
    end  % function

    function Test_closes_models(testcase)
      name = "unittest_closeAllFigures_model";
      new_system(name)
      addTeardown(testcase, @() bdclose(name))
      verifyTrue(testcase, bdIsLoaded(name))

      mus2.TestUtil.closeAllFigures

      verifyFalse(testcase, bdIsLoaded(name))
    end  % function

  end  % methods

end  % classdef
