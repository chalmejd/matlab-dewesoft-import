function varargout = calllib(~, fn, varargin)
% Stand-in for the Dewesoft library. Serves the file description in the global FAKE_DXD.
global FAKE_DXD
a = varargin;
FAKE_DXD.calls{end+1} = fn;
varargout = {'DWSTAT_OK'};
switch fn
    case {'DWInit', 'DWDeInit', 'DWCloseDataFile'}
    case 'DWGetVersion'
        varargout = {int32(4020024)};
    case 'DWOpenDataFile'
        varargout = {'DWSTAT_OK', a{1}, struct()};
    case 'DWGetEventListCount'
        varargout = {int32(0)};
    case 'DWGetChannelListCount'
        varargout = {int32(numel(FAKE_DXD.channels))};
    case 'DWGetHeaderEntryCount'
        varargout = {int32(numel(FAKE_DXD.headers))};
    case {'DWGetChannelListItem', 'DWGetHeaderEntryListItem'}
        if strcmp(fn, 'DWGetChannelListItem')
            c = FAKE_DXD.channels(a{1} + 1);
        else
            c = FAKE_DXD.headers(a{1} + 1);
        end
        a{2}.Value = int32(a{1});
        a{6}.Value = int32(0);
        a{7}.Value = int32(max(1, size(c.data, 2)));
        varargout = {'DWSTAT_OK', a{2}, c.name, c.unit, ''};
    case 'DWGetHeaderEntryText'
        varargout = {'DWSTAT_OK', 'header text'};
    case 'DWGetScaledSamplesCount'
        varargout = {int64(size(FAKE_DXD.channels(a{1} + 1).data, 1))};
    case {'DWGetScaledSamples', 'DWGetReducedAveValues'}
        if FAKE_DXD.failOnRead
            varargout = {'DWSTAT_ERROR_FILE_CORRUPT'};
            return
        end
        c = FAKE_DXD.channels(a{1} + 1);
        a{4}.Value = reshape(c.data.', [], 1); % all the values of one sample are stored together
        a{5}.Value = c.time;
    case 'DWGetReducedValuesCount'
        a{2}.Value = int32(size(FAKE_DXD.channels(a{1} + 1).data, 1));
    otherwise
        error('unexpected library call %s', fn);
end
end
