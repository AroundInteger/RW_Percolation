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
    CC = cc6_open(mask);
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