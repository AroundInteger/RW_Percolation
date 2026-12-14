function opts = stage1_parse_nv(pairs, defaults)
%STAGE1_PARSE_NV  Simple name-value parser (Octave-compatible).
opts = defaults;
if isempty(pairs)
    return;
end
if mod(numel(pairs), 2) ~= 0
    error('Name-value pairs must have even length');
end
keys = fieldnames(defaults);
for k = 1:2:numel(pairs)
    name = char(pairs{k});
    hit = '';
    for j = 1:numel(keys)
        if strcmpi(keys{j}, name)
            hit = keys{j};
            break;
        end
    end
    if isempty(hit)
        error('Unknown parameter: %s', name);
    end
    opts.(hit) = pairs{k + 1};
end
end