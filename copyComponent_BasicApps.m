function copyComponent_BasicApps(NameValuePair)
% Copy files from the Devel folder to the Release folder.
%
% This function assumes that the source files are version-managed with git.
% The API files are copied separately.

% Copyright 2026 The MathWorks, Inc.

arguments (Input)
  NameValuePair.DryRun (1,1) logical = true
end  % arguments

try
  repo = gitrepo;
catch exception

  rethrow(exception)

end  % try, catch
repo_top_folder = repo.WorkingFolder;

source_top = fullfile(repo_top_folder, "Devel", "BasicApps");
assert(isfolder(source_top))

dst = fullfile(repo_top_folder, "Release-mus2", "ModelingUtilityForSimscape");
safe_mkdir(dst, NameValuePair.DryRun)

dst_media = fullfile(dst, "media");
safe_mkdir(dst_media, NameValuePair.DryRun)

% -----------------------------------------------------------------------------
% FileList

safe_copyfile(fullfile(source_top, "FileList", "mus2", "mus2_FileListApp.m"), dst, NameValuePair.DryRun)
safe_copyfile(fullfile(source_top, "FileList", "mus2", "media", "screenshot-FileListApp-light-1.png"), dst_media, NameValuePair.DryRun)

% FileSearch
safe_copyfile(fullfile(source_top, "FileSearch", "mus2", "mus2_FileSearchApp.m"), dst, NameValuePair.DryRun)
safe_copyfile(fullfile(source_top, "FileSearch", "mus2", "media", "screenshot-FileSearchAppMain-light-1.png"), dst_media, NameValuePair.DryRun)
safe_copyfile(fullfile(source_top, "FileSearch", "mus2", "media", "screenshot-FileSearchResultAppMain-light-1.png"), dst_media, NameValuePair.DryRun)

% FolderSearch
safe_copyfile(fullfile(source_top, "FolderSearch", "mus2", "mus2_FolderSearchApp.m"), dst, NameValuePair.DryRun)
safe_copyfile(fullfile(source_top, "FolderSearch", "mus2", "media", "screenshot-FolderSearchAppMain-light-1.png"), dst_media, NameValuePair.DryRun)
safe_copyfile(fullfile(source_top, "FolderSearch", "mus2", "media", "screenshot-FolderSearchResultAppMain-light-1.png"), dst_media, NameValuePair.DryRun)

% TextSearch
safe_copyfile(fullfile(source_top, "TextSearch", "mus2", "mus2_TextSearchApp.m"), dst, NameValuePair.DryRun)
safe_copyfile(fullfile(source_top, "TextSearch", "mus2", "mus2_TextSearchResultApp.m"), dst, NameValuePair.DryRun)
safe_copyfile(fullfile(source_top, "TextSearch", "mus2", "media", "screenshot-TextSearchAppMain-light-1.png"), dst_media, NameValuePair.DryRun)
safe_copyfile(fullfile(source_top, "TextSearch", "mus2", "media", "screenshot-TextSearchResultAppMain-light-1.png"), dst_media, NameValuePair.DryRun)

end  % function
