function Updated = exportAppIfDifferent(Figure, Destination)
% Export an app screenshot over a file under version control only if the image differs.
%
% This exports the figure to a temporary file and calls mus2.TestUtil.updateFileIfDifferent.
%
% Example
%   mus2.TestUtil.exportAppIfDifferent(app.Window.MainFigure, destination_fullpath)

% Copyright 2026 The MathWorks, Inc.

arguments (Input)
  Figure (1,1) matlab.ui.Figure
  Destination (1,1) string
end  % arguments

arguments (Output)
  Updated (1,1) logical
end  % arguments

[~, name, ext] = fileparts(Destination);
generated = fullfile(mus2.TestUtil.getTestOutputFolder("exportAppIfDifferent"), name + ext);
exportapp(Figure, generated)
Updated = mus2.TestUtil.updateFileIfDifferent(generated, Destination);

end  % function
