function names = dw_variable_names(channelNames, reservedNames)
% Turn Dewesoft channel names into valid MATLAB variable names, with no two the same.
%
%   names = dw_variable_names(channelNames, reservedNames)
%
%% Inputs
% channelNames  - Cell array of channel names, in file order.
% reservedNames - Cell array of variable names that must not be used.
%
%% Outputs
% names - Cell array of variable names. names{k} and [names{k} '_time'] are both free to use for channel k.
%
%% Description
% The characters % ( ) # / \ - and spaces are removed. Anything else MATLAB does not allow in a name becomes an
% underscore, and a name that starts with a number gets an x in front. When two channels end up with the same name, the
% first keeps it and the next ones get _1, _2, ... at the end. Every name changed this way is printed.

TIME_SUFFIX = '_time';
MAX_LENGTH = namelengthmax - 10; % leave room for a number and the time suffix

names = cell(size(channelNames));
used = reservedNames(:);
for iChannel = 1:numel(channelNames)
    % Remove invalid characters from channel names for variables
    stripped = regexprep(channelNames{iChannel}, '[\% ()#/\\-]', '');
    base = matlab.lang.makeValidName(stripped);
    base = base(1:min(end, MAX_LENGTH));

    % Add a number until the name and its time name are both free
    name = base;
    n = 0;
    while any(ismember({name, [name TIME_SUFFIX]}, used))
        n = n + 1;
        name = sprintf('%s_%d', base, n);
    end

    if ~strcmp(name, stripped)
        fprintf('Channel %d "%s" is saved as %s\n', iChannel, channelNames{iChannel}, name);
    end
    names{iChannel} = name;
    used = [used; {name; [name TIME_SUFFIX]}]; %#ok<AGROW>
end
end
