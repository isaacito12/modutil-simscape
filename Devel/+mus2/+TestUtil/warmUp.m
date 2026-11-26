function warmUp
% Use the graphics and Simulink features once so that one-time warnings appear before the tests start.
%
% MATLAB displays some warnings at the first use of a feature in a session only. Examples:
%   MATLAB:graphics:HardwareUnavailable  (machine without graphics acceleration hardware)
%   RTW:buildProcess:BadFolderPreferences  (Simulink CacheFolder or CodeGenFolder does not exist)
% If that happens during a test, verifyWarningFree fails for a reason unrelated to the test.
% Calling this function before the tests moves such warnings out of the tests.
% The warnings are displayed here as usual. They are not suppressed.
%
% Example
%   mus2.TestUtil.warmUp

% Copyright 2026 The MathWorks, Inc.

% Simulink: starts Simulink in this session.
load_system("simulink")

% Graphics: use both the figure types, uifigure (apps) and figure (plots).
UIFigure = uifigure(Visible="off");
cleanup_1 = onCleanup(@() delete(UIFigure));
UIAxes = uiaxes(UIFigure);
plot(UIAxes, 1:3)

Figure = figure(Visible="off");
cleanup_2 = onCleanup(@() delete(Figure));
plot(axes(Figure), 1:3)

drawnow

end  % function
