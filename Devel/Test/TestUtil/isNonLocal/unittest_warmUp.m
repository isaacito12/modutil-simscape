classdef unittest_warmUp < matlab.unittest.TestCase
  % Class-based unit test

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html
  %
  % matlab.unittest.TestCase Class
  % https://www.mathworks.com/help/matlab/ref/matlab.unittest.testcase-class.html

  % Copyright 2026 The MathWorks, Inc.

  methods (Test)

    function Test_runs_twice_and_leaves_no_figures(testcase)
      % The hardware-unavailable warning is expected on a machine without graphics
      % acceleration. It is turned off here only to keep the test output clean.
      id = "MATLAB:graphics:HardwareUnavailable";
      old = warning("off", id);
      addTeardown(testcase, @() warning(old))
      before = numel(findall(groot, Type="Figure"));

      mus2.TestUtil.warmUp
      mus2.TestUtil.warmUp

      after = numel(findall(groot, Type="Figure"));
      verifyEqual(testcase, after, before)
    end  % function

  end  % methods

end  % classdef
