classdef unittest_mustBeTextOrPositiveNumber < matlab.unittest.TestCase
  % Class-based unit test

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html
  %
  % matlab.unittest.TestCase Class
  % https://www.mathworks.com/help/matlab/ref/matlab.unittest.testcase-class.html
  %
  % Test Browser
  % https://www.mathworks.com/help/matlab/ref/testbrowser-app.html

  % Copyright 2025 The MathWorks, Inc.

  methods (Test)

    function Test_1(~)
      mus2.CodeUtil.mustBeTextOrPositiveNumber("test")
    end  % function

    function Test_2(~)
      mus2.CodeUtil.mustBeTextOrPositiveNumber(0.1)
    end  % function

    function Test_error_1(testcase)
      verifyError(testcase, @() test_target, "mustBeTextOrPositiveNumber:NotTextNorPositiveNumber")
      function test_target
        mus2.CodeUtil.mustBeTextOrPositiveNumber(0)
      end  % nested function
    end  % function

  end  % methods
end  % classdef
