function App = mus2_SignalDesignApp(BlockPath)

% Copyright 2025 The MathWorks, Inc.

arguments (Input)
  BlockPath (1,1) string = ""
end  % arguments

arguments (Output)
  App mus2.SignalUtil.SignalDesignAppMain {mustBeScalarOrEmpty}
end  % arguments

app_main = mus2.SignalUtil.SignalDesignAppMain(BlockPath=BlockPath);

app_main.Window.HeaderUI.AppSourceName = mfilename;

if nargout > 0
  App = app_main;
end  % if
end  % function
