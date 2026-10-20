classdef unittest_isVariableNameOrFieldPath < matlab.unittest.TestCase
  % Class-based unit test

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html
  %
  % matlab.unittest.TestCase Class
  % https://www.mathworks.com/help/matlab/ref/matlab.unittest.testcase-class.html

  % Copyright 2026 The MathWorks, Inc.

  properties (TestParameter)

    ValidName = {"a", "A1", "k_0", "SpeedParams", "Params.Speed", "p.q.r.s", 'a.b', ...
      string(repmat('a', 1, namelengthmax))}

    InvalidName = {"", '', " ", " a", "a ", "a b", "1a", "_a", "a.", ".a", "a..b", "a.1b", ...
      "disp(1)", "a;b", "a, b", "a=1", "a.b; x = 1", "assignin('base', 'x', 1)", """a""", "'a'", ...
      "a(1)", "a{1}", "a.(b)", "a+b", "end", "for", "a.end", "ä", ...
      string(repmat('a', 1, namelengthmax + 1))}

    NotText = {1, true, {}, {'a'}, ["a", "b"], ['a'; 'b'], struct("a", 1), missing, string(missing)}

  end  % properties

  methods (Test)

    function test_validName(testcase, ValidName)
      verifyTrue(testcase, mus1.CodeUtil.isVariableNameOrFieldPath(ValidName))
    end  % function

    function test_invalidName(testcase, InvalidName)
      verifyFalse(testcase, mus1.CodeUtil.isVariableNameOrFieldPath(InvalidName))
    end  % function

    function test_notText(testcase, NotText)
      verifyFalse(testcase, mus1.CodeUtil.isVariableNameOrFieldPath(NotText))
    end  % function

    function test_returnsLogicalScalar(testcase)
      verifyClass(testcase, mus1.CodeUtil.isVariableNameOrFieldPath("a"), "logical")
      verifySize(testcase, mus1.CodeUtil.isVariableNameOrFieldPath("a"), [1 1])
    end  % function

  end  % methods
end  % classdef
