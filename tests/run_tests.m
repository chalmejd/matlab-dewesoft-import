function run_tests()
% Tests for dw_variable_names, dw_data_reader and main. See README.md.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..'));
tests = {@test_ordinary_names_are_unchanged, @test_invalid_names, @test_duplicate_names, @test_time_name_collision, ...
    @test_reserved_names, @test_long_names};
if exist('OCTAVE_VERSION', 'builtin')
    addpath(fullfile(here, 'octave_fakes'));
    tests = [tests, {@test_reader_plain_channel, @test_reader_header_entries, @test_reader_array_channel, ...
        @test_reader_no_channels, @test_reader_closes_file_after_error, @test_main_duplicates, ...
        @test_main_script_names, @test_main_cancel}];
end

failed = 0;
for k = 1:numel(tests)
    try
        tests{k}();
        fprintf('ok    %s\n', func2str(tests{k}));
    catch err
        failed = failed + 1;
        fprintf('FAIL  %s: %s\n', func2str(tests{k}), err.message);
    end
end
fprintf('%d of %d passed\n', numel(tests) - failed, numel(tests));
if failed > 0
    error('run_tests:failed', '%d tests failed', failed);
end
end

%% Channel names
function test_ordinary_names_are_unchanged()
names = dw_variable_names({'Input Torque (Nm)'; 'GPSvel'; 'cos_phi_1p'; 'A/B-1'}, {});
assert(isequal(names, {'InputTorqueNm'; 'GPSvel'; 'cos_phi_1p'; 'AB1'}))
end

function test_invalid_names()
names = dw_variable_names({'AI 1.2'; 'P&T'; '1st gear'; 'x=1;y'; ''}, {});
assert(all(cellfun(@isvarname, names)))
assert(numel(unique(names)) == 5)
end

function test_duplicate_names()
names = dw_variable_names({'Speed'; 'Speed'; 'Speed 1'; 'Speed_1'}, {});
assert(strcmp(names{1}, 'Speed'))
assert(strcmp(names{2}, 'Speed_1'))
assert(numel(unique(names)) == 4)
end

function test_time_name_collision()
names = dw_variable_names({'Speed'; 'Speed_time'; 'Oil_time'; 'Oil'}, {});
allNames = [names; strcat(names, '_time')];
assert(numel(unique(allNames)) == 8)
end

function test_reserved_names()
names = dw_variable_names({'data'; 'i'}, {'data', 'i'});
assert(isequal(names, {'data_1'; 'i_1'}))
end

function test_long_names()
long = repmat('a', 1, 90);
names = dw_variable_names({long; [long 'b']}, {});
assert(~strcmp(names{1}, names{2}))
assert(all(cellfun(@(n) isvarname([n '_time']), names)))
end

%% Reader (GNU Octave with the stand-in library)
function setup(channels)
global FAKE_DXD
FAKE_DXD = struct('channels', channels, 'headers', [], 'loaded', false, 'failOnRead', false, 'file', 'test.dxd');
FAKE_DXD.calls = {};
end

function c = channel(name, data)
c = struct('name', name, 'unit', 'Nm', 'data', data, 'time', (0:size(data, 1) - 1).' / 10);
end

function test_reader_plain_channel()
setup(channel('Torque', [1; 2; 3]))
t = dw_data_reader('test.dxd');
assert(isequal(t.data{1}, [1; 2; 3]))
assert(isequal(t.time{1}, [0; 0.1; 0.2]))
end

function test_reader_header_entries()
global FAKE_DXD
setup(channel('Torque', [1; 2; 3]))
FAKE_DXD.headers = channel('Operator', []);
t = dw_data_reader('test.dxd');
assert(isequal(t.data{1}, [1; 2; 3]))
end

function test_reader_array_channel()
fft = [11 12 13; 21 22 23]; % 2 samples of 3 values
setup(channel('FFT', fft))
t = dw_data_reader('test.dxd');
assert(isequal(t.data{1}, fft))
end

function test_reader_no_channels()
setup(struct('name', {}, 'unit', {}, 'data', {}, 'time', {}))
FAKE = [];
try
    dw_data_reader('test.dxd');
catch FAKE
end
assert(~isempty(FAKE) && strcmp(FAKE.identifier, 'dw_data_reader:noChannels'))
end

function test_reader_closes_file_after_error()
global FAKE_DXD
setup(channel('Torque', [1; 2; 3]))
FAKE_DXD.failOnRead = true;
failed = false;
try
    dw_data_reader('test.dxd');
catch
    failed = true;
end
assert(failed)
assert(isequal(FAKE_DXD.calls(end-1:end), {'DWCloseDataFile', 'DWDeInit'}))
end

%% main.m (GNU Octave with the stand-in library)
function test_main_duplicates()
setup([channel('P', [1; 2]), channel('P', [3; 4]), channel('AI 1.2', [5; 6])])
v = run_main();
assert(isequal(v.P, [1; 2]))
assert(isequal(v.P_1, [3; 4]))
assert(isequal(v.AI1_2, [5; 6]))
end

function test_main_script_names()
setup([channel('data', [1; 2]), channel('i', [3; 4]), channel('Speed', [5; 6]), channel('Slow', zeros(0, 1))])
v = run_main();
assert(isequal(v.data_1, [1; 2]))
assert(isequal(v.i_1, [3; 4]))
assert(isequal(v.Speed, [5; 6]))
assert(isempty(v.Slow))
end

function test_main_cancel()
global FAKE_DXD
setup(channel('Torque', [1; 2]))
FAKE_DXD.file = 0;
run_main();
assert(isempty(FAKE_DXD.calls))
end

function vars = run_main()
% Run main.m in the base workspace, where it can clear and create variables freely
evalin('base', 'main');
names = evalin('base', 'who');
vars = struct();
for k = 1:numel(names)
    vars.(names{k}) = evalin('base', names{k});
end
end
