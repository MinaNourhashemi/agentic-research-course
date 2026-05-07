function [EEG, removed_chans] = hbn_chan_reject(EEG, corr_thr)
% hbn_chan_reject  Reject bad channels using clean_rawdata (no ASR).
%
%   [EEG, removed_chans] = hbn_chan_reject(EEG, corr_thr)
%
%   Inputs
%     EEG      - EEGLAB struct
%     corr_thr - minimum correlation of a channel with its neighbours to be
%                kept (default 0.85); channels below this are removed
%
%   Output
%     EEG           - struct with bad channels removed
%     removed_chans - cell array of removed channel labels (for logging)
%
%   All ASR thresholds are set to -1 (disabled) so only channel rejection
%   runs. ASR burst repair is deferred to Phase 2 to avoid distorting the
%   continuous data before ICA decomposition.

if nargin < 2 || isempty(corr_thr)
    corr_thr = 0.85;
end

orig_labels = {EEG.chanlocs.labels};

EEG = clean_rawdata(EEG, ...
    -1, ...         % FlatlineCriterion  - disabled
    -1, ...         % HighpassCutoff     - disabled (already filtered)
    corr_thr, ...   % ChannelCriterion
    -1, ...         % LineNoiseCriterion - disabled (cleanline already ran)
    -1, ...         % BurstCriterion     - ASR disabled
    -1);            % WindowCriterion    - window rejection disabled

kept_labels   = {EEG.chanlocs.labels};
removed_chans = setdiff(orig_labels, kept_labels, 'stable');
EEG = eeg_checkset(EEG);
end
