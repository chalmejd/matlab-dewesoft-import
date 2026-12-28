# matlab-dewesoft-import
Import Dewsoft data into MATLAB for further analysis

This package is based on the [DEWESoft Data Reader Library](https://dewesoft.com/download/developer-downloads). With this package you can import full speed data from analog or digital channels. Reduced data (Min, Max, Average, RMS) is not returned, so a channel that was only stored at the reduced rate comes in empty.

## Basic function overview.
- Use main.m
  - Prompts user for .dxd file to import into MATLAB
  - Removes any invalid characters from the channel names
  - Adds a number when two channels have the same name (`Speed`, `Speed_1`), and prints each channel that was renamed
  - Assigns channel data and time values into MATLAB arrays named after each channel.
  - Array channels (for example an FFT) come in with one row per sample

## Tests
In the `tests` folder, run `run_tests` in MATLAB, or `octave --eval run_tests` from a terminal. No Dewesoft file is needed. MATLAB runs the channel name tests; the reader and main.m tests use a stand-in for the Dewesoft library and only run in GNU Octave.
