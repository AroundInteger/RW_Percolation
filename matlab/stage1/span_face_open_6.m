function s = span_face_open_6(mask, ax)
%SPAN_FACE_OPEN_6  Face-to-face 6-connectivity spanning (open boundaries).
%
%   ax = 1,2,3 for x,y,z.  Uses Image Processing Toolbox bwlabeln when available;
%   otherwise a simple UF fallback on the axis slices.

if nargin < 2
    ax = 3;
end

if ~islogical(mask)
    mask = logical(mask);
end

if exist('bwlabeln', 'file') == 2
    CC = bwlabeln(mask, 6);
    switch ax
        case 1
            a = CC(1, :, :);
            b = CC(end, :, :);
        case 2
            a = CC(:, 1, :);
            b = CC(:, end, :);
        case 3
            a = CC(:, :, 1);
            b = CC(:, :, end);
        otherwise
            error('ax must be 1,2,3');
    end
else
    CC = connected_components_6_open(mask);
    switch ax
        case 1
            a = CC(1, :, :);
            b = CC(end, :, :);
        case 2
            a = CC(:, 1, :);
            b = CC(:, end, :);
        case 3
            a = CC(:, :, 1);
            b = CC(:, :, end);
    end
end

a = unique(a(:));
b = unique(b(:));
a(a == 0) = [];
b(b == 0) = [];
s = ~isempty(intersect(a, b));
end

function CC = connected_components_6_open(mask)
% Minimal 6-connectivity labeling (open boundaries) for modest L.
L = size(mask, 1);
N = L^3;
lab = zeros(N, 1, 'int32');
comp = 0;
for idx = 1:N
    if mask(idx) && lab(idx) == 0
        comp = comp + 1;
        stack = idx;
        lab(idx) = comp;
        while ~isempty(stack)
            v = stack(end);
            stack(end) = [];
            [i, j, k] = ind2sub([L, L, L], v);
            nbrs = [i+1 j k; i-1 j k; i j+1 k; i j-1 k; i j k+1; i j k-1];
            for r = 1:6
                ni = nbrs(r, 1);
                nj = nbrs(r, 2);
                nk = nbrs(r, 3);
                if ni < 1 || ni > L || nj < 1 || nj > L || nk < 1 || nk > L
                    continue;
                end
                u = sub2ind([L, L, L], ni, nj, nk);
                if mask(u) && lab(u) == 0
                    lab(u) = comp;
                    stack(end+1) = u; %#ok<AGROW>
                end
            end
        end
    end
end
CC = reshape(lab, [L, L, L]);