% -------------------------------------------------------------------------
% Script to add pmod (2nd-order polynomial) for speed to event .mat files
% -------------------------------------------------------------------------
% USER: set these two paths
inDir  = 'D:\skoltech\sk_term2\mri\D2_CAM_PARS\D2_CAM_PARS\Events';          % folder with original .mat files
outDir = 'D:\skoltech\sk_term2\mri\D2_CAM_PARS\D2_CAM_PARS\Events_pmod';     % folder to save modified .mat files

if ~exist(outDir, 'dir')
    mkdir(outDir);
end

files = dir(fullfile(inDir, '*.mat'));

for k = 1:numel(files)
    inFile  = fullfile(inDir,  files(k).name);
    outFile = fullfile(outDir, files(k).name);

    fprintf('Processing %s\n', inFile);

    % Load original variables
    S = load(inFile);

    % Basic checks
    if ~isfield(S, 'names') || ~isfield(S, 'onsets') || ~isfield(S, 'durations')
        warning('File %s missing names/onsets/durations, skipping.', files(k).name);
        continue;
    end
    if ~isfield(S, 'pars')
        warning('File %s has no pars field, skipping.', files(k).name);
        continue;
    end

    names     = S.names;
    onsets    = S.onsets;
    durations = S.durations;
    pars      = S.pars;

    nCond = numel(names);
    pmod  = struct('name', [], 'param', [], 'poly', []);

    for c = 1:nCond
        % Make sure pars{c} exists and matches number of events
        if c > numel(pars)
            error('File %s: pars missing for condition %d', files(k).name, c);
        end
        if numel(pars{c}) ~= numel(onsets{c})
            warning('File %s: length(pars{%d}) ~= length(onsets{%d}).', ...
                    files(k).name, c, c);
        end

        % Set pmod for condition c: single modulator, 2nd-order polynomial
        pmod(c).name  = {sprintf('%s_speed', names{c})};  % or use pars_names if you prefer
        pmod(c).param = {pars{c}};                        % 1xNevents double
        pmod(c).poly  = {2};                                % 2nd-order expansion
    end

    % Keep other fields if present
    if isfield(S, 'pars_names')
        pars_names = S.pars_names; %#ok<NASGU>
    end

    % Save modified structure (SPM will use names/onsets/durations/pmod)
    if isfield(S, 'pars_names')
        save(outFile, 'names', 'onsets', 'durations', 'pmod', 'pars', 'pars_names');
    else
        save(outFile, 'names', 'onsets', 'durations', 'pmod', 'pars');
    end

    fprintf('Saved modified file to %s\n', outFile);
end

fprintf('Done.\n');
