function EEG = hbn_highpass(EEG, cutoff_hz)
% hbn_highpass  Apply a high-pass FIR filter to remove slow drift.
%
%   EEG = hbn_highpass(EEG, cutoff_hz)
%
%   Inputs
%     EEG       - EEGLAB struct
%     cutoff_hz - high-pass edge frequency in Hz (default 1)
%
%   Uses pop_eegfiltnew (Hamming-windowed sinc FIR). Filter order is chosen
%   automatically to reach the requested transition band. Run before cleanline
%   because cleanline assumes a detrended signal.

if nargin < 2 || isempty(cutoff_hz)
    cutoff_hz = 1;
end

EEG = pop_eegfiltnew(EEG, cutoff_hz, []);
EEG = eeg_checkset(EEG);
end
