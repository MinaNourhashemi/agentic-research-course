function EEG = hbn_import_bids(bids_root, subj_id, derivatives_dir)
% hbn_import_bids  Import a single HBN subject from BIDS using pop_importbids.
%
%   EEG = hbn_import_bids(bids_root, subj_id, derivatives_dir)
%
%   Inputs
%     bids_root       - path to the BIDS dataset root (ds005507-mini)
%     subj_id         - subject label WITHOUT the 'sub-' prefix (e.g. 'NDARAB123')
%     derivatives_dir - path where pop_importbids will write intermediate files
%
%   Output
%     EEG - EEGLAB struct for the ThePresent task, channel locations included

if ~exist(bids_root, 'dir')
    error('hbn_import_bids: bids_root not found: %s', bids_root);
end

subj_eeg_dir = fullfile(bids_root, ['sub-' subj_id], 'eeg');
if ~exist(subj_eeg_dir, 'dir')
    error('hbn_import_bids: no eeg/ folder for sub-%s', subj_id);
end

% pop_importbids loads all tasks; filter to ThePresent afterward because
% the BIDS importer does not support a task argument directly.
[ALLEEG, ~, ~, ~] = pop_importbids(bids_root, ...
    'bidsevent',   'on', ...
    'bidschanloc', 'on', ...
    'outputdir',   derivatives_dir, ...
    'subjects',    {subj_id});

% Keep only the ThePresent task set.
idx = find(arrayfun(@(e) contains(e.task, 'ThePresent', 'IgnoreCase', true), ALLEEG));

if isempty(idx)
    error('hbn_import_bids: ThePresent task not found for sub-%s', subj_id);
end
if numel(idx) > 1
    warning('hbn_import_bids: %d ThePresent sets found for sub-%s; using first.', ...
        numel(idx), subj_id);
end

EEG = ALLEEG(idx(1));
EEG = eeg_checkset(EEG);
end
