function closeAllFigures
% Delete all figure windows and close all Simulink models, to give a clean state for the next test.
%
% This function deletes every figure, including the ones that "close all" does not close:
% figures with hidden handles such as the figures created by uifigure (HandleVisibility is "off").
% It deletes not only the figures of the test target but also all the other figures.
%
% Variables in the base workspace are not cleared, to make it easy to debug after a test.
%
% Use this function in a test class as a teardown function.
%   addTeardown(testcase, @mus2.TestUtil.closeAllFigures)
%
% Example
%   mus2.TestUtil.closeAllFigures

% Copyright 2026 The MathWorks, Inc.

figs = findall(0, Type="Figure");
delete(figs)

bdclose all

end  % function
