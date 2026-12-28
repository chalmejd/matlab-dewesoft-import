clc
clear
close all

% Prompting user for target Dewesoft file
[file,location] = uigetfile('*.dxd');
if isequal(file, 0)
    disp('No file selected')
    return
end
fullFileName = fullfile(location, file);

% Importing data from Dewesoft file
data = dw_data_reader(fullFileName);

% Pick a valid, unique variable name for each channel. The names listed here are used by this script, so a channel with
% one of these names gets a number at the end instead of overwriting it.
scriptNames = {'file', 'location', 'fullFileName', 'data', 'scriptNames', 'channels', 'i', 'channel', 'output', ...
    'timeOutput', 'ans', 'eval', 'cell2mat', 'isempty', 'fprintf'};
channels = dw_variable_names(data.name, scriptNames);

% Loop through each channel in the Dewesoft file
for i = 1:height(data)
    channel = channels{i};
    % Change cell array to matlab array
    output = cell2mat(data.data(i));
    % Assign output array to variable matching channel name
    eval([channel '= output;']);
    
    % Repeat above for time data for each channel
    timeOutput = cell2mat(data.time(i));
    eval([channel '_time = timeOutput;']);

    % Point out channels that would otherwise look like a failed import
    if isempty(output)
        fprintf('%s is empty: the file has no full speed data for this channel\n', channel);
    end
end
