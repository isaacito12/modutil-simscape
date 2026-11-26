function App = CodeCoverageApp_AppUtil
% Open the code coverage app with the AppUtil's code coverage result.

% Copyright 2026 The MathWorks, Inc.

arguments (Output)
  App struct
end  % arguments

result = matlab.buildtool.io.FileCollection.fromPaths("**/code-coverage.xml").paths';

if isempty(result)
  disp("Code coverage file was not found.")

  return

end  % if

logical_index = contains(result, "AppUtil") & contains(result, "test-result" + ("/"|"\"));

if any(logical_index)
  target_file = result(logical_index);

else
  disp("Code coverage file for AppUtil was not found.")

  return

end  % if

coverage_app = CodeCoverageApp(target_file(1));

if nargout > 0
  App = coverage_app;
end  % if
end  % function
