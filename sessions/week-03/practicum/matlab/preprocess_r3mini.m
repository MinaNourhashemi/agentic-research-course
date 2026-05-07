% preprocess_r3mini.m  Phase 1 preprocessing for HBN R3-mini (20 subjects).
%
% Steps per subject
%   1. Import BIDS (ThePresent task, channel locs from BIDS)
%   2. High-pass filter at 1 Hz
%   3. Remove line noise at 60/120/180 Hz (CleanLine)
%   4. Reject bad channels (clean_rawdata, channel criterion only)
%   5. Save cleaned set to derivatives/preproc/
%
% Run from MATLAB or via matlab-mcp-tools:
%   run('/path/to/preprocess_r3mini.m')

%% --- Configuration (edit these) ---
bids_root       = '/path/to/ds005507-mini';   % R3-mini BIDS root
derivatives_dir = fullfile(bids_root, 'derivatives', 'preproc');

hp_cutoff_hz  = 1;             % high-pass edge (Hz)
line_freqs    = [60 120 180];  % US mains + harmonics
chan_corr_thr = 0.85;          % clean_rawdata channel correlation threshold

%% --- Discover subjects ---
subj_dirs = dir(fullfile(bids_root, 'sub-*'));
subj_dirs = subj_dirs([subj_dirs.isdir]);
subj_ids  = {subj_dirs.name};
subj_ids  = cellfun(@(s) strrep(s, 'sub-', ''), subj_ids, 'UniformOutput', false);

if isempty(subj_ids)
    error('preprocess_r3mini: no sub-* directories found in %s', bids_root);
end
fprintf('Found %d subjects.\n', numel(subj_ids));

%% --- Preprocessing loop ---
log = struct('subj', {}, 'status', {}, 'removed_chans', {}, 'msg', {});

for i = 1:numel(subj_ids)
    subj = subj_ids{i};
    fprintf('\n[%d/%d] sub-%s\n', i, numel(subj_ids), subj);

    entry.subj          = subj;
    entry.removed_chans = {};
    entry.msg           = '';

    try
        % Step 1: import
        EEG = hbn_import_bids(bids_root, subj, derivatives_dir);
        fprintf('  Imported: %d channels, %.1f s at %d Hz\n', ...
            EEG.nbchan, EEG.xmax, EEG.srate);

        % Step 2: high-pass
        EEG = hbn_highpass(EEG, hp_cutoff_hz);

        % Step 3: line noise removal
        EEG = hbn_cleanline(EEG, line_freqs);

        % Step 4: channel rejection
        [EEG, removed] = hbn_chan_reject(EEG, chan_corr_thr);
        entry.removed_chans = removed;
        if ~isempty(removed)
            fprintf('  Removed channels (%d): %s\n', numel(removed), strjoin(removed, ', '));
        end

        % Step 5: save
        out_dir  = fullfile(derivatives_dir, ['sub-' subj], 'eeg');
        if ~exist(out_dir, 'dir'), mkdir(out_dir); end
        out_name = sprintf('sub-%s_task-ThePresent_preproc.set', subj);
        pop_saveset(EEG, 'filename', out_name, 'filepath', out_dir, 'savemode', 'onefile');
        fprintf('  Saved: %s\n', fullfile(out_dir, out_name));

        entry.status = 'ok';

    catch err
        entry.status = 'error';
        entry.msg    = err.message;
        fprintf('  ERROR: %s\n', err.message);
    end

    log(end+1) = entry; %#ok<SAGROW>
end

%% --- Summary ---
ok_n  = sum(strcmp({log.status}, 'ok'));
err_n = sum(strcmp({log.status}, 'error'));
fprintf('\n--- Phase 1 complete: %d ok, %d errors ---\n', ok_n, err_n);

if err_n > 0
    fprintf('Failed subjects:\n');
    for k = find(strcmp({log.status}, 'error'))
        fprintf('  sub-%s: %s\n', log(k).subj, log(k).msg);
    end
end
